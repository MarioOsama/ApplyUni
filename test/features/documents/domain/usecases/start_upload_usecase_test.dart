import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_start_result.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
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

  group('StartUploadUseCase', () {
    for (final result in UploadStartResult.values) {
      test('returns Right($result) from the contract', () async {
        when(
          () => uploads.start(DocumentType.passport, _file),
        ).thenAnswer((_) async => result);

        final answer = await StartUploadUseCase(uploads)(
          const StartUploadParams(DocumentType.passport, _file),
        );

        expect(answer, Right<Object, UploadStartResult>(result));
        verify(() => uploads.start(DocumentType.passport, _file)).called(1);
      });
    }
  });

  test('its params compare by value', () {
    expect(
      const StartUploadParams(DocumentType.passport, _file),
      const StartUploadParams(DocumentType.passport, _file),
    );
  });
}
