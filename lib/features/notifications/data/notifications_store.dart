import 'dart:async';

import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';

/// The notifications the app holds for the signed-in student, for the life
/// of the app (spec 008, research R9, data-model §2).
///
/// The unread badge and the list read the same [current] snapshot, so they
/// always agree (SC-001), and a push that arrives on any screen can refresh
/// it. It keeps the list, an optimistic read mark per tap, and the state of
/// the last load; the cubits call the repository for the mark-read request
/// itself and report its outcome with [confirmRead] or [rollbackRead].
///
/// A failed [refresh] keeps the items already loaded and puts the failure in
/// the snapshot (`status: failure`), so a screen can show its error or
/// offline state over stale content or, with none, instead of it.
/// [clear] drops everything when the student leaves; a load that was in
/// flight then is ignored when it ends.
class NotificationsStore implements NotificationsFeed {
  /// Creates the store. [clock] is the source of time for the throttle, so
  /// tests can set it; [throttle] is research R9's 30 s.
  NotificationsStore({
    required NotificationsRepository repository,
    DateTime Function() clock = DateTime.now,
    Duration throttle = const Duration(seconds: 30),
  }) : _repository = repository,
       _clock = clock,
       _throttle = throttle;

  final NotificationsRepository _repository;
  final DateTime Function() _clock;
  final Duration _throttle;
  final StreamController<NotificationsSnapshot> _changes =
      StreamController<NotificationsSnapshot>.broadcast();

  NotificationsSnapshot _current = const NotificationsSnapshot();
  Future<void>? _inFlight;

  // Bumped by [clear]: the answer to a load started before it is dropped, so
  // one student's notifications never reach the next.
  int _generation = 0;

  /// The snapshot now. A new listener reads it first: [changes] does not
  /// replay it.
  @override
  NotificationsSnapshot get current => _current;

  /// Every later change of [current], to any number of listeners.
  @override
  Stream<NotificationsSnapshot> get changes => _changes.stream;

  /// Loads the list from the server.
  ///
  /// Calls made while a load is in flight share it. A call within 30 s of
  /// the last successful load does nothing, unless [force] is set (pull to
  /// refresh, a push received, the list opened). It never throws: the
  /// outcome is in [current].
  @override
  Future<void> refresh({bool force = false}) {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight;
    final loadedAt = _current.loadedAt;
    if (!force &&
        loadedAt != null &&
        _clock().difference(loadedAt) < _throttle) {
      return Future<void>.value();
    }
    return _inFlight = _load();
  }

  Future<void> _load() async {
    final generation = _generation;
    _emit(
      _current.copyWith(
        status: NotificationsLoadStatus.loading,
        clearFailure: true,
      ),
    );
    final result = await _repository.load();
    if (generation != _generation) return;
    _inFlight = null;
    result.fold(
      // The previous items stay (and so does `loadedAt`: a failure doesn't
      // restart the throttle).
      (failure) => _emit(
        _current.copyWith(
          status: NotificationsLoadStatus.failure,
          failure: failure,
        ),
      ),
      (items) => _emit(
        NotificationsSnapshot(
          items: items,
          // A read still being sent stays pending: the server's list may not
          // show it yet.
          pendingReads: _current.pendingReads,
          loadedAt: _clock(),
        ),
      ),
    );
  }

  /// Counts the notification [id] as read at once, before the server
  /// answers: the badge drops and the row can look read.
  ///
  /// Follow it with [confirmRead] or [rollbackRead].
  @override
  void markReadOptimistic(int id) {
    if (_current.pendingReads.contains(id)) return;
    _emit(_current.copyWith(pendingReads: {..._current.pendingReads, id}));
  }

  /// The server accepted the read mark of [id]: the item is read for good.
  @override
  void confirmRead(int id) {
    final items = _current.items;
    _emit(
      _current.copyWith(
        items: items == null
            ? null
            : [for (final item in items) _readIf(item, id)],
        pendingReads: _without(id),
      ),
    );
  }

  /// The read mark of [id] failed: the item counts as unread again.
  @override
  void rollbackRead(int id) {
    if (!_current.pendingReads.contains(id)) return;
    _emit(_current.copyWith(pendingReads: _without(id)));
  }

  /// Drops the list, the pending marks and the failure: the student signed
  /// out, or the session ended.
  @override
  void clear() {
    _generation++;
    _inFlight = null;
    _emit(const NotificationsSnapshot());
  }

  /// Closes [changes]. For tests; the store lives as long as the app.
  Future<void> dispose() => _changes.close();

  static AppNotification _readIf(AppNotification item, int id) =>
      item.id == id && !item.isRead ? item.copyWith(isRead: true) : item;

  Set<int> _without(int id) => {..._current.pendingReads}..remove(id);

  void _emit(NotificationsSnapshot snapshot) {
    if (snapshot == _current) return;
    _current = snapshot;
    if (!_changes.isClosed) _changes.add(snapshot);
  }
}
