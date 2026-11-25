import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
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

  group('WatchUploadsUseCase', () {
    test('passes the contract stream through, in order', () async {
      final controller =
          StreamController<Map<DocumentType, UploadJob>>.broadcast();
      addTearDown(controller.close);
      when(() => uploads.jobs).thenAnswer((_) => controller.stream);
      final seen = <Map<DocumentType, UploadJob>>[];
      final subscription = WatchUploadsUseCase(uploads)(
        const NoParams(),
      ).listen(seen.add);
      addTearDown(subscription.cancel);

      const job = UploadJob(
        type: DocumentType.passport,
        fileName: 'a.jpg',
        state: UploadJobUploading(),
      );
      controller
        ..add(const {})
        ..add(const {DocumentType.passport: job});
      await Future<void>.delayed(Duration.zero);

      expect(seen, [
        const <DocumentType, UploadJob>{},
        const {DocumentType.passport: job},
      ]);
    });
  });
}
