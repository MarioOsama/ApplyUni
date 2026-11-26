import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements DocumentsRepository {}

void main() {
  late _MockRepository repository;
  late DeleteDocumentUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = DeleteDocumentUseCase(repository);
  });

  test(
    'asks the repository to delete the slot and returns its answer',
    () async {
      when(
        () => repository.deleteDocument(DocumentType.attachment),
      ).thenAnswer((_) async => const Right(unit));

      final result = await useCase(DocumentType.attachment);

      expect(result, const Right<Failure, Unit>(unit));
      verify(
        () => repository.deleteDocument(DocumentType.attachment),
      ).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test('returns the failure as it is', () async {
    when(
      () => repository.deleteDocument(DocumentType.passport),
    ).thenAnswer((_) async => const Left(Failure.unauthorized()));

    expect(
      await useCase(DocumentType.passport),
      const Left<Failure, Unit>(Failure.unauthorized()),
    );
  });
}
