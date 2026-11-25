import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/upload_type_params.dart';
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

  group('CancelUploadUseCase', () {
    test('cancels the type and returns Right(unit)', () async {
      when(() => uploads.cancel(any())).thenAnswer((_) async {});

      final answer = await CancelUploadUseCase(uploads)(
        const UploadTypeParams(DocumentType.passport),
      );

      expect(answer, const Right<Object, Unit>(unit));
      verify(() => uploads.cancel(DocumentType.passport)).called(1);
    });
  });
}
