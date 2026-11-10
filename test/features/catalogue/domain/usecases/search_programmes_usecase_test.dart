import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/usecases/search_programmes_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../catalogue_mocks.dart';
import '../../catalogue_samples.dart';

void main() {
  late MockCatalogueRepository repository;
  late SearchProgrammesUseCase search;

  setUp(() {
    repository = MockCatalogueRepository();
    search = SearchProgrammesUseCase(repository);
  });

  const params = SearchProgrammesParams(
    name: 'Diploma in Accounting',
    levelId: 6,
  );

  test('passes the name and level and returns the programmes', () async {
    final hits = [CatalogueSamples.programme()];
    when(
      () => repository.searchProgrammes('Diploma in Accounting', 6),
    ).thenAnswer((_) async => Right(hits));

    expect(await search(params), Right<Failure, List<Programme>>(hits));
  });

  test('returns the failure', () async {
    when(
      () => repository.searchProgrammes('Diploma in Accounting', 6),
    ).thenAnswer((_) async => const Left(Failure.network()));

    expect(
      await search(params),
      const Left<Failure, List<Programme>>(Failure.network()),
    );
  });

  test('params compare by value', () {
    expect(
      params,
      const SearchProgrammesParams(name: 'Diploma in Accounting', levelId: 6),
    );
    expect(
      params,
      isNot(const SearchProgrammesParams(name: 'Diploma', levelId: 6)),
    );
  });
}
