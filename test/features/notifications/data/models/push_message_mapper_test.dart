import 'dart:convert';
import 'dart:io';

import 'package:apply_uni_app/features/notifications/data/models/push_message_mapper.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:flutter_test/flutter_test.dart';

// PROVISIONAL (spec 008 R11): the fixture is hand-made until a backend push
// is captured (T060).
void main() {
  late Map<String, Object?> cases;

  setUpAll(() {
    final file = File('test/fixtures/push/push_provisional.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    cases = json['cases']! as Map<String, Object?>;
  });

  Map<String, Object?> fixtureCase(String name) =>
      cases[name]! as Map<String, Object?>;

  Map<String, Object?> withId(Object? id) => {
    'notification': {'title': 'T', 'body': 'B'},
    'data': {'notificationId': id},
  };

  group('push_provisional.json', () {
    test('with_id maps the id, the title and the body', () {
      final message = pushMessageFromMap(fixtureCase('with_id'));

      expect(message.notificationId, 102);
      expect(message.title, 'Document needed');
      expect(message.body, startsWith('Please upload a clear copy'));
      expect(message.hasId, isTrue);
    });

    test('no_data keeps the text and has no id', () {
      final message = pushMessageFromMap(fixtureCase('no_data'));

      expect(message.notificationId, isNull);
      expect(message.title, 'Welcome to Apply Uni');
      expect(message.body, isNotNull);
      expect(message.hasId, isFalse);
    });

    test('bad_id keeps the text and drops the id', () {
      final message = pushMessageFromMap(fixtureCase('bad_id'));

      expect(message.notificationId, isNull);
      expect(message.title, 'Application sent');
      expect(message.body, 'Your application was sent to 3 universities.');
    });
  });

  group('ids', () {
    test('"0", "-3", "+5", "1.5", "" and words are not ids', () {
      for (final bad in ['0', '-3', '+5', '1.5', '', ' ', 'abc', '1e3']) {
        expect(
          pushMessageFromMap(withId(bad)).notificationId,
          isNull,
          reason: bad,
        );
      }
    });

    test('surrounding spaces are trimmed: " 12 " is 12', () {
      expect(pushMessageFromMap(withId(' 12 ')).notificationId, 12);
    });

    test('Arabic-Indic digits are not ids', () {
      expect(pushMessageFromMap(withId('١٢')).notificationId, isNull);
    });

    test('a number too large for an int is not an id', () {
      expect(
        pushMessageFromMap(withId('99999999999999999999999')).notificationId,
        isNull,
      );
    });

    test('a real int is accepted when positive only', () {
      expect(pushMessageFromMap(withId(7)).notificationId, 7);
      expect(pushMessageFromMap(withId(0)).notificationId, isNull);
      expect(pushMessageFromMap(withId(-3)).notificationId, isNull);
    });

    test('a null, a list or a bool is not an id', () {
      expect(pushMessageFromMap(withId(null)).notificationId, isNull);
      expect(pushMessageFromMap(withId([1])).notificationId, isNull);
      expect(pushMessageFromMap(withId(true)).notificationId, isNull);
    });
  });

  group('shape', () {
    test('an empty map gives an empty message', () {
      expect(pushMessageFromMap(const {}), const PushMessage());
    });

    test('a missing notification gives no text but keeps the id', () {
      final message = pushMessageFromMap({
        'data': {'notificationId': '5'},
      });

      expect(message, const PushMessage(notificationId: 5));
    });

    test('a data-only push with no notification block has no text', () {
      final message = pushMessageFromMap({'data': <String, Object?>{}});

      expect(message.title, isNull);
      expect(message.body, isNull);
    });

    test('blank texts are null, other texts are kept as sent', () {
      final blank = pushMessageFromMap({
        'notification': {'title': '  ', 'body': ''},
      });
      final spaced = pushMessageFromMap({
        'notification': {'title': ' Hello ', 'body': 'مرحبا'},
      });

      expect(blank.title, isNull);
      expect(blank.body, isNull);
      expect(spaced.title, ' Hello ');
      expect(spaced.body, 'مرحبا');
    });

    test('wrongly typed fields are ignored, never thrown on', () {
      final message = pushMessageFromMap({
        'notification': 'nope',
        'data': 3,
      });
      final texts = pushMessageFromMap({
        'notification': {'title': 1, 'body': <String>[]},
        'data': {
          'notificationId': {'a': 1},
        },
      });

      expect(message, const PushMessage());
      expect(texts, const PushMessage());
    });

    test('maps with Object? keys, as a platform channel gives them', () {
      final message = pushMessageFromMap({
        'notification': <Object?, Object?>{'title': 'T'},
        'data': <Object?, Object?>{'notificationId': '9'},
      });

      expect(message, const PushMessage(notificationId: 9, title: 'T'));
    });

    test('toString shows no content', () {
      final message = pushMessageFromMap(fixtureCase('with_id'));

      expect(message.toString(), isNot(contains('Document')));
      expect(message.toString(), isNot(contains('102')));
    });
  });

  // PROVISIONAL (spec 009 R16): the payload is hand-made from the backend
  // guide's description; FCM data values are strings.
  group('the application-status fields (spec 009 R16, PROVISIONAL)', () {
    Map<String, Object?> status(Map<String, Object?> data) => {
      'notification': {'title': 'T', 'body': 'B'},
      'data': data,
    };

    test('contentType "3" and value "25" name the application', () {
      final message = pushMessageFromMap(
        status({'notificationId': '9', 'contentType': '3', 'value': '25'}),
      );

      expect(message.notificationId, 9);
      expect(message.contentType, 3);
      expect(message.value, '25');
      expect(message.target, const NotificationTarget.applicationStatus(25));
    });

    test('real ints are tolerated', () {
      final message = pushMessageFromMap(
        status({'contentType': 3, 'value': 25}),
      );

      expect(message.target, const NotificationTarget.applicationStatus(25));
    });

    test('a GUID value or another kind leads nowhere', () {
      expect(
        pushMessageFromMap(
          status({'contentType': '3', 'value': 'f47ac10b-58cc'}),
        ).target,
        const NotificationTarget.none(),
      );
      expect(
        pushMessageFromMap(status({'contentType': '6', 'value': '25'})).target,
        const NotificationTarget.none(),
      );
    });

    test('a bad contentType is dropped and the rest still maps', () {
      final message = pushMessageFromMap(
        status({'notificationId': '9', 'contentType': 'x', 'value': '25'}),
      );

      expect(message.notificationId, 9);
      expect(message.contentType, isNull);
      expect(message.target, const NotificationTarget.none());
    });

    test('a payload without them has no target', () {
      expect(
        pushMessageFromMap(fixtureCase('with_id')).target,
        const NotificationTarget.none(),
      );
    });

    test('toString still shows no content', () {
      final message = pushMessageFromMap(
        status({'contentType': '3', 'value': '4242'}),
      );

      expect(message.toString(), isNot(contains('4242')));
    });
  });
}
