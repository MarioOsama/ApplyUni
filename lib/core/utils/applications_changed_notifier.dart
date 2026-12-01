import 'dart:async';

/// Tells the applications list that the student's applications changed.
///
/// Apply's repository calls [notify] after a successful send, so the list
/// reloads when it is shown next; the applications feature listens to
/// [changes]. Going through core keeps the two features from importing each
/// other (spec 007, contracts routing-and-slots §3).
///
/// It follows `SessionExpiredNotifier`: a broadcast stream, never touching
/// storage, and a single instance for the app's lifetime.
class ApplicationsChangedNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  /// Emits once per [notify]. Broadcast, so several listeners can watch it;
  /// events are not buffered for listeners that subscribe later.
  Stream<void> get changes => _controller.stream;

  /// Signals that the applications changed.
  ///
  /// A no-op after [dispose], so a late call during teardown can't throw.
  void notify() {
    if (_controller.isClosed) return;
    _controller.add(null);
  }

  /// Closes the stream. Only for tests and teardown: the app keeps a single
  /// notifier for its whole lifetime.
  Future<void> dispose() => _controller.close();
}
