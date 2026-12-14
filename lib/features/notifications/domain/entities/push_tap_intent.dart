import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:equatable/equatable.dart';

/// What a tap on a push (the system's or the in-app banner) asks the router
/// to open (spec 008, data-model §4).
class PushTapIntent extends Equatable {
  /// Creates a [PushTapIntent].
  const PushTapIntent({this.notificationId, this.contentType, this.value});

  /// The notification to highlight; null opens the list with no highlight.
  final int? notificationId;

  /// The server's kind of content, when the push carried one. PROVISIONAL
  /// (spec 009 R16).
  final int? contentType;

  /// What the push points at (an application id for kind 3), when it carried
  /// it. PROVISIONAL (spec 009 R16).
  final String? value;

  /// The screen opened over the list: the application's details for a status
  /// notification, nothing otherwise. PROVISIONAL (spec 009 R16).
  NotificationTarget get target =>
      NotificationTarget.fromServer(contentType: contentType, value: value);

  @override
  List<Object?> get props => [notificationId, contentType, value];
}
