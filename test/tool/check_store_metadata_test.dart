import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_store_metadata.dart';

// ---- A minimal PNG encoder ------------------------------------------------

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final b in bytes) {
    c = _crcTable[(c ^ b) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

List<int> _u32(int value) => [
  (value >> 24) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
];

List<int> _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  return [..._u32(data.length), ...body, ..._u32(_crc32(body))];
}

const Map<int, int> _channels = {0: 1, 2: 3, 4: 2, 6: 4};

final Map<String, Uint8List> _pngCache = {};

/// A valid all-black PNG; [trns] adds a tRNS chunk.
Uint8List png(int width, int height, {int colorType = 2, bool trns = false}) {
  final key = '$width-$height-$colorType-$trns';
  return _pngCache.putIfAbsent(key, () {
    final channels = _channels[colorType]!;
    final raw = Uint8List(height * (1 + width * channels));
    final header = [
      ..._u32(width),
      ..._u32(height),
      8, // bit depth
      colorType,
      0, // compression
      0, // filter
      0, // interlace
    ];
    return Uint8List.fromList([
      0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, //
      ..._chunk('IHDR', header),
      if (trns) ..._chunk('tRNS', const [0, 0, 0, 0, 0, 0]),
      ..._chunk('IDAT', ZLibCodec().encode(raw)),
      ..._chunk('IEND', const []),
    ]);
  });
}

// ---- Test data -------------------------------------------------------------

const String metadata = 'fastlane/metadata';
const String android = 'fastlane/metadata/android';
const String shots = 'fastlane/screenshots';

String chars(int count, [String char = 'a']) => List.filled(count, char).join();

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('store_metadata_test_');
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  void write(String path, String content) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  void writeBytes(String path, List<int> bytes) {
    File('${root.path}/$path')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }

  void writeAppStoreLocale(String locale) {
    final arabic = locale == 'ar-SA';
    final dir = '$metadata/$locale';
    write('$dir/name.txt', arabic ? 'ApplyUni: ادرس بالخارج\n' : 'ApplyUni\n');
    write(
      '$dir/subtitle.txt',
      arabic ? 'قدّم على جامعتك\n' : 'Find a university\n',
    );
    write(
      '$dir/keywords.txt',
      arabic ? 'دراسة,جامعة,تقديم\n' : 'study,university,abroad\n',
    );
    write(
      '$dir/promotional_text.txt',
      'Apply to universities from your phone.\n',
    );
    write('$dir/description.txt', 'Plain description.\n');
    write('$dir/release_notes.txt', 'First release.\n');
    write('$dir/support_url.txt', 'https://applyuni.com/contact\n');
    write('$dir/marketing_url.txt', 'https://applyuni.com\n');
    write('$dir/privacy_url.txt', 'https://abeereducation.com/privacy\n');
  }

  void writePlayLocale(String locale) {
    final dir = '$android/$locale';
    write('$dir/title.txt', 'ApplyUni: Study Abroad\n');
    write('$dir/short_description.txt', 'Find a university and apply.\n');
    write('$dir/full_description.txt', 'Full description.\n');
    write('$dir/changelogs/default.txt', 'First release.\n');
  }

  void writeTopLevel() {
    write('$metadata/copyright.txt', '2026 Abeer Education\n');
    write('$metadata/primary_category.txt', 'EDUCATION\n');
    const review = '$metadata/review_information';
    write('$review/first_name.txt', 'Mario\n');
    write('$review/last_name.txt', 'Osama\n');
    write('$review/phone_number.txt', '+20 100 123 4567\n');
    write('$review/email_address.txt', 'review@example.com\n');
    write('$review/notes.txt', 'Sign in with the demo account.\n');
  }

  void writePlayImages(String locale) {
    const phone = 'images/phoneScreenshots';
    writeBytes('$android/$locale/images/icon.png', png(512, 512, colorType: 6));
    writeBytes('$android/$locale/images/featureGraphic.png', png(1024, 500));
    writeBytes('$android/$locale/$phone/01_a.png', png(1080, 1920));
    writeBytes('$android/$locale/$phone/02_b.png', png(1080, 1920));
  }

  void writeAppStoreShots(String locale) {
    writeBytes('$shots/$locale/01_a.png', png(1320, 2868));
    writeBytes('$shots/$locale/03_ipad.png', png(2064, 2752));
  }

  void writeEverything() {
    appStoreLocales
      ..forEach(writeAppStoreLocale)
      ..forEach(writeAppStoreShots);
    for (final locale in playLocales) {
      writePlayLocale(locale);
      writePlayImages(locale);
    }
    writeTopLevel();
  }

  StoreMetadataResult check({
    bool strict = false,
    bool testflight = false,
    bool noPlay = false,
    bool playOnly = false,
  }) => checkStoreMetadata(
    root: root,
    strict: strict,
    testflight: testflight,
    noPlay: noPlay,
    playOnly: playOnly,
  );

  List<String> problems({
    bool strict = false,
    bool testflight = false,
    bool noPlay = false,
    bool playOnly = false,
  }) => check(
    strict: strict,
    testflight: testflight,
    noPlay: noPlay,
    playOnly: playOnly,
  ).problems;

  group('no metadata, arguments and exit codes', () {
    test('a missing tree passes with a message', () {
      final result = check();
      expect(result.treeFound, isFalse);
      expect(result.passed, isTrue);
      final out = StringBuffer();
      expect(run([root.path], out: out), exitPassed);
      expect(out.toString(), contains('no store metadata yet'));
    });

    test('a missing tree fails in strict mode', () {
      final out = StringBuffer();
      expect(run(['--strict', root.path], out: out), exitProblems);
      expect(out.toString(), contains('App Store en-GB: folder missing'));
      expect(out.toString(), contains('Google Play ar: folder missing'));
      expect(out.toString(), contains('copyright'));
    });

    test('a missing root is an input error', () {
      final err = StringBuffer();
      expect(run(['${root.path}/nope'], err: err), exitInputError);
      expect(err.toString(), contains('Package root not found'));
    });

    test('an unknown option or two roots are input errors', () {
      expect(run(['--nope', root.path], err: StringBuffer()), exitInputError);
      expect(run([root.path, root.path], err: StringBuffer()), exitInputError);
    });

    test('a complete listing passes in both modes', () {
      writeEverything();
      expect(problems(), isEmpty);
      expect(problems(strict: true), isEmpty);
      final out = StringBuffer();
      expect(run(['--strict', root.path], out: out), exitPassed);
      expect(out.toString(), contains('no problems'));
    });

    test('problems give exit code 1 and name store, locale and field', () {
      writeEverything();
      write('$metadata/ar-SA/subtitle.txt', '${chars(34)}\n');
      final out = StringBuffer();
      expect(run([root.path], out: out), exitProblems);
      expect(
        out.toString(),
        contains('App Store ar-SA subtitle: 34 characters, limit 30'),
      );
      expect(out.toString(), contains('failed: 1 problem'));
    });
  });

  group('App Store text limits', () {
    void expectLimit(String locale, String file, int ok, int over) {
      writeEverything();
      final field = file.replaceAll('.txt', '');
      write('$metadata/$locale/$file', '${chars(ok)}\n');
      // A name or keyword can't be only letters of a URL; only length fields
      // reach here.
      expect(problems(), isEmpty, reason: '$file at $ok');
      write('$metadata/$locale/$file', '${chars(over)}\n');
      expect(
        problems(),
        contains('App Store $locale $field: $over characters, limit $ok'),
      );
    }

    test('name is 2 to 30', () {
      writeEverything();
      write('$metadata/en-GB/name.txt', '${chars(30)}\n');
      expect(problems(), isEmpty);
      write('$metadata/en-GB/name.txt', '${chars(31)}\n');
      expect(
        problems(),
        ['App Store en-GB name: 31 characters, limit 2 to 30'],
      );
      write('$metadata/en-GB/name.txt', 'a\n');
      expect(
        problems(),
        ['App Store en-GB name: 1 character, limit 2 to 30'],
      );
      write('$metadata/en-GB/name.txt', 'ab\n');
      expect(problems(), isEmpty);
    });

    test(
      'subtitle is at most 30',
      () => expectLimit('en-GB', 'subtitle.txt', 30, 31),
    );

    test('promotional text is at most 170', () {
      expectLimit('en-GB', 'promotional_text.txt', 170, 171);
    });

    test('description is at most 4000', () {
      expectLimit('ar-SA', 'description.txt', 4000, 4001);
    });

    test('release notes are at most 4000', () {
      expectLimit('ar-SA', 'release_notes.txt', 4000, 4001);
    });

    test('characters are counted as code points, not bytes', () {
      writeEverything();
      // 30 Arabic letters are 60 bytes; 30 emoji are 120 bytes.
      write('$metadata/ar-SA/subtitle.txt', '${chars(30, 'ك')}\n');
      expect(problems(), isEmpty);
      write('$metadata/en-GB/subtitle.txt', chars(30, '\u{1F393}'));
      expect(problems(), isEmpty);
      write('$metadata/en-GB/subtitle.txt', chars(31, '\u{1F393}'));
      expect(problems(), hasLength(1));
    });

    test('only one trailing newline is not counted', () {
      writeEverything();
      write('$metadata/en-GB/subtitle.txt', '${chars(30)}\n');
      expect(problems(), isEmpty);
      write('$metadata/en-GB/subtitle.txt', '${chars(30)}\r\n');
      expect(problems(), isEmpty);
      write('$metadata/en-GB/subtitle.txt', '${chars(31)}\n');
      expect(problems(), hasLength(1));
      // The second newline is a character, and a line break too.
      write('$metadata/en-GB/subtitle.txt', '${chars(10)}\n\n');
      expect(problems().single, contains('must be a single line'));
    });

    test('an empty file, a byte order mark and bad UTF-8 are reported', () {
      writeEverything();
      write('$metadata/en-GB/subtitle.txt', '\n');
      expect(problems().single, contains('en-GB subtitle: file is empty'));
      write('$metadata/en-GB/subtitle.txt', '\u{FEFF}Hello');
      expect(problems().single, contains('byte order mark'));
      writeBytes('$metadata/en-GB/subtitle.txt', [0xC3, 0x28]);
      expect(problems().single, contains('not UTF-8'));
    });
  });

  group('App Store keywords', () {
    test('100 bytes of ASCII pass, 101 fail', () {
      writeEverything();
      write('$metadata/en-GB/keywords.txt', '${chars(100)}\n');
      expect(problems(), isEmpty);
      write('$metadata/en-GB/keywords.txt', '${chars(101)}\n');
      expect(
        problems(),
        ['App Store en-GB keywords: 101 bytes, limit 100'],
      );
    });

    test('Arabic counts two bytes a letter', () {
      writeEverything();
      write('$metadata/ar-SA/keywords.txt', '${chars(50, 'ك')}\n');
      expect(problems(), isEmpty);
      write('$metadata/ar-SA/keywords.txt', '${chars(50, 'ك')}a\n');
      expect(
        problems(),
        ['App Store ar-SA keywords: 101 bytes, limit 100'],
      );
      // 51 Arabic letters are 51 characters but 102 bytes.
      write('$metadata/ar-SA/keywords.txt', '${chars(51, 'ك')}\n');
      expect(problems().single, contains('102 bytes, limit 100'));
    });

    test('a space after a comma is refused', () {
      writeEverything();
      write('$metadata/en-GB/keywords.txt', 'study, abroad\n');
      expect(problems().single, contains('space next to a comma'));
      write('$metadata/en-GB/keywords.txt', 'study ,abroad\n');
      expect(problems().single, contains('space next to a comma'));
      write('$metadata/en-GB/keywords.txt', 'study abroad,apply\n');
      expect(problems(), isEmpty);
    });

    test('empty keywords and the Arabic comma are refused', () {
      writeEverything();
      write('$metadata/en-GB/keywords.txt', 'study,,abroad\n');
      expect(problems().single, contains('empty keyword'));
      write('$metadata/en-GB/keywords.txt', 'study,abroad,\n');
      expect(problems().single, contains('empty keyword'));
      writeAppStoreLocale('en-GB');
      write('$metadata/ar-SA/keywords.txt', 'دراسة،جامعة\n');
      expect(problems().single, contains('Arabic comma'));
    });

    test('the app name is not repeated, in any case', () {
      writeEverything();
      write('$metadata/en-GB/keywords.txt', 'study,applyuni\n');
      expect(problems().single, contains('repeats the app name'));
      write('$metadata/en-GB/keywords.txt', 'ApplyUni app\n');
      expect(problems().single, contains('repeats the app name'));
    });

    test('keywords must be one line', () {
      writeEverything();
      write('$metadata/en-GB/keywords.txt', 'study,\nabroad\n');
      expect(problems().single, contains('single line'));
    });
  });

  group('App Store URLs', () {
    const files = ['support_url', 'marketing_url', 'privacy_url'];

    test('https URLs pass', () {
      writeEverything();
      for (final file in files) {
        write('$metadata/en-GB/$file.txt', 'https://example.com/a?b=c\n');
      }
      expect(problems(), isEmpty);
    });

    test('http, bare hosts, spaces, no host and two lines fail', () {
      writeEverything();
      for (final file in files) {
        for (final bad in [
          'http://example.com',
          'example.com',
          'https://example.com/a b',
          'https://',
          'https://example.com\nhttps://example.org',
        ]) {
          writeAppStoreLocale('ar-SA');
          write('$metadata/ar-SA/$file.txt', '$bad\n');
          final found = problems();
          expect(found, hasLength(1), reason: '$file: $bad');
          expect(found.single, startsWith('App Store ar-SA $file: '));
        }
      }
    });
  });

  group('App Store top-level files', () {
    test('the category must be EDUCATION', () {
      writeEverything();
      write('$metadata/primary_category.txt', 'GAMES\n');
      expect(
        problems().single,
        contains('primary_category: must be EDUCATION'),
      );
    });

    test('the phone number is international, digits and spaces', () {
      writeEverything();
      const phone = '$metadata/review_information/phone_number.txt';
      for (final ok in ['+20 100 123 4567', '+601234567890']) {
        write(phone, '$ok\n');
        expect(problems(), isEmpty, reason: ok);
      }
      for (final bad in [
        '0100 123 4567',
        '+20-100',
        '+20 abc',
        '+',
        '20 100',
      ]) {
        write(phone, '$bad\n');
        expect(problems().single, contains('phone_number'), reason: bad);
      }
    });

    test('the demo account files are never required', () {
      writeEverything();
      expect(problems(strict: true), isEmpty);
      expect(
        File(
          '${root.path}/$metadata/review_information/demo_user.txt',
        ).existsSync(),
        isFalse,
      );
    });

    test('strict needs the top-level files and the review contact', () {
      writeEverything();
      File('${root.path}/$metadata/copyright.txt').deleteSync();
      File('${root.path}/$metadata/review_information/notes.txt').deleteSync();
      expect(problems(), isEmpty);
      final found = problems(strict: true);
      expect(found, hasLength(2));
      expect(found.join('\n'), contains('copyright: file missing'));
      expect(found.join('\n'), contains('review information notes'));
    });
  });

  group('Google Play text limits', () {
    void expectLimit(String file, int ok, int over) {
      writeEverything();
      final field = file.replaceAll('.txt', '');
      write('$android/ar/$file', '${chars(ok)}\n');
      expect(problems(), isEmpty, reason: '$file at $ok');
      write('$android/ar/$file', '${chars(over)}\n');
      expect(
        problems(),
        ['Google Play ar $field: $over characters, limit $ok'],
      );
    }

    test('title is at most 30', () => expectLimit('title.txt', 30, 31));

    test('short description is at most 80', () {
      expectLimit('short_description.txt', 80, 81);
    });

    test('full description is at most 4000', () {
      expectLimit('full_description.txt', 4000, 4001);
    });

    test('changelogs are at most 500, default or by version code', () {
      writeEverything();
      write('$android/en-US/changelogs/default.txt', '${chars(500)}\n');
      write('$android/en-US/changelogs/42.txt', '${chars(500)}\n');
      expect(problems(), isEmpty);
      write('$android/en-US/changelogs/42.txt', '${chars(501)}\n');
      expect(
        problems(),
        ['Google Play en-US changelog 42.txt: 501 characters, limit 500'],
      );
    });

    test('a locale folder needs a changelog', () {
      writeEverything();
      File('${root.path}/$android/ar/changelogs/default.txt').deleteSync();
      expect(problems().single, contains('Google Play ar changelog'));
    });
  });

  group('locale folders and strict mode', () {
    test('default mode needs the full text set of an existing locale', () {
      write('$metadata/en-GB/name.txt', 'ApplyUni\n');
      final found = problems();
      expect(found, hasLength(7));
      expect(found.join('\n'), isNot(contains('privacy_url')));
      expect(
        found,
        contains(startsWith('App Store en-GB subtitle: file missing')),
      );
    });

    test('the privacy URL is required only in strict mode', () {
      writeAppStoreLocale('en-GB');
      File('${root.path}/$metadata/en-GB/privacy_url.txt').deleteSync();
      expect(problems(), isEmpty);
      expect(
        problems(strict: true),
        contains(startsWith('App Store en-GB privacy_url: file missing')),
      );
      // Present, it is checked in both modes.
      write('$metadata/en-GB/privacy_url.txt', 'http://example.com\n');
      expect(problems().single, contains('en-GB privacy_url: must be a full'));
    });

    test('default mode ignores a locale folder that does not exist', () {
      writeAppStoreLocale('en-GB');
      expect(problems(), isEmpty);
      final strict = problems(strict: true);
      expect(
        strict,
        contains('App Store ar-SA: folder missing ($metadata/ar-SA)'),
      );
    });

    test('a Play locale that exists needs title and descriptions', () {
      write('$android/ar/title.txt', 'ApplyUni\n');
      final found = problems();
      expect(found, hasLength(3));
      expect(found.join('\n'), contains('Google Play ar short_description'));
      expect(found.join('\n'), contains('Google Play ar full_description'));
      expect(found.join('\n'), contains('Google Play ar changelog'));
    });

    test('strict needs every locale', () {
      writeEverything();
      for (final locale in playLocales) {
        Directory('${root.path}/$android/$locale').deleteSync(recursive: true);
      }
      expect(problems(), isEmpty);
      expect(problems(strict: true), hasLength(2));
    });
  });

  group('App Store screenshots', () {
    test('both sizes without alpha pass', () {
      writeAppStoreShots('en-GB');
      expect(problems(), isEmpty);
    });

    test('another size is refused', () {
      writeBytes('$shots/en-GB/01.png', png(1242, 2688));
      expect(problems().single, contains('1242x2688, allowed 1320x2868'));
    });

    test('alpha is refused: RGBA, grey with alpha and a tRNS chunk', () {
      writeBytes('$shots/en-GB/01.png', png(1206, 2622, colorType: 6));
      writeBytes('$shots/en-GB/02.png', png(1206, 2622, colorType: 4));
      writeBytes('$shots/en-GB/03.png', png(1206, 2622, trns: true));
      final found = problems();
      expect(found, hasLength(3));
      expect(
        found,
        everyElement(contains('has an alpha channel')),
      );
      expect(found.first, startsWith('App Store en-GB screenshot 01.png'));
    });

    test('ten per size pass, eleven fail', () {
      for (var i = 0; i < 10; i++) {
        writeBytes(
          '$shots/en-GB/${i.toString().padLeft(2, '0')}.png',
          png(1320, 2868),
        );
      }
      expect(problems(), isEmpty);
      writeBytes('$shots/en-GB/10.png', png(1320, 2868));
      expect(
        problems().single,
        endsWith('1320x2868: 11 screenshots, limit 1 to 10'),
      );
      expect(problems().single, startsWith('App Store en-GB screenshots'));
    });

    test('files that are not PNG are refused', () {
      writeBytes('$shots/en-GB/01.jpg', [0xFF, 0xD8, 0xFF]);
      writeBytes('$shots/en-GB/02.png', [0xFF, 0xD8, 0xFF, 0xE0]);
      writeBytes('$shots/en-GB/.DS_Store', [1, 2, 3]);
      final found = problems();
      expect(found, hasLength(2));
      expect(found.join('\n'), contains('01.jpg: not a PNG file'));
      expect(found.join('\n'), contains('02.png: not a complete PNG'));
    });

    test('a truncated PNG is refused', () {
      final bytes = png(1206, 2622);
      writeBytes('$shots/en-GB/01.png', bytes.sublist(0, bytes.length - 20));
      expect(problems().single, contains('not a complete PNG'));
    });

    test('strict needs each required size in each locale', () {
      writeEverything();
      File('${root.path}/$shots/ar-SA/03_ipad.png').deleteSync();
      expect(problems(), isEmpty);
      expect(
        problems(strict: true),
        ['App Store ar-SA screenshots 2064x2752: 0 screenshots, limit 1 to 10'],
      );
      Directory('${root.path}/$shots/en-GB').deleteSync(recursive: true);
      expect(
        problems(strict: true).join('\n'),
        contains('App Store en-GB screenshots: folder missing'),
      );
    });
  });

  group('iPhone 6.9 and iPad 13 screenshots', () {
    const zeroOfTen = '0 screenshots, limit 1 to 10';

    // Strict and TestFlight both need at least one of each in each locale.
    for (final testflight in [false, true]) {
      final mode = testflight ? 'testflight' : 'strict';

      test('$mode: a missing iPhone 6.9 shot is named', () {
        writeEverything();
        File('${root.path}/$shots/en-GB/01_a.png').deleteSync();
        expect(
          problems(strict: true, testflight: testflight),
          [
            'App Store en-GB screenshots 1320x2868: $zeroOfTen',
          ],
        );
      });

      test('$mode: a missing iPad 13 shot is named', () {
        writeEverything();
        File('${root.path}/$shots/ar-SA/03_ipad.png').deleteSync();
        expect(
          problems(strict: true, testflight: testflight),
          [
            'App Store ar-SA screenshots 2064x2752: $zeroOfTen',
          ],
        );
      });

      test('$mode: an iPad shot of another size is refused', () {
        writeEverything();
        writeBytes('$shots/en-GB/04.png', png(2048, 2732));
        expect(
          problems(strict: true, testflight: testflight).single,
          contains('2048x2732, allowed'),
        );
      });
    }

    for (final testflight in [false, true]) {
      final mode = testflight ? 'testflight' : 'strict';
      test('$mode: 6.9 and iPad 13 are enough, 6.3 is optional', () {
        writeEverything();
        expect(problems(strict: true, testflight: testflight), isEmpty);
        writeBytes('$shots/en-GB/02_b.png', png(1206, 2622));
        expect(problems(strict: true, testflight: testflight), isEmpty);
      });
    }

    test('the 6.3 size still counts against the maximum of ten', () {
      writeEverything();
      for (var i = 0; i < 11; i++) {
        writeBytes('$shots/en-GB/x$i.png', png(1206, 2622));
      }
      expect(
        problems(strict: true).single,
        contains('1206x2622: 11 screenshots'),
      );
    });

    test(
      'without strict, the iPad shot is optional but its size is checked',
      () {
        writeBytes('$shots/en-GB/01.png', png(2064, 2752));
        expect(problems(), isEmpty);
        writeBytes('$shots/en-GB/02.png', png(2752, 2064));
        expect(problems().single, contains('2752x2064, allowed'));
      },
    );
  });

  group('TestFlight mode', () {
    test('passes without privacy_url and without any Play file', () {
      writeEverything();
      for (final locale in appStoreLocales) {
        File('${root.path}/$metadata/$locale/privacy_url.txt').deleteSync();
      }
      Directory('${root.path}/$android').deleteSync(recursive: true);
      Directory(
        '${root.path}/$metadata/review_information',
      ).deleteSync(recursive: true);
      expect(problems(testflight: true), isEmpty);
      // The same tree fails the full release, which needs all three.
      final strict = problems(strict: true).join('\n');
      expect(strict, contains('en-GB privacy_url: file missing'));
      expect(strict, contains('Google Play en-US: folder missing'));
      expect(strict, contains('review information'));
    });

    test('--testflight alone is strict for the App Store texts', () {
      writeEverything();
      File('${root.path}/$metadata/ar-SA/subtitle.txt').deleteSync();
      Directory('${root.path}/$metadata/en-GB').deleteSync(recursive: true);
      final found = problems(testflight: true);
      expect(found, hasLength(2));
      expect(found, contains(startsWith('App Store ar-SA subtitle: file')));
      expect(found, contains(startsWith('App Store en-GB: folder missing')));
    });

    test('fails without App Store screenshots', () {
      writeEverything();
      Directory('${root.path}/$shots').deleteSync(recursive: true);
      final found = problems(testflight: true);
      expect(found, hasLength(2));
      expect(
        found,
        everyElement(contains('screenshots: folder missing')),
      );
      // The flag alone is strict: it needs no --strict beside it.
      expect(
        run(['--testflight', root.path], out: StringBuffer()),
        exitProblems,
      );
    });

    test('still needs the top-level files and the text limits', () {
      writeEverything();
      File('${root.path}/$metadata/copyright.txt').deleteSync();
      write('$metadata/ar-SA/subtitle.txt', '${chars(34)}\n');
      final found = problems(testflight: true).join('\n');
      expect(found, contains('copyright: file missing'));
      expect(found, contains('App Store ar-SA subtitle: 34 characters'));
    });

    test(
      'does not check a Play file that exists, but checks a privacy URL',
      () {
        writeEverything();
        write('$android/en-US/title.txt', '${chars(31)}\n');
        expect(problems(testflight: true), isEmpty);
        expect(problems(strict: true), isNotEmpty);
        write('$metadata/en-GB/privacy_url.txt', 'http://example.com\n');
        expect(
          problems(testflight: true).single,
          contains('en-GB privacy_url: must be a full'),
        );
      },
    );

    test('strict mode still fails without the privacy URL', () {
      writeEverything();
      File('${root.path}/$metadata/en-GB/privacy_url.txt').deleteSync();
      expect(
        problems(strict: true),
        contains(startsWith('App Store en-GB privacy_url: file missing')),
      );
      expect(problems(testflight: true), isEmpty);
    });

    test('the command line flag runs the mode and says so', () {
      writeEverything();
      Directory('${root.path}/$android').deleteSync(recursive: true);
      final out = StringBuffer();
      expect(
        run(['--strict', '--testflight', root.path], out: out),
        exitPassed,
      );
      expect(out.toString(), contains('(strict, TestFlight)'));
      expect(run(['--strict', root.path], out: StringBuffer()), exitProblems);
    });
  });

  group('No Google Play mode', () {
    test('passes with no Play folder at all, which strict refuses', () {
      writeEverything();
      Directory('${root.path}/$android').deleteSync(recursive: true);
      expect(problems(noPlay: true), isEmpty);
      expect(
        problems(strict: true).join('\n'),
        contains('Google Play en-US: folder missing'),
      );
    });

    test('does not check a Play file that exists', () {
      writeEverything();
      write('$android/en-US/title.txt', '${chars(31)}\n');
      expect(problems(noPlay: true), isEmpty);
      expect(problems(strict: true), isNotEmpty);
    });

    test('still needs the privacy URL', () {
      writeEverything();
      Directory('${root.path}/$android').deleteSync(recursive: true);
      File('${root.path}/$metadata/en-GB/privacy_url.txt').deleteSync();
      expect(
        problems(noPlay: true).single,
        startsWith('App Store en-GB privacy_url: file missing'),
      );
      // TestFlight mode would let the same tree through.
      expect(problems(testflight: true), isEmpty);
    });

    test('still needs the App Review information', () {
      writeEverything();
      Directory('${root.path}/$android').deleteSync(recursive: true);
      File('${root.path}/$metadata/review_information/notes.txt').deleteSync();
      expect(
        problems(noPlay: true).single,
        startsWith('App Store review information notes: file missing'),
      );
      expect(problems(testflight: true), isEmpty);
    });

    test('is strict for the App Store texts, top-level files and shots', () {
      writeEverything();
      Directory('${root.path}/$android').deleteSync(recursive: true);
      File('${root.path}/$metadata/ar-SA/subtitle.txt').deleteSync();
      File('${root.path}/$metadata/copyright.txt').deleteSync();
      Directory('${root.path}/$shots/en-GB').deleteSync(recursive: true);
      final found = problems(noPlay: true).join('\n');
      expect(found, contains('App Store ar-SA subtitle: file missing'));
      expect(found, contains('copyright: file missing'));
      expect(found, contains('App Store en-GB screenshots: folder missing'));
    });

    test('with --testflight, TestFlight rules apply', () {
      writeEverything();
      Directory('${root.path}/$android').deleteSync(recursive: true);
      File('${root.path}/$metadata/en-GB/privacy_url.txt').deleteSync();
      expect(problems(testflight: true, noPlay: true), isEmpty);
    });

    test('the command line flag runs the mode and says so', () {
      writeEverything();
      Directory('${root.path}/$android').deleteSync(recursive: true);
      final out = StringBuffer();
      expect(run(['--strict', '--no-play', root.path], out: out), exitPassed);
      expect(out.toString(), contains('(strict, no Google Play)'));
      // The flag alone is strict: it needs no --strict beside it.
      File('${root.path}/$metadata/copyright.txt').deleteSync();
      expect(run(['--no-play', root.path], out: StringBuffer()), exitProblems);
      expect(run(['--strict', root.path], out: StringBuffer()), exitProblems);
    });
  });

  group('Play only mode', () {
    // Everything of the App Store that this mode does not ask for.
    void deleteAppStore() {
      for (final locale in appStoreLocales) {
        for (final entity in Directory(
          '${root.path}/$metadata/$locale',
        ).listSync()) {
          if (!entity.path.endsWith('privacy_url.txt')) entity.deleteSync();
        }
      }
      Directory('${root.path}/$shots').deleteSync(recursive: true);
      Directory(
        '${root.path}/$metadata/review_information',
      ).deleteSync(recursive: true);
      File('${root.path}/$metadata/copyright.txt').deleteSync();
      File('${root.path}/$metadata/primary_category.txt').deleteSync();
    }

    test('passes with no App Store files but the privacy URL', () {
      writeEverything();
      deleteAppStore();
      expect(problems(playOnly: true), isEmpty);
      expect(problems(strict: true), isNotEmpty);
    });

    test('does not check an App Store file that exists', () {
      writeEverything();
      write('$metadata/ar-SA/subtitle.txt', '${chars(34)}\n');
      writeBytes('$shots/en-GB/05_x.png', png(100, 100));
      expect(problems(playOnly: true), isEmpty);
      expect(problems(strict: true), hasLength(2));
    });

    test('is strict for the Play texts and images', () {
      writeEverything();
      Directory('${root.path}/$android/ar').deleteSync(recursive: true);
      File(
        '${root.path}/$android/en-US/changelogs/default.txt',
      ).deleteSync();
      File('${root.path}/$android/en-US/images/icon.png').deleteSync();
      Directory(
        '${root.path}/$android/en-US/images/phoneScreenshots',
      ).deleteSync(recursive: true);
      final found = problems(playOnly: true);
      expect(found, hasLength(4));
      expect(found, contains(startsWith('Google Play ar: folder missing')));
      expect(found, contains(startsWith('Google Play en-US changelog: file')));
      expect(found, contains(startsWith('Google Play en-US icon.png: file')));
      expect(
        found,
        contains(startsWith('Google Play en-US phone screenshots: folder')),
      );
    });

    test('still needs the privacy URL, and checks it', () {
      writeEverything();
      deleteAppStore();
      File('${root.path}/$metadata/en-GB/privacy_url.txt').deleteSync();
      write('$metadata/ar-SA/privacy_url.txt', 'http://example.com\n');
      final found = problems(playOnly: true);
      expect(found, hasLength(2));
      expect(
        found,
        contains(startsWith('App Store en-GB privacy_url: file missing')),
      );
      expect(found, contains(contains('ar-SA privacy_url: must be a full')));
    });

    test('cannot be combined with a mode that leaves Google Play out', () {
      writeEverything();
      for (final other in ['--testflight', '--no-play']) {
        final err = StringBuffer();
        expect(
          run(['--play-only', other, root.path], err: err),
          exitInputError,
        );
        expect(err.toString(), contains('--play-only cannot be combined'));
      }
      expect(
        () => check(playOnly: true, noPlay: true),
        throwsA(isA<StoreMetadataInputException>()),
      );
    });

    test('the command line flag runs the mode and says so', () {
      writeEverything();
      deleteAppStore();
      final out = StringBuffer();
      expect(
        run(['--strict', '--play-only', root.path], out: out),
        exitPassed,
      );
      expect(out.toString(), contains('(strict, Google Play only)'));
      // The flag alone is strict: it needs no --strict beside it.
      Directory(
        '${root.path}/$android/ar/images',
      ).deleteSync(recursive: true);
      expect(
        run(['--play-only', root.path], out: StringBuffer()),
        exitProblems,
      );
    });
  });

  group('Google Play images', () {
    void play(String file, Uint8List bytes) =>
        writeBytes('$android/en-US/images/$file', bytes);

    // The locale folder needs its text before its images are the only thing
    // under test.
    setUp(() => writePlayLocale('en-US'));

    test('the icon is 512 x 512 and may have alpha', () {
      play('icon.png', png(512, 512, colorType: 6));
      expect(problems(), isEmpty);
      play('icon.png', png(500, 512, colorType: 6));
      expect(
        problems().last,
        'Google Play en-US icon.png: 500x512, required 512x512',
      );
    });

    test('the feature graphic is 1024 x 500 without alpha', () {
      play('featureGraphic.png', png(1024, 500));
      expect(problems().where((p) => p.contains('featureGraphic')), isEmpty);
      play('featureGraphic.png', png(1024, 501));
      expect(
        problems().where((p) => p.contains('featureGraphic')).single,
        contains('1024x501, required 1024x500'),
      );
      play('featureGraphic.png', png(1024, 500, colorType: 6));
      expect(
        problems().where((p) => p.contains('featureGraphic')).single,
        contains('alpha'),
      );
    });

    test('an icon that is not a PNG is refused', () {
      writeBytes('$android/en-US/images/icon.jpg', [0xFF, 0xD8]);
      expect(problems().single, contains('icon.jpg: not a PNG file'));
    });

    test('phone screenshots are exactly 9:16', () {
      play('phoneScreenshots/01.png', png(1080, 1920));
      play('phoneScreenshots/02.png', png(360, 640));
      expect(problems(), isEmpty);
      play('phoneScreenshots/03.png', png(1080, 1921));
      expect(
        problems().single,
        contains('03.png: 1080x1921, required exactly 9:16'),
      );
      play('phoneScreenshots/03.png', png(1920, 1080));
      expect(problems().single, contains('required exactly 9:16'));
    });

    test('each side is 320 to 3840', () {
      play('phoneScreenshots/01.png', png(2160, 3840));
      play('phoneScreenshots/02.png', png(180, 320));
      final found = problems();
      expect(found, hasLength(1));
      expect(found.single, contains('02.png: 180x320, each side must be 320'));
      play('phoneScreenshots/02.png', png(2250, 4000));
      expect(problems().single, contains('2250x4000, each side'));
    });

    test('phone screenshots have no alpha', () {
      play('phoneScreenshots/01.png', png(1080, 1920, colorType: 6));
      expect(problems().single, contains('01.png: has an alpha channel'));
    });

    test('eight pass and nine fail; the minimum of two is strict only', () {
      for (var i = 0; i < 8; i++) {
        play('phoneScreenshots/0$i.png', png(360, 640));
      }
      expect(problems(), isEmpty);
      play('phoneScreenshots/09.png', png(360, 640));
      expect(
        problems().single,
        'Google Play en-US phone screenshots: 9 screenshots, limit 2 to 8',
      );
    });

    test('one screenshot passes by default and fails in strict', () {
      writeEverything();
      File(
        '${root.path}/$android/ar/images/phoneScreenshots/02_b.png',
      ).deleteSync();
      expect(problems(), isEmpty);
      expect(
        problems(strict: true),
        ['Google Play ar phone screenshots: 1 screenshot, limit 2 to 8'],
      );
    });

    test('strict needs the icon, the feature graphic and the screenshots', () {
      writeEverything();
      Directory(
        '${root.path}/$android/en-US/images',
      ).deleteSync(recursive: true);
      write('$android/en-US/images/.keep', '');
      expect(problems(), isEmpty);
      final found = problems(strict: true).join('\n');
      expect(found, contains('Google Play en-US icon.png: file missing'));
      expect(
        found,
        contains('Google Play en-US featureGraphic.png: file missing'),
      );
      expect(
        found,
        contains('Google Play en-US phone screenshots: folder missing'),
      );
    });

    test('strict needs an images folder', () {
      writeEverything();
      Directory('${root.path}/$android/ar/images').deleteSync(recursive: true);
      expect(problems(), isEmpty);
      expect(
        problems(strict: true),
        ['Google Play ar images: folder missing ($android/ar/images)'],
      );
    });
  });

  group('readPng', () {
    test('reads size and colour type', () {
      final info = readPng(png(7, 9, colorType: 6))!;
      expect([info.width, info.height, info.colorType], [7, 9, 6]);
      expect(info.hasAlpha, isTrue);
      expect(readPng(png(7, 9))!.hasAlpha, isFalse);
      expect(readPng(png(7, 9, trns: true))!.hasAlpha, isTrue);
    });

    test('refuses bytes that are not a PNG', () {
      expect(readPng(Uint8List(0)), isNull);
      expect(readPng(Uint8List.fromList(List.filled(100, 1))), isNull);
    });
  });
}
