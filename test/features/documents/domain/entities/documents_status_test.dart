import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:flutter_test/flutter_test.dart';

const _passport = StoredDocument(
  type: DocumentType.passport,
  fileName: 'ali-passport.jpg',
  kind: FileKind.jpg,
);
const _attachment = StoredDocument(
  type: DocumentType.attachment,
  fileName: 'ali-transcript.pdf',
  kind: FileKind.pdf,
);

void main() {
  group('DocumentsStatus.missing', () {
    test('both slots empty → both types', () {
      expect(const DocumentsStatus(complete: false).missing, {
        DocumentType.passport,
        DocumentType.attachment,
      });
    });

    test('only the passport filled → the attachment', () {
      expect(
        const DocumentsStatus(passport: _passport, complete: false).missing,
        {DocumentType.attachment},
      );
    });

    test('both filled → empty', () {
      expect(
        const DocumentsStatus(
          passport: _passport,
          attachment: _attachment,
          complete: true,
        ).missing,
        isEmpty,
      );
    });
  });

  test('of returns the slot of a type', () {
    const status = DocumentsStatus(passport: _passport, complete: false);
    expect(status.of(DocumentType.passport), _passport);
    expect(status.of(DocumentType.attachment), isNull);
  });

  test('equal when the slots and complete are equal', () {
    expect(
      const DocumentsStatus(passport: _passport, complete: false),
      const DocumentsStatus(passport: _passport, complete: false),
    );
    expect(
      const DocumentsStatus(passport: _passport, complete: false),
      isNot(const DocumentsStatus(passport: _passport, complete: true)),
    );
  });
}
