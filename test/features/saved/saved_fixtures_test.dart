import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';
import 'saved_fixtures.dart';

void main() {
  const folder = '$fixturesRoot/saved';
  const all = [...savedFixtureNames, ...savedProvisionalFixtureNames];

  test('every saved fixture loads as {status, headers, body}', () {
    for (final name in all) {
      final data = savedFixture(name);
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
    expect(all.toSet(), hasLength(13));
    for (final name in savedFixtureNames) {
      final status = int.parse(name.split('_').last);
      expect(savedFixture(name)['status'], status, reason: name);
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

  test('the provisional list has one item whose programme is gone', () {
    final body =
        savedFixtureBody('wishlist_item_null_program_PROVISIONAL')!
            as Map<String, Object?>;
    final items = (body['data']! as List<Object?>).cast<Map<String, Object?>>();
    expect(items, hasLength(3));
    expect(items.where((item) => item['program'] == null), hasLength(1));
  });

  test('the 401 has no body', () {
    expect(savedFixtureBody('wishlist_no_token_401'), isNull);
    expect(savedResponse('wishlist_no_token_401').body, isNull);
  });

  test('savedResponse replays the status, headers and body', () {
    final response = savedResponse('wishlist_remove_not_saved_400');
    expect(response.statusCode, 400);
    expect(
      response.headers['content-type'],
      ['application/json; charset=utf-8'],
    );
    expect(response.body, contains('Program is not in the wishlist.'));
  });
}
