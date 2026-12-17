import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:equatable/equatable.dart';

/// One notification in the student's list (spec 008, data-model §1).
///
/// Its fields follow the list reply captured on dev on 2026-12-05 (spec 008
/// R2).
class AppNotification extends Equatable {
  /// Creates an [AppNotification].
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.sentAt,
    this.isRead = false,
    this.target = const NotificationTarget.none(),
  }) : assert(id > 0, 'A notification id is positive');

  /// The server's id: the key for mark-read and for the highlight.
  final int id;

  /// The title as sent. It may be empty, and is shown as sent.
  final String title;

  /// The text as sent. It may be empty, and is shown in full.
  final String body;

  /// When it was sent, in the phone's local time; null when the server sent
  /// none (the row shows no time and sorts last).
  final DateTime? sentAt;

  /// Whether the student has read it. A flag the server doesn't send counts
  /// as unread.
  final bool isRead;

  /// Where a tap leads besides marking it read. PROVISIONAL (spec 009 R16):
  /// `applicationStatus` when the server marks it as an application status
  /// change and names the application; `none` otherwise.
  final NotificationTarget target;

  /// A copy with [isRead] changed.
  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    body: body,
    sentAt: sentAt,
    isRead: isRead ?? this.isRead,
    target: target,
  );

  @override
  List<Object?> get props => [id, title, body, sentAt, isRead, target];

  // Title and text are personal content: never printed (FR-033).
  @override
  String toString() => 'AppNotification(id: $id, isRead: $isRead)';
}
