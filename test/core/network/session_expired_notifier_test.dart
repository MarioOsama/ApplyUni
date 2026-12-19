import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lets the broadcast stream deliver pending events.
Future<void> flush() => Future<void>.delayed(Duration.zero);

void main() {
  late SessionExpiredNotifier notifier;
  late int events;

  setUp(() {
    notifier = SessionExpiredNotifier();
    events = 0;
    notifier.stream.listen((_) => events++);
  });

  tearDown(() => notifier.dispose());

  test('starts active', () {
    expect(notifier.isExpired, isFalse);
  });

  test('the first notifyExpired emits once and latches', () async {
    notifier.notifyExpired();
    await flush();

    expect(events, 1);
    expect(notifier.isExpired, isTrue);
  });

  test('later calls while latched emit nothing', () async {
    notifier
      ..notifyExpired()
      ..notifyExpired()
      ..notifyExpired();
    await flush();

    expect(events, 1);
    expect(notifier.isExpired, isTrue);
  });

  test('reset makes it active again and the next call emits', () async {
    notifier.notifyExpired();
    await flush();
    notifier.reset();

    expect(notifier.isExpired, isFalse);

    notifier.notifyExpired();
    await flush();

    expect(events, 2);
    expect(notifier.isExpired, isTrue);
  });

  test('reset while active is harmless', () async {
    notifier.reset();
    await flush();

    expect(events, 0);
    expect(notifier.isExpired, isFalse);
  });

  test('the stream is broadcast: every listener gets the event', () async {
    var second = 0;
    notifier.stream.listen((_) => second++);

    notifier.notifyExpired();
    await flush();

    expect(events, 1);
    expect(second, 1);
  });

  test('notifyExpired after dispose does not throw', () async {
    await notifier.dispose();

    expect(notifier.notifyExpired, returnsNormally);
  });
}
