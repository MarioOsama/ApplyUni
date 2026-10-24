import 'dart:async';

/// Signals, exactly once, that the session has expired.
///
/// It is a latch, not a debounce (research R5): the first 401 on a
/// non-public endpoint emits and latches, and every later 401 is ignored
/// until [reset]. A time window could still emit twice when a slow request
/// fails late; the latch cannot.
///
/// It never touches storage: clearing the session is the auth feature's job.
class SessionExpiredNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  bool _isExpired = false;

  /// Emits once per expiry. Broadcast, so several listeners can watch it;
  /// events are not buffered for listeners that subscribe later.
  Stream<void> get stream => _controller.stream;

  /// Whether the latch is set: an expiry was signalled and [reset] has not
  /// been called since.
  bool get isExpired => _isExpired;

  /// Signals that the session expired. Called by the error interceptor on a
  /// 401 from a non-public endpoint.
  ///
  /// A no-op while latched, and after [dispose].
  void notifyExpired() {
    if (_isExpired || _controller.isClosed) return;
    _isExpired = true;
    _controller.add(null);
  }

  /// Re-arms the latch. Called after a successful login (spec 003).
  void reset() => _isExpired = false;

  /// Closes the stream. Only for tests and teardown: the app keeps a single
  /// notifier for its whole lifetime.
  Future<void> dispose() => _controller.close();
}
