import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_missing_universities_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_mocks.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../../apply_samples.dart';

void main() {
  late MockCatalogueRepository catalogue;
  late FindMissingUniversitiesUseCase useCase;

  setUp(() {
    catalogue = MockCatalogueRepository();
    useCase = FindMissingUniversitiesUseCase(catalogue);
  });

  void listHas(List<int> ids) =>
      when(
        () => catalogue.getUniversities(refresh: any(named: 'refresh')),
      ).thenAnswer(
        (_) async =>
            Right([for (final id in ids) CatalogueSamples.university(id: id)]),
      );

  test('reads the list again, not from the cache: the cache would still '
      'hold a university the server just dropped (FR-034)', () async {
    listHas([1, 3]);
    await useCase([ApplySamples.offering(1)]);
    verify(() => catalogue.getUniversities(refresh: true)).called(1);
  });

  test('the listed ones the list no longer has, in the order picked', () async {
    listHas([2, 4]);
    final result = await useCase([
      ApplySamples.offering(5),
      ApplySamples.offering(2),
      ApplySamples.offering(1),
    ]);
    // Lists don't compare by value inside Either.
    expect(result.getOrElse((_) => const []), [5, 1]);
  });

  test('none missing: empty', () async {
    listHas([1, 2]);
    final result = await useCase([
      ApplySamples.offering(1),
      ApplySamples.offering(2),
    ]);
    expect(result.getOrElse((_) => [-1]), isEmpty);
  });

  test('a university that was never on the list (isListed: false, such as '
      "005's university 37) is never reported missing", () async {
    listHas([1]);
    final result = await useCase([
      ApplySamples.offering(1),
      ApplySamples.offering(37, isListed: false),
    ]);
    expect(result.getOrElse((_) => [-1]), isEmpty);
  });

  test("the list can't be read: the failure", () async {
    when(
      () => catalogue.getUniversities(refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Left(Failure.network()));
    final result = await useCase([ApplySamples.offering(1)]);
    expect(result, const Left<Failure, List<int>>(Failure.network()));
  });
}
