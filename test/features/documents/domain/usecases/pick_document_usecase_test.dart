import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class _MockPicker extends Mock implements DocumentPicker {}

class _MockDocuments extends Mock implements DocumentsRepository {}

class _MockUploads extends Mock implements DocumentUploads {}

const _file = PickedFile(
  name: 'a.pdf',
  lengthInBytes: 1,
  kind: FileKind.pdf,
  path: '/a.pdf',
);

StoredDocument _stored(int id, DocumentType type, String name) =>
    StoredDocument(id: id, type: type, fileName: name, kind: FileKind.jpg);

UploadJob _job(int id, String name, {UploadJobState? state}) => UploadJob(
  id: id,
  type: DocumentType.attachment,
  fileName: name,
  state: state ?? const UploadJobUploading(),
);

void main() {
  late _MockPicker picker;
  late _MockDocuments documents;
  late _MockUploads uploads;

  setUpAll(() {
    registerFallbackValue(PickSource.files);
    registerFallbackValue(DocumentType.passport);
  });

  setUp(() {
    picker = _MockPicker();
    documents = _MockDocuments();
    uploads = _MockUploads();
    when(() => documents.getStatus()).thenAnswer(
      (_) async => const Right(DocumentsStatus(complete: false)),
    );
    when(() => uploads.currentJobs).thenReturn(const []);
  });

  PickDocumentUseCase useCase() => PickDocumentUseCase(
    picker: picker,
    documents: documents,
    uploads: uploads,
  );

  Future<void> pickStub([PickResult? result]) async {
    when(
      () => picker.pick(
        any(),
        any(),
        takenNames: any(named: 'takenNames'),
      ),
    ).thenAnswer((_) async => result ?? const PickCancelled());
  }

  group('PickDocumentUseCase', () {
    final results = <PickResult>[
      const Picked(_file),
      const Rejected(TooBig(1), 'big.pdf'),
      const AccessDenied(PickSource.camera),
      const PickCancelled(),
    ];
    for (final result in results) {
      test('returns Right(${result.runtimeType}) from the picker', () async {
        await pickStub(result);

        final answer = await useCase()(
          const PickDocumentParams(
            PickSource.files,
            DocumentType.attachment,
            currentName: 'old.pdf',
          ),
        );

        expect(answer, Right<Object, PickResult>(result));
        verify(
          () => picker.pick(
            PickSource.files,
            DocumentType.attachment,
            takenNames: {'old.pdf'},
          ),
        ).called(1);
      });
    }

    test('passes no names when nothing is listed or running', () async {
      await pickStub();

      await useCase()(
        const PickDocumentParams(PickSource.photos, DocumentType.passport),
      );

      verify(
        () => picker.pick(
          PickSource.photos,
          DocumentType.passport,
          takenNames: <String>{},
        ),
      ).called(1);
    });

    test(
      'avoids every listed document, the passport too, and every running '
      'upload (two photos on one day, a listed photo, a job in flight)',
      () async {
        await pickStub();
        when(() => documents.getStatus()).thenAnswer(
          (_) async => Right(
            DocumentsStatus(
              complete: true,
              passport: _stored(
                1,
                DocumentType.passport,
                'passport-2026-11-25.jpg',
              ),
              attachments: [
                _stored(
                  2,
                  DocumentType.attachment,
                  'attachment-2026-11-25.jpg',
                ),
                _stored(
                  3,
                  DocumentType.attachment,
                  'attachment-2026-11-25-2.jpg',
                ),
              ],
            ),
          ),
        );
        when(() => uploads.currentJobs).thenReturn([
          _job(4, 'attachment-2026-11-25-3.jpg'),
          _job(
            5,
            'failed-one.pdf',
            state: const UploadJobFailed(UploadFailure.network),
          ),
        ]);

        await useCase()(
          const PickDocumentParams(PickSource.camera, DocumentType.attachment),
        );

        verify(
          () => picker.pick(
            PickSource.camera,
            DocumentType.attachment,
            takenNames: {
              'passport-2026-11-25.jpg',
              'attachment-2026-11-25.jpg',
              'attachment-2026-11-25-2.jpg',
              'attachment-2026-11-25-3.jpg',
              'failed-one.pdf',
            },
          ),
        ).called(1);
      },
    );

    test('a list that cannot be read adds no names; the jobs and the '
        'current name still count', () async {
      await pickStub();
      when(() => documents.getStatus()).thenAnswer(
        (_) async => const Left(NetworkFailure()),
      );
      when(() => uploads.currentJobs).thenReturn([_job(1, 'running.jpg')]);

      await useCase()(
        const PickDocumentParams(
          PickSource.camera,
          DocumentType.passport,
          currentName: 'old.jpg',
        ),
      );

      verify(
        () => picker.pick(
          PickSource.camera,
          DocumentType.passport,
          takenNames: {'old.jpg', 'running.jpg'},
        ),
      ).called(1);
    });
  });

  test('its params compare by value and print no file name', () {
    const params = PickDocumentParams(
      PickSource.camera,
      DocumentType.passport,
      currentName: 'secret.jpg',
    );
    expect(
      params,
      const PickDocumentParams(
        PickSource.camera,
        DocumentType.passport,
        currentName: 'secret.jpg',
      ),
    );
    expect(params.toString(), isNot(contains('secret')));
  });
}
