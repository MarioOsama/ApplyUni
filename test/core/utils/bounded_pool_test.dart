import 'dart:async';

import 'package:apply_uni_app/core/utils/bounded_pool.dart';
import 'package:flutter_test/flutter_test.dart';

/// Jobs that finish only when the test completes them, recording how many
/// run at once and the order they start in.
class _Jobs {
  final List<Completer<int>> completers = [];
  final List<int> started = [];
  int running = 0;
  int peak = 0;

  Future<int> Function() job(int id) => () {
    started.add(id);
    running++;
    if (running > peak) peak = running;
    final completer = Completer<int>();
    completers.add(completer);
    return completer.future.whenComplete(() => running--);
  };

  /// Completes the job that started [index]th with its id.
  void finish(int index) => completers[index].complete(started[index]);
}

void main() {
  test('never runs more than the limit at once', () async {
    final pool = BoundedPool(4);
    final jobs = _Jobs();
    final results = [for (var i = 0; i < 10; i++) pool.run(jobs.job(i))];
    await pumpEventQueue();
    expect(jobs.running, 4);
    for (var i = 0; i < 10; i++) {
      jobs.finish(i);
      await pumpEventQueue();
    }
    expect(await Future.wait(results), [for (var i = 0; i < 10; i++) i]);
    expect(jobs.peak, 4);
  });

  test('starts waiting jobs first in, first out', () async {
    final pool = BoundedPool(2);
    final jobs = _Jobs();
    for (var i = 0; i < 5; i++) {
      unawaited(pool.run(jobs.job(i)));
    }
    await pumpEventQueue();
    expect(jobs.started, [0, 1]);
    jobs.finish(1);
    await pumpEventQueue();
    expect(jobs.started, [0, 1, 2]);
    jobs.finish(0);
    await pumpEventQueue();
    expect(jobs.started, [0, 1, 2, 3]);
  });

  test('runAll keeps the input order whatever order jobs finish in', () async {
    final pool = BoundedPool(3);
    final jobs = _Jobs();
    final all = pool.runAll([for (var i = 0; i < 3; i++) jobs.job(i)]);
    await pumpEventQueue();
    jobs
      ..finish(2)
      ..finish(0)
      ..finish(1);
    expect(await all, [0, 1, 2]);
  });

  test('runAll fails with the first error, and the rest still run', () async {
    final pool = BoundedPool(1);
    var laterRan = false;
    final all = pool.runAll<int>([
      () async => 1,
      () async => throw StateError('page 2'),
      () async {
        laterRan = true;
        return 3;
      },
    ]);
    await expectLater(all, throwsA(isA<StateError>()));
    await pumpEventQueue();
    expect(laterRan, isTrue);
  });

  test('a job that throws before returning a future fails its run', () async {
    final pool = BoundedPool(1);
    await expectLater(
      pool.run<int>(() => throw ArgumentError('sync')),
      throwsA(isA<ArgumentError>()),
    );
    // The slot was freed: the next job runs.
    expect(await pool.run(() async => 7), 7);
  });

  test('a limit below 1 asserts', () {
    expect(() => BoundedPool(0), throwsA(isA<AssertionError>()));
  });
}
