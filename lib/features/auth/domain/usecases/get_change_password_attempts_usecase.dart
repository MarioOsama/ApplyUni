import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Reads the device's wrong-current-password count and any wait
/// (spec 004, FR-024a).
class GetChangePasswordAttemptsUseCase
    implements UseCase<ChangePasswordAttempts, NoParams> {
  /// Creates the use case.
  const GetChangePasswordAttemptsUseCase(this._preferences);

  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, ChangePasswordAttempts>> call(NoParams params) async =>
      Right(await _preferences.readChangeAttempts());
}
