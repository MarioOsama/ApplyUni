import 'dart:ui';

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/language_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockPreferencesService preferences;
  late LanguageRepositoryImpl repository;

  setUp(() {
    preferences = MockPreferencesService();
    repository = LanguageRepositoryImpl(preferences);
  });

  group('readSaved', () {
    test("returns ar for a saved 'ar'", () async {
      when(preferences.readLanguageCode).thenAnswer((_) async => 'ar');

      expect(
        await repository.readSaved(),
        const Right<Failure, AppLanguage?>(AppLanguage.ar),
      );
    });

    test("returns en for a saved 'en'", () async {
      when(preferences.readLanguageCode).thenAnswer((_) async => 'en');

      expect(
        await repository.readSaved(),
        const Right<Failure, AppLanguage?>(AppLanguage.en),
      );
    });

    test('returns null when nothing is saved', () async {
      when(preferences.readLanguageCode).thenAnswer((_) async => null);

      expect(
        await repository.readSaved(),
        const Right<Failure, AppLanguage?>(null),
      );
    });

    for (final invalid in ['fr', 'garbage', '', 'AR', 'ar_EG']) {
      test('ignores the unsupported saved value "$invalid"', () async {
        when(preferences.readLanguageCode).thenAnswer((_) async => invalid);

        expect(
          await repository.readSaved(),
          const Right<Failure, AppLanguage?>(null),
        );
      });
    }

    test('maps a CacheException to CacheFailure without throwing', () async {
      when(preferences.readLanguageCode).thenThrow(const CacheException());

      expect(
        await repository.readSaved(),
        const Left<Failure, AppLanguage?>(Failure.cache()),
      );
    });
  });

  group('save', () {
    test("writes 'ar' and returns unit", () async {
      when(() => preferences.writeLanguageCode(any())).thenAnswer((_) async {});

      final result = await repository.save(AppLanguage.ar);

      expect(result, const Right<Failure, Unit>(unit));
      verify(() => preferences.writeLanguageCode('ar')).called(1);
    });

    test("writes 'en' for English", () async {
      when(() => preferences.writeLanguageCode(any())).thenAnswer((_) async {});

      await repository.save(AppLanguage.en);

      verify(() => preferences.writeLanguageCode('en')).called(1);
    });

    test('maps a CacheException to CacheFailure without throwing', () async {
      when(
        () => preferences.writeLanguageCode(any()),
      ).thenThrow(const CacheException());

      expect(
        await repository.save(AppLanguage.ar),
        const Left<Failure, Unit>(Failure.cache()),
      );
    });
  });

  // The repository relies on these conversions, so they are pinned here.
  group('AppLanguage', () {
    test('en is English, left to right', () {
      expect(AppLanguage.en.locale, const Locale('en'));
      expect(AppLanguage.en.direction, TextDirection.ltr);
    });

    test('ar is Arabic, right to left', () {
      expect(AppLanguage.ar.locale, const Locale('ar'));
      expect(AppLanguage.ar.direction, TextDirection.rtl);
    });

    test('tryParse accepts only the exact codes', () {
      expect(AppLanguage.tryParse('en'), AppLanguage.en);
      expect(AppLanguage.tryParse('ar'), AppLanguage.ar);
      expect(AppLanguage.tryParse(null), isNull);
      expect(AppLanguage.tryParse('AR'), isNull);
      expect(AppLanguage.tryParse('ar_EG'), isNull);
      expect(AppLanguage.tryParse('fr'), isNull);
    });
  });
}
