import 'package:equatable/equatable.dart';

/// A push message that arrived while the app is open (spec 008,
/// data-model §4).
///
/// Its mapping from the push payload is PROVISIONAL (spec 008 R11). It is
/// never stored and never logged.
class PushMessage extends Equatable {
  /// Creates a [PushMessage].
  const PushMessage({this.notificationId, this.title, this.body});

  /// The id of the notification the push is about; null when the payload had
  /// none or an invalid one.
  final int? notificationId;

  /// The title, for the in-app banner only.
  final String? title;

  /// The text, for the in-app banner only.
  final String? body;

  /// Whether the payload named a notification.
  bool get hasId => notificationId != null;

  @override
  List<Object?> get props => [notificationId, title, body];

  // Title and text are personal content: never printed (FR-033).
  @override
  String toString() => 'PushMessage(hasId: $hasId)';
}
