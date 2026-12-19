import 'dart:io';
import 'dart:ui';

import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/features/apply/data/models/apply_country_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/country_choices.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_fixtures.dart';

const _en = Locale('en');
const _ar = Locale('ar');

void main() {
  // The real asset and the real capture, read once.
  final catalogue = CountryCatalog.fromJson(
    File(CountryCatalog.assetPath).readAsStringSync(),
  );
  final server = [
    for (final model in ApplyCountryModel.listFromData(
      (applyFixtureBody('countries_200')! as Map<String, Object?>)['data'],
    ))
      model.toEntity(),
  ];
  final choices = CountryChoices.from(server: server, catalogue: catalogue);

  List<String> codes(Locale locale) => [
    for (final c in choices.all(locale)) c.iso,
  ];

  group('the join with the server list (countries_200)', () {
    test('239 listed → 230 offered', () {
      expect(server, hasLength(239));
      expect(choices.length, 230);
      expect(choices.all(_en), hasLength(230));
      expect(choices.isUsable, isTrue);
    });

    test('the 9 codes with no catalogue name are dropped', () {
      for (final code in [
        'AN',
        'AQ',
        'BV',
        'CS',
        'GS',
        'HM',
        'PN',
        'TF',
        'UM',
      ]) {
        expect(catalogue.byIso(code), isNull, reason: code);
        expect(choices.contains(code), isFalse, reason: code);
      }
    });

    test("catalogue countries the server doesn't list are not offered", () {
      for (final code in ['RS', 'ME', 'SS', 'XK', 'CW', 'SX']) {
        expect(catalogue.byIso(code), isNotNull, reason: code);
        expect(choices.contains(code), isFalse, reason: code);
        expect(codes(_en), isNot(contains(code)), reason: code);
      }
    });

    test('AN is listed by the server but not offered; EG and SA are '
        'offered', () {
      expect(server.any((c) => c.code == 'AN'), isTrue);
      expect(choices.contains('AN'), isFalse);
      expect(choices.contains('EG'), isTrue);
      expect(choices.contains('SA'), isTrue);
      expect(choices.contains('sa'), isTrue);
      expect(choices.byIso('EG')?.nameEn, 'Egypt');
    });

    test('offered countries are the app names, not the server ones', () {
      expect(server.firstWhere((c) => c.code == 'EG').serverName, 'EGYPT');
      final egypt = choices.byIso('EG')!;
      expect(egypt.name(_en), 'Egypt');
      expect(egypt.name(_ar), 'مصر');
    });
  });

  group('sort and search in the shown language', () {
    test('English: sorted by the English name', () {
      expect(choices.all(_en).first.nameEn, 'Afghanistan');
      expect(codes(_en).indexOf('EG'), lessThan(codes(_en).indexOf('SA')));
    });

    test('Arabic: sorted by the Arabic name, and the order differs', () {
      expect(codes(_ar), unorderedEquals(codes(_en)));
      expect(codes(_ar), isNot(codes(_en)));
    });

    test('search finds a country by its English or Arabic name', () {
      expect([for (final c in choices.search('egy', _en)) c.iso], ['EG']);
      expect([for (final c in choices.search('مصر', _ar)) c.iso], ['EG']);
      expect([for (final c in choices.search('saudi', _en)) c.iso], ['SA']);
    });

    test("search doesn't find a country that is not offered", () {
      expect(choices.search('serbia', _en), isEmpty);
      expect(choices.search('صربيا', _ar), isEmpty);
    });

    test('an empty query is everything offered', () {
      expect(choices.search('  ', _en), hasLength(230));
    });
  });

  group('validate (the country rule, one place)', () {
    final empty = CountryChoices.from(server: const [], catalogue: catalogue);

    test('empty or blank → required, whatever the list', () {
      for (final value in [null, '', '  ']) {
        for (final list in [choices, empty, null]) {
          expect(
            CountryChoices.validate(
              country: value,
              catalogue: catalogue,
              choices: list,
            ),
            CountryProblem.required,
          );
        }
      }
    });

    test('a usable list: the code must be in it', () {
      CountryProblem? check(String code) => CountryChoices.validate(
        country: code,
        catalogue: catalogue,
        choices: choices,
      );
      expect(check('EG'), isNull);
      expect(check('SA'), isNull);
      // The catalogue knows Serbia, the server doesn't list it.
      expect(check('RS'), CountryProblem.notListed);
      expect(check('ZZ'), CountryProblem.notListed);
    });

    test('the list failed, is offline or is still loading (null): accepted '
        'when the catalogue knows the code', () {
      CountryProblem? check(String code) =>
          CountryChoices.validate(country: code, catalogue: catalogue);
      expect(check('EG'), isNull);
      expect(check('RS'), isNull);
      expect(check('ZZ'), CountryProblem.notListed);
    });

    test('an empty list is not usable: the same leniency', () {
      expect(empty.isUsable, isFalse);
      expect(empty.length, 0);
      CountryProblem? check(String code) => CountryChoices.validate(
        country: code,
        catalogue: catalogue,
        choices: empty,
      );
      expect(check('EG'), isNull);
      expect(check('RS'), isNull);
      expect(check('ZZ'), CountryProblem.notListed);
    });

    test('a list with only names the app lacks is not usable either', () {
      final unknown = CountryChoices.from(
        server: const [ApplyCountry(code: 'AQ', serverName: 'ANTARCTICA')],
        catalogue: catalogue,
      );
      expect(unknown.isUsable, isFalse);
    });
  });

  test('equal by the offered codes; toString names no country', () {
    expect(
      CountryChoices.from(server: server, catalogue: catalogue),
      choices,
    );
    expect(choices.toString(), 'CountryChoices(length: 230)');
  });
}
