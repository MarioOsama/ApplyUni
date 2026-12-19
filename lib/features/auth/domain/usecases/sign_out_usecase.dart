import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Signs the student out. Always succeeds on the device (FR-024).
///
/// The change-password count is cleared too, so the next student on this
/// phone never inherits its wait (spec 004 research R9). It goes first,
/// with the rest of the device, before the logout request.
class SignOutUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const SignOutUseCase(this._auth, this._preferences);

  final AuthRepository _auth;
  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _preferences.clearChangeAttempts();
    await _auth.signOut();
    return const Right(unit);
  }
}
