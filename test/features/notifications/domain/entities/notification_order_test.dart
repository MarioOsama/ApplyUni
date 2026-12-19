import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_order.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification _n(int id, {DateTime? at, bool read = false}) =>
    AppNotification(id: id, title: 't', body: 'b', sentAt: at, isRead: read);

List<int> _ids(List<AppNotification> items) => [for (final i in items) i.id];

void main() {
  final t1 = DateTime(2026, 12, 1, 10);
  final t2 = DateTime(2026, 12, 2, 10);
  final t3 = DateTime(2026, 12, 3, 10);

  test('an empty list stays empty', () {
    expect(unreadFirst(const []), isEmpty);
  });

  test('unread rows come before read rows, whatever their time', () {
    final out = unreadFirst([
      _n(1, at: t3, read: true),
      _n(2, at: t1),
    ]);
    expect(_ids(out), [2, 1]);
  });

  test('inside a group the newest comes first', () {
    final out = unreadFirst([
      _n(1, at: t1),
      _n(2, at: t3),
      _n(3, at: t2),
      _n(4, at: t1, read: true),
      _n(5, at: t3, read: true),
    ]);
    expect(_ids(out), [2, 3, 1, 5, 4]);
  });

  test('rows with no time come last in their group', () {
    final out = unreadFirst([
      _n(1),
      _n(2, at: t1),
      _n(3, read: true),
      _n(4, at: t1, read: true),
    ]);
    expect(_ids(out), [2, 1, 4, 3]);
  });

  test('equal times fall back to the higher id first', () {
    final out = unreadFirst([
      _n(1, at: t1),
      _n(3, at: t1),
      _n(2, at: t1),
    ]);
    expect(_ids(out), [3, 2, 1]);
  });

  test('rows with no time are ordered by id descending', () {
    final out = unreadFirst([_n(1), _n(5), _n(3)]);
    expect(_ids(out), [5, 3, 1]);
  });

  test('the input list is not changed', () {
    final input = [_n(1, at: t1), _n(2, at: t3)];
    unreadFirst(input);
    expect(_ids(input), [1, 2]);
  });

  group('newestFirst', () {
    test('sorts one group newest first whatever the read flag', () {
      final out = newestFirst([
        _n(1, at: t1, read: true),
        _n(2, at: t3),
        _n(3, at: t2, read: true),
      ]);
      expect(_ids(out), [2, 3, 1]);
    });

    test('rows with no time come last, then the higher id first', () {
      final out = newestFirst([_n(1), _n(2, at: t1), _n(3)]);
      expect(_ids(out), [2, 3, 1]);
    });

    test('the input is not changed', () {
      final input = [_n(1, at: t1), _n(2, at: t3)];
      newestFirst(input);
      expect(_ids(input), [1, 2]);
    });
  });
}
