import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Reads the device's wrong-credential count and any wait (FR-044).
class GetSignInAttemptsUseCase implements UseCase<SignInAttempts, NoParams> {
  /// Creates the use case.
  const GetSignInAttemptsUseCase(this._preferences);

  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, SignInAttempts>> call(NoParams params) async =>
      Right(await _preferences.readAttempts());
}
