import 'package:apply_uni_app/features/applications/data/models/application_item_model.dart';
import 'package:apply_uni_app/features/applications/data/models/application_model.dart';
import 'package:apply_uni_app/features/applications/data/models/my_applications_model.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fixture.dart';

Object? _data(String name) {
  final body =
      fixture('applications/$name.json')['body']! as Map<String, Object?>;
  return body['data'];
}

MyApplicationsModel _mine(String name) =>
    MyApplicationsModel.fromData(_data(name));

Map<String, Object?> _application({
  Object? createdDate = '2026-11-25T13:24:46.7764799',
  List<Map<String, Object?>> items = const [],
}) => {
  'applicationId': 5,
  'sheetId': '00000000-0000-0000-0000-000000000001',
  'department': {'id': 1, 'name': 'ACCOUNTING'},
  'createdDate': createdDate,
  'items': items,
};

void main() {
  group('Application/mine fixtures', () {
    test('mine_empty_200: no applications', () {
      final model = _mine('mine_empty_200');
      expect(model.applications, isEmpty);
      expect(model.toEntity(), isEmpty);
    });

    test('prod_mine_empty_200 (prod, 2026-12-22): no applications', () {
      final model = _mine('prod_mine_empty_200');
      expect(model.applications, isEmpty);
      expect(model.toEntity(), isEmpty);
    });

    test('prod_mine_one_200 (prod, 2026-12-22): application 1 with two '
        'items; the extra status and statusDate keys are tolerated', () {
      final model = _mine('prod_mine_one_200');

      expect(model.countryCode, 'EG');
      expect(model.toEntity(), [
        ApplicationSummary(
          id: 1,
          departmentId: 1,
          sentOn: DateTime(2026, 12, 22),
          programmeName: 'BA (Hons) in Accounting and Finance',
          firstProgrammeId: 54,
          universities: const [
            AppliedUniversity(
              universityId: 1,
              programmeId: 54,
              programmeName: 'BA (Hons) in Accounting and Finance',
              universityName: 'جامعة APU',
              logoUrl:
                  'https://abeereducation.com/storage/universities_logos/'
                  'thumbs/01J406N6X2JGCHX47MP375RAFX.webp',
            ),
            AppliedUniversity(
              universityId: 32,
              programmeId: 2649,
              programmeName:
                  'Bachelor of Science (Hons) in Accounting and Finance',
              universityName: 'جامعة مالايا (UM)',
              logoUrl:
                  'https://abeereducation.com/storage/universities_logos/'
                  'thumbs/01KEVMNXS0F7J0Q6D9GKG0Y9D1.webp',
            ),
          ],
        ),
      ]);
    });

    test('prod_application_by_id_200 (prod, 2026-12-22): the same '
        'application as in mine', () {
      final byId = ApplicationModel.fromJson(
        _data('prod_application_by_id_200')! as Map<String, Object?>,
      );
      expect(
        byId.toEntity(),
        _mine('prod_mine_one_200').toEntity().single,
      );
    });

    test('mine_one_200: one application with its one item', () {
      final model = _mine('mine_one_200');

      expect(model.countryCode, 'EG');
      expect(model.toEntity(), [
        ApplicationSummary(
          id: 25,
          departmentId: 1,
          sentOn: DateTime(2026, 11, 25),
          programmeName: 'Diploma in Accounting',
          firstProgrammeId: 29,
          universities: const [
            AppliedUniversity(
              universityId: 1,
              programmeId: 29,
              programmeName: 'Diploma in Accounting',
              universityName: 'جامعة APU',
              logoUrl:
                  'https://abeereducation.com/storage/universities_logos/'
                  'thumbs/01J406N6X2JGCHX47MP375RAFX.webp',
            ),
          ],
        ),
      ]);
    });

    test("mine_three_200: three applications in the server's order, "
        'items in order', () {
      final applications = _mine('mine_three_200').toEntity();

      expect(applications.map((a) => a.id), [8, 7, 6]);
      expect(applications.map((a) => a.departmentId), [1, 20, 1]);
      expect(
        applications.map((a) => a.sentOn),
        everyElement(DateTime(2026, 11, 21)),
      );
      expect(
        applications[1].universities.map(
          (u) => (u.universityId, u.programmeId),
        ),
        [(3, 469), (11, 589)],
      );
      expect(applications[1].firstProgrammeId, 469);
    });

    test('mine_item_nulls_PROVISIONAL: an item without names keeps its ids, '
        'an application with no items has no programme', () {
      final applications = _mine('mine_item_nulls_PROVISIONAL').toEntity();

      final withNulls = applications.first;
      expect(withNulls.universities, hasLength(2));
      expect(withNulls.universities[1].programmeId, 272);
      expect(withNulls.universities[1].universityId, 7);
      expect(withNulls.universities[1].programmeName, isNull);
      expect(withNulls.universities[1].universityName, isNull);
      expect(withNulls.universities[1].logoUrl, isNull);
      // The first item still names the programme.
      expect(withNulls.programmeName, 'Diploma in Accounting');

      final noItems = applications[1];
      expect(noItems.id, 24);
      expect(noItems.universities, isEmpty);
      expect(noItems.programmeName, isNull);
      expect(noItems.firstProgrammeId, isNull);
    });
  });

  group('sentOn', () {
    test('a createdDate with no offset is the day written', () {
      final model = ApplicationModel.fromJson(
        _application(createdDate: '2026-11-25T23:59:59.9999999'),
      );
      expect(model.toEntity().sentOn, DateTime(2026, 11, 25));
    });

    test('a createdDate with +02:00 is the day written, not converted', () {
      final model = ApplicationModel.fromJson(
        _application(createdDate: '2026-11-25T00:30:00+02:00'),
      );
      expect(model.toEntity().sentOn, DateTime(2026, 11, 25));
    });

    test('a missing or unreadable date throws a FormatException', () {
      for (final date in [null, '', 'yesterday', '2026-02-31T10:00:00']) {
        final model = ApplicationModel.fromJson(
          _application(createdDate: date),
        );
        expect(model.toEntity, throwsFormatException, reason: '$date');
      }
    });
  });

  group('items', () {
    test('a blank programme name is null, so the card shows no empty '
        'label', () {
      final model = ApplicationItemModel.fromJson({
        'programId': 1,
        'universityId': 2,
        'programName': '   ',
        'universityName': ' APU ',
        'universityLogoUrl': '',
      });
      final university = model.toEntity();
      expect(university.programmeName, isNull);
      expect(university.universityName, 'APU');
      expect(university.logoUrl, isNull);
    });

    test('the first item names the programme, even when it is not the '
        'first with a name', () {
      final application = ApplicationModel.fromJson(
        _application(
          items: [
            {'programId': 1, 'universityId': 1, 'programName': null},
            {'programId': 2, 'universityId': 2, 'programName': 'Named'},
          ],
        ),
      ).toEntity();
      expect(application.programmeName, isNull);
      expect(application.firstProgrammeId, 1);
    });
  });

  group('parsing', () {
    test('a data that is not an object is a FormatException', () {
      expect(
        () => MyApplicationsModel.fromData('nope'),
        throwsFormatException,
      );
      expect(() => MyApplicationsModel.fromData(null), throwsFormatException);
    });

    test('a missing applications list reads as none', () {
      expect(
        MyApplicationsModel.fromData(<String, Object?>{}).toEntity(),
        isEmpty,
      );
    });
  });

  group('toString hides personal data (FR-030)', () {
    test('MyApplicationsModel: no name, phone or country code', () {
      final model = MyApplicationsModel.fromData({
        'fullName': 'Ali Secret',
        'phone': '+201000000000',
        'countryCode': 'EG',
        'applications': [_application()],
      });
      final text = model.toString();
      expect(text, contains('applications: 1'));
      expect(text, isNot(contains('Ali')));
      expect(text, isNot(contains('+2010')));
      expect(text, isNot(contains('EG')));
    });

    test('ApplicationModel: no sheet id or department name', () {
      final text = ApplicationModel.fromJson(_application()).toString();
      expect(text, isNot(contains('0000-0000')));
      expect(text, isNot(contains('ACCOUNTING')));
    });

    test('items: no programme or university names, no logo address', () {
      final text = ApplicationItemModel.fromJson({
        'programId': 1,
        'universityId': 2,
        'programName': 'Secret Programme',
        'universityName': 'Secret University',
        'universityLogoUrl': 'https://example.com/secret.webp',
      }).toString();
      expect(text, contains('programId: 1'));
      expect(text, isNot(contains('Secret')));
      expect(text, isNot(contains('example.com')));
    });
  });
}
