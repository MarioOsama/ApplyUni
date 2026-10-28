import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/launch_state.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Decides where the app starts from the session stored on the device
/// (FR-017). Never fails: anything unreadable is no session.
class RestoreSessionUseCase implements UseCase<LaunchState, NoParams> {
  /// Creates the use case.
  const RestoreSessionUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Future<Either<Failure, LaunchState>> call(NoParams params) async =>
      Right(await _auth.restoreSession());
}
