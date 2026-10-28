import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Records that the student reached Sign in or Create account, so Welcome
/// no longer opens by itself.
class MarkOnboardingSeenUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const MarkOnboardingSeenUseCase(this._preferences);

  final AuthPreferencesRepository _preferences;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _preferences.markOnboardingSeen();
    return const Right(unit);
  }
}
