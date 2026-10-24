import 'dart:async';
import 'dart:ui';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockResolveInitialLanguageUseCase resolveInitialLanguage;
  late MockSetLanguageUseCase setLanguage;
  late MockAppLogger logger;

  LocaleCubit buildCubit() => LocaleCubit(
    resolveInitialLanguage: resolveInitialLanguage,
    setLanguage: setLanguage,
    logger: logger,
  );

  setUpAll(() {
    registerFallbackValue(AppLanguage.en);
    registerFallbackValue(<Locale>[]);
  });

  setUp(() {
    resolveInitialLanguage = MockResolveInitialLanguageUseCase();
    setLanguage = MockSetLanguageUseCase();
    logger = MockAppLogger();
  });

  test('starts in English', () {
    expect(buildCubit().state.language, AppLanguage.en);
  });

  test('LocaleState defaults to English', () {
    expect(const LocaleState().language, AppLanguage.en);
  });

  group('init', () {
    blocTest<LocaleCubit, LocaleState>(
      'emits ar for an Arabic device',
      setUp: () => when(
        () => resolveInitialLanguage(const [Locale('ar')]),
      ).thenAnswer((_) async => AppLanguage.ar),
      build: buildCubit,
      act: (cubit) => cubit.init(const [Locale('ar')]),
      expect: () => const [LocaleState(language: AppLanguage.ar)],
      verify: (_) => verifyNever(() => setLanguage(any())),
    );

    blocTest<LocaleCubit, LocaleState>(
      'stays en for a French device',
      setUp: () => when(
        () => resolveInitialLanguage(const [Locale('fr')]),
      ).thenAnswer((_) async => AppLanguage.en),
      build: buildCubit,
      act: (cubit) => cubit.init(const [Locale('fr')]),
      // bloc lets a Cubit's first emit through even when it equals the
      // initial state, so the resolved English is emitted once.
      expect: () => [
        isA<LocaleState>().having(
          (s) => s.language,
          'language',
          AppLanguage.en,
        ),
      ],
      verify: (_) => verifyNever(() => setLanguage(any())),
    );

    blocTest<LocaleCubit, LocaleState>(
      'a saved choice wins over the device language',
      // The use case owns the rule; the cubit emits whatever it resolves,
      // here a saved ar on an English device.
      setUp: () => when(
        () => resolveInitialLanguage(const [Locale('en')]),
      ).thenAnswer((_) async => AppLanguage.ar),
      build: buildCubit,
      act: (cubit) => cubit.init(const [Locale('en')]),
      expect: () => const [LocaleState(language: AppLanguage.ar)],
      verify: (_) => verifyNever(() => setLanguage(any())),
    );
  });

  group('setLanguage', () {
    blocTest<LocaleCubit, LocaleState>(
      'emits ar and persists the choice',
      setUp: () => when(
        () => setLanguage(AppLanguage.ar),
      ).thenAnswer((_) async => const Right<Failure, Unit>(unit)),
      build: buildCubit,
      act: (cubit) => cubit.setLanguage(AppLanguage.ar),
      expect: () => const [LocaleState(language: AppLanguage.ar)],
      verify: (_) {
        verify(() => setLanguage(AppLanguage.ar)).called(1);
        verifyNever(() => logger.warning(any()));
      },
    );

    blocTest<LocaleCubit, LocaleState>(
      'keeps the new language and logs a warning when saving fails',
      setUp: () => when(
        () => setLanguage(AppLanguage.ar),
      ).thenAnswer((_) async => const Left<Failure, Unit>(Failure.cache())),
      build: buildCubit,
      act: (cubit) => cubit.setLanguage(AppLanguage.ar),
      expect: () => const [LocaleState(language: AppLanguage.ar)],
      verify: (cubit) {
        expect(cubit.state, const LocaleState(language: AppLanguage.ar));
        verify(() => logger.warning(any())).called(1);
      },
    );

    blocTest<LocaleCubit, LocaleState>(
      'switches the state before the save completes',
      setUp: () {
        when(() => setLanguage(AppLanguage.ar)).thenAnswer(
          (_) => Future<Either<Failure, Unit>>.delayed(
            const Duration(milliseconds: 50),
            () => const Right(unit),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) {
        // Not awaited: the UI must switch without waiting for storage.
        unawaited(cubit.setLanguage(AppLanguage.ar));
        expect(cubit.state, const LocaleState(language: AppLanguage.ar));
      },
      wait: const Duration(milliseconds: 100),
      expect: () => const [LocaleState(language: AppLanguage.ar)],
    );
  });
}
