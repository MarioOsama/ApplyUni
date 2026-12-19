import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/features/notifications/data/notifications_store.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_pre_prompt_shown_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/should_show_pre_prompt_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_unread_count_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/unread_badge_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

class _NeverCalledRepository extends Mock implements NotificationsRepository {}

// A phone where the pre-prompt was already shown: never due, so no sheet opens.
class _ShownPush extends Mock implements PushRepository {
  @override
  Future<bool> isPrePromptShown() async => true;
}

/// Registers an [UnreadBadgeCubit] factory in [locator] (the app's `sl` by
/// default) over a store of its own that never loads, so Explore's bell
/// (spec 008 N.5) builds with no badge for a signed-in student.
///
/// For tests that land on Explore signed in but check something else. The
/// badge is tested under `test/features/notifications/` and in
/// `catalogue_slot_builders_test.dart`. Nothing is registered when an
/// [UnreadBadgeCubit] already is. Undo it with [unregisterNoUnreadBadge].
///
/// Explore's pre-prompt slot (spec 008 N.6) also builds a [PrePromptCubit]
/// for a signed-in student, so one is registered here too, over a phone that
/// has shown the sheet already: it is never due, and nothing opens.
void registerNoUnreadBadge([GetIt? locator]) {
  final l = locator ?? sl;
  if (!l.isRegistered<PrePromptCubit>()) {
    l.registerFactory<PrePromptCubit>(() {
      final push = _ShownPush();
      return PrePromptCubit(
        shouldShow: ShouldShowPrePromptUseCase(push),
        markShown: MarkPrePromptShownUseCase(push),
        turnOn: TurnOnNotificationsUseCase(push),
      );
    });
  }
  if (l.isRegistered<UnreadBadgeCubit>()) return;
  l.registerFactory<UnreadBadgeCubit>(
    () => UnreadBadgeCubit(
      WatchUnreadCountUseCase(
        NotificationsStore(repository: _NeverCalledRepository()),
      ),
    ),
  );
}

/// Removes what [registerNoUnreadBadge] registered, if it is there.
Future<void> unregisterNoUnreadBadge([GetIt? locator]) async {
  final l = locator ?? sl;
  if (l.isRegistered<PrePromptCubit>()) await l.unregister<PrePromptCubit>();
  if (l.isRegistered<UnreadBadgeCubit>()) {
    await l.unregister<UnreadBadgeCubit>();
  }
}
