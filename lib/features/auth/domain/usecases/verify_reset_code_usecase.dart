import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Checks a reset code (spec 004, US2).
class VerifyResetCodeUseCase
    implements UseCase<VerifyCodeOutcome, VerifyCodeParams> {
  /// Creates the use case.
  const VerifyResetCodeUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Future<Either<Failure, VerifyCodeOutcome>> call(VerifyCodeParams params) =>
      _auth.verifyResetCode(params);
}
