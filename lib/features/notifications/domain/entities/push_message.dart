import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:equatable/equatable.dart';

/// A push message that arrived while the app is open (spec 008,
/// data-model §4).
///
/// Its mapping from the push payload is PROVISIONAL (spec 008 R11). It is
/// never stored and never logged.
class PushMessage extends Equatable {
  /// Creates a [PushMessage].
  const PushMessage({
    this.notificationId,
    this.title,
    this.body,
    this.contentType,
    this.value,
  });

  /// The id of the notification the push is about; null when the payload had
  /// none or an invalid one.
  final int? notificationId;

  /// The title, for the in-app banner only.
  final String? title;

  /// The text, for the in-app banner only.
  final String? body;

  /// The server's kind of content, when the payload carried one.
  /// PROVISIONAL (spec 009 R16).
  final int? contentType;

  /// What the notification points at (an application id for kind 3), when
  /// the payload carried it. PROVISIONAL (spec 009 R16).
  final String? value;

  /// Where a tap on this push leads besides the list. PROVISIONAL (spec 009
  /// R16).
  NotificationTarget get target =>
      NotificationTarget.fromServer(contentType: contentType, value: value);

  /// Whether the payload named a notification.
  bool get hasId => notificationId != null;

  @override
  List<Object?> get props => [notificationId, title, body, contentType, value];

  // Title and text are personal content: never printed (FR-033).
  @override
  String toString() => 'PushMessage(hasId: $hasId)';
}
