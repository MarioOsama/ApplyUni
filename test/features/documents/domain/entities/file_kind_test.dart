import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FileKind.fromFileName', () {
    const cases = {
      'transcript.pdf': FileKind.pdf,
      'passport.jpg': FileKind.jpg,
      'passport.jpeg': FileKind.jpg,
      'scan.png': FileKind.png,
      'SCAN.PNG': FileKind.png,
      'Photo.JPG': FileKind.jpg,
      'Photo.JpEg': FileKind.jpg,
      'Doc.PDF': FileKind.pdf,
      'my.report.pdf': FileKind.pdf,
      'notes.txt': FileKind.unknown,
      'archive.pdf.zip': FileKind.unknown,
      'pdf': FileKind.unknown,
      'passport': FileKind.unknown,
      '': FileKind.unknown,
    };
    for (final MapEntry(key: name, value: kind) in cases.entries) {
      test('"$name" is ${kind.name}', () {
        expect(FileKind.fromFileName(name), kind);
      });
    }
  });
}
