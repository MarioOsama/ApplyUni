import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';

/// Device-level auth settings that hold no personal data: guest mode, the
/// onboarding flag, and the sign-in and change-password attempt counts
/// (data-model §2; spec 004 data-model §2).
///
/// No method throws: a value that can't be read is its default, and a write
/// that fails is logged as a type only.
abstract interface class AuthPreferencesRepository {
  /// Turns guest mode on.
  Future<void> continueAsGuest();

  /// Turns guest mode off.
  Future<void> leaveGuestMode();

  /// Records that the student has reached Sign in or Create account.
  Future<void> markOnboardingSeen();

  /// The current attempt count. An ended wait is cleared on the way.
  Future<SignInAttempts> readAttempts();

  /// Counts one wrong-credential reply at [now] and returns the new count.
  /// The fifth in a row starts the wait (FR-044).
  Future<SignInAttempts> recordFailure(DateTime now);

  /// Resets the count and any wait, after a successful sign-in.
  Future<void> clearAttempts();

  /// The current change-password attempt count. An ended wait is cleared on
  /// the way (spec 004, FR-024a).
  Future<ChangePasswordAttempts> readChangeAttempts();

  /// Counts one wrong current password at [now] and returns the new count.
  /// The fifth in a row starts the wait.
  Future<ChangePasswordAttempts> recordChangeFailure(DateTime now);

  /// Resets the change-password count and any wait: after a change, a
  /// sign-out or a session expiry (research R9).
  Future<void> clearChangeAttempts();
}
