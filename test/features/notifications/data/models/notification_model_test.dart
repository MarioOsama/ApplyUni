import 'package:apply_uni_app/features/notifications/data/models/notification_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fixture.dart';

void main() {
  Object? data(String name) =>
      (fixture('notifications/$name.json')['body']! as Map)['data'];

  group('parseList on the real dev list fixture (captured 2026-12-05)', () {
    late NotificationListModel list;

    setUp(() => list = NotificationModel.parseList(data('list_dev_200')));

    test('keeps both items in the server order, skips none', () {
      expect(list.items.map((m) => m.id), [2, 1]);
      expect(list.skipped, 0);
    });

    test('reads the title, the text (content) and the read flag', () {
      for (final n in list.toEntities()) {
        expect(n.title, 'Welcome test');
        expect(n.body, isNotEmpty);
        expect(n.isRead, isTrue);
      }
    });

    test('createdAt has no offset and seven or five fraction digits: it is '
        'read as written, not converted', () {
      final entities = list.toEntities();
      expect(entities[0].sentAt!.isUtc, isFalse);
      expect(
        entities[0].sentAt,
        DateTime(2026, 12, 5, 20, 8, 57, 367, 425),
      );
      expect(entities[1].sentAt, DateTime(2026, 12, 5, 17, 11, 10, 453, 530));
    });
  });

  group('parseList on the edge-case list fixture (spec 008 R2)', () {
    late NotificationListModel list;

    setUp(
      () => list = NotificationModel.parseList(data('list_provisional_200')),
    );

    test('keeps the five valid items in the server order, skips two', () {
      expect(list.items.map((m) => m.id), [101, 102, 103, 104, 105]);
      expect(list.skipped, 2);
    });

    test('the blank-title-and-text item and the item with no id are the '
        'skipped ones', () {
      expect(list.items.any((m) => m.id == 106), isFalse);
    });

    test('maps the read flags', () {
      expect(
        list.toEntities().map((n) => n.isRead),
        [false, false, true, true, true],
      );
    });

    test('keeps the long English and Arabic texts whole', () {
      final entities = list.toEntities();
      expect(entities[0].body.length, greaterThanOrEqualTo(400));
      expect(entities[2].title, 'مستند مطلوب');
      expect(entities[2].body.length, greaterThan(300));
    });

    test('an offset time is converted to the phone time; one without an '
        'offset is the wall-clock time as written', () {
      final entities = list.toEntities();
      final withOffset = entities[0].sentAt!;
      expect(withOffset.isUtc, isFalse);
      expect(
        withOffset.isAtSameMomentAs(DateTime.utc(2026, 12, 2, 8, 15)),
        isTrue,
      );
      expect(entities[1].sentAt, DateTime(2026, 12, 1, 9));
      expect(entities[1].sentAt!.isUtc, isFalse);
      expect(entities[3].sentAt, DateTime(2026, 11, 28, 16, 45));
    });

    test('a missing time leaves sentAt null', () {
      expect(list.toEntities()[4].sentAt, isNull);
    });

    test('toString prints no title or text', () {
      expect(list.toString(), 'NotificationListModel(kept: 5, skipped: 2)');
      expect(list.items.first.toString(), isNot(contains('Document')));
      expect(list.items.first.toString(), contains('101'));
    });
  });

  test('list_empty_200: no items, none skipped', () {
    final list = NotificationModel.parseList(data('list_empty_200'));
    expect(list.items, isEmpty);
    expect(list.skipped, 0);
  });

  group('parseList: data that is not a list', () {
    for (final bad in <Object?>[null, <String, Object?>{}, 'x', 3]) {
      test('${bad.runtimeType} throws a FormatException', () {
        expect(
          () => NotificationModel.parseList(bad),
          throwsA(isA<FormatException>()),
        );
      });
    }
  });

  group('tryParse (R2 rules)', () {
    Map<String, Object?> item([Map<String, Object?> over = const {}]) => {
      'id': 7,
      'title': 'T',
      'content': 'B',
      'isRead': true,
      'createdAt': '2026-12-02T10:15:00Z',
      ...over,
    };

    test('an item that is not an object is skipped', () {
      for (final bad in <Object?>[null, 'x', 5, <Object?>[], true]) {
        expect(NotificationModel.tryParse(bad), isNull, reason: '$bad');
      }
    });

    test('an id that is not a positive integer is skipped', () {
      for (final id in <Object?>[null, '7', 7.5, 0, -1, true]) {
        expect(NotificationModel.tryParse(item({'id': id})), isNull);
      }
    });

    test('a missing or blank title becomes an empty string when the text '
        'is there', () {
      for (final title in <Object?>[null, '', '   ', 5]) {
        final model = NotificationModel.tryParse(item({'title': title}));
        expect(model!.title, '');
        expect(model.body, 'B');
      }
    });

    test('a missing or blank text becomes an empty string when the title '
        'is there', () {
      final model = NotificationModel.tryParse(item({'content': '  '}));
      expect(model!.body, '');
      expect(model.title, 'T');
    });

    test('neither a title nor a text: skipped', () {
      expect(
        NotificationModel.tryParse(item({'title': null, 'content': ' '})),
        isNull,
      );
    });

    test('a title or text that is not text counts as missing', () {
      expect(
        NotificationModel.tryParse(item({'title': 1, 'content': <Object?>[]})),
        isNull,
      );
    });

    test('text is kept as sent, not trimmed', () {
      final model = NotificationModel.tryParse(item({'title': ' T '}));
      expect(model!.title, ' T ');
    });

    test('a missing or unreadable read flag counts as unread', () {
      for (final flag in <Object?>[null, 'true', 1, 'yes']) {
        expect(
          NotificationModel.tryParse(item({'isRead': flag}))!.isRead,
          false,
        );
      }
      expect(NotificationModel.tryParse(item())!.isRead, isTrue);
    });

    test('a missing or unreadable time leaves sentAt null', () {
      for (final time in <Object?>[null, '', 'yesterday', 5, '2026-13-45']) {
        expect(
          NotificationModel.tryParse(item({'createdAt': time}))!.sentAt,
          isNull,
          reason: '$time',
        );
      }
    });

    test('a .NET time with seven fraction digits and an offset parses', () {
      final model = NotificationModel.tryParse(
        item({'createdAt': '2026-11-21T13:09:08.6838456+02:00'}),
      );
      final expected = DateTime.utc(2026, 11, 21, 11, 9, 8, 683);
      expect(
        model!.sentAt!.difference(expected).abs(),
        lessThan(const Duration(milliseconds: 1)),
      );
    });

    test('the entity keeps every field', () {
      final entity = NotificationModel.tryParse(item())!.toEntity();
      expect(entity.id, 7);
      expect(entity.title, 'T');
      expect(entity.body, 'B');
      expect(entity.isRead, isTrue);
      expect(entity.sentAt, isNotNull);
    });
  });
}
