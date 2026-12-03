import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';

/// Turns a raw push payload into a [PushMessage].
///
/// PROVISIONAL (spec 008 R11): no push has been received from the backend
/// yet, so the shape is the one proposed on 2026-12-01 —
/// `{notification: {title, body}, data: {notificationId: "102"}}`. Replace it
/// with a captured payload (T060).
///
/// It never throws: anything missing or of the wrong type becomes null, so a
/// push the app can't read still opens the list (FR-025).
PushMessage pushMessageFromMap(Map<String, Object?> raw) {
  final notification = _asMap(raw['notification']);
  final data = _asMap(raw['data']);
  return PushMessage(
    notificationId: _positiveId(data?['notificationId']),
    title: _text(notification?['title']),
    body: _text(notification?['body']),
  );
}

Map<Object?, Object?>? _asMap(Object? value) => value is Map ? value : null;

// A blank text is "no text": the banner shows nothing rather than an empty
// line. The text itself is kept as sent, spaces included.
String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

// FCM data values are strings. Surrounding spaces are tolerated; anything that
// is not plain ASCII digits (a sign, a decimal point, a word) is "not
// identified", and so is zero or a number too large for an int.
int? _positiveId(Object? value) {
  final text = switch (value) {
    final String s => s.trim(),
    final int i => i.toString(),
    _ => null,
  };
  if (text == null || !RegExp(r'^[0-9]+$').hasMatch(text)) return null;
  final id = int.tryParse(text);
  return id != null && id > 0 ? id : null;
}
