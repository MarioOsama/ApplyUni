import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:flutter_test/flutter_test.dart';

const _passport = StoredDocument(
  id: 1,
  type: DocumentType.passport,
  fileName: 'ali-passport.jpg',
  kind: FileKind.jpg,
);
const _attachment = StoredDocument(
  id: 2,
  type: DocumentType.attachment,
  fileName: 'ali-transcript.pdf',
  kind: FileKind.pdf,
);

List<StoredDocument> _attachments(int count) => [
  for (var i = 0; i < count; i++)
    StoredDocument(
      id: 100 + i,
      type: DocumentType.attachment,
      // The same name, as the server keeps it.
      fileName: 'ali-transcript.pdf',
      kind: FileKind.pdf,
    ),
];

void main() {
  group('DocumentsStatus.missing', () {
    test('nothing uploaded → both types', () {
      expect(const DocumentsStatus(complete: false).missing, {
        DocumentType.passport,
        DocumentType.attachment,
      });
    });

    test('only the passport → the attachment', () {
      expect(
        const DocumentsStatus(passport: _passport, complete: false).missing,
        {DocumentType.attachment},
      );
    });

    test('only attachments → the passport', () {
      expect(
        DocumentsStatus(attachments: _attachments(3), complete: false).missing,
        {DocumentType.passport},
      );
    });

    test('a passport and an attachment → empty', () {
      expect(
        const DocumentsStatus(
          passport: _passport,
          attachments: [_attachment],
          complete: true,
        ).missing,
        isEmpty,
      );
    });
  });

  group('DocumentsStatus.complete', () {
    test('is the server value, not derived from the files', () {
      expect(
        const DocumentsStatus(
          passport: _passport,
          attachments: [_attachment],
          complete: false,
        ).complete,
        isFalse,
      );
      expect(const DocumentsStatus(complete: true).complete, isTrue);
    });
  });

  group('DocumentsStatus.attachmentsFull', () {
    test('the default maximum is 10', () {
      expect(DocumentsStatus.defaultMaxAttachments, 10);
      expect(const DocumentsStatus(complete: false).maxAttachments, 10);
    });

    test('false below the maximum, true at it', () {
      expect(
        DocumentsStatus(
          attachments: _attachments(9),
          complete: false,
        ).attachmentsFull,
        isFalse,
      );
      expect(
        DocumentsStatus(
          attachments: _attachments(10),
          complete: false,
        ).attachmentsFull,
        isTrue,
      );
    });

    test('follows the maximum the server sends', () {
      expect(
        DocumentsStatus(
          attachments: _attachments(3),
          maxAttachments: 3,
          complete: false,
        ).attachmentsFull,
        isTrue,
      );
      expect(
        const DocumentsStatus(
          maxAttachments: 3,
          complete: false,
        ).attachmentsFull,
        isFalse,
      );
    });
  });

  group('DocumentsStatus.of (by id)', () {
    final status = DocumentsStatus(
      passport: _passport,
      attachments: [_attachment, ..._attachments(2)],
      complete: true,
    );

    test('finds the passport', () => expect(status.of(1), _passport));

    test('finds an attachment', () {
      expect(status.of(2), _attachment);
      expect(status.of(101)?.id, 101);
    });

    test('is null for an id that is not listed', () {
      expect(status.of(999), isNull);
      expect(const DocumentsStatus(complete: false).of(1), isNull);
    });
  });

  group('DocumentsStatus.firstOf (by type)', () {
    test('the passport, or the oldest attachment', () {
      final status = DocumentsStatus(
        passport: _passport,
        attachments: _attachments(2),
        complete: true,
      );
      expect(status.firstOf(DocumentType.passport), _passport);
      expect(status.firstOf(DocumentType.attachment)?.id, 100);
    });

    test('null when the type has no file', () {
      const status = DocumentsStatus(complete: false);
      expect(status.firstOf(DocumentType.passport), isNull);
      expect(status.firstOf(DocumentType.attachment), isNull);
    });
  });

  test('equal when the files, the maximum and complete are equal', () {
    expect(
      const DocumentsStatus(
        passport: _passport,
        attachments: [_attachment],
        complete: false,
      ),
      const DocumentsStatus(
        passport: _passport,
        attachments: [_attachment],
        complete: false,
      ),
    );
    expect(
      const DocumentsStatus(passport: _passport, complete: false),
      isNot(const DocumentsStatus(passport: _passport, complete: true)),
    );
    expect(
      const DocumentsStatus(complete: false),
      isNot(const DocumentsStatus(maxAttachments: 5, complete: false)),
    );
    expect(
      const DocumentsStatus(complete: false),
      isNot(const DocumentsStatus(attachments: [_attachment], complete: false)),
    );
  });
}
