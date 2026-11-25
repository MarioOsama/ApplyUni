import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../applications_mocks.dart';
import '../../applications_samples.dart';

void main() {
  late MockApplicationsRepository repository;
  late GetApplicationUseCase useCase;

  setUp(() {
    repository = MockApplicationsRepository();
    useCase = GetApplicationUseCase(repository);
  });

  test('asks the repository for the id and returns its lookup', () async {
    final found = ApplicationFound(
      ApplicationDetails(summary: ApplicationsSamples.application(id: 25)),
    );
    when(
      () => repository.getApplication(25),
    ).thenAnswer((_) async => Right(found));

    final result = await useCase(const GetApplicationParams(25));

    expect(result, Right<Failure, ApplicationLookup>(found));
    verify(() => repository.getApplication(25)).called(1);
  });

  test('not found comes back as a right value', () async {
    when(
      () => repository.getApplication(any()),
    ).thenAnswer((_) async => const Right(ApplicationNotFound()));

    expect(
      await useCase(const GetApplicationParams(7)),
      const Right<Failure, ApplicationLookup>(ApplicationNotFound()),
    );
  });

  test('a failure comes back on the left', () async {
    when(
      () => repository.getApplication(any()),
    ).thenAnswer((_) async => const Left(Failure.network()));

    expect(
      await useCase(const GetApplicationParams(7)),
      const Left<Failure, ApplicationLookup>(Failure.network()),
    );
  });

  test('the params compare by id', () {
    expect(const GetApplicationParams(1), const GetApplicationParams(1));
    expect(const GetApplicationParams(1), isNot(const GetApplicationParams(2)));
  });
}
