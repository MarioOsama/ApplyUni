/// A source of periodic ticks for countdowns (spec 004 research R6).
///
/// Blocs take a [Ticker] instead of creating timers so tests can drive a
/// countdown by hand, without waiting in real time. A tick carries no time:
/// listeners read the clock on each tick, so a tick skipped while the app
/// was in the background can't stretch a wait.
// A class, not a function type, so it can be registered in get_it and
// replaced by a fake in tests.
// ignore: one_member_abstracts
abstract interface class Ticker {
  /// A stream that emits once every [interval] while it is listened to.
  ///
  /// Each listen starts its own schedule; cancelling the subscription stops
  /// it.
  Stream<void> every(Duration interval);
}

/// The [Ticker] the app uses, backed by `Stream.periodic`.
class PeriodicTicker implements Ticker {
  /// Creates a [PeriodicTicker].
  const PeriodicTicker();

  @override
  Stream<void> every(Duration interval) => Stream<void>.periodic(interval);
}
