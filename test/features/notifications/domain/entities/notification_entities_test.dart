import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_tap_intent.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppNotification', () {
    test('is unread by default and has no time', () {
      const n = AppNotification(id: 1, title: '', body: '');
      expect(n.isRead, isFalse);
      expect(n.sentAt, isNull);
    });

    test('has no target by default, and copyWith keeps it', () {
      const n = AppNotification(
        id: 1,
        title: 'a',
        body: 'b',
        target: NotificationTarget.applicationStatus(3),
      );
      expect(
        const AppNotification(id: 1, title: 'a', body: 'b').target,
        const NotificationTarget.none(),
      );
      expect(n.copyWith(isRead: true).target, n.target);
      expect(
        n,
        isNot(const AppNotification(id: 1, title: 'a', body: 'b')),
      );
    });

    test('compares by every field', () {
      const a = AppNotification(id: 1, title: 'a', body: 'b');
      const same = AppNotification(id: 1, title: 'a', body: 'b');
      expect(a, same);
      expect(a, isNot(a.copyWith(isRead: true)));
    });

    test('copyWith changes only the read flag', () {
      final at = DateTime(2026, 12, 3);
      final n = AppNotification(id: 7, title: 'a', body: 'b', sentAt: at);
      final read = n.copyWith(isRead: true);
      expect(read.isRead, isTrue);
      expect(read.id, 7);
      expect(read.title, 'a');
      expect(read.body, 'b');
      expect(read.sentAt, at);
      expect(n.copyWith(), n);
    });

    test('toString prints the id and the read flag, not the content', () {
      const n = AppNotification(
        id: 4,
        title: 'SECRET-TITLE',
        body: 'SECRET-BODY',
        isRead: true,
      );
      expect(n.toString(), 'AppNotification(id: 4, isRead: true)');
      expect(n.toString(), isNot(contains('SECRET')));
    });
  });

  group('PushMessage', () {
    test('hasId follows the id', () {
      expect(const PushMessage(notificationId: 3).hasId, isTrue);
      expect(const PushMessage().hasId, isFalse);
    });

    test('toString prints hasId only', () {
      const m = PushMessage(
        notificationId: 3,
        title: 'SECRET-TITLE',
        body: 'SECRET-BODY',
      );
      expect(m.toString(), 'PushMessage(hasId: true)');
      expect(m.toString(), isNot(contains('SECRET')));
      expect(m.toString(), isNot(contains('3')));
    });
  });

  test('PushTapIntent compares by id', () {
    expect(
      const PushTapIntent(notificationId: 1),
      const PushTapIntent(notificationId: 1),
    );
    expect(const PushTapIntent().notificationId, isNull);
  });

  test('NotificationPermission has the four values', () {
    expect(NotificationPermission.values.map((v) => v.name), [
      'granted',
      'notDetermined',
      'deniedCanAsk',
      'deniedSettingsOnly',
    ]);
  });
}
