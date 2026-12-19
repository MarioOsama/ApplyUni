import 'dart:async';
import 'dart:collection';

/// Runs async jobs at most [limit] at a time, in the order they were given
/// (spec 005, research R6).
///
/// The catalogue reads every page of a field through one pool of 4: the dev
/// server answers no faster with more at once, and one at a time is about
/// four times slower. Written by hand because `bloc_concurrency` and `rxdart`
/// aren't approved packages.
class BoundedPool {
  /// A pool that runs at most [limit] jobs at once.
  BoundedPool(this.limit) : assert(limit >= 1, 'limit must be at least 1');

  /// The most jobs running at the same time.
  final int limit;

  final Queue<void Function()> _waiting = Queue<void Function()>();
  int _running = 0;

  /// Runs [job] when a slot is free and completes with its result or error.
  ///
  /// Jobs start in the order [run] was called. A job that throws before
  /// returning its future fails the same way as one whose future fails.
  Future<T> run<T>(Future<T> Function() job) {
    final completer = Completer<T>();
    void start() {
      _running++;
      // The error is handed to the caller's future, so this chain itself
      // never fails and nothing awaits it.
      unawaited(
        Future<T>.sync(job)
            .then(completer.complete, onError: completer.completeError)
            .whenComplete(_finish),
      );
    }

    if (_running < limit) {
      start();
    } else {
      _waiting.add(start);
    }
    return completer.future;
  }

  /// Runs every job in [jobs] through the pool and completes with their
  /// results in the input order.
  ///
  /// Fails with the first error. The other jobs still run to the end (they
  /// may already be on the wire), and their results are dropped.
  Future<List<T>> runAll<T>(Iterable<Future<T> Function()> jobs) =>
      Future.wait([for (final job in jobs) run(job)], eagerError: true);

  void _finish() {
    _running--;
    if (_waiting.isNotEmpty) _waiting.removeFirst()();
  }
}
