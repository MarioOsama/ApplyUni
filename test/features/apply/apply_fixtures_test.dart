import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';
import 'apply_fixtures.dart';

void main() {
  const folder = '$fixturesRoot/apply';
  const all = [...applyFixtureNames, ...applyProvisionalFixtureNames];

  test('every apply fixture loads as {status, headers, body}', () {
    for (final name in all) {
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
    expect(all.toSet(), hasLength(12));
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
    expect(files, all.map((name) => '$name.json').toSet());
  });

  test('every listed file has a row in the README', () {
    final readme = File('$folder/README.md').readAsStringSync();
    for (final name in all) {
      expect(readme, contains('| `$name.json` |'), reason: name);
    }
  });

  test('the provisional list holds the two captured records', () {
    Map<String, Object?> data(String name) =>
        (applyFixtureBody(name)! as Map<String, Object?>)['data']!
            as Map<String, Object?>;
    final list =
        (applyFixtureBody('mine_list_PROVISIONAL')!
                as Map<String, Object?>)['data']!
            as List<Object?>;
    expect(list, [data('mine_one_200'), data('mine_one_two_universities_200')]);
  });

  test('the 500 and the 401 have no body', () {
    expect(applyFixtureBody('apply_country_code_500'), isNull);
    expect(applyFixtureBody('apply_no_token_401'), isNull);
  });

  test('applyResponse replays the status, headers and body', () {
    final response = applyResponse('apply_empty_body_400');
    expect(response.statusCode, 400);
    expect(
      response.headers['content-type'],
      ['application/problem+json; charset=utf-8'],
    );
    expect(response.body, contains('UniversityIds'));
  });
}
