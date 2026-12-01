import 'package:apply_uni_app/core/error/failures.dart';

/// Something the Applications page tells the student once, as a snackbar
/// (MA.1; spec 007 US1).
///
/// Effects ride in `ApplicationsState.loaded` and are compared by identity,
/// so the page shows each one once, and the same kind twice in a row still
/// shows twice. Create a new instance every time: never a `const` one. They
/// follow Saved's effects (`saved_effect.dart`).
sealed class ApplicationsEffect {
  /// Creates an effect.
  ApplicationsEffect();
}

/// A pull to refresh (or the reload after a send) failed; the cards on
/// screen stay.
///
/// A 401 never produces one: the session handler is already taking the
/// student to Sign in.
final class ApplicationsRefreshFailedEffect extends ApplicationsEffect {
  /// Creates the effect for [failure].
  ApplicationsRefreshFailedEffect(this.failure);

  /// Why the reload failed. A [NetworkFailure] is "no connection"; the page
  /// shows the localized message for any other.
  final Failure failure;
}
