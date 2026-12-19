import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';

/// The notifications the app holds for the signed-in student, as the
/// domain's use cases see them (spec 008, research R9).
///
/// The app-lifetime `NotificationsStore` in the data layer implements it, so
/// the use cases reach the shared state through this contract and never
/// import the data layer (CLAUDE.md §4).
abstract interface class NotificationsFeed {
  /// The snapshot now. A new listener reads it first: [changes] does not
  /// replay it.
  NotificationsSnapshot get current;

  /// Every later change of [current], to any number of listeners.
  Stream<NotificationsSnapshot> get changes;

  /// Loads the list from the server.
  ///
  /// Calls made while a load is in flight share it. A call within the
  /// throttle window of the last successful load does nothing, unless
  /// [force] is set. It never throws: the outcome is in [current].
  Future<void> refresh({bool force = false});

  /// Counts the notification [id] as read at once, before the server
  /// answers. Follow it with [confirmRead] or [rollbackRead].
  void markReadOptimistic(int id);

  /// The server accepted the read mark of [id]: the item is read for good.
  void confirmRead(int id);

  /// The read mark of [id] failed: the item counts as unread again.
  void rollbackRead(int id);

  /// Drops the list, the pending marks and the failure: the student signed
  /// out, or the session ended.
  void clear();
}
