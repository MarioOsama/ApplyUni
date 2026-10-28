import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Clears the session the server rejected, keeping the marker that tells
/// whether the same student signs back in (research R7).
class ExpireSessionUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const ExpireSessionUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _auth.expireSession();
    return const Right(unit);
  }
}
