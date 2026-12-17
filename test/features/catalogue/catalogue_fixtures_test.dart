import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';
import 'catalogue_fixtures.dart';

void main() {
  const folder = '$fixturesRoot/catalogue';

  const everyName = [...catalogueFixtureNames, ...catalogueProdFixtureNames];

  test('every catalogue fixture loads as {status, headers, body}', () {
    for (final name in everyName) {
      final data = catalogueFixture(name);
      expect(
        data.keys,
        unorderedEquals(['status', 'headers', 'body']),
        reason: name,
      );
      expect(data['status'], isA<int>(), reason: name);
      expect(data['headers'], isA<Map<String, Object?>>(), reason: name);
    }
  });

  test('the names are unique and the status matches the name', () {
    expect(catalogueFixtureNames.toSet(), hasLength(25));
    expect(catalogueProdFixtureNames.toSet(), hasLength(7));
    expect(everyName.toSet(), hasLength(32));
    for (final name in everyName) {
      final status = int.parse(name.split('_').last);
      expect(catalogueFixture(name)['status'], status, reason: name);
    }
  });

  test('every file in the folder, except the README, is listed', () {
    final files = Directory(folder)
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where((file) => file != 'README.md')
        .toSet();
    expect(
      files,
      everyName.map((name) => '$name.json').toSet(),
    );
  });

  test('every listed file has a row in the README', () {
    final readme = File('$folder/README.md').readAsStringSync();
    for (final name in everyName) {
      expect(readme, contains('| `$name.json` |'), reason: name);
    }
  });

  test('catalogueResponse replays the status, headers and body', () {
    final response = catalogueResponse('program_not_found_400');
    expect(response.statusCode, 400);
    expect(
      response.headers['content-type'],
      ['application/json; charset=utf-8'],
    );
    expect(response.body, isNotNull);
    expect(response.body, contains('Program not found.'));
  });
}
