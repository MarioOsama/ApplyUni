import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_unread_count_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/unread_badge_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'unread_badge_state.dart';

/// The unread count on Explore's bell (N.5; spec 008 US3).
///
/// It only follows the shared notifications: loading them is the app's job
/// (the lifecycle binding), so it asks the server for nothing. It starts
/// with the count the store holds now, so the first frame already has the
/// badge, and it is not global: the app layer provides it where the bell
/// is, for a signed-in student only.
class UnreadBadgeCubit extends Cubit<UnreadBadgeState> {
  /// Creates the cubit and starts following the count.
  UnreadBadgeCubit(WatchUnreadCountUseCase watchUnreadCount)
    : super(UnreadBadgeState(count: watchUnreadCount.current)) {
    _changes = watchUnreadCount(
      const NoParams(),
    ).listen((count) => emit(UnreadBadgeState(count: count)));
  }

  late final StreamSubscription<int?> _changes;

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
