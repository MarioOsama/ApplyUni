import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';

/// Tells the bell how many notifications the student has not read (spec 008
/// US3, FR-013 – FR-015).
///
/// The count is the shared store's own, so the badge and the list always
/// agree (SC-001): a read mark lowers it at once, a load changes it, and
/// signing out makes it null. A failed load keeps it, because the store
/// keeps its items when a load fails (FR-015). Null means no list has been
/// loaded in this session, so there is nothing to show.
class WatchUnreadCountUseCase implements StreamUseCase<int?, NoParams> {
  /// Creates the use case.
  const WatchUnreadCountUseCase(this._feed);

  final NotificationsFeed _feed;

  /// The count now, so a listener can draw its first frame with it.
  int? get current => _feed.current.unreadCount;

  /// Every later change of the count. A snapshot that leaves the count as it
  /// was (a load in flight, a failure) is not repeated.
  ///
  /// It starts with the count at the time of listening, then follows the
  /// feed; both happen in the same turn, so no change is missed in between.
  @override
  Stream<int?> call(NoParams params) {
    final controller = StreamController<int?>();
    StreamSubscription<Object?>? changes;
    controller
      ..onListen = () {
        controller.add(current);
        changes = _feed.changes.listen(
          (snapshot) => controller.add(snapshot.unreadCount),
        );
      }
      ..onCancel = () => changes?.cancel();
    return controller.stream.distinct();
  }
}
