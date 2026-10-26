import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/auth_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Signs the student in and keeps the device's attempt count (FR-044).
///
/// The bookkeeping lives here rather than in the cubit so it can't be
/// forgotten: a sign-in leaves guest mode and clears the count, and a wrong
/// email or password counts one failure. Any other result changes nothing.
class SignInUseCase implements UseCase<SignInOutcome, SignInParams> {
  /// Creates the use case. [now] is the clock a failure is recorded at.
  const SignInUseCase(this._auth, this._preferences, {required this.now});

  final AuthRepository _auth;
  final AuthPreferencesRepository _preferences;

  /// The current time.
  final DateTime Function() now;

  @override
  Future<Either<Failure, SignInOutcome>> call(SignInParams params) async {
    final result = await _auth.signIn(params);
    switch (result) {
      case Right(value: SignedIn()):
        await _preferences.leaveGuestMode();
        await _preferences.clearAttempts();
      case Right(value: InvalidCredentials()):
        await _preferences.recordFailure(now());
      case Right(value: TooManyAttempts()) || Left():
        break;
    }
    return result;
  }
}
