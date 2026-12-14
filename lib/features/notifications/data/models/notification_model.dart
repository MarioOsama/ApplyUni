import 'package:apply_uni_app/core/utils/written_day.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';

/// One item of `GET Notifications/GetNotifications`, read leniently.
///
/// The item's shape is from a real reply captured on 2026-12-05 (spec 008
/// R2, `test/fixtures/api/notifications/list_dev_200.json`): `id`, `title`,
/// `content` (the text), `isRead` and `createdAt` (the time) are read.
/// `type` is not read: its meaning is unknown, and an undocumented enum is not
/// mapped until it is confirmed (CLAUDE.md section 5). `contentType` and
/// `value` are read only to find an application-status target (PROVISIONAL,
/// spec 009 R16: `contentType` 3 with the application's id as `value`, from
/// the backend guide; no real one captured, and dev's `contentType` 6 with a
/// GUID leads nowhere).
///
/// PROVISIONAL (R4): `createdAt` has no offset, and whether the server always
/// writes it in Cairo time is unconfirmed.
///
/// It is hand-written rather than `freezed` + `json_serializable` on
/// purpose: R2's rules say a bad item is skipped, not that the whole list
/// fails, and generated code throws on the first field of the wrong type.
/// Here a wrong type is the same as a missing field, whatever the real
/// names turn out to be.
class NotificationModel {
  const NotificationModel._({
    required this.id,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.isRead,
    required this.contentType,
    required this.value,
  });

  /// The server's id; always positive.
  final int id;

  /// The title; empty when it is missing, not text, or blank.
  final String title;

  /// The text; empty when it is missing, not text, or blank.
  final String body;

  /// When it was sent, in the phone's time; null when missing or unreadable.
  final DateTime? sentAt;

  /// The read flag; `false` when it is missing or not a bool, so the student
  /// sees the item rather than miss it.
  final bool isRead;

  /// The server's kind of content; null when missing or not an integer.
  /// PROVISIONAL (spec 009 R16).
  final int? contentType;

  /// What the notification points at, as text (an application id for kind
  /// 3); null when missing. PROVISIONAL (spec 009 R16).
  final String? value;

  /// Reads one list item; null when it must be skipped.
  ///
  /// An item is skipped when it is not an object, has no positive integer
  /// `id`, or has neither a title nor a text (R2).
  static NotificationModel? tryParse(Object? item) {
    if (item is! Map<Object?, Object?>) return null;
    final id = item['id'];
    if (id is! int || id <= 0) return null;
    final title = _text(item['title']);
    final body = _text(item['content']);
    if (title.isEmpty && body.isEmpty) return null;
    final isRead = item['isRead'];
    return NotificationModel._(
      id: id,
      title: title,
      body: body,
      sentAt: _time(item['createdAt']),
      isRead: isRead is bool && isRead,
      contentType: switch (item['contentType']) {
        final int kind => kind,
        _ => null,
      },
      value: _value(item['value']),
    );
  }

  /// Reads the `data` of the list reply: the kept items, in the server's
  /// order, and how many were skipped.
  ///
  /// Throws a [FormatException] when [data] is not a list at all (the API
  /// client turns it into a parse failure): an error with Retry beats
  /// showing "no notifications" for a reply that could not be read.
  static NotificationListModel parseList(Object? data) {
    if (data is! List<Object?>) {
      throw FormatException(
        'Expected a list of notifications, got ${data.runtimeType}',
      );
    }
    final items = <NotificationModel>[];
    var skipped = 0;
    for (final item in data) {
      final model = tryParse(item);
      if (model == null) {
        skipped++;
      } else {
        items.add(model);
      }
    }
    return NotificationListModel(items: items, skipped: skipped);
  }

  /// The notification this item stands for.
  AppNotification toEntity() => AppNotification(
    id: id,
    title: title,
    body: body,
    sentAt: sentAt,
    isRead: isRead,
    target: NotificationTarget.fromServer(
      contentType: contentType,
      value: value,
    ),
  );

  // Title and text are personal content: never printed (FR-033).
  @override
  String toString() => 'NotificationModel(id: $id, isRead: $isRead)';

  // A number is accepted as its digits; anything but text or a number is "no
  // value". PROVISIONAL (spec 009 R16).
  static String? _value(Object? value) => switch (value) {
    final String s when s.trim().isNotEmpty => s,
    final int i => i.toString(),
    _ => null,
  };

  static String _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : '';

  /// `DateTime.parse` returns UTC for a value with an offset (`+02:00`, `Z`),
  /// which is converted to the phone's time; for a value without one it
  /// returns the wall-clock time as written, which stays as it is, the way
  /// spec 007 reads the server's offset-less `createdDate`. The real
  /// `createdAt` has no offset and up to seven fraction digits (Dart reads
  /// them, keeping microseconds). PROVISIONAL (R4): the time zone it is
  /// written in matched Cairo (+02:00) at capture but is unconfirmed.
  static DateTime? _time(Object? value) {
    if (value is! String) return null;
    // `DateTime.parse` rolls an impossible date over (month 13 becomes the
    // next January), so the written day is checked first.
    if (writtenDay(value) == null) return null;
    final parsed = DateTime.tryParse(value.trim());
    if (parsed == null) return null;
    return parsed.isUtc ? parsed.toLocal() : parsed;
  }
}

/// What [NotificationModel.parseList] read: the items kept and how many were
/// skipped.
class NotificationListModel {
  /// Creates the result.
  const NotificationListModel({required this.items, required this.skipped});

  /// The items kept, in the server's order.
  final List<NotificationModel> items;

  /// How many items of the reply were skipped (R2).
  final int skipped;

  /// The kept items as notifications.
  List<AppNotification> toEntities() => [
    for (final item in items) item.toEntity(),
  ];

  // Counts only, never content.
  @override
  String toString() =>
      'NotificationListModel(kept: ${items.length}, skipped: $skipped)';
}
