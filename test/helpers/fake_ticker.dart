import 'dart:async';

import 'package:apply_uni_app/core/utils/ticker.dart';

/// A [Ticker] that emits only when a test calls [tick].
///
/// Every listener of every [every] stream gets each tick. The intervals asked
/// for are recorded in [intervals], and [cancelCount] counts the
/// subscriptions cancelled, so a test can check that a countdown stops its
/// ticker.
class FakeTicker implements Ticker {
  final List<StreamController<void>> _controllers = [];

  /// The interval of each [every] call, in order.
  final List<Duration> intervals = [];

  /// How many subscriptions have been cancelled.
  int get cancelCount => _cancelCount;
  int _cancelCount = 0;

  /// How many subscriptions are listening now.
  int get activeListeners => _controllers.where((c) => c.hasListener).length;

  @override
  Stream<void> every(Duration interval) {
    intervals.add(interval);
    late final StreamController<void> controller;
    controller = StreamController<void>(
      onCancel: () {
        _cancelCount++;
        _controllers.remove(controller);
      },
    );
    _controllers.add(controller);
    return controller.stream;
  }

  /// Emits one tick to every listener, then lets the listeners run.
  Future<void> tick() async {
    for (final controller in [..._controllers]) {
      if (controller.hasListener) controller.add(null);
    }
    await Future<void>.delayed(Duration.zero);
  }
}
