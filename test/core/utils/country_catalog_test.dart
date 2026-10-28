import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:apply_uni_app/core/utils/arabic_folding.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// A bundle serving one string for every key.
class _StringBundle extends CachingAssetBundle {
  _StringBundle(this.text);

  final String text;
  final List<String> keys = [];

  @override
  Future<ByteData> load(String key) async {
    keys.add(key);
    return ByteData.sublistView(utf8.encode(text));
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    keys.add(key);
    return text;
  }
}

void main() {
  const en = Locale('en');
  const ar = Locale('ar');
  late CountryCatalog catalog;

  setUpAll(() {
    // The committed asset, read from disk as the app reads it.
    catalog = CountryCatalog.fromJson(
      File(CountryCatalog.assetPath).readAsStringSync(),
    );
  });

  List<String> isoOf(List<CountryOption> countries) => [
    for (final c in countries) c.iso,
  ];

  test('load reads the asset', () async {
    final bundle = _StringBundle('[{"iso":"EG","en":"Egypt","ar":"مصر"}]');
    final loaded = await CountryCatalog.load(bundle);
    expect(bundle.keys, [CountryCatalog.assetPath]);
    expect(isoOf(loaded.all(en)), ['EG']);
  });

  test('every country has a dial code from the metadata', () {
    final egypt = catalog.byIso('EG');
    expect(
      egypt,
      const CountryOption(
        iso: 'EG',
        dialCode: '20',
        nameEn: 'Egypt',
        nameAr: 'مصر',
      ),
    );
    expect(egypt?.dialCodeLabel, '+20');
    expect(catalog.all(en).every((c) => c.dialCode.isNotEmpty), isTrue);
    expect(catalog.all(en).length, greaterThan(200));
  });

  test('the default country is Egypt', () {
    expect(catalog.defaultCountry.iso, 'EG');
    expect(catalog.defaultCountry.dialCode, '20');
    expect(CountryCatalog([]).defaultCountry.dialCodeLabel, '+20');
  });

  test('byIso ignores case and returns null for an unknown code', () {
    expect(catalog.byIso('eg')?.iso, 'EG');
    expect(catalog.byIso('XX'), isNull);
  });

  test('name follows the language', () {
    final egypt = catalog.defaultCountry;
    expect(egypt.name(en), 'Egypt');
    expect(egypt.name(ar), 'مصر');
  });

  group('all', () {
    test('sorts English names ignoring accents and case', () {
      final names = [for (final c in catalog.all(en)) c.nameEn];
      expect(names.first, 'Afghanistan');
      // Åland sorts among the A's, not after Z.
      expect(
        names.indexOf('Åland Islands'),
        lessThan(names.indexOf('Albania')),
      );
      expect(
        names.indexOf('Côte d’Ivoire'),
        lessThan(names.indexOf('Croatia')),
      );
      expect(names.last.startsWith('Z'), isTrue);
    });

    test('sorts Arabic names ignoring the article and hamza forms', () {
      final keys = [for (final c in catalog.all(ar)) sortKeyArabic(c.nameAr)];
      expect(keys, [...keys]..sort());
      final names = [for (final c in catalog.all(ar)) c.nameAr];
      // A.13's order for these.
      expect(names.indexOf('أذربيجان'), lessThan(names.indexOf('الأرجنتين')));
      expect(names.indexOf('الأردن'), lessThan(names.indexOf('أرمينيا')));
      expect(names.indexOf('أفغانستان'), lessThan(names.indexOf('ألبانيا')));
    });

    test('has every country once in both languages', () {
      final english = isoOf(catalog.all(en));
      expect(english.toSet().length, english.length);
      expect(isoOf(catalog.all(ar)).toSet(), english.toSet());
    });
  });

  group('search', () {
    test('finds Egypt by name in both languages', () {
      expect(isoOf(catalog.search('مصر', ar)), contains('EG'));
      expect(isoOf(catalog.search('egy', en)), ['EG']);
      expect(isoOf(catalog.search('EGYPT', ar)), ['EG']);
    });

    test('finds by dial code, with or without + or 00', () {
      for (final query in ['20', '+20', '0020', '+٢٠']) {
        expect(isoOf(catalog.search(query, en)), contains('EG'), reason: query);
      }
      expect(isoOf(catalog.search('+971', en)), ['AE']);
    });

    test('a dial code matches from its start', () {
      expect(isoOf(catalog.search('20', en)), isNot(contains('AE')));
    });

    test('finds by ISO code', () {
      expect(isoOf(catalog.search('ae', en)), contains('AE'));
    });

    test('folds hamza forms and accents', () {
      expect(isoOf(catalog.search('الاردن', ar)), ['JO']);
      expect(isoOf(catalog.search('اسبانيا', ar)), ['ES']);
      // "aland" is in New Zealand too.
      expect(isoOf(catalog.search('aland', en)), containsAll(['AX', 'NZ']));
      expect(isoOf(catalog.search('curacao', en)), ['CW']);
    });

    test('keeps the sorted order and returns all for an empty query', () {
      final results = catalog.search('an', en);
      final all = isoOf(catalog.all(en));
      final positions = [for (final iso in isoOf(results)) all.indexOf(iso)];
      expect(positions, [...positions]..sort());
      expect(catalog.search('  ', en), catalog.all(en));
    });

    test('finds nothing for nonsense', () {
      expect(catalog.search('zzzz', en), isEmpty);
    });
  });
}
