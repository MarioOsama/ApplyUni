import 'package:equatable/equatable.dart';

/// What a tap on a push (the system's or the in-app banner) asks the router
/// to open (spec 008, data-model §4).
class PushTapIntent extends Equatable {
  /// Creates a [PushTapIntent].
  const PushTapIntent({this.notificationId});

  /// The notification to highlight; null opens the list with no highlight.
  final int? notificationId;

  @override
  List<Object?> get props => [notificationId];
}
