import 'package:equatable/equatable.dart';

/// What the bell's badge shows (data-model §3).
class UnreadBadgeState extends Equatable {
  /// Creates the state. A null or zero [count] means no badge.
  const UnreadBadgeState({this.count});

  /// How many notifications are unread; null while none were loaded.
  final int? count;

  @override
  List<Object?> get props => [count];
}
