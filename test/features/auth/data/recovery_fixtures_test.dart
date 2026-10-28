import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fixture.dart';
import '../auth_fixtures.dart';

// The masked values the fixtures may hold (contracts/recovery-api.md §3).
const _maskedEmail = 'student@example.com';
const _maskedId = '00000000-0000-0000-0000-000000000001';
const _maskedTraceId = '00-<32 hex>-<16 hex>-00';

final _email = RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+');
final _sixDigits = RegExp(r'\b\d{6}\b');
final _statusInName = RegExp(r'_(\d{3})$');
final _recoveryFile = RegExp('^(forgot|verify|reset|change)_');

/// Every string inside [value], however deeply it is nested.
Iterable<String> _stringsIn(Object? value) sync* {
  switch (value) {
    case final String text:
      yield text;
    case final Map<String, Object?> map:
      for (final entry in map.entries) {
        yield entry.key;
        yield* _stringsIn(entry.value);
      }
    case final List<Object?> list:
      for (final item in list) {
        yield* _stringsIn(item);
      }
  }
}

void main() {
  // The captures came from the real server with a real account, so these
  // checks keep a later re-capture from committing a real email, code or
  // token (spec FR-032, contracts/recovery-api.md §3).
  test('the list names every recovery fixture on disk', () {
    final onDisk = Directory('$fixturesRoot/auth')
        .listSync()
        .whereType<File>()
        .map((file) => file.uri.pathSegments.last)
        .where(_recoveryFile.hasMatch)
        .map((name) => name.replaceFirst(RegExp(r'\.json$'), ''))
        .toSet();

    expect(onDisk, recoveryFixtureNames.toSet());
    expect(recoveryFixtureNames, hasLength(20));
  });

  for (final name in recoveryFixtureNames) {
    group(name, () {
      test('is {status, headers, body} with the status its name says', () {
        final data = authFixture(name);

        expect(data.keys.toSet(), {'status', 'headers', 'body'});
        expect(data['headers'], isA<Map<String, Object?>>());
        // Every name ends in its status; the first test checks the names.
        final status = int.parse(_statusInName.firstMatch(name)!.group(1)!);
        expect(data['status'], status);
      });

      test('holds no real email, token or code', () {
        final raw = File('$fixturesRoot/auth/$name.json').readAsStringSync();

        for (final match in _email.allMatches(raw)) {
          expect(match.group(0), _maskedEmail, reason: 'an unmasked email');
        }
        expect(raw, isNot(contains('eyJ')), reason: 'a JWT');
        expect(raw.toLowerCase(), isNot(contains('bearer')), reason: 'a token');

        // Codes are six digits; the masked id and trace id are the only
        // digit runs allowed in the body.
        for (final text in _stringsIn(authFixtureBody(name))) {
          final cleaned = text
              .replaceAll(_maskedId, '')
              .replaceAll(_maskedTraceId, '');
          expect(
            _sixDigits.hasMatch(cleaned),
            isFalse,
            reason: 'a 6-digit number in "$cleaned"',
          );
        }
      });
    });
  }

  // Guards the check itself, so a broken pattern can't pass every fixture.
  test('the six-digit check finds a code and only a code', () {
    expect(_sixDigits.hasMatch('Your code is 481516.'), isTrue);
    expect(_sixDigits.hasMatch('Please wait 60 seconds'), isFalse);
    expect(_sixDigits.hasMatch('a run of 12345678 digits'), isFalse);
  });
}
