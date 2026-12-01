import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DocumentType', () {
    test('wire values are the API spellings', () {
      expect(DocumentType.passport.wireValue, 'Passport');
      expect(DocumentType.attachment.wireValue, 'Attachment');
    });

    test('fromWire ignores case', () {
      expect(DocumentType.fromWire('Passport'), DocumentType.passport);
      expect(DocumentType.fromWire('passport'), DocumentType.passport);
      expect(DocumentType.fromWire('ATTACHMENT'), DocumentType.attachment);
      expect(DocumentType.fromWire(' Attachment '), DocumentType.attachment);
    });

    test('fromWire returns null for an unknown or empty value', () {
      expect(DocumentType.fromWire('Visa'), isNull);
      expect(DocumentType.fromWire(''), isNull);
    });
  });
}
