import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';
import 'apply_fixtures.dart';

Map<String, Object?> _body(String name) =>
    applyFixtureBody(name)! as Map<String, Object?>;

void main() {
  const folder = '$fixturesRoot/apply';

  test('every apply fixture loads as {status, headers, body}', () {
    for (final name in applyFixtureNames) {
      final data = applyFixture(name);
      expect(
        data.keys,
        unorderedEquals(['status', 'headers', 'body']),
        reason: name,
      );
      expect(data['status'], isA<int>(), reason: name);
      expect(data['headers'], isA<Map<String, Object?>>(), reason: name);
    }
  });

  test("the names are unique and a capture's status matches its name", () {
    expect(applyFixtureNames.toSet(), hasLength(19));
    for (final name in applyFixtureNames) {
      final status = int.parse(name.split('_').last);
      expect(applyFixture(name)['status'], status, reason: name);
    }
  });

  test('every file in the folder, except the README, is listed', () {
    final files = Directory(folder)
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((file) => file != 'README.md')
        .toSet();
    expect(files, applyFixtureNames.map((name) => '$name.json').toSet());
  });

  test('every listed file has a row in the README', () {
    final readme = File('$folder/README.md').readAsStringSync();
    for (final name in applyFixtureNames) {
      expect(readme, contains('| `$name.json` |'), reason: name);
    }
  });

  group('the sends that were accepted (200)', () {
    for (final (name, applicationId) in [
      ('apply_success_200', 6),
      ('apply_duplicate_200', 8),
    ]) {
      test(
        '$name: the envelope, applicationId $applicationId and two items',
        () {
          final body = _body(name);
          expect(body['success'], isTrue);
          final data = body['data']! as Map<String, Object?>;
          expect(data['applicationId'], applicationId);
          final items = data['items']! as List<Object?>;
          expect(items, hasLength(2));
          for (final item in items.cast<Map<String, Object?>>()) {
            expect(item.keys, containsAll(['programId', 'universityId']));
            expect(item['programId'], isA<int>());
            expect(item['universityId'], isA<int>());
          }
          expect(
            [
              for (final i in items.cast<Map<String, Object?>>())
                i['universityId'],
            ],
            [1, 7],
          );
        },
      );
    }
  });

  group('the sends the server refused (400): a plain envelope, no data', () {
    const messages = {
      'apply_empty_items_400': 'Select at least one program and university.',
      'apply_old_body_400': 'Select at least one program and university.',
      'apply_blank_name_400': 'Full name is required.',
      'apply_unknown_university_400':
          'Invalid items: (programId 29, universityId 99999): '
          'university not found.',
      'apply_unknown_programme_400':
          'Invalid items: (programId 9999999, universityId 1): '
          'program not found.',
      'apply_mismatch_400':
          'Invalid items: (programId 272, universityId 1): '
          'program does not belong to this university.',
      'apply_mixed_department_400':
          'Invalid items: (programId 1784, universityId 19): '
          'program does not belong to department 6.',
      'apply_country_code_400': "Unknown country code 'EG'.",
      'apply_documents_missing_400':
          'Required documents missing: Attachment, Passport. '
          'Upload them first.',
    };
    for (final MapEntry(key: name, value: message) in messages.entries) {
      test(name, () {
        expect(_body(name), {
          'success': false,
          'message': message,
          'data': null,
        });
      });
    }
  });

  test('apply_country_code_200: the send with countryCode EG was accepted', () {
    final body = _body('apply_country_code_200');
    expect(body['success'], isTrue);
    expect(body['message'], 'Application submitted successfully');
    final data = body['data']! as Map<String, Object?>;
    expect(data['applicationId'], 17);
    expect(data['items'], hasLength(1));
  });

  group('captured on prod (2026-12-22)', () {
    test('prod_countries_200: the very same 239 countries as dev', () {
      expect(_body('prod_countries_200'), _body('countries_200'));
    });

    test('prod_apply_success_200: the dev shape, applicationId 1, two '
        'items, sheetId a fake guid', () {
      final body = _body('prod_apply_success_200');
      expect(body['success'], isTrue);
      expect(body['message'], 'Application submitted successfully');
      final data = body['data']! as Map<String, Object?>;
      expect(
        data.keys,
        unorderedEquals([
          'applicationId',
          'sheetId',
          'departmentId',
          'createdDate',
          'items',
        ]),
      );
      expect(data['applicationId'], 1);
      expect(data['sheetId'], '00000000-0000-0000-0000-000000000003');
      expect(data['createdDate'], endsWith('+02:00'));
      final items = (data['items']! as List<Object?>)
          .cast<Map<String, Object?>>();
      expect([for (final i in items) i['universityId']], [1, 32]);
      expect([for (final i in items) i['programId']], [54, 2649]);
      for (final item in items) {
        expect(
          item.keys,
          unorderedEquals([
            'programId',
            'programName',
            'universityId',
            'universityName',
          ]),
        );
      }
    });
  });

  group('countries_200 (Dropdowns/Countries)', () {
    List<Map<String, Object?>> countries() =>
        (_body('countries_200')['data']! as List<Object?>)
            .cast<Map<String, Object?>>();

    test('the envelope and 239 entries', () {
      expect(_body('countries_200')['success'], isTrue);
      expect(countries(), hasLength(239));
    });

    test('every entry has id, iso, name and phoneCode', () {
      final twoLetters = RegExp(r'^[A-Z]{2}$');
      for (final country in countries()) {
        expect(country['id'], matches(twoLetters), reason: '$country');
        expect(country['iso'], isA<String>(), reason: '$country');
        expect(country['name'], isNotEmpty, reason: '$country');
        expect(country['phoneCode'], isA<String>(), reason: '$country');
      }
    });

    test('iso is alpha-3, except 13 entries the server fills with "0  "', () {
      // Real data: the app joins on `id`, never on `iso`.
      final threeLetters = RegExp(r'^[A-Z]{3}$');
      final odd = [
        for (final country in countries())
          if (!threeLetters.hasMatch(country['iso']! as String)) country['id'],
      ];
      expect(odd, hasLength(13));
      expect(odd, containsAll(['AQ', 'BV', 'CS', 'GS', 'HM', 'TF', 'UM']));
    });

    test('AD is first and KSA is not an id', () {
      final list = countries();
      expect(list.first['id'], 'AD');
      expect(list.any((country) => country['id'] == 'KSA'), isFalse);
    });
  });

  test('the 401 has no body', () {
    expect(applyFixtureBody('apply_no_token_401'), isNull);
  });

  group('Application/mine (200)', () {
    List<Map<String, Object?>> applications(String name) =>
        ((_body(name)['data']! as Map<String, Object?>)['applications']!
                as List<Object?>)
            .cast<Map<String, Object?>>();

    test('mine_empty_200: applications is an empty list', () {
      expect(applications('mine_empty_200'), isEmpty);
    });

    test('mine_one_200: application 6, two items with ids and names', () {
      final list = applications('mine_one_200');
      expect(list.single['applicationId'], 6);
      final items = (list.single['items']! as List<Object?>)
          .cast<Map<String, Object?>>();
      expect([for (final i in items) i['universityId']], [1, 7]);
      expect([for (final i in items) i['programId']], [29, 272]);
      expect(items.first['programName'], 'Diploma in Accounting');
    });

    test('mine_three_200: applications 8, 7, 6, newest first', () {
      final list = applications('mine_three_200');
      expect([for (final a in list) a['applicationId']], [8, 7, 6]);
      List<Object?> universities(Map<String, Object?> application) => [
        for (final i
            in (application['items']! as List<Object?>)
                .cast<Map<String, Object?>>())
          i['universityId'],
      ];
      expect(universities(list[0]), [1, 7]);
      expect(universities(list[1]), [3, 11]);
      expect(universities(list[2]), [1, 7]);
    });
  });

  test('applyResponse replays the status, headers and body', () {
    final response = applyResponse('apply_blank_name_400');
    expect(response.statusCode, 400);
    expect(
      response.headers['content-type'],
      ['application/json; charset=utf-8'],
    );
    expect(response.body, contains('Full name is required.'));
  });
}
