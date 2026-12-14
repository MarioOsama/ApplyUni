part of 'auth_repository_impl.dart';

/// Password recovery and change password (spec 004), kept apart so the
/// repository file stays readable. The 400 replies map through
/// `recovery_reply_mapping.dart` (research R2); nothing here throws, and
/// only exception types are logged (FR-032).
extension _PasswordRecovery on AuthRepositoryImpl {
  Future<Either<Failure, RequestCodeOutcome>> _requestResetCode(
    RequestCodeParams params,
  ) async {
    try {
      await _remote.forgotPassword(
        ForgotPasswordRequestModel.fromParams(params),
      );
      return const Right(CodeSent());
    } on TimeoutException catch (e) {
      // The server sends the email before it replies, so a reply that never
      // came most likely means a code that did (research R4). A connect or
      // send timeout may never have reached the server, so it stays a
      // failure (Maro, 2026-10-28).
      if (e.cause != DioExceptionType.receiveTimeout) {
        return Left(_failureOf(e, 'Reset-code request failed'));
      }
      _logger.info('Reset-code reply timed out; treated as sent');
      return const Right(CodeSentUnconfirmed());
    } on ServerException catch (e) {
      final tooSoon = resendTooSoonOf(e);
      if (tooSoon != null) return Right(tooSoon);
      return Left(_failureOf(e, 'Reset-code request failed'));
    } on Object catch (e) {
      return Left(_failureOf(e, 'Reset-code request failed'));
    }
  }

  Future<Either<Failure, VerifyCodeOutcome>> _verifyResetCode(
    VerifyCodeParams params,
  ) async {
    try {
      await _remote.verifyOtp(VerifyOtpRequestModel.fromParams(params));
      return const Right(CodeAccepted());
    } on ServerException catch (e) {
      final rejection = codeRejectionOf(e);
      if (rejection != null) return Right(rejection);
      return Left(_failureOf(e, 'Code check failed'));
    } on Object catch (e) {
      return Left(_failureOf(e, 'Code check failed'));
    }
  }

  Future<Either<Failure, ResetPasswordOutcome>> _resetPassword(
    ResetPasswordParams params,
  ) async {
    try {
      await _remote.resetPassword(ResetPasswordRequestModel.fromParams(params));
    } on ServerException catch (e) {
      // The password rules first: their message doesn't name the code, and
      // any other 400 is a code rejection.
      final refusal = newPasswordRefusalOf(e);
      if (refusal != null) return Left(refusal);
      final rejection = codeRejectionOf(e);
      if (rejection != null) return Right(ResetCodeRejected(rejection));
      return Left(_failureOf(e, 'Reset failed'));
    } on Object catch (e) {
      return Left(_failureOf(e, 'Reset failed'));
    }

    // The password changed. Sign in with it (research R3); if that fails for
    // any reason, the student signs in by hand with the email filled in.
    try {
      final session = await _signInAndSave(
        SignInParams(email: params.email, password: params.newPassword),
      );
      // A reset disconnects every linked provider on the server (spec 009
      // R4), so the phone forgets the ones it knew for this account. A write
      // the record can't make is its own to log.
      await _knownMethods?.forgetAll(session.userId);
      return Right(PasswordResetAndSignedIn(session));
    } on Object catch (e) {
      _logger.warning('Sign-in after reset failed: ${e.runtimeType}');
      return Right(PasswordResetButSignInFailed(params.email));
    }
  }

  Future<Either<Failure, ChangePasswordOutcome>> _changePassword(
    ChangePasswordParams params,
  ) async {
    try {
      await _remote.changePassword(
        ChangePasswordRequestModel.fromParams(params),
      );
      return const Right(PasswordChanged());
    } on ServerException catch (e) {
      // "Incorrect password." also mentions a password, so it goes first.
      final wrongCurrent = wrongCurrentPasswordOf(e);
      if (wrongCurrent != null) return Right(wrongCurrent);
      final refusal = newPasswordRefusalOf(e);
      if (refusal != null) return Left(refusal);
      return Left(_failureOf(e, 'Change password failed'));
    } on Object catch (e) {
      // A 401 lands here as Failure.unauthorized; the error interceptor has
      // already signalled the expiry (FR-026).
      return Left(_failureOf(e, 'Change password failed'));
    }
  }
}
