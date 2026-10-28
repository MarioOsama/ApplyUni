import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/reset_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Resets the password, then signs in with it (spec 004, US3, research R3).
///
/// Any reset that worked leaves guest mode and clears the sign-in attempt
/// count and its wait, even when the sign-in after it failed: students
/// usually arrive here after five wrong passwords, and the 30 s wait must
/// not greet them on Sign in (FR-017, FR-019). A refused code or a failure
/// changes nothing.
class ResetPasswordUseCase
    implements UseCase<ResetPasswordOutcome, ResetPasswordParams> {
  /// Creates the use case.
  const ResetPasswordUseCase(this._auth, this._preferences);

  final AuthRepository _auth;
  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, ResetPasswordOutcome>> call(
    ResetPasswordParams params,
  ) async {
    final result = await _auth.resetPassword(params);
    switch (result) {
      case Right(value: PasswordResetAndSignedIn()) ||
          Right(value: PasswordResetButSignInFailed()):
        await _preferences.leaveGuestMode();
        await _preferences.clearAttempts();
      case Right(value: ResetCodeRejected()) || Left():
        break;
    }
    return result;
  }
}
