import 'package:apply_uni_app/features/apply/data/models/past_application_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_fixtures.dart';

Object? _data(String name) =>
    (applyFixtureBody(name)! as Map<String, Object?>)['data'];

Map<String, dynamic> _record({
  String? programId = '29',
  String? programName = 'Diploma in Accounting',
  String? uniId = '1,5',
}) => {
  'id': 'r1',
  'fullName': 'Layla Hassan',
  'phone': '+201012345678',
  'countryCode': null,
  'programId': programId,
  'programName': programName,
  'uniId': uniId,
  'uniName': 'جامعة APU, جامعة Mahsa',
};

PastApplication _entity({String? programId, String? uniId = '1,5'}) =>
    PastApplicationModel.fromJson(
      _record(programId: programId, uniId: uniId),
    ).toEntity();

void main() {
  group('PastApplicationModel (data-model §2.6)', () {
    test('mine_one_200: the captured object, field by field', () {
      final models = PastApplicationModel.listFromData(_data('mine_one_200'));
      expect(models, hasLength(1));
      final model = models.single;
      expect(model.id, '7324ca38-8512-4a58-963c-6a779ad0940a');
      expect(model.fullName, 'Devcheck Tester');
      expect(model.phone, '+201012345678');
      expect(model.countryCode, isNull);
      expect(model.programId, '29');
      expect(model.programName, 'Diploma in Accounting');
      expect(model.uniId, '1,5');
      expect(model.uniName, 'جامعة APU, جامعة Mahsa');
      expect(
        model.toEntity(),
        PastApplication(
          id: '7324ca38-8512-4a58-963c-6a779ad0940a',
          programmeId: 29,
          programmeName: 'Diploma in Accounting',
          universityIds: const [1, 5],
        ),
      );
    });

    test('mine_one_two_universities_200: "5,6"', () {
      final entity = PastApplicationModel.listFromData(
        _data('mine_one_two_universities_200'),
      ).single.toEntity();
      expect(entity.id, 'dcd80d79-cf8a-44e3-919c-9387eacbac1e');
      expect(entity.universityIds, [5, 6]);
    });

    test('mine_list_PROVISIONAL (PROVISIONAL list shape, research R8): two '
        'records in order', () {
      final entities = [
        for (final m in PastApplicationModel.listFromData(
          _data('mine_list_PROVISIONAL'),
        ))
          m.toEntity(),
      ];
      expect(entities.map((e) => e.id), [
        '7324ca38-8512-4a58-963c-6a779ad0940a',
        'dcd80d79-cf8a-44e3-919c-9387eacbac1e',
      ]);
      expect(entities.map((e) => e.universityIds), [
        [1, 5],
        [5, 6],
      ]);
    });

    test('null data is no record; anything else than an object or a list '
        'throws', () {
      expect(PastApplicationModel.listFromData(null), isEmpty);
      expect(PastApplicationModel.listFromData(<Object?>[]), isEmpty);
      expect(
        () => PastApplicationModel.listFromData('x'),
        throwsFormatException,
      );
      expect(
        () => PastApplicationModel.listFromData(<Object?>[1]),
        throwsFormatException,
      );
    });

    test('uniId "5, x,6" keeps the numbers: [5, 6]', () {
      expect(_entity(uniId: '5, x,6').universityIds, [5, 6]);
    });

    test('uniId null or empty → no universities', () {
      expect(_entity(uniId: null).universityIds, isEmpty);
      expect(_entity(uniId: '').universityIds, isEmpty);
    });

    test('programId missing or not a number → null', () {
      expect(_entity().programmeId, isNull);
      expect(_entity(programId: 'abc').programmeId, isNull);
      expect(_entity(programId: ' 29 ').programmeId, 29);
    });

    test('programName is trimmed; missing stays null', () {
      final padded = PastApplicationModel.fromJson(
        _record(programName: '  Diploma in Accounting '),
      ).toEntity();
      expect(padded.programmeName, 'Diploma in Accounting');
      final none = PastApplicationModel.fromJson(
        _record(programName: null),
      ).toEntity();
      expect(none.programmeName, isNull);
    });

    test('toString prints none of the personal fields (FR-033)', () {
      final text = PastApplicationModel.fromJson(_record()).toString();
      for (final secret in [
        'Layla',
        '1012345678',
        'APU',
        'Mahsa',
        'countryCode',
      ]) {
        expect(text, isNot(contains(secret)));
      }
    });
  });
}
