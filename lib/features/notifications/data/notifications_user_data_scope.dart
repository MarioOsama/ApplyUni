import 'dart:async';

import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/push_address_source.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';

/// What the notifications feature drops when the student leaves (spec 008
/// T041, FR-028, FR-031, research R7).
///
/// Registered with `UserDataCleaner`, so auth never depends on this feature.
class NotificationsUserDataScope implements UserDataScope {
  /// Creates the scope over the shared [feed], the phone's [push] service and
  /// the [address] it cancels (the same object as [push] in the app).
  NotificationsUserDataScope({
    required NotificationsFeed feed,
    required PushRepository push,
    required PushAddressSource address,
  }) : _feed = feed,
       _push = push,
       _address = address;

  final NotificationsFeed _feed;
  final PushRepository _push;
  final PushAddressSource _address;

  /// Sign-out: the list and the badge go at once, the notification area is
  /// cleared, and the push address is cancelled so nothing more arrives.
  ///
  /// The cancel is started and not awaited: it needs the network, and an
  /// offline sign-out must still finish at once. `releaseAddress` records that
  /// the cancel is owed before it deletes, and clears that only when the
  /// delete succeeds, so a failure or a kill leaves it owed and the app
  /// retries it while nobody is signed in (R7, T042). A sign-in that starts
  /// before it ends shares it. The repository's methods never throw; the
  /// `catchError` is a second guard so an unexpected error can't surface as
  /// an unhandled one.
  @override
  Future<void> onSignedOut() async {
    _feed.clear();
    unawaited(
      _address.releaseAddress().catchError((Object _) {
        // Nothing to report: the retry flag is what matters, and an error's
        // text could hold the address.
      }),
    );
    await _push.clearDelivered();
  }

  /// Expiry: only the list goes, because it can't be shown without a
  /// session. The address stays registered and the notification area is left
  /// alone, so the same student signing in again keeps both (FR-031).
  @override
  Future<void> onSessionExpired() async => _feed.clear();
}
