import 'package:apply_uni_app/features/documents/domain/entities/attachment_limit.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:flutter_test/flutter_test.dart';

DocumentsStatus _status(int attachments, {int max = 10}) => DocumentsStatus(
  complete: false,
  maxAttachments: max,
  attachments: [
    for (var i = 0; i < attachments; i++)
      StoredDocument(
        id: i + 1,
        type: DocumentType.attachment,
        fileName: 'f$i.pdf',
        kind: FileKind.pdf,
      ),
  ],
);

UploadJob _job(
  UploadJobState state, {
  DocumentType type = DocumentType.attachment,
}) => UploadJob(id: 1, type: type, fileName: 'a.pdf', state: state);

void main() {
  group('attachmentPlacesHeld', () {
    test('counts the listed attachments', () {
      expect(attachmentPlacesHeld(_status(4), const []), 4);
    });

    test('adds uploading, preparing, done and failed attachment jobs', () {
      final jobs = [
        _job(const UploadJobUploading()),
        _job(const UploadJobPreparing()),
        _job(const UploadJobDone()),
        _job(const UploadJobFailed(UploadFailure.network)),
      ];
      expect(attachmentPlacesHeld(_status(2), jobs), 6);
    });

    test('a cancelled job, a job the limit stopped and a passport job hold '
        'none', () {
      final jobs = [
        _job(const UploadJobCancelled()),
        _job(const UploadJobFailed(UploadFailure.attachmentLimit)),
        _job(const UploadJobUploading(), type: DocumentType.passport),
      ];
      expect(attachmentPlacesHeld(_status(2), jobs), 2);
    });
  });

  group('attachmentLimitReached', () {
    test('false below the maximum, true at it', () {
      expect(attachmentLimitReached(_status(9), const []), isFalse);
      expect(attachmentLimitReached(_status(10), const []), isTrue);
    });

    test('running jobs count towards it', () {
      expect(
        attachmentLimitReached(_status(9), [_job(const UploadJobUploading())]),
        isTrue,
      );
    });

    test("the maximum is the status's", () {
      expect(attachmentLimitReached(_status(3, max: 3), const []), isTrue);
      expect(attachmentLimitReached(_status(2, max: 3), const []), isFalse);
    });

    test('a default status allows ten', () {
      expect(
        attachmentLimitReached(
          const DocumentsStatus(complete: false),
          const [],
        ),
        isFalse,
      );
    });
  });
}
