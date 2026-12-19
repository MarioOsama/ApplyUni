import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_pre_prompt_shown_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/should_show_pre_prompt_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockShouldShow extends Mock implements ShouldShowPrePromptUseCase {}

class _MockMarkShown extends Mock implements MarkPrePromptShownUseCase {}

class _MockTurnOn extends Mock implements TurnOnNotificationsUseCase {}

/// The pre-prompt's logic (spec 008 US4, T050): when it is due, the flag
/// written as the sheet opens, and what "Turn on notifications" does.
void main() {
  late _MockShouldShow shouldShow;
  late _MockMarkShown markShown;
  late _MockTurnOn turnOn;
  const params = ShouldShowPrePromptParams(signedIn: true);

  setUpAll(() {
    registerFallbackValue(params);
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    shouldShow = _MockShouldShow();
    markShown = _MockMarkShown();
    turnOn = _MockTurnOn();
    when(() => shouldShow(any())).thenAnswer((_) async => const Right(true));
    when(() => markShown(any())).thenAnswer((_) async => const Right(unit));
    when(() => turnOn(any())).thenAnswer(
      (_) async => const Right(NotificationPermission.granted),
    );
  });

  PrePromptCubit build() {
    final cubit = PrePromptCubit(
      shouldShow: shouldShow,
      markShown: markShown,
      turnOn: turnOn,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  group('check', () {
    test('asks the use case as a signed-in student and answers its '
        'verdict', () async {
      final cubit = build();

      expect(await cubit.check(), isTrue);
      verify(() => shouldShow(params)).called(1);

      when(() => shouldShow(any())).thenAnswer((_) async => const Right(false));
      expect(await cubit.check(), isFalse);
    });

    test('changes no state and writes nothing', () async {
      final cubit = build();

      await cubit.check();

      expect(cubit.state, const PrePromptState.idle());
      verifyNever(() => markShown(any()));
    });

    test('a failure of the use case means "not due"', () async {
      when(() => shouldShow(any())).thenAnswer(
        (_) async => const Left(Failure.unknown()),
      );

      expect(await build().check(), isFalse);
    });

    test('one check at a time: a second one while the first reads the '
        'phone is false', () async {
      final slow = Completer<Either<Failure, bool>>();
      when(() => shouldShow(any())).thenAnswer((_) => slow.future);
      final cubit = build();

      final first = cubit.check();
      expect(await cubit.check(), isFalse);
      slow.complete(const Right(true));

      expect(await first, isTrue);
      verify(() => shouldShow(any())).called(1);
    });

    test('a verdict that arrives after the cubit closed is false', () async {
      final slow = Completer<Either<Failure, bool>>();
      when(() => shouldShow(any())).thenAnswer((_) => slow.future);
      final cubit = PrePromptCubit(
        shouldShow: shouldShow,
        markShown: markShown,
        turnOn: turnOn,
      );

      final pending = cubit.check();
      await cubit.close();
      slow.complete(const Right(true));

      expect(await pending, isFalse);
    });
  });

  group('sheetOpened', () {
    test('records the flag at once and says the sheet is open', () async {
      final cubit = build();

      await cubit.sheetOpened();

      verify(() => markShown(const NoParams())).called(1);
      expect(cubit.state, const PrePromptState.open());
    });

    test(
      'after it, no check is due again, and the phone is not asked',
      () async {
        final cubit = build();
        await cubit.sheetOpened();
        cubit.sheetDismissed();

        expect(await cubit.check(), isFalse);
        verifyNever(() => shouldShow(any()));
      },
    );

    test('while the sheet is open no second check is due', () async {
      final cubit = build();
      await cubit.sheetOpened();

      expect(await cubit.check(), isFalse);
    });
  });

  group('sheetDismissed', () {
    test('goes back to idle and asks nothing (FR-019)', () async {
      final cubit = build();
      await cubit.sheetOpened();

      cubit.sheetDismissed();

      expect(cubit.state, const PrePromptState.idle());
      verifyNever(() => turnOn(any()));
    });
  });

  group('turnOn', () {
    test('runs "turn on" through asking, then idle again', () async {
      final states = <PrePromptState>[];
      final answer = Completer<Either<Failure, NotificationPermission>>();
      when(() => turnOn(any())).thenAnswer((_) => answer.future);
      final cubit = build()..stream.listen(states.add);
      await cubit.sheetOpened();

      final done = cubit.turnOn();
      await pumpEventQueue();
      expect(cubit.state, const PrePromptState.asking());
      answer.complete(const Right(NotificationPermission.deniedSettingsOnly));
      await done;
      await pumpEventQueue();

      expect(states, [
        const PrePromptState.open(),
        const PrePromptState.asking(),
        const PrePromptState.idle(),
      ]);
      verify(() => turnOn(const NoParams())).called(1);
    });

    test('whatever the answer, nothing else follows (FR-021)', () async {
      final cubit = build();
      await cubit.sheetOpened();

      await cubit.turnOn();

      expect(cubit.state, const PrePromptState.idle());
      verify(() => markShown(any())).called(1);
    });

    test('a closed cubit does nothing', () async {
      final cubit = PrePromptCubit(
        shouldShow: shouldShow,
        markShown: markShown,
        turnOn: turnOn,
      );
      await cubit.close();

      await cubit.turnOn();
      await cubit.sheetOpened();
      cubit.sheetDismissed();

      verifyNever(() => turnOn(any()));
      verifyNever(() => markShown(any()));
    });
  });
}
