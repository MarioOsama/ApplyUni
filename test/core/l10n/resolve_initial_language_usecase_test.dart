import 'dart:ui';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/resolve_initial_language_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockLanguageRepository repository;
  late ResolveInitialLanguageUseCase resolve;

  void givenSaved(AppLanguage? language) {
    when(
      repository.readSaved,
    ).thenAnswer((_) async => Right<Failure, AppLanguage?>(language));
  }

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  setUp(() {
    repository = MockLanguageRepository();
    resolve = ResolveInitialLanguageUseCase(repository);
  });

  test('a valid saved en wins over an Arabic device', () async {
    givenSaved(AppLanguage.en);

    expect(await resolve(const [Locale('ar')]), AppLanguage.en);
  });

  test('a valid saved ar wins over an English device', () async {
    givenSaved(AppLanguage.ar);

    expect(await resolve(const [Locale('en', 'US')]), AppLanguage.ar);
  });

  group('nothing saved', () {
    setUp(() => givenSaved(null));

    test('device [ar_EG] resolves to ar', () async {
      expect(await resolve(const [Locale('ar', 'EG')]), AppLanguage.ar);
    });

    test('device [ar_SA, en] resolves to ar', () async {
      expect(
        await resolve(const [Locale('ar', 'SA'), Locale('en')]),
        AppLanguage.ar,
      );
    });

    test('device [fr] resolves to en', () async {
      expect(await resolve(const [Locale('fr')]), AppLanguage.en);
    });

    test('only the first preferred locale counts: [en, ar] is en', () async {
      expect(
        await resolve(const [Locale('en'), Locale('ar')]),
        AppLanguage.en,
      );
    });

    test('an empty device list resolves to en', () async {
      expect(await resolve(const []), AppLanguage.en);
    });
  });

  test('an invalid saved value falls back to the device rule', () async {
    // The repository reports an unsupported stored value as null.
    givenSaved(null);

    expect(await resolve(const [Locale('ar')]), AppLanguage.ar);
  });

  test('a read failure falls back to the device rule', () async {
    when(repository.readSaved).thenAnswer(
      (_) async => const Left<Failure, AppLanguage?>(Failure.cache()),
    );

    expect(await resolve(const [Locale('ar')]), AppLanguage.ar);
    expect(await resolve(const [Locale('fr')]), AppLanguage.en);
  });

  test('never saves the resolved language', () async {
    givenSaved(null);

    await resolve(const [Locale('ar')]);

    verifyNever(() => repository.save(any()));
  });
}
