import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_apply_countries_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';

void main() {
  late MockApplyCountriesRepository repository;
  late GetApplyCountriesUseCase useCase;

  setUp(() {
    repository = MockApplyCountriesRepository();
    useCase = GetApplyCountriesUseCase(repository);
  });

  test('passes the list through', () async {
    const list = [ApplyCountry(code: 'EG', serverName: 'EGYPT')];
    when(
      () => repository.getCountries(),
    ).thenAnswer((_) async => const Right(list));
    expect(
      await useCase(const NoParams()),
      const Right<Failure, List<ApplyCountry>>(list),
    );
    verify(() => repository.getCountries()).called(1);
  });

  test('passes a failure through', () async {
    when(
      () => repository.getCountries(),
    ).thenAnswer((_) async => const Left(Failure.network()));
    expect(
      await useCase(const NoParams()),
      const Left<Failure, List<ApplyCountry>>(NetworkFailure()),
    );
  });
}
