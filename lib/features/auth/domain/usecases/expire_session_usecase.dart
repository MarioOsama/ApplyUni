import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Clears the session the server rejected, keeping the marker that tells
/// whether the same student signs back in (research R7).
///
/// The change-password count is cleared too (spec 004 research R9).
class ExpireSessionUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const ExpireSessionUseCase(this._auth, this._preferences);

  final AuthRepository _auth;
  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _auth.expireSession();
    await _preferences.clearChangeAttempts();
    return const Right(unit);
  }
}
