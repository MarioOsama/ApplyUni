import 'package:apply_uni_app/features/documents/data/models/document_slot_model.dart';
import 'package:apply_uni_app/features/documents/data/models/documents_mine_model.dart';
import 'package:apply_uni_app/features/documents/data/models/uploaded_document_model.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fixture.dart';

Object? _data(String name) {
  final body = fixture('documents/$name.json')['body']! as Map<String, Object?>;
  return body['data'];
}

DocumentsMineModel _mine(String name) =>
    DocumentsMineModel.fromData(_data(name));

Map<String, Object?> _slot(
  String type, {
  bool uploaded = true,
  String? fileName = 'file.pdf',
  String? createdDate = '2026-11-25T13:09:08',
}) => {
  'type': type,
  'uploaded': uploaded,
  'fileName': fileName,
  'driveId': 'FAKE-DRIVE-ID-99',
  'createdDate': createdDate,
};

DocumentsMineModel _mineOf(
  List<Map<String, Object?>> slots, {
  bool? complete,
}) => DocumentsMineModel.fromData({
  'complete': complete ?? slots.length == 2,
  'documents': slots,
});

void main() {
  group('Documents/mine fixtures', () {
    test('mine_empty_200: both slots empty', () {
      final model = _mine('mine_empty_200');
      expect(model.documents, hasLength(2));
      expect(
        model.toEntity(),
        const DocumentsStatus(complete: false),
      );
      expect(model.toEntity().missing, DocumentType.values.toSet());
      expect(model.completeDisagrees, isFalse);
    });

    test('mine_passport_only_200: only the passport', () {
      final status = _mine('mine_passport_only_200').toEntity();
      expect(status.complete, isFalse);
      expect(status.attachment, isNull);
      expect(
        status.passport,
        StoredDocument(
          type: DocumentType.passport,
          fileName: 'passport-specimen.jpg',
          kind: FileKind.jpg,
          uploadedOn: DateTime(2026, 11, 25),
        ),
      );
      expect(_mine('mine_passport_only_200').completeDisagrees, isFalse);
    });

    test('mine_complete_200: both, a jpg passport and a png attachment', () {
      final model = _mine('mine_complete_200');
      final status = model.toEntity();
      expect(status.complete, isTrue);
      expect(status.passport?.kind, FileKind.jpg);
      expect(status.attachment?.kind, FileKind.png);
      expect(status.attachment?.fileName, 'certificate-specimen.png');
      expect(status.missing, isEmpty);
      expect(model.completeDisagrees, isFalse);
    });

    test('mine_unknown_kind_200: notes.txt shows with the unknown kind', () {
      final status = _mine('mine_unknown_kind_200').toEntity();
      expect(status.complete, isTrue);
      expect(status.attachment?.fileName, 'notes.txt');
      expect(status.attachment?.kind, FileKind.unknown);
    });

    test('driveId never reaches the entity or a toString', () {
      final model = _mine('mine_complete_200');
      expect(model.toString(), isNot(contains('DRIVE')));
      expect(model.documents.first.toString(), isNot(contains('DRIVE')));
      expect(model.toEntity().toString(), isNot(contains('DRIVE')));
      expect(
        model.documents.any((slot) => slot.driveId == 'FAKE-DRIVE-ID-01'),
        isTrue,
        reason: 'parsed, though never mapped',
      );
    });

    test('toString hides the file names', () {
      final model = _mine('mine_complete_200');
      expect(model.toString(), isNot(contains('specimen')));
      expect(model.documents.first.toString(), isNot(contains('specimen')));
    });
  });

  group('Documents/upload fixtures', () {
    test('upload_passport_200: a +02:00 date keeps its written day', () {
      final model = UploadedDocumentModel.fromData(
        _data('upload_passport_200'),
      );
      expect(model.driveId, 'FAKE-DRIVE-ID-01');
      expect(
        model.toEntity(),
        StoredDocument(
          type: DocumentType.passport,
          fileName: 'passport-specimen.jpg',
          kind: FileKind.jpg,
          uploadedOn: DateTime(2026, 11, 25),
        ),
      );
    });

    test('upload_attachment_200: a pdf attachment', () {
      final entity = UploadedDocumentModel.fromData(
        _data('upload_attachment_200'),
      ).toEntity();
      expect(entity?.type, DocumentType.attachment);
      expect(entity?.kind, FileKind.pdf);
    });

    test('an unknown type or an empty name maps to null', () {
      expect(
        const UploadedDocumentModel(type: 'Visa', fileName: 'a.pdf').toEntity(),
        isNull,
      );
      expect(
        const UploadedDocumentModel(type: 'Passport', fileName: ' ').toEntity(),
        isNull,
      );
    });

    test('a data that is not an object is a FormatException', () {
      expect(
        () => UploadedDocumentModel.fromData('nope'),
        throwsFormatException,
      );
    });
  });

  group('slot mapping', () {
    test('an unknown type is skipped, not a crash', () {
      final model = _mineOf([
        _slot('Visa'),
        _slot('Passport'),
      ], complete: false);
      final status = model.toEntity();
      expect(status.passport?.type, DocumentType.passport);
      expect(status.attachment, isNull);
    });

    test('the type is matched in any case', () {
      final upper = _mineOf([_slot('PASSPORT'), _slot('ATTACHMENT')]);
      expect(upper.toEntity().missing, isEmpty);
      final lower = _mineOf([_slot('passport'), _slot('attachment')]);
      expect(lower.toEntity().missing, isEmpty);
    });

    test('a null createdDate gives a null uploadedOn', () {
      final status = _mineOf(
        [_slot('Passport', createdDate: null)],
        complete: false,
      ).toEntity();
      expect(status.passport, isNotNull);
      expect(status.passport?.uploadedOn, isNull);
    });

    test('uploaded: true with an empty or missing name is an empty slot', () {
      final emptyName = _mineOf(
        [_slot('Passport', fileName: '')],
        complete: false,
      );
      expect(emptyName.toEntity().passport, isNull);
      final noName = _mineOf(
        [_slot('Passport', fileName: null)],
        complete: false,
      );
      expect(noName.toEntity().passport, isNull);
      const slot = DocumentSlotModel(type: 'Passport', uploaded: true);
      expect(slot.toStoredDocument(), isNull);
    });

    test('uploaded: false is an empty slot even with a name', () {
      final model = _mineOf(
        [_slot('Passport', uploaded: false)],
        complete: false,
      );
      expect(model.toEntity().passport, isNull);
    });

    test('createdDate with no offset keeps its day', () {
      final status = _mineOf(
        [_slot('Passport', createdDate: '2026-11-25T23:59:59.5')],
        complete: false,
      ).toEntity();
      expect(status.passport?.uploadedOn, DateTime(2026, 11, 25));
    });
  });

  group('complete', () {
    test('the server value wins when it says complete with one slot', () {
      final model = _mineOf([_slot('Passport')], complete: true);
      expect(model.toEntity().complete, isTrue);
      expect(model.completeDisagrees, isTrue);
      expect(model.filledSlots, 1);
    });

    test('the server value wins when it says incomplete with two slots', () {
      final model = _mineOf(
        [_slot('Passport'), _slot('Attachment')],
        complete: false,
      );
      expect(model.toEntity().complete, isFalse);
      expect(model.completeDisagrees, isTrue);
      expect(model.filledSlots, 2);
    });

    test('agreement is not reported', () {
      expect(
        _mineOf([_slot('Passport')], complete: false).completeDisagrees,
        isFalse,
      );
    });
  });

  group('envelope', () {
    test('a data that is not an object is a FormatException', () {
      expect(() => DocumentsMineModel.fromData(null), throwsFormatException);
      expect(() => DocumentsMineModel.fromData([]), throwsFormatException);
    });

    test('missing documents parse as none', () {
      final model = DocumentsMineModel.fromData({'complete': false});
      expect(model.documents, isEmpty);
      expect(model.toEntity().missing, hasLength(2));
    });
  });
}
