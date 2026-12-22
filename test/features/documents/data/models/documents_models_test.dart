import 'package:apply_uni_app/features/documents/data/models/document_file_model.dart';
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

Map<String, Object?> _file(
  int id, {
  String? fileName = 'file.pdf',
  String? createdDate = '2026-11-25T13:09:08',
}) => {
  'id': id,
  'fileName': fileName,
  'driveId': 'FAKE-DRIVE-ID-99',
  'createdDate': createdDate,
};

Map<String, Object?> _slot(String type, List<Map<String, Object?>> files) => {
  'type': type,
  'uploaded': files.isNotEmpty,
  'files': files,
};

DocumentsMineModel _mineOf(
  List<Map<String, Object?>> slots, {
  bool complete = false,
  Object? maxAttachments = 10,
}) => DocumentsMineModel.fromData({
  'complete': complete,
  'maxAttachments': ?maxAttachments,
  'documents': slots,
});

void main() {
  group('Documents/mine fixtures', () {
    test('mine_empty_200 (PROVISIONAL): both types, no files', () {
      final model = _mine('mine_empty_200');
      expect(model.documents, hasLength(2));
      expect(model.toEntity(), const DocumentsStatus(complete: false));
      expect(model.toEntity().missing, DocumentType.values.toSet());
      expect(model.completeDisagrees, isFalse);
      expect(model.filledSlots, 0);
    });

    test('prod_mine_empty_200 (prod, 2026-12-22): both types, no files', () {
      final model = _mine('prod_mine_empty_200');
      expect(model.documents, hasLength(2));
      expect(model.toEntity(), const DocumentsStatus(complete: false));
      expect(model.toEntity().maxAttachments, 10);
      expect(model.toEntity().missing, DocumentType.values.toSet());
      expect(model.completeDisagrees, isFalse);
      expect(model.filledSlots, 0);
    });

    test('prod_mine_complete_200 (prod, 2026-12-22): a jpg passport (id 1) '
        'and a pdf attachment (id 2), complete', () {
      final model = _mine('prod_mine_complete_200');
      final status = model.toEntity();
      expect(status.complete, isTrue);
      expect(status.passport?.id, 1);
      expect(status.passport?.type, DocumentType.passport);
      expect(status.passport?.kind, FileKind.jpg);
      expect(status.passport?.fileName, 'passport-specimen.jpg');
      expect(status.attachments.single.id, 2);
      expect(status.attachments.single.kind, FileKind.pdf);
      expect(
        status.attachments.single.fileName,
        'high-school-certificate-specimen.pdf',
      );
      // `createdDate` has no offset, as on dev.
      expect(status.passport?.uploadedOn, DateTime(2026, 12, 22));
      expect(status.missing, isEmpty);
      expect(model.completeDisagrees, isFalse);
    });

    test('mine_passport_only_200: the passport (id 13) only', () {
      final model = _mine('mine_passport_only_200');
      final status = model.toEntity();
      expect(status.complete, isFalse);
      expect(status.attachments, isEmpty);
      expect(
        status.passport,
        StoredDocument(
          id: 13,
          type: DocumentType.passport,
          fileName: 'passport-specimen.jpg',
          kind: FileKind.jpg,
          uploadedOn: DateTime(2026, 11, 27),
        ),
      );
      expect(status.maxAttachments, 10);
      expect(model.completeDisagrees, isFalse);
    });

    test('mine_attachment_only_200: one pdf attachment (id 16)', () {
      final model = _mine('mine_attachment_only_200');
      final status = model.toEntity();
      expect(status.complete, isFalse);
      expect(status.passport, isNull);
      expect(status.attachments.map((file) => file.id), [16]);
      expect(status.attachments.single.kind, FileKind.pdf);
      expect(status.attachments.single.type, DocumentType.attachment);
      expect(status.missing, {DocumentType.passport});
      expect(model.completeDisagrees, isFalse);
    });

    test('mine_complete_200: a jpg passport and a pdf attachment', () {
      final model = _mine('mine_complete_200');
      final status = model.toEntity();
      expect(status.complete, isTrue);
      expect(status.passport?.id, 13);
      expect(status.passport?.kind, FileKind.jpg);
      expect(status.attachments.single.id, 14);
      expect(status.attachments.single.kind, FileKind.pdf);
      expect(status.attachments.single.fileName, 'transcript-specimen.pdf');
      expect(status.missing, isEmpty);
      expect(model.completeDisagrees, isFalse);
    });

    test('mine_ten_attachments_200: ten attachments, oldest first, the '
        'passport, full', () {
      final status = _mine('mine_ten_attachments_200').toEntity();
      expect(status.complete, isTrue);
      expect(status.passport?.id, 18);
      expect(status.passport?.fileName, 'passport-specimen-2.png');
      expect(status.passport?.kind, FileKind.png);
      expect(status.attachments.map((file) => file.id), [
        for (var id = 19; id <= 28; id++) id,
      ]);
      expect(status.attachmentsFull, isTrue);
      // The same name is kept as separate files.
      final names = status.attachments.map((file) => file.fileName);
      expect(names.toSet().length, lessThan(names.length));
      // The server's order is kept, never re-sorted.
      final dates = [for (final file in status.attachments) file.uploadedOn!];
      expect(dates, [...dates]..sort());
    });

    test('mine_ten_attachments_no_passport_200: ten files, no passport', () {
      final model = _mine('mine_ten_attachments_no_passport_200');
      final status = model.toEntity();
      expect(status.complete, isFalse);
      expect(status.passport, isNull);
      expect(status.attachments, hasLength(10));
      expect(status.attachmentsFull, isTrue);
      expect(status.missing, {DocumentType.passport});
      expect(model.completeDisagrees, isFalse);
    });

    test('a name edited to .txt maps to the unknown kind', () {
      final data = Map<String, Object?>.of(
        _data('mine_complete_200')! as Map<String, Object?>,
      );
      final documents = (data['documents']! as List<Object?>)
          .cast<Map<String, Object?>>()
          .map((slot) {
            if (slot['type'] != 'Attachment') return slot;
            final files = (slot['files']! as List<Object?>)
                .cast<Map<String, Object?>>();
            return {
              ...slot,
              'files': [
                for (final file in files) {...file, 'fileName': 'notes.txt'},
              ],
            };
          })
          .toList();
      final status = DocumentsMineModel.fromData({
        ...data,
        'documents': documents,
      }).toEntity();
      expect(status.attachments.single.fileName, 'notes.txt');
      expect(status.attachments.single.kind, FileKind.unknown);
    });

    test('driveId never reaches the entity or a toString', () {
      final model = _mine('mine_complete_200');
      expect(model.toString(), isNot(contains('DRIVE')));
      expect(model.documents.first.toString(), isNot(contains('DRIVE')));
      expect(
        model.documents.first.files.first.toString(),
        isNot(contains('DRIVE')),
      );
      expect(model.toEntity().toString(), isNot(contains('DRIVE')));
      expect(
        model.documents.any(
          (slot) =>
              slot.files.any((file) => file.driveId == 'FAKE-DRIVE-ID-01'),
        ),
        isTrue,
        reason: 'parsed, though never mapped',
      );
    });

    test('toString hides the file names', () {
      final model = _mine('mine_complete_200');
      expect(model.toString(), isNot(contains('specimen')));
      expect(model.documents.first.toString(), isNot(contains('specimen')));
      expect(
        model.documents.first.files.first.toString(),
        isNot(contains('specimen')),
      );
    });
  });

  group('Documents/upload fixtures', () {
    test('upload_passport_200: a +02:00 date keeps its written day', () {
      final model = UploadedDocumentModel.fromData(
        _data('upload_passport_200'),
      );
      expect(model.files.single.driveId, 'FAKE-DRIVE-ID-16');
      expect(
        model.toEntity(),
        StoredDocument(
          id: 18,
          type: DocumentType.passport,
          fileName: 'passport-specimen.jpg',
          kind: FileKind.jpg,
          uploadedOn: DateTime(2026, 11, 29),
        ),
      );
    });

    test('upload_passport_replace_200: the same id, a new name', () {
      final first = UploadedDocumentModel.fromData(
        _data('upload_passport_200'),
      ).toEntity();
      final second = UploadedDocumentModel.fromData(
        _data('upload_passport_replace_200'),
      ).toEntity();
      expect(second?.id, first?.id);
      expect(second?.fileName, 'passport-specimen-2.png');
      expect(second?.kind, FileKind.png);
    });

    test('upload_attachment_200: a pdf attachment with its id', () {
      final entity = UploadedDocumentModel.fromData(
        _data('upload_attachment_200'),
      ).toEntity();
      expect(entity?.id, 16);
      expect(entity?.type, DocumentType.attachment);
      expect(entity?.kind, FileKind.pdf);
    });

    test('prod_upload_passport_200 and prod_upload_attachment_200 (prod, '
        '2026-12-22): the stored file with its id', () {
      final passport = UploadedDocumentModel.fromData(
        _data('prod_upload_passport_200'),
      ).toEntity();
      expect(passport?.id, 1);
      expect(passport?.type, DocumentType.passport);
      expect(passport?.kind, FileKind.jpg);
      expect(passport?.fileName, 'passport-specimen.jpg');
      final attachment = UploadedDocumentModel.fromData(
        _data('prod_upload_attachment_200'),
      ).toEntity();
      expect(attachment?.id, 2);
      expect(attachment?.type, DocumentType.attachment);
      expect(attachment?.kind, FileKind.pdf);
    });

    test('the limit 400 is an error envelope, not a model', () {
      final body =
          fixture('documents/upload_attachment_limit_400.json')['body']!
              as Map<String, Object?>;
      expect(body['data'], isNull);
      expect(
        () => UploadedDocumentModel.fromData(body['data']),
        throwsFormatException,
      );
    });

    test('failed is ignored, whatever it holds', () {
      final model = UploadedDocumentModel.fromData({
        'type': 'Attachment',
        'files': [_file(5, fileName: 'a.pdf')],
        'failed': [
          {'fileName': 'b.pdf', 'reason': 'x'},
        ],
      });
      expect(model.toEntity()?.id, 5);
    });

    test('an unknown type, an empty name or no file maps to null', () {
      expect(
        const UploadedDocumentModel(
          type: 'Visa',
          files: [DocumentFileModel(id: 1, fileName: 'a.pdf')],
        ).toEntity(),
        isNull,
      );
      expect(
        const UploadedDocumentModel(
          type: 'Passport',
          files: [DocumentFileModel(id: 1, fileName: ' ')],
        ).toEntity(),
        isNull,
      );
      expect(const UploadedDocumentModel(type: 'Passport').toEntity(), isNull);
    });

    test('a 200 with no usable file is a FormatException (a failure)', () {
      for (final data in [
        {'type': 'Passport', 'files': <Object?>[], 'failed': <Object?>[]},
        {'type': 'Passport'},
        {
          'type': 'Passport',
          'files': [_file(1, fileName: '')],
        },
        {
          'type': 'Visa',
          'files': [_file(1)],
        },
      ]) {
        expect(
          () => UploadedDocumentModel.fromData(data),
          throwsFormatException,
          reason: '$data',
        );
      }
    });

    test('a data that is not an object is a FormatException', () {
      expect(
        () => UploadedDocumentModel.fromData('nope'),
        throwsFormatException,
      );
    });

    test('toString hides the names and ids', () {
      final model = UploadedDocumentModel.fromData(
        _data('upload_passport_200'),
      );
      expect(model.toString(), isNot(contains('specimen')));
      expect(model.toString(), isNot(contains('DRIVE')));
    });
  });

  group('file mapping', () {
    test('an unknown type is skipped, not a crash', () {
      final model = _mineOf([
        _slot('Visa', [_file(1)]),
        _slot('Passport', [_file(2)]),
      ]);
      final status = model.toEntity();
      expect(status.passport?.id, 2);
      expect(status.attachments, isEmpty);
    });

    test('the type is matched in any case', () {
      final upper = _mineOf([
        _slot('PASSPORT', [_file(1)]),
        _slot('ATTACHMENT', [_file(2)]),
      ]);
      expect(upper.toEntity().missing, isEmpty);
      final lower = _mineOf([
        _slot('passport', [_file(1)]),
        _slot('attachment', [_file(2)]),
      ]);
      expect(lower.toEntity().missing, isEmpty);
    });

    test('a null createdDate gives a null uploadedOn', () {
      final status = _mineOf([
        _slot('Passport', [_file(1, createdDate: null)]),
      ]).toEntity();
      expect(status.passport, isNotNull);
      expect(status.passport?.uploadedOn, isNull);
    });

    test('a file with an empty or missing name is skipped', () {
      final status = _mineOf([
        _slot('Passport', [_file(1, fileName: '')]),
        _slot('Attachment', [
          _file(2, fileName: null),
          _file(3, fileName: '  '),
          _file(4, fileName: 'ok.pdf'),
        ]),
      ]).toEntity();
      expect(status.passport, isNull);
      expect(status.attachments.map((file) => file.id), [4]);
      const slot = DocumentSlotModel(
        type: 'Passport',
        uploaded: true,
        files: [DocumentFileModel(id: 1)],
      );
      expect(slot.toStoredDocuments(), isEmpty);
    });

    test('the files of a type keep the server order, same names included', () {
      final status = _mineOf([
        _slot('Attachment', [
          _file(30, fileName: 'a.pdf'),
          _file(10, fileName: 'a.pdf'),
          _file(20, fileName: 'b.png'),
        ]),
      ]).toEntity();
      expect(status.attachments.map((file) => file.id), [30, 10, 20]);
    });

    test('a passport slot with several files keeps the first', () {
      final status = _mineOf([
        _slot('Passport', [_file(1), _file(2)]),
      ]).toEntity();
      expect(status.passport?.id, 1);
    });

    test('createdDate with no offset keeps its day', () {
      final status = _mineOf([
        _slot('Passport', [_file(1, createdDate: '2026-11-25T23:59:59.5')]),
      ]).toEntity();
      expect(status.passport?.uploadedOn, DateTime(2026, 11, 25));
    });

    test('the kind comes from the name', () {
      final status = _mineOf([
        _slot('Attachment', [
          _file(1, fileName: 'a.PDF'),
          _file(2, fileName: 'b.jpeg'),
          _file(3, fileName: 'c.docx'),
        ]),
      ]).toEntity();
      expect(status.attachments.map((file) => file.kind), [
        FileKind.pdf,
        FileKind.jpg,
        FileKind.unknown,
      ]);
    });
  });

  group('maxAttachments', () {
    test('the server value is kept', () {
      expect(_mineOf([], maxAttachments: 5).toEntity().maxAttachments, 5);
    });

    test('a missing or non-positive value is 10', () {
      expect(_mineOf([], maxAttachments: null).toEntity().maxAttachments, 10);
      expect(_mineOf([], maxAttachments: 0).toEntity().maxAttachments, 10);
      expect(_mineOf([], maxAttachments: -3).toEntity().maxAttachments, 10);
    });
  });

  group('complete', () {
    test('the server value wins when it says complete with one type', () {
      final model = _mineOf([
        _slot('Passport', [_file(1)]),
      ], complete: true);
      expect(model.toEntity().complete, isTrue);
      expect(model.completeDisagrees, isTrue);
      expect(model.filledSlots, 1);
    });

    test('the server value wins when it says incomplete with both types', () {
      final model = _mineOf([
        _slot('Passport', [_file(1)]),
        _slot('Attachment', [_file(2), _file(3)]),
      ]);
      expect(model.toEntity().complete, isFalse);
      expect(model.completeDisagrees, isTrue);
      expect(model.filledSlots, 2);
    });

    test('agreement is not reported', () {
      expect(
        _mineOf([
          _slot('Passport', [_file(1)]),
        ]).completeDisagrees,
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

    test('a slot with no files key has none', () {
      final model = DocumentsMineModel.fromData({
        'documents': [
          {'type': 'Passport', 'uploaded': false},
        ],
      });
      expect(model.toEntity().passport, isNull);
    });
  });
}
