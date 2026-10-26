import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

const int _fsi = 0x2068;
const int _lri = 0x2066;
const int _pdi = 0x2069;

// Values the components pass: a Latin name, an Arabic name, a phone number,
// fees with separators, Arabic-Indic digits and a file name.
const List<String> _samples = [
  'abc',
  'Cairo University',
  'جامعة القاهرة',
  '+20 100 123 4567',
  'EGP 12,500.00',
  '١٢٬٥٠٠',
  'transcript_v2.pdf',
];

const Map<String, String Function(String)> _wrappers = {
  'isolate': isolate,
  'ltr': ltr,
};

/// Lays [text] out on one line and returns its width.
double _width(String text, TextDirection direction, {String? fontFamily}) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(fontFamily: fontFamily, fontSize: 16),
    ),
    textDirection: direction,
  )..layout();
  addTearDown(painter.dispose);
  return painter.width;
}

void main() {
  group('isolate', () {
    test('wraps the text in FSI and PDI, and nothing else', () {
      expect(isolate('abc').codeUnits, [_fsi, ...'abc'.codeUnits, _pdi]);
    });

    test('keeps an empty string as an empty isolate', () {
      expect(isolate('').codeUnits, [_fsi, _pdi]);
    });

    test('leaves every sample exactly as passed inside the isolate', () {
      for (final sample in _samples) {
        expect(isolate(sample), '\u2068$sample\u2069', reason: sample);
      }
    });
  });

  group('ltr', () {
    test('wraps the text in LRI and PDI, and nothing else', () {
      expect(ltr('abc').codeUnits, [_lri, ...'abc'.codeUnits, _pdi]);
    });

    test('keeps an empty string as an empty isolate', () {
      expect(ltr('').codeUnits, [_lri, _pdi]);
    });

    test('leaves every sample exactly as passed inside the isolate', () {
      for (final sample in _samples) {
        expect(ltr(sample), '\u2066$sample\u2069', reason: sample);
      }
    });

    test('does not reformat digits or separators', () {
      // No grouping, no digit-shaping, no trimming: the value is the
      // caller's, already formatted.
      expect(ltr('+20 100 123 4567'), '\u2066+20 100 123 4567\u2069');
      expect(ltr('EGP 12,500.00'), '\u2066EGP 12,500.00\u2069');
      expect(ltr('١٢٬٥٠٠'), '\u2066١٢٬٥٠٠\u2069');
      expect(ltr(' 007 '), '\u2066 007 \u2069');
    });
  });

  group('contentDirection', () {
    test('is LTR for Latin text and RTL for Arabic text', () {
      expect(contentDirection('Cairo University'), TextDirection.ltr);
      expect(contentDirection('جامعة القاهرة'), TextDirection.rtl);
    });

    test('follows the first strong character in mixed text', () {
      expect(contentDirection('جامعة APU'), TextDirection.rtl);
      expect(contentDirection('APU جامعة'), TextDirection.ltr);
    });

    test('skips leading digits, spaces and punctuation', () {
      expect(contentDirection('  (2026) Computer Science'), TextDirection.ltr);
      expect(contentDirection('١٢٣ - جامعة'), TextDirection.rtl);
    });

    test('is null when there is no strong character', () {
      expect(contentDirection('12,500.00'), isNull);
      expect(contentDirection('+20 100 123 4567'), isNull);
      expect(contentDirection('١٢٬٥٠٠'), isNull);
      expect(contentDirection(' - '), isNull);
      expect(contentDirection(''), isNull);
    });

    test('skips the isolates ltr() and isolate() add', () {
      expect(contentDirection(ltr('Bachelor')), TextDirection.ltr);
      expect(contentDirection(isolate('جامعة')), TextDirection.rtl);
      expect(contentDirection(ltr('EGP 12,500')), TextDirection.ltr);
      expect(contentDirection(ltr('12,500')), isNull);
      expect(contentDirection(ltr('')), isNull);
    });
  });

  // Cairo has no glyphs for U+2066–U+2069 (research R1). The isolates must
  // still draw nothing: no tofu box and no fallback glyph. Either would add
  // width, so the wrapped text must be exactly as wide as the plain text.
  group('rendering with Cairo', () {
    test('Cairo is loaded, so the widths below are Cairo widths', () {
      // The test font draws every glyph as a 1 em square; Cairo does not.
      // If Cairo had not loaded, both would fall back to the test font.
      final cairo = _width('abc', TextDirection.ltr, fontFamily: 'Cairo');
      final testFont = _width('abc', TextDirection.ltr);
      expect(cairo, isNot(closeTo(testFont, 0.01)));
    });

    test('a character Cairo lacks does add width', () {
      // Control for the width checks below: U+E000 (private use) is not in
      // Cairo and is not default-ignorable, so it draws a box or a fallback
      // glyph. An isolate that drew anything would show up the same way.
      final plain = _width('abc', TextDirection.ltr, fontFamily: 'Cairo');
      final missing = _width(
        'abc\uE000',
        TextDirection.ltr,
        fontFamily: 'Cairo',
      );
      expect(missing, greaterThan(plain + 0.01));
    });

    const rendered = ['abc', 'جامعة القاهرة', '+20 100 123 4567'];
    for (final direction in TextDirection.values) {
      for (final MapEntry(key: name, value: wrap) in _wrappers.entries) {
        for (final sample in rendered) {
          test('$name("$sample") is as wide as the plain text '
              'in ${direction.name}', () {
            final plain = _width(sample, direction, fontFamily: 'Cairo');
            final wrapped = _width(
              wrap(sample),
              direction,
              fontFamily: 'Cairo',
            );
            expect(plain, greaterThan(0));
            expect(wrapped, closeTo(plain, 0.01));
          });
        }
      }
    }
  });
}
