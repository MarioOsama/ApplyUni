import 'package:apply_uni_app/features/apply/data/models/apply_country_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_fixtures.dart';

Object? get _data =>
    (applyFixtureBody('countries_200')! as Map<String, Object?>)['data'];

void main() {
  group('ApplyCountryModel (data-model §2.4a)', () {
    test('countries_200: 239 entries, the first and the last', () {
      final models = ApplyCountryModel.listFromData(_data);
      expect(models, hasLength(239));
      expect(models.first.id, 'AD');
      expect(models.first.name, 'ANDORRA');
      expect(models.first.iso, 'AND');
      expect(models.first.phoneCode, '376');
      expect(models.last.id, 'ZW');
      expect(models.last.name, 'ZIMBABWE');
    });

    test('prod_countries_200 (prod, 2026-12-22): parses to the same list as '
        'dev', () {
      final prod = ApplyCountryModel.listFromData(
        (applyFixtureBody('prod_countries_200')!
            as Map<String, Object?>)['data'],
      );
      expect(prod, ApplyCountryModel.listFromData(_data));
      expect(prod, hasLength(239));
    });

    test('KSA is not an id, and every id is two capital letters', () {
      final ids = [for (final m in ApplyCountryModel.listFromData(_data)) m.id];
      expect(ids, isNot(contains('KSA')));
      expect(ids, contains('SA'));
      expect(ids.every((id) => RegExp(r'^[A-Z]{2}$').hasMatch(id)), isTrue);
    });

    test('toEntity maps id and name only', () {
      final first = ApplyCountryModel.listFromData(_data).first;
      expect(
        first.toEntity(),
        const ApplyCountry(code: 'AD', serverName: 'ANDORRA'),
      );
    });

    test('data [] → an empty list', () {
      expect(ApplyCountryModel.listFromData(const <Object>[]), isEmpty);
    });

    test('an entry without a string id is dropped', () {
      final models = ApplyCountryModel.listFromData([
        {'name': 'NOWHERE'},
        {'id': 5, 'name': 'NUMBER'},
        {'id': null, 'name': 'NULL'},
        'not an object',
        {'id': 'EG', 'name': 'EGYPT'},
      ]);
      expect([for (final m in models) m.id], ['EG']);
    });

    test('a data that is not a list throws a FormatException', () {
      expect(
        () => ApplyCountryModel.listFromData(const <String, Object?>{}),
        throwsFormatException,
      );
      expect(() => ApplyCountryModel.listFromData(null), throwsFormatException);
    });
  });
}
