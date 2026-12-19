import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/upload_job_params.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockUploads extends Mock implements DocumentUploads {}

const _file = PickedFile(
  name: 'a.jpg',
  lengthInBytes: 1,
  kind: FileKind.jpg,
  path: '/a.jpg',
);

void main() {
  late _MockUploads uploads;

  setUpAll(() {
    registerFallbackValue(DocumentType.passport);
    registerFallbackValue(_file);
  });

  setUp(() => uploads = _MockUploads());

  group('RetryUploadUseCase', () {
    test('retries the job by id and returns Right(unit)', () async {
      when(() => uploads.retry(any())).thenAnswer((_) async {});

      final answer = await RetryUploadUseCase(uploads)(
        const UploadJobParams(7),
      );

      expect(answer, const Right<Object, Unit>(unit));
      verify(() => uploads.retry(7)).called(1);
    });
  });

  test('UploadJobParams compare by value', () {
    expect(
      const UploadJobParams(3),
      const UploadJobParams(3),
    );
    expect(const UploadJobParams(3), isNot(const UploadJobParams(4)));
  });
}
