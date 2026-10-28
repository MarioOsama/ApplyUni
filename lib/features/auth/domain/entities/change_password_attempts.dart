import 'package:equatable/equatable.dart';

/// The wrong-current-password count on Change password and the wait it
/// triggers (spec 004, FR-024a, research R9).
///
/// The same rules as `SignInAttempts`, as a separate type so the two counts
/// can't be mixed up. [failures] runs from 0 to 4. The fifth wrong current
/// password in a row sets [waitUntil] to [wait] from then and resets
/// [failures] to 0.
class ChangePasswordAttempts extends Equatable {
  /// Creates a [ChangePasswordAttempts].
  const ChangePasswordAttempts({this.failures = 0, this.waitUntil});

  /// No failures and no wait.
  static const ChangePasswordAttempts none = ChangePasswordAttempts();

  /// The wrong current passwords in a row that start a wait.
  static const int maxFailures = 5;

  /// How long Change password waits after [maxFailures] wrong replies.
  static const Duration wait = Duration(seconds: 30);

  /// Wrong current passwords in a row, 0 to 4.
  final int failures;

  /// When the wait ends, or `null` when there is no wait.
  final DateTime? waitUntil;

  /// The time left to wait at [now]; [Duration.zero] when not waiting.
  Duration remaining(DateTime now) {
    final waitUntil = this.waitUntil;
    if (waitUntil == null || !now.isBefore(waitUntil)) return Duration.zero;
    return waitUntil.difference(now);
  }

  /// Whether Change password must still wait at [now].
  bool isWaiting(DateTime now) => remaining(now) > Duration.zero;

  @override
  List<Object?> get props => [failures, waitUntil];
}
