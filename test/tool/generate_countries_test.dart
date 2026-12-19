import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/generate_countries.dart';

/// A CLDR `territories.json` file for [locale] holding [names].
String cldrFile(String locale, Map<String, String> names) => jsonEncode({
  'main': {
    locale: {
      'identity': {'language': locale},
      'localeDisplayNames': {'territories': names},
    },
  },
});

void main() {
  group('the committed asset', () {
    test('passes --check against the parser codes', () {
      final asset = File(countriesAssetPath).readAsStringSync();

      expect(checkCountries(asset, parserIsoCodes()), isEmpty);
    });

    test('is sorted by iso, one entry per line, with a trailing newline', () {
      final asset = File(countriesAssetPath).readAsStringSync();
      final codes = (jsonDecode(asset) as List)
          .map((entry) => (entry as Map)['iso'] as String)
          .toList();

      expect(codes, [...codes]..sort());
      expect(asset, endsWith('}\n]\n'));
      expect(asset, isNot(contains('\r')));
      expect('\n'.allMatches(asset).length, codes.length + 2);
    });

    test('names Egypt in both languages and stores no dial code', () {
      final asset = File(countriesAssetPath).readAsStringSync();
      final egypt = (jsonDecode(asset) as List)
          .cast<Map<String, dynamic>>()
          .singleWhere((entry) => entry['iso'] == 'EG');

      expect(egypt, {'iso': 'EG', 'en': 'Egypt', 'ar': 'مصر'});
    });
  });

  group('checkCountries', () {
    const codes = {'EG', 'SA'};
    const valid =
        '[{"iso":"EG","en":"Egypt","ar":"مصر"},'
        '{"iso":"SA","en":"Saudi Arabia","ar":"المملكة العربية السعودية"}]';

    test('accepts an asset with exactly the parser codes', () {
      expect(checkCountries(valid, codes), isEmpty);
    });

    test('reports a code the asset lacks', () {
      expect(checkCountries(valid, {...codes, 'AE'}), [
        'missing codes: [AE]',
      ]);
    });

    test('reports a code the parser does not know', () {
      expect(checkCountries(valid, {'EG'}), [
        'codes the parser does not know: [SA]',
      ]);
    });

    test('reports an empty or missing name', () {
      final broken = jsonEncode([
        {'iso': 'EG', 'en': 'Egypt', 'ar': '  '},
        {'iso': 'SA', 'ar': 'السعودية'},
      ]);

      expect(checkCountries(broken, codes), [
        'EG has no "ar" name',
        'SA has no "en" name',
      ]);
    });

    test('reports a duplicate code', () {
      const twice =
          '[{"iso":"EG","en":"Egypt","ar":"مصر"},'
          '{"iso":"EG","en":"Egypt","ar":"مصر"}]';

      expect(checkCountries(twice, {'EG'}), ['EG is listed twice']);
    });

    test('reports entries that are not objects or have no code', () {
      expect(checkCountries('[1, {"en":"x","ar":"y"}]', const {}), [
        'entry 0 is not an object',
        'entry 1 has no iso code',
      ]);
    });

    test('rejects text that is not a JSON array', () {
      expect(checkCountries('{}', codes), ['not a JSON array']);
      expect(checkCountries('[', codes).single, startsWith('not valid JSON'));
    });
  });

  group('readTerritories', () {
    test('returns the names under main.<locale>', () {
      final names = readTerritories(
        cldrFile('en', {'EG': 'Egypt', '001': 'world'}),
        'en',
      );

      expect(names, {'EG': 'Egypt', '001': 'world'});
    });

    test('rejects a file for another locale or another shape', () {
      expect(
        () => readTerritories(cldrFile('ar', {'EG': 'مصر'}), 'en'),
        throwsFormatException,
      );
      expect(() => readTerritories('[]', 'en'), throwsFormatException);
    });
  });

  group('buildCountries', () {
    test('keeps plain names for parser codes only, sorted by iso', () {
      final entries = buildCountries(
        en: {
          'GB': 'United Kingdom',
          'GB-alt-short': 'UK',
          'CI': 'Côte d’Ivoire',
          'CI-alt-variant': 'Ivory Coast',
          '150': 'Europe',
          'EU': 'European Union',
        },
        ar: {'GB': 'المملكة المتحدة', 'CI': 'ساحل العاج', '150': 'أوروبا'},
        isoCodes: {'GB', 'CI'},
      );

      expect(entries.map((entry) => entry.toJson()), [
        {'iso': 'CI', 'en': 'Côte d’Ivoire', 'ar': 'ساحل العاج'},
        {'iso': 'GB', 'en': 'United Kingdom', 'ar': 'المملكة المتحدة'},
      ]);
    });

    test('fails, naming each code, when a name is missing', () {
      expect(
        () => buildCountries(
          en: {'EG': 'Egypt', 'SA': 'Saudi Arabia'},
          ar: {'EG': ' '},
          isoCodes: {'EG', 'SA', 'AE'},
        ),
        throwsA(
          isA<CountriesException>().having(
            (error) => error.message,
            'message',
            contains('[AE, EG, SA]'),
          ),
        ),
      );
    });
  });

  test('encodeCountries keeps Arabic unescaped', () {
    final text = encodeCountries(const [
      CountryEntry(iso: 'EG', en: 'Egypt', ar: 'مصر'),
    ]);

    expect(text, '[\n  {"iso":"EG","en":"Egypt","ar":"مصر"}\n]\n');
  });

  group('run', () {
    late Directory temp;
    late StringBuffer out;
    late StringBuffer err;

    setUp(() {
      temp = Directory.systemTemp.createTempSync('countries_test');
      out = StringBuffer();
      err = StringBuffer();
    });
    tearDown(() => temp.deleteSync(recursive: true));

    String write(String name, String text) {
      final file = File('${temp.path}/$name')..writeAsStringSync(text);
      return file.path;
    }

    test('rejects wrong arguments', () {
      for (final args in [
        <String>[],
        ['--en', 'a'],
        ['--en', 'a', '--en', 'b'],
        ['--check', 'x'],
      ]) {
        expect(
          run(args, out: out, err: err),
          exitInputError,
          reason: '$args',
        );
      }
      expect(err.toString(), contains('Usage:'));
    });

    test('--check passes the committed asset and fails a broken one', () {
      expect(run(['--check'], out: out, err: err), exitPassed);

      final broken = write('broken.json', '[{"iso":"EG","en":"Egypt"}]');
      expect(
        run(['--check'], assetPath: broken, out: out, err: err),
        exitInvalid,
      );
      expect(err.toString(), contains('EG has no "ar" name'));
    });

    test('--check reports a missing asset as an input error', () {
      final missing = '${temp.path}/none.json';

      expect(
        run(['--check'], assetPath: missing, out: out, err: err),
        exitInputError,
      );
    });

    test('generate fails when CLDR lacks a name the parser needs', () {
      final en = write('en.json', cldrFile('en', {'EG': 'Egypt'}));
      final ar = write('ar.json', cldrFile('ar', {'EG': 'مصر'}));
      final asset = '${temp.path}/out.json';

      expect(
        run(['--ar', ar, '--en', en], assetPath: asset, out: out, err: err),
        exitInvalid,
      );
      expect(File(asset).existsSync(), isFalse);
    });

    test('generate reports unreadable input', () {
      final asset = '${temp.path}/out.json';

      expect(
        run(
          ['--en', '${temp.path}/no.json', '--ar', '${temp.path}/no.json'],
          assetPath: asset,
          out: out,
          err: err,
        ),
        exitInputError,
      );
      final notCldr = write('bad.json', '{}');
      expect(
        run(
          ['--en', notCldr, '--ar', notCldr],
          assetPath: asset,
          out: out,
          err: err,
        ),
        exitInputError,
      );
    });

    test('generate writes an asset that passes --check', () {
      final names = {for (final iso in parserIsoCodes()) iso: 'Name $iso'};
      final en = write('en.json', cldrFile('en', names));
      final ar = write('ar.json', cldrFile('ar', names));
      final asset = '${temp.path}/data/out.json';

      expect(
        run(['--en', en, '--ar', ar], assetPath: asset, out: out, err: err),
        exitPassed,
      );
      expect(
        checkCountries(File(asset).readAsStringSync(), parserIsoCodes()),
        isEmpty,
      );
    });
  });
}
