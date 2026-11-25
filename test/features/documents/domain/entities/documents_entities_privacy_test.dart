import 'dart:typed_data';

import 'package:apply_uni_app/features/documents/domain/entities/document_content.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:flutter_test/flutter_test.dart';

const _name = 'ali-secret-passport.jpg';
const _path = '/tmp/ali-secret-temp/photo.jpg';

void main() {
  group('toString never shows a file name, a path or bytes', () {
    void hides(Object value) {
      final text = value.toString();
      expect(text, isNot(contains('secret')));
      expect(text, isNot(contains('ali')));
      expect(text, isNot(contains('/tmp')));
    }

    test('StoredDocument', () {
      hides(
        const StoredDocument(
          type: DocumentType.passport,
          fileName: _name,
          kind: FileKind.jpg,
        ),
      );
    });

    test('DocumentContent', () {
      final text = DocumentContent(
        kind: FileKind.pdf,
        bytes: Uint8List.fromList([1, 2, 3]),
      ).toString();
      expect(text, isNot(contains('1, 2, 3')));
    });

    test('PickedFile', () {
      hides(
        const PickedFile(
          name: _name,
          lengthInBytes: 10,
          kind: FileKind.jpg,
          path: _path,
        ),
      );
    });

    test('Rejected', () {
      hides(const Rejected(UnsupportedType(), _name));
    });

    test('UploadJob', () {
      hides(
        const UploadJob(
          type: DocumentType.passport,
          fileName: _name,
          state: UploadJobUploading(),
        ),
      );
    });
  });

  group('equality', () {
    test('TooBig compares its size', () {
      expect(const TooBig(10), const TooBig(10));
      expect(const TooBig(10), isNot(const TooBig(11)));
    });

    test('rejection cases differ from each other', () {
      expect(const UnsupportedType(), isNot(const Unusable()));
    });

    test('pick results', () {
      const file = PickedFile(
        name: 'a.pdf',
        lengthInBytes: 1,
        kind: FileKind.pdf,
        path: 'p',
      );
      expect(const Picked(file), const Picked(file));
      expect(
        const Rejected(TooBig(5), 'a.pdf'),
        const Rejected(TooBig(5), 'a.pdf'),
      );
      expect(
        const AccessDenied(PickSource.camera),
        isNot(const AccessDenied(PickSource.photos)),
      );
      expect(const PickCancelled(), const PickCancelled());
    });

    test('upload job states', () {
      expect(
        const UploadJobFailed(UploadFailure.network),
        const UploadJobFailed(UploadFailure.network),
      );
      expect(
        const UploadJobFailed(UploadFailure.network),
        isNot(const UploadJobFailed(UploadFailure.timeout)),
      );
      expect(const UploadJobDone(), isNot(const UploadJobCancelled()));
    });
  });
}
