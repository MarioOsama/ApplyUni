import 'dart:typed_data';

import 'package:apply_uni_app/features/documents/data/file_inspector.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

Uint8List _bytes(List<int> values) => Uint8List.fromList(values);

Uint8List _ascii(String text) => _bytes(text.codeUnits);

/// An ISO-BMFF `ftyp` box with [major] and [compatible] brands.
Uint8List _ftyp(String major, {List<String> compatible = const []}) {
  final size = 16 + compatible.length * 4;
  final box = BytesBuilder()
    ..add([0, 0, 0, size])
    ..add('ftyp'.codeUnits)
    ..add(major.codeUnits)
    ..add([0, 0, 0, 0]);
  for (final brand in compatible) {
    box.add(brand.codeUnits);
  }
  return box.toBytes();
}

void main() {
  group('detectKind', () {
    test('PDF by its %PDF- start', () {
      expect(detectKind(_ascii('%PDF-1.7\n%')), DetectedKind.pdf);
    });

    test('a PDF is a PDF whatever its name says (the name is never read)', () {
      // The function only sees bytes; a ".jpg" PDF is still a PDF.
      expect(detectKind(_ascii('%PDF-1.4 photo.jpg')), DetectedKind.pdf);
    });

    test('JPG by FF D8 FF', () {
      expect(
        detectKind(_bytes([0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10])),
        DetectedKind.jpg,
      );
      expect(detectKind(_bytes([0xFF, 0xD8, 0xFF])), DetectedKind.jpg);
    });

    test('PNG by its 8-byte signature', () {
      expect(
        detectKind(
          _bytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0]),
        ),
        DetectedKind.png,
      );
    });

    test('a PNG signature cut short is unsupported', () {
      expect(
        detectKind(_bytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A])),
        DetectedKind.unsupported,
      );
    });

    test('a text file (named .pdf by the caller) is unsupported', () {
      expect(
        detectKind(_ascii('hello, this is not a PDF')),
        DetectedKind.unsupported,
      );
      expect(
        detectKind(_ascii('PDF-1.4 without the percent')),
        DetectedKind.unsupported,
      );
    });

    test('zero bytes is empty', () {
      expect(detectKind(Uint8List(0)), DetectedKind.empty);
    });

    test('heads shorter than any signature are unsupported, never a throw', () {
      expect(detectKind(_bytes([0x25])), DetectedKind.unsupported);
      expect(detectKind(_ascii('%PDF')), DetectedKind.unsupported);
      expect(detectKind(_bytes([0xFF, 0xD8])), DetectedKind.unsupported);
      expect(detectKind(_ascii('RIFF')), DetectedKind.unsupported);
      expect(
        detectKind(_ascii('\x00\x00\x00\x18ftyp')),
        DetectedKind.unsupported,
      );
    });

    for (final brand in [
      'heic',
      'heix',
      'heim',
      'heis',
      'hevc',
      'hevx',
      'mif1',
      'msf1',
    ]) {
      test('HEIF with major brand $brand is convertible', () {
        expect(detectKind(_ftyp(brand)), DetectedKind.convertible);
      });
    }

    test('a HEIF compatible brand counts when the major brand is another', () {
      expect(
        detectKind(_ftyp('avcs', compatible: ['iso8', 'heic'])),
        DetectedKind.convertible,
      );
    });

    test('brands past the ftyp box size are ignored', () {
      final head = BytesBuilder()
        ..add(_ftyp('isom', compatible: ['mp41']))
        ..add('heic'.codeUnits);
      expect(detectKind(head.toBytes()), DetectedKind.unsupported);
    });

    test('a video ftyp is unsupported', () {
      expect(
        detectKind(_ftyp('isom', compatible: ['isom', 'mp42'])),
        DetectedKind.unsupported,
      );
    });

    test('a box size larger than the head reads only what is there', () {
      final head = _ftyp('xxxx', compatible: ['heic']);
      head.buffer.asByteData().setUint32(0, 0xFFFFFF);
      expect(detectKind(head), DetectedKind.convertible);
    });

    test('WebP (RIFF....WEBP) is convertible', () {
      final head = BytesBuilder()
        ..add('RIFF'.codeUnits)
        ..add([0x24, 0, 0, 0])
        ..add('WEBPVP8 '.codeUnits);
      expect(detectKind(head.toBytes()), DetectedKind.convertible);
    });

    test('RIFF that is not WebP (a WAV) is unsupported', () {
      final head = BytesBuilder()
        ..add('RIFF'.codeUnits)
        ..add([0x24, 0, 0, 0])
        ..add('WAVEfmt '.codeUnits);
      expect(detectKind(head.toBytes()), DetectedKind.unsupported);
    });
  });

  group('limits', () {
    test('the constants are 15 MiB and 5 MiB', () {
      expect(pdfLimitBytes, 15 * 1024 * 1024);
      expect(imageLimitBytes, 5 * 1024 * 1024);
    });

    test('a PDF of exactly 15 MiB passes, 15 MiB + 1 does not', () {
      expect(isPdfWithinLimit(pdfLimitBytes), isTrue);
      expect(isPdfWithinLimit(pdfLimitBytes + 1), isFalse);
      expect(isPdfWithinLimit(0), isTrue);
    });

    test('an image must be under 5 MiB: exactly 5 MiB does not pass', () {
      expect(isImageWithinLimit(imageLimitBytes - 1), isTrue);
      expect(isImageWithinLimit(imageLimitBytes), isFalse);
      expect(isImageWithinLimit(imageLimitBytes + 1), isFalse);
    });
  });

  group('photoName', () {
    final day = DateTime(2026, 11, 25);

    test('type, date and .jpg by default', () {
      expect(
        photoName(DocumentType.passport, day, const <String>[]),
        'passport-2026-11-25.jpg',
      );
      expect(
        photoName(DocumentType.attachment, day, const <String>[]),
        'attachment-2026-11-25.jpg',
      );
    });

    test('the extension follows what is sent', () {
      expect(
        photoName(
          DocumentType.attachment,
          day,
          const <String>[],
          extension: 'png',
        ),
        'attachment-2026-11-25.png',
      );
      expect(
        photoName(DocumentType.attachment, day, const <String>[]),
        'attachment-2026-11-25.jpg',
      );
    });

    test('the counter compares the whole name, extension included', () {
      expect(
        photoName(
          DocumentType.passport,
          day,
          ['passport-2026-11-25.png'],
          extension: 'png',
        ),
        'passport-2026-11-25-2.png',
      );
      expect(
        photoName(
          DocumentType.passport,
          day,
          ['passport-2026-11-25.jpg'],
          extension: 'png',
        ),
        'passport-2026-11-25.png',
      );
    });

    test('month and day are zero-padded', () {
      expect(
        photoName(
          DocumentType.passport,
          DateTime(2027, 3, 4),
          const <String>[],
        ),
        'passport-2027-03-04.jpg',
      );
    });

    test('Latin digits even when the locale is Arabic', () {
      final previous = Intl.defaultLocale;
      Intl.defaultLocale = 'ar';
      addTearDown(() => Intl.defaultLocale = previous);
      expect(
        photoName(DocumentType.passport, day, const <String>[]),
        'passport-2026-11-25.jpg',
      );
    });

    test('a different taken name changes nothing', () {
      expect(
        photoName(DocumentType.passport, day, ['passport-2026-11-24.jpg']),
        'passport-2026-11-25.jpg',
      );
      expect(
        photoName(DocumentType.passport, day, ['my passport.pdf']),
        'passport-2026-11-25.jpg',
      );
    });

    test('the same taken name gets -2', () {
      expect(
        photoName(DocumentType.passport, day, ['passport-2026-11-25.jpg']),
        'passport-2026-11-25-2.jpg',
      );
    });

    test('the -2 name as current is not the base, so the base is free', () {
      // Only one name is compared (the type's current file), so -3 can't come
      // up; the loop would add it if the base and -2 were both taken.
      expect(
        photoName(DocumentType.passport, day, ['passport-2026-11-25-2.jpg']),
        'passport-2026-11-25.jpg',
      );
    });

    test('every taken name counts: -2 and -3 follow, whatever the order', () {
      expect(
        photoName(DocumentType.attachment, day, [
          'attachment-2026-11-25-2.jpg',
          'attachment-2026-11-25.jpg',
        ]),
        'attachment-2026-11-25-3.jpg',
      );
      expect(
        photoName(DocumentType.attachment, day, [
          'attachment-2026-11-25.jpg',
        ]),
        'attachment-2026-11-25-2.jpg',
      );
    });

    test('the comparison ignores case', () {
      expect(
        photoName(DocumentType.passport, day, ['Passport-2026-11-25.JPG']),
        'passport-2026-11-25-2.jpg',
      );
    });
  });

  group('convertedName', () {
    test('replaces the extension with .jpg', () {
      expect(convertedName('scan.heic'), 'scan.jpg');
      expect(convertedName('IMG_0001.HEIC'), 'IMG_0001.jpg');
      expect(convertedName('pic.webp'), 'pic.jpg');
      expect(convertedName('shot.png'), 'shot.jpg');
    });

    test('a name with no extension gets .jpg', () {
      expect(convertedName('photo'), 'photo.jpg');
    });

    test('only the last extension is replaced', () {
      expect(convertedName('archive.tar.webp'), 'archive.tar.jpg');
      expect(convertedName('my.passport scan.heic'), 'my.passport scan.jpg');
    });

    test('a leading dot is not an extension', () {
      expect(convertedName('.hidden'), '.hidden.jpg');
    });

    test('a trailing dot is dropped', () {
      expect(convertedName('photo.'), 'photo.jpg');
    });

    test('the name is trimmed', () {
      expect(convertedName('  scan.heic  '), 'scan.jpg');
    });

    test('a blank name becomes image.jpg', () {
      expect(convertedName(''), 'image.jpg');
      expect(convertedName('   '), 'image.jpg');
    });

    test('Arabic names keep their letters', () {
      expect(convertedName('جواز.heic'), 'جواز.jpg');
    });
  });
}
