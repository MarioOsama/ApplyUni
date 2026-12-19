import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/set_language_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockLanguageRepository repository;
  late SetLanguageUseCase setLanguage;

  setUp(() {
    repository = MockLanguageRepository();
    setLanguage = SetLanguageUseCase(repository);
  });

  test('saves the explicit choice and returns Right(unit)', () async {
    when(
      () => repository.save(AppLanguage.ar),
    ).thenAnswer((_) async => const Right<Failure, Unit>(unit));

    expect(await setLanguage(AppLanguage.ar), const Right<Failure, Unit>(unit));
    verify(() => repository.save(AppLanguage.ar)).called(1);
  });

  test('returns a CacheFailure unchanged', () async {
    when(
      () => repository.save(AppLanguage.en),
    ).thenAnswer((_) async => const Left<Failure, Unit>(Failure.cache()));

    expect(
      await setLanguage(AppLanguage.en),
      const Left<Failure, Unit>(Failure.cache()),
    );
    verify(() => repository.save(AppLanguage.en)).called(1);
  });
}
