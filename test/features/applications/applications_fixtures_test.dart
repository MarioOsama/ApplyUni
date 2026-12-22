import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';

const _captured = [
  'mine_empty_200',
  'mine_one_200',
  'mine_three_200',
  'application_by_id_200',
  'application_by_id_404',
  'application_no_token_401',
  // Captured on prod on 2026-12-22 (spec 010, T013/T014).
  'prod_mine_empty_200',
  'prod_mine_one_200',
  'prod_application_by_id_200',
];
const _provisional = ['mine_item_nulls_PROVISIONAL'];
const List<String> _all = [..._captured, ..._provisional];

Map<String, Object?> _file(String name) => fixture('applications/$name.json');

Object? _body(String name) => _file(name)['body'];

Map<String, Object?> _data(String name) =>
    ((_body(name)! as Map<String, Object?>)['data']!) as Map<String, Object?>;

List<Map<String, Object?>> _applications(String name) =>
    (_data(name)['applications']! as List<Object?>)
        .cast<Map<String, Object?>>();

List<Map<String, Object?>> _items(Map<String, Object?> application) =>
    (application['items']! as List<Object?>).cast<Map<String, Object?>>();

void main() {
  const folder = '$fixturesRoot/applications';
  final fakeGuid = RegExp(r'^00000000-0000-0000-0000-0000000000\d\d$');

  test('every applications fixture loads as {status, headers, body}', () {
    for (final name in _all) {
      final data = _file(name);
      expect(
        data.keys,
        unorderedEquals(['status', 'headers', 'body']),
        reason: name,
      );
      expect(data['status'], isA<int>(), reason: name);
      expect(data['headers'], isA<Map<String, Object?>>(), reason: name);
    }
  });

  test("a capture's status matches its name", () {
    for (final name in _captured) {
      final status = int.parse(name.split('_').last);
      expect(_file(name)['status'], status, reason: name);
    }
  });

  test('every file in the folder, except the README, is listed', () {
    final files = Directory(folder)
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((file) => file != 'README.md')
        .toSet();
    expect(files, _all.map((name) => '$name.json').toSet());
  });

  test('every listed file has a row in the README', () {
    final readme = File('$folder/README.md').readAsStringSync();
    for (final name in _all) {
      expect(readme, contains('| `$name.json` |'), reason: name);
    }
  });

  test('every sheetId is a fake guid', () {
    for (final name in _all) {
      final body = _body(name);
      if (body == null || _file(name)['status'] != 200) continue;
      final data = (body as Map<String, Object?>)['data']!;
      final applications = data is Map<String, Object?>
          ? (data['applications'] as List<Object?>? ?? [data])
          : <Object?>[];
      for (final application in applications.cast<Map<String, Object?>>()) {
        expect(application['sheetId'], matches(fakeGuid), reason: name);
      }
    }
  });

  group('Application/mine (200)', () {
    test('mine_empty_200: no applications and null top-level fields', () {
      final data = _data('mine_empty_200');
      expect(_applications('mine_empty_200'), isEmpty);
      expect(data['fullName'], isNull);
      expect(data['phone'], isNull);
      expect(data['countryCode'], isNull);
    });

    test('mine_one_200: application 25 with one item', () {
      final list = _applications('mine_one_200');
      expect(list, hasLength(1));
      expect(list.single['applicationId'], 25);
      expect(list.single['department'], {
        'id': 1,
        'name': 'ACCOUNTING, BANKING, FINANCE',
      });
      expect(list.single['createdDate'], '2026-11-25T13:24:46.7764799');
      final items = _items(list.single);
      expect(items, hasLength(1));
      expect(items.single['programId'], 29);
      expect(items.single['universityId'], 1);
      expect(items.single['programName'], 'Diploma in Accounting');
    });

    test('mine_three_200: applications 8, 7, 6, newest first', () {
      final list = _applications('mine_three_200');
      expect(list, hasLength(3));
      expect([for (final a in list) a['applicationId']], [8, 7, 6]);
      for (final application in list) {
        expect(_items(application), hasLength(2));
      }
    });
  });

  group('captured on prod (2026-12-22)', () {
    test('prod_mine_empty_200: the same as dev mine_empty_200', () {
      expect(_file('prod_mine_empty_200'), _file('mine_empty_200'));
    });

    test('prod_mine_one_200: application 1 with two items; prod adds status '
        'and statusDate (both null)', () {
      final data = _data('prod_mine_one_200');
      expect(data['countryCode'], 'EG');
      final application = _applications('prod_mine_one_200').single;
      expect(application['applicationId'], 1);
      expect(application['department'], {
        'id': 1,
        'name': 'ACCOUNTING, BANKING, FINANCE',
      });
      expect(application.keys, [
        'applicationId',
        'sheetId',
        'department',
        'createdDate',
        'status',
        'statusDate',
        'items',
      ]);
      expect(application['status'], isNull);
      expect(application['statusDate'], isNull);
      expect(application['createdDate'], isNot(contains('+')));
      final items = _items(application);
      expect([for (final i in items) i['programId']], [54, 2649]);
      expect([for (final i in items) i['universityId']], [1, 32]);
      for (final item in items) {
        expect(item['universityLogoUrl'], isNotNull);
      }
    });

    test('prod_application_by_id_200: the same object as the one of '
        'prod_mine_one_200', () {
      expect(
        _data('prod_application_by_id_200'),
        _applications('prod_mine_one_200').single,
      );
    });
  });

  group('Application/{id}', () {
    test('application_by_id_200: one application, same shape as mine', () {
      final data = _data('application_by_id_200');
      expect(data['applicationId'], 25);
      expect(data.keys, containsAll(['sheetId', 'department', 'createdDate']));
      expect(_items(data), hasLength(1));
      final mine = _applications('mine_one_200').single;
      expect(data, mine);
    });

    test('application_by_id_404: "Application not found."', () {
      expect(_body('application_by_id_404'), {
        'success': false,
        'message': 'Application not found.',
        'data': null,
      });
    });

    test('the 401 has no body and asks for a Bearer token', () {
      final file = _file('application_no_token_401');
      expect(file['body'], isNull);
      expect(file['headers'], {'www-authenticate': 'Bearer'});
    });
  });

  test('the nulls fixture: an item with no names and an empty application', () {
    final list = _applications('mine_item_nulls_PROVISIONAL');
    expect(list, hasLength(2));
    final items = _items(list.first);
    expect(items, hasLength(2));
    expect(items.last['programName'], isNull);
    expect(items.last['universityName'], isNull);
    expect(items.last['universityLogoUrl'], isNull);
    expect(items.last['programId'], isA<int>());
    expect(items.last['universityId'], isA<int>());
    expect(_items(list.last), isEmpty);
  });
}
