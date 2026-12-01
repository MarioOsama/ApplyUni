import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_applications_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../applications_mocks.dart';

void main() {
  late MockApplicationsRepository repository;
  late GetApplicationsUseCase useCase;

  final summary = ApplicationSummary(
    id: 1,
    departmentId: 1,
    sentOn: DateTime(2026, 11, 25),
    universities: const [],
  );

  setUp(() {
    repository = MockApplicationsRepository();
    useCase = GetApplicationsUseCase(repository);
  });

  test('asks without refresh by default and returns the list', () async {
    when(
      () => repository.getApplications(refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => Right([summary]));

    final result = await useCase(const GetApplicationsParams());

    expect(result.getOrElse((_) => const []), [summary]);
    verify(() => repository.getApplications()).called(1);
  });

  test('passes refresh true through', () async {
    when(
      () => repository.getApplications(refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Right([]));

    await useCase(const GetApplicationsParams(refresh: true));

    verify(() => repository.getApplications(refresh: true)).called(1);
  });

  test('returns the failure unchanged', () async {
    when(
      () => repository.getApplications(refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Left(Failure.network()));

    expect(
      await useCase(const GetApplicationsParams()),
      const Left<Failure, List<ApplicationSummary>>(Failure.network()),
    );
  });
}
