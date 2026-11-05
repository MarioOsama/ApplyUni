import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/password_recovery_params.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Asks for a reset code by email (spec 004, US1).
class RequestResetCodeUseCase
    implements UseCase<RequestCodeOutcome, RequestCodeParams> {
  /// Creates the use case.
  const RequestResetCodeUseCase(this._auth);

  final AuthRepository _auth;

  @override
  Future<Either<Failure, RequestCodeOutcome>> call(RequestCodeParams params) =>
      _auth.requestResetCode(params);
}
