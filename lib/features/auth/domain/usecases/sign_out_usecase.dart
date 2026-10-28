import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Signs the student out. Always succeeds on the device (FR-024).
class SignOutUseCase implements UseCase<Unit, NoParams> {
  /// Creates the use case.
  const SignOutUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    await _auth.signOut();
    return const Right(unit);
  }
}
