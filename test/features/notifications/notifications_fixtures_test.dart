import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fixture.dart';

/// Sanity checks on the spec 008 fixtures: their shape and the key facts the
/// DTO, repository and store tests rely on.
void main() {
  const provisionalList = 'notifications/list_provisional_200.json';

  Map<String, Object?> body(String path) =>
      fixture(path)['body']! as Map<String, Object?>;

  List<Map<String, Object?>> provisionalItems() =>
      (body(provisionalList)['data']! as List<Object?>)
          .cast<Map<String, Object?>>();

  group('captured notifications fixtures', () {
    test('list_empty_200: an empty list in the envelope', () {
      final f = fixture('notifications/list_empty_200.json');
      expect(f['status'], 200);
      expect(f.containsKey('_provisional'), isFalse);
      expect((f['headers']! as Map)['content-type'], contains('json'));
      expect(f['body'], {'success': true, 'message': '', 'data': <Object?>[]});
    });

    test('list_no_token_401 and list_prod_no_token_401: no body', () {
      for (final name in ['list_no_token_401', 'list_prod_no_token_401']) {
        final f = fixture('notifications/$name.json');
        expect(f['status'], 401, reason: name);
        expect(f['body'], isNull, reason: name);
        expect(f.containsKey('_provisional'), isFalse, reason: name);
      }
    });

    test('list_dev_200: two real items with the real field names', () {
      final f = fixture('notifications/list_dev_200.json');
      expect(f['status'], 200);
      expect(f.containsKey('_provisional'), isFalse);
      final items =
          (body('notifications/list_dev_200.json')['data']! as List<Object?>)
              .cast<Map<String, Object?>>();
      expect(items.map((i) => i['id']), [2, 1]);
      for (final i in items) {
        expect(
          i.keys,
          [
            'id',
            'title',
            'content',
            'isRead',
            'type',
            'contentType',
            'value',
            'createdAt',
          ],
        );
        expect(i['title'], 'Welcome test');
        expect(i['createdAt'], isNot(matches(RegExp(r'(Z|[+-]\d\d:\d\d)$'))));
      }
    });

    test('prod_list_200 (prod, 2026-12-22): one Welcome item, the dev keys, '
        'unread, no offset on createdAt', () {
      final f = fixture('notifications/prod_list_200.json');
      expect(f['status'], 200);
      expect(f.containsKey('_provisional'), isFalse);
      final items =
          (body('notifications/prod_list_200.json')['data']! as List<Object?>)
              .cast<Map<String, Object?>>();
      expect(items.map((i) => i['id']), [1742393]);
      final item = items.single;
      expect(item.keys, [
        'id',
        'title',
        'content',
        'isRead',
        'type',
        'contentType',
        'value',
        'createdAt',
      ]);
      expect(item['isRead'], isFalse);
      expect(item['type'], 1);
      expect(item['contentType'], 6);
      expect(item['value'], '00000000-0000-0000-0000-000000000000');
      expect(item['createdAt'], isNot(matches(RegExp(r'(Z|[+-]\d\d:\d\d)$'))));
    });

    test('prod_read_200 (prod, 2026-12-22): the success reply of mark-read '
        'is the envelope with data true', () {
      final f = fixture('notifications/prod_read_200.json');
      expect(f['status'], 200);
      expect(f.containsKey('_provisional'), isFalse);
      expect(f['body'], {'success': true, 'message': '', 'data': true});
    });

    test('read_not_found_400: the "not found" message in a 400', () {
      final f = fixture('notifications/read_not_found_400.json');
      expect(f['status'], 400);
      expect(f['body'], {
        'success': false,
        'message': 'Notification not found',
        'data': null,
      });
    });

    test('read_no_token_401: no body', () {
      final f = fixture('notifications/read_no_token_401.json');
      expect(f['status'], 401);
      expect(f['body'], isNull);
    });
  });

  group('PROVISIONAL notifications fixtures', () {
    test('both carry _provisional with their research note', () {
      expect(
        fixture(provisionalList)['_provisional'],
        contains('hand-made'),
      );
      expect(
        fixture('notifications/read_provisional_200.json')['_provisional'],
        'spec 008 R3 — replace with a capture',
      );
    });

    test('read_provisional_200: success with no data', () {
      final f = fixture('notifications/read_provisional_200.json');
      expect(f['status'], 200);
      expect(f['body'], {'success': true, 'message': '', 'data': null});
    });

    test('list_provisional_200: 7 items, 2 meant to be skipped', () {
      final f = fixture(provisionalList);
      expect(f['status'], 200);
      final items = provisionalItems();
      expect(items, hasLength(7));

      final noId = items.where((i) => !i.containsKey('id'));
      expect(noId, hasLength(1));
      final blank = items.where(
        (i) =>
            i.containsKey('id') &&
            (i['title']! as String).trim().isEmpty &&
            (i['content']! as String).trim().isEmpty,
      );
      expect(blank.map((i) => i['id']), [106]);

      final valid = items.where((i) => i['id'] != null && i['id'] != 106);
      expect(valid.map((i) => i['id']), [101, 102, 103, 104, 105]);
      expect(valid.where((i) => i['isRead'] == false), hasLength(2));
      expect(valid.where((i) => i['isRead'] == true), hasLength(3));
    });

    test('list_provisional_200: the long bodies and the dates', () {
      final byId = {
        for (final i in provisionalItems())
          if (i['id'] != null) i['id']! as int: i,
      };
      expect((byId[101]!['content']! as String).length, 400);
      expect((byId[103]!['content']! as String).length, 400);
      expect(
        (byId[103]!['content']! as String).contains(RegExp('[؀-ۿ]')),
        isTrue,
      );
      expect(byId[101]!['createdAt'], '2026-12-02T10:15:00+02:00');
      expect(byId[102]!['createdAt'], '2026-12-01T09:00:00');
      expect(byId[105]!.containsKey('createdAt'), isFalse);
    });
  });

  group('push fixtures', () {
    late Map<String, Object?> push;

    setUp(() {
      push =
          jsonDecode(
                File(
                  'test/fixtures/push/push_provisional.json',
                ).readAsStringSync(),
              )
              as Map<String, Object?>;
    });

    test('is PROVISIONAL (R11)', () {
      expect(
        push['_provisional'],
        'spec 008 R11 — replace with a backend push (T060)',
      );
    });

    test('the three cases', () {
      final cases = push['cases']! as Map<String, Object?>;
      expect(cases.keys, ['with_id', 'no_data', 'bad_id']);
      for (final c in cases.values) {
        final notification =
            (c! as Map<String, Object?>)['notification']!
                as Map<String, Object?>;
        expect(notification['title'], isNotEmpty);
        expect(notification['body'], isNotEmpty);
      }
      final withId = cases['with_id']! as Map<String, Object?>;
      expect(withId['data'], {'notificationId': '102'});
      expect((cases['no_data']! as Map).containsKey('data'), isFalse);
      expect((cases['bad_id']! as Map)['data'], {'notificationId': 'abc'});
    });
  });

  group('auth fixtures from the 2026-12-03 capture', () {
    test('login_device_token_200 is masked like login_success_200', () {
      final a = fixture('auth/login_device_token_200.json');
      final b = fixture('auth/login_success_200.json');
      expect(a, b);
    });

    test('logout_device_token_body_302: the host is dev.example', () {
      final f = fixture('auth/logout_device_token_body_302.json');
      expect(f['status'], 302);
      expect(f['body'], isNull);
      expect(
        (f['headers']! as Map)['location'],
        'https://dev.example/Identity/Account/Login?ReturnUrl=%2Fapi%2FAuth%2Flogout',
      );
    });
  });
}
