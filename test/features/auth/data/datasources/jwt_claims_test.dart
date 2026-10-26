import 'dart:convert';

import 'package:apply_uni_app/features/auth/data/datasources/jwt_claims.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_fixtures.dart';
import '../../auth_samples.dart';

/// A token with [payload] as its middle segment, unpadded like a real JWT.
String tokenWith(Object? payload) {
  final encoded = base64Url
      .encode(utf8.encode(jsonEncode(payload)))
      .replaceAll('=', '');
  return 'eyJhbGciOiJIUzI1NiJ9.$encoded.sig';
}

void main() {
  group('the fixture token', () {
    test('exp is 4102531200 (2100-01-02T00:00:00Z)', () {
      expect(readExpSeconds(fixtureToken), 4102531200);
      expect(
        DateTime.fromMillisecondsSinceEpoch(4102531200 * 1000, isUtc: true),
        sampleExpiresAt,
      );
    });

    test('the user id is the fake GUID', () {
      expect(readUserId(fixtureToken), sampleUserId);
    });
  });

  test('a payload needing padding decodes', () {
    // 1 to 3 padding characters are dropped across these lengths.
    for (final id in ['a', 'ab', 'abc', 'abcd']) {
      final token = tokenWith({'exp': 1, nameIdentifierClaim: id});
      expect(readUserId(token), id);
      expect(readExpSeconds(token), 1);
    }
  });

  test('readExpiry: the fixture expiry, and null when out of range', () {
    expect(readExpiry(fixtureToken), sampleExpiresAt);
    expect(readExpiry(tokenWith({'exp': 8640000000001})), isNull);
    expect(readExpiry(tokenWith({'exp': -8640000000001})), isNull);
    expect(readExpiry(tokenWith({'exp': 8640000000000})), isNotNull);
    expect(readExpiry('garbage'), isNull);
  });

  test('a fractional exp is truncated', () {
    expect(readExpSeconds(tokenWith({'exp': 12.9})), 12);
  });

  for (final MapEntry(key: label, value: token) in {
    'garbage': 'not a token',
    'empty': '',
    'two segments': 'aaa.bbb',
    'four segments': 'a.b.c.d',
    'bad base64': 'a.***.c',
    'not JSON': 'a.${base64Url.encode(utf8.encode('nope'))}.c',
    'a JSON list': tokenWith([1, 2]),
    'no claims': tokenWith(<String, Object?>{}),
    'a string exp': tokenWith({'exp': '4102531200'}),
    'an empty id': tokenWith({nameIdentifierClaim: ''}),
    'a numeric id': tokenWith({nameIdentifierClaim: 7}),
  }.entries) {
    test('$label → null, no throw', () {
      expect(readUserId(token), isNull);
      if (label != 'an empty id' && label != 'a numeric id') {
        expect(readExpSeconds(token), isNull);
      }
    });
  }
}
