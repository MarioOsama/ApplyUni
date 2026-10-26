import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The signed-in student's name and email, or `null` without a session.
///
/// Later features read the student through this use case rather than the
/// auth feature's bloc (contracts/auth-routing.md).
class GetSignedInStudentUseCase implements UseCase<Student?, NoParams> {
  /// Creates the use case.
  const GetSignedInStudentUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Future<Either<Failure, Student?>> call(NoParams params) async =>
      Right(await _auth.currentStudent());
}
