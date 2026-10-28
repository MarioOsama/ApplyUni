import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Changes the signed-in student's password and keeps the device's
/// wrong-current-password count (spec 004, US4, FR-024a).
///
/// A wrong current password counts one failure; a change clears the count.
/// Offline, timeouts and other failures change nothing.
class ChangePasswordUseCase
    implements UseCase<ChangePasswordOutcome, ChangePasswordParams> {
  /// Creates the use case. [now] is the clock a failure is recorded at.
  const ChangePasswordUseCase(
    this._auth,
    this._preferences, {
    required this.now,
  });

  final AuthRepository _auth;
  final AuthPreferencesRepository _preferences;

  /// The current time.
  final DateTime Function() now;

  @override
  Future<Either<Failure, ChangePasswordOutcome>> call(
    ChangePasswordParams params,
  ) async {
    final result = await _auth.changePassword(params);
    switch (result) {
      case Right(value: PasswordChanged()):
        await _preferences.clearChangeAttempts();
      case Right(value: WrongCurrentPassword()):
        await _preferences.recordChangeFailure(now());
      case Left():
        break;
    }
    return result;
  }
}
