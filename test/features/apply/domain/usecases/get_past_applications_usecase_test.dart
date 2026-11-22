import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_past_applications_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';

void main() {
  late MockApplyRepository repository;
  late GetPastApplicationsUseCase useCase;

  setUp(() {
    repository = MockApplyRepository();
    useCase = GetPastApplicationsUseCase(repository);
  });

  test("returns the repository's list", () async {
    final list = [
      PastApplication(
        id: 1,
        items: const [
          PastApplicationItem(
            programmeId: 29,
            programmeName: 'Diploma in Accounting',
            universityId: 1,
          ),
        ],
      ),
    ];
    when(
      () => repository.getPastApplications(),
    ).thenAnswer((_) async => Right(list));

    expect(await useCase(const NoParams()), Right<Failure, Object>(list));
  });

  test('an empty list stays a Right', () async {
    when(
      () => repository.getPastApplications(),
    ).thenAnswer((_) async => const Right([]));
    expect(
      (await useCase(const NoParams())).getRight().toNullable(),
      isEmpty,
    );
  });

  test("returns the repository's failure", () async {
    when(
      () => repository.getPastApplications(),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    expect(
      await useCase(const NoParams()),
      const Left<Failure, Object>(NetworkFailure()),
    );
  });
}
