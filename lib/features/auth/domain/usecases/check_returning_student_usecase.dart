import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Whether a new session may return to where the last expired session was:
/// true when no session expired, or when the same student signed back in
/// (FR-028, research R7).
class CheckReturningStudentUseCase implements UseCase<bool, Session> {
  /// Creates the use case.
  const CheckReturningStudentUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Future<Either<Failure, bool>> call(Session params) async =>
      Right(await _auth.isReturningStudent(params));
}
