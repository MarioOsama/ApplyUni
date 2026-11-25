import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements DocumentsRepository {}

// The `refresh` of every getStatus call, in order.
List<Object?> _refreshSent(_MockRepository repository) => verify(
  () => repository.getStatus(refresh: captureAny(named: 'refresh')),
).captured;

void main() {
  late _MockRepository repository;
  late GetDocumentsStatusUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = GetDocumentsStatusUseCase(repository);
  });

  test('passes refresh false by default and returns the status', () async {
    const status = DocumentsStatus(complete: false);
    when(
      () => repository.getStatus(refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Right(status));

    final result = await useCase(const GetDocumentsStatusParams());

    expect(result, const Right<Failure, DocumentsStatus>(status));
    expect(_refreshSent(repository), [false]);
  });

  test('passes refresh true through', () async {
    const status = DocumentsStatus(complete: true);
    when(
      () => repository.getStatus(refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Right(status));

    final result = await useCase(
      const GetDocumentsStatusParams(refresh: true),
    );

    expect(result, const Right<Failure, DocumentsStatus>(status));
    expect(_refreshSent(repository), [true]);
  });

  test('a failure comes back as the left side', () async {
    when(
      () => repository.getStatus(refresh: any(named: 'refresh')),
    ).thenAnswer((_) async => const Left(Failure.network()));

    final result = await useCase(const GetDocumentsStatusParams());

    expect(result, const Left<Failure, DocumentsStatus>(Failure.network()));
  });
}
