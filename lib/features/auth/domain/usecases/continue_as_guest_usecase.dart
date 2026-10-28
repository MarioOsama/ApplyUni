import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Turns guest mode on, so Explore opens without an account.
class ContinueAsGuestUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const ContinueAsGuestUseCase(this._preferences);

  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _preferences.continueAsGuest();
    return const Right(unit);
  }
}
