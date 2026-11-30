import 'dart:typed_data';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements DocumentsRepository {}

void main() {
  late _MockRepository repository;
  late GetDocumentContentUseCase useCase;

  setUp(() {
    repository = _MockRepository();
    useCase = GetDocumentContentUseCase(repository);
  });

  test(
    'asks the repository for the file by id and returns its content',
    () async {
      final content = DocumentContent(
        kind: FileKind.png,
        bytes: Uint8List.fromList([1, 2, 3]),
      );
      when(
        () => repository.fetchContent(21),
      ).thenAnswer((_) async => Right(content));

      final result = await useCase(21);

      expect(result, Right<Failure, DocumentContent>(content));
      verify(() => repository.fetchContent(21)).called(1);
      verifyNoMoreInteractions(repository);
    },
  );

  test('a 404 comes back as the server failure it is', () async {
    when(
      () => repository.fetchContent(9),
    ).thenAnswer((_) async => const Left(Failure.server(statusCode: 404)));

    expect(
      await useCase(9),
      const Left<Failure, DocumentContent>(Failure.server(statusCode: 404)),
    );
  });

  test('returns the failure as it is', () async {
    when(
      () => repository.fetchContent(18),
    ).thenAnswer((_) async => const Left(Failure.network()));

    expect(
      await useCase(18),
      const Left<Failure, DocumentContent>(Failure.network()),
    );
  });
}
