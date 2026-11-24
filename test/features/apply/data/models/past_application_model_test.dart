import 'package:apply_uni_app/features/apply/data/models/past_application_model.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_fixtures.dart';

Object? _data(String name) =>
    (applyFixtureBody(name)! as Map<String, Object?>)['data'];

List<PastApplication> _entities(Object? data) => [
  for (final model in PastApplicationModel.listFromData(data)) model.toEntity(),
];

const _accounting = 'Diploma in Accounting';
const _business = 'Bachelor of Business Administration (Hons)';

void main() {
  group('PastApplicationModel (data-model §2.6)', () {
    test('mine_empty_200: applications [] → no application', () {
      expect(
        PastApplicationModel.listFromData(_data('mine_empty_200')),
        isEmpty,
      );
    });

    test('mine_one_200: the application, field by field', () {
      final models = PastApplicationModel.listFromData(_data('mine_one_200'));
      expect(models, hasLength(1));
      expect(models.single.applicationId, 6);
      expect(models.single.items, hasLength(2));
      expect(models.single.items.first.programId, 29);
      expect(models.single.items.first.programName, _accounting);
      expect(models.single.items.first.universityId, 1);
      expect(
        models.single.toEntity(),
        PastApplication(
          id: 6,
          items: const [
            PastApplicationItem(
              programmeId: 29,
              programmeName: _accounting,
              universityId: 1,
            ),
            PastApplicationItem(
              programmeId: 272,
              programmeName: _accounting,
              universityId: 7,
            ),
          ],
        ),
      );
    });

    test('mine_three_200: three applications, newest first', () {
      final entities = _entities(_data('mine_three_200'));
      expect(entities.map((e) => e.id), [8, 7, 6]);
      expect(
        entities.map((e) => [for (final i in e.items) i.universityId]),
        [
          [1, 7],
          [3, 11],
          [1, 7],
        ],
      );
      expect(
        entities.map((e) => {for (final i in e.items) i.programmeName}),
        [
          {_accounting},
          {_business},
          {_accounting},
        ],
      );
    });

    test('data that is not an object, or applications missing or not a '
        'list → FormatException', () {
      expect(
        () => PastApplicationModel.listFromData(null),
        throwsFormatException,
      );
      expect(
        () => PastApplicationModel.listFromData('x'),
        throwsFormatException,
      );
      expect(
        () => PastApplicationModel.listFromData(<Object?>[]),
        throwsFormatException,
      );
      expect(
        () => PastApplicationModel.listFromData(<String, Object?>{}),
        throwsFormatException,
      );
      expect(
        () => PastApplicationModel.listFromData({'applications': 'x'}),
        throwsFormatException,
      );
      expect(
        () => PastApplicationModel.listFromData({
          'applications': [1],
        }),
        throwsFormatException,
      );
    });

    test('an item without a programme or a university id is dropped; the '
        'name is trimmed', () {
      final entities = _entities({
        'applications': [
          {
            'applicationId': 1,
            'items': [
              {
                'programId': 5,
                'programName': '  $_accounting ',
                'universityId': 2,
              },
              {'programName': _accounting, 'universityId': 3},
              {'programId': 6, 'programName': _accounting},
              {'programId': 7, 'universityId': 4},
            ],
          },
        ],
      });
      expect(entities.single.items, const [
        PastApplicationItem(
          programmeId: 5,
          programmeName: _accounting,
          universityId: 2,
        ),
        PastApplicationItem(
          programmeId: 7,
          programmeName: null,
          universityId: 4,
        ),
      ]);
    });

    test('toString prints only the id (FR-033)', () {
      final text = PastApplicationModel.listFromData(
        _data('mine_one_200'),
      ).single.toString();
      expect(text, 'PastApplicationModel(id: 6)');
    });
  });
}
