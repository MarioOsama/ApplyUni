part of 'auth_repository_impl.dart';

/// Account deletion (spec 009, US4, research R10), kept apart so the
/// repository file stays readable. Nothing here throws, and only exception
/// types are logged (FR-062).
extension _AccountDeletion on AuthRepositoryImpl {
  Future<Either<Failure, DeleteAccountOutcome>> _deleteAccount(
    DeleteAccountProof proof,
  ) async {
    // Read before anything is cleared: the token is the request's bearer,
    // sent explicitly as `logout` does, and the user id keys the record of
    // the account's sign-in methods.
    final Session? session;
    try {
      session = await _local.readSession();
    } on Object catch (e) {
      return Left(_failureOf(e, 'Reading the session to delete failed'));
    }
    if (session == null || session.token.isEmpty) {
      // Nothing to prove the request with; spec 003's flow already owns a
      // session that is gone.
      return const Left(Failure.unauthorized());
    }

    try {
      await _remote.removeAccount(_requestOf(proof), session.token);
    } on ServerException catch (e) {
      final outcome = _refusalOf(proof, e);
      if (outcome != null) return Right(outcome);
      return Left(_failureOf(e, 'Account deletion failed'));
    } on Object catch (e) {
      // A 401 lands here as Failure.unauthorized; the error interceptor has
      // already signalled the expiry.
      return Left(_failureOf(e, 'Account deletion failed'));
    }

    await _finishDeletion(proof, session.userId);
    return const Right(DeleteAccountOutcome.deleted);
  }

  static RemoveAccountRequestModel _requestOf(DeleteAccountProof proof) =>
      switch (proof) {
        DeleteWithPassword(:final password) ||
        // AD.5b sends the password only; Apple's code is kept for the
        // withdrawal.
        DeleteWithPasswordAndApple(
          :final password,
        ) => RemoveAccountRequestModel.password(password),
        DeleteWithProvider(:final idToken) => RemoveAccountRequestModel.idToken(
          idToken,
        ),
      };

  /// What a 400 means for [proof], or null when it is neither refusal.
  static DeleteAccountOutcome? _refusalOf(
    DeleteAccountProof proof,
    ServerException e,
  ) => switch (proof) {
    DeleteWithPassword() || DeleteWithPasswordAndApple() =>
      // "Incorrect password." (captured), as on Change password.
      wrongCurrentPasswordOf(e) == null
          ? null
          : DeleteAccountOutcome.wrongPassword,
    DeleteWithProvider() => _wrongAccountOfTokenProof(e),
  };

  /// PROVISIONAL (spec 009 R10, wrong-account reply): the reply to a token
  /// of another account than the signed-in student's is not captured (Maro
  /// skipped the capture, 2026-12-10), so any 400 answered to a token proof
  /// reads as "not this account's sign-in". Network, timeout, 401 and 5xx
  /// never reach here. Replace it with the captured reply's exact shape; a
  /// release blocker until then.
  static DeleteAccountOutcome? _wrongAccountOfTokenProof(ServerException e) =>
      e.statusCode == 400 ? DeleteAccountOutcome.wrongAccount : null;

  /// The device cleanup after a 200, in this order (research R10). No step
  /// can undo the deletion: a failure is logged by type and the next step
  /// still runs. There is no `Auth/logout`: the account no longer exists.
  Future<void> _finishDeletion(DeleteAccountProof proof, String userId) async {
    try {
      await _local.clearEverything();
    } on Object catch (e) {
      _logger.warning(
        'Clearing the session on deletion failed: ${e.runtimeType}',
      );
    }
    // Never throws (UserDataCleaner). Starts 008's release of the push
    // address, which needs no token, and clears the other features' data.
    await _userDataCleaner?.signedOut();

    final code = switch (proof) {
      DeleteWithProvider(:final appleCode) => appleCode,
      DeleteWithPasswordAndApple(:final appleCode) => appleCode,
      DeleteWithPassword() => null,
    };
    final service = _socialAuthService;
    if (service != null) {
      if (code != null && code.isNotEmpty) {
        try {
          final revoked = await service.revokeApple(code);
          if (!revoked) _logger.warning("Withdrawing Apple's access failed");
        } on Object catch (e) {
          _logger.warning(
            "Withdrawing Apple's access failed: ${e.runtimeType}",
          );
        }
      }
      try {
        await service.signOut();
      } on Object catch (e) {
        _logger.warning('Provider sign-out failed: ${e.runtimeType}');
      }
    }

    if (userId.isNotEmpty) {
      try {
        await _knownMethods?.forgetAll(userId);
      } on Object catch (e) {
        _logger.warning(
          'Forgetting the sign-in methods failed: ${e.runtimeType}',
        );
      }
    }
  }
}
