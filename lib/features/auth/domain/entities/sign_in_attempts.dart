import 'package:equatable/equatable.dart';

/// The wrong-credential count on this device and the wait it triggers
/// (FR-044).
///
/// [failures] runs from 0 to 4. The fifth wrong reply in a row sets
/// [waitUntil] to [wait] from then and resets [failures] to 0.
class SignInAttempts extends Equatable {
  /// Creates a [SignInAttempts].
  const SignInAttempts({this.failures = 0, this.waitUntil});

  /// No failures and no wait.
  static const SignInAttempts none = SignInAttempts();

  /// The wrong replies in a row that start a wait.
  static const int maxFailures = 5;

  /// How long sign-in waits after [maxFailures] wrong replies.
  static const Duration wait = Duration(seconds: 30);

  /// Wrong-credential replies in a row, 0 to 4.
  final int failures;

  /// When the wait ends, or `null` when there is no wait.
  final DateTime? waitUntil;

  /// The time left to wait at [now]; [Duration.zero] when not waiting.
  Duration remaining(DateTime now) {
    final waitUntil = this.waitUntil;
    if (waitUntil == null || !now.isBefore(waitUntil)) return Duration.zero;
    return waitUntil.difference(now);
  }

  /// Whether sign-in must still wait at [now].
  bool isWaiting(DateTime now) => remaining(now) > Duration.zero;

  @override
  List<Object?> get props => [failures, waitUntil];
}
