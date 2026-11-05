import 'dart:async';

import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_ticker.dart';

void main() {
  group('PeriodicTicker', () {
    // Real time with a short interval. Each check only relies on a lower
    // bound, so a slow machine can't make it flaky.
    const interval = Duration(milliseconds: 20);

    test('emits once per interval, not sooner', () async {
      final watch = Stopwatch()..start();

      final ticks = await const PeriodicTicker()
          .every(interval)
          .take(3)
          .toList()
          .timeout(const Duration(seconds: 10));

      expect(ticks, hasLength(3));
      expect(watch.elapsed, greaterThanOrEqualTo(interval * 3));
    });

    test('stops when the subscription is cancelled', () async {
      var ticks = 0;
      final first = Completer<void>();
      final subscription = const PeriodicTicker().every(interval).listen((_) {
        ticks++;
        if (!first.isCompleted) first.complete();
      });

      await first.future.timeout(const Duration(seconds: 10));
      await subscription.cancel();
      final atCancel = ticks;
      await Future<void>.delayed(interval * 5);

      expect(ticks, atCancel);
    });

    test('each call gives its own stream', () async {
      const ticker = PeriodicTicker();

      final a = await ticker
          .every(interval)
          .take(1)
          .toList()
          .timeout(const Duration(seconds: 10));
      final b = await ticker
          .every(interval)
          .take(1)
          .toList()
          .timeout(const Duration(seconds: 10));

      expect((a.length, b.length), (1, 1));
    });
  });

  group('FakeTicker', () {
    test('emits to every listener only when tick is called', () async {
      final ticker = FakeTicker();
      var first = 0;
      var second = 0;
      final a = ticker.every(const Duration(seconds: 1)).listen((_) => first++);
      final b = ticker.every(const Duration(seconds: 1)).listen((_) {
        second++;
      });
      addTearDown(a.cancel);
      addTearDown(b.cancel);

      await pumpEventQueue();
      expect((first, second), (0, 0));

      await ticker.tick();
      await ticker.tick();

      expect((first, second), (2, 2));
      expect(ticker.intervals, [
        const Duration(seconds: 1),
        const Duration(seconds: 1),
      ]);
      expect(ticker.activeListeners, 2);
    });

    test('records cancellation and stops emitting to that listener', () async {
      final ticker = FakeTicker();
      var ticks = 0;
      final subscription = ticker
          .every(const Duration(seconds: 1))
          .listen((_) => ticks++);

      await ticker.tick();
      await subscription.cancel();
      await ticker.tick();

      expect(ticks, 1);
      expect(ticker.cancelCount, 1);
      expect(ticker.activeListeners, 0);
    });
  });
}
