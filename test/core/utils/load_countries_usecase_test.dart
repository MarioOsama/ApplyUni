import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/load_countries_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

void main() {
  test('loads the catalog once and keeps it', () async {
    var loads = 0;
    final catalog = CountryCatalog([]);
    final useCase = LoadCountriesUseCase(() async {
      loads++;
      return catalog;
    });

    final results = await Future.wait([
      useCase(const NoParams()),
      useCase(const NoParams()),
    ]);
    expect(
      await useCase(const NoParams()),
      Right<Failure, CountryCatalog>(catalog),
    );

    expect(results, everyElement(Right<Failure, CountryCatalog>(catalog)));
    expect(loads, 1);
  });

  test('a failed load is a cache failure and is tried again', () async {
    var loads = 0;
    final catalog = CountryCatalog([]);
    final useCase = LoadCountriesUseCase(() async {
      loads++;
      if (loads == 1) throw const FormatException('bad asset');
      return catalog;
    });

    expect(
      await useCase(const NoParams()),
      const Left<Failure, CountryCatalog>(Failure.cache()),
    );
    expect(
      await useCase(const NoParams()),
      Right<Failure, CountryCatalog>(catalog),
    );
    expect(loads, 2);
  });
}
