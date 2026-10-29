part of 'password_recovery_bloc.dart';

/// The code step (A.7, data-model §7), kept apart so the bloc's file stays
/// readable. Every request shares the bloc's in-flight flag.
extension _CodeStep on PasswordRecoveryBloc {
  void _onCodeChanged(CodeChanged event, Emitter<PasswordRecoveryState> emit) {
    // The boxes are locked while a check runs; a late edit can't change the
    // code being checked.
    if (state.step != RecoveryStep.code || _requesting || state.isBusy) {
      return;
    }
    if (event.code == state.code.value) return;
    // Typing again answers the last message, so it goes.
    emit(
      state.copyWith(
        code: OtpInput.dirty(event.code),
        status: FormzSubmissionStatus.initial,
        error: null,
        notice: null,
      ),
    );
    // There is no button: the sixth digit checks the code (FR-007).
    if (state.code.isValid) add(const PasswordRecoveryEvent.codeSubmitted());
  }

  Future<void> _onCodeSubmitted(
    CodeSubmitted event,
    Emitter<PasswordRecoveryState> emit,
  ) async {
    final email = state.requestedEmail;
    if (_requesting || state.isBusy) return;
    if (state.step != RecoveryStep.code || email == null) return;
    if (!state.code.isValid) return;

    final code = state.code.normalized;
    _requesting = true;
    try {
      if (await _isOffline()) {
        // The code stays, so Retry checks it again.
        emit(_failed(RecoveryError.offline));
        return;
      }
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.inProgress,
          error: null,
          notice: null,
        ),
      );
      final result = await _verifyCode(
        VerifyCodeParams(email: email, code: code),
      );
      if (isClosed) return;
      switch (result) {
        case Right(value: CodeAccepted()):
          emit(
            state.copyWith(
              step: RecoveryStep.newPassword,
              status: FormzSubmissionStatus.initial,
              acceptedCode: code,
            ),
          );
        case Right(value: CodeInvalid()):
          emit(_codeRefused(RecoveryError.codeInvalid));
        case Right(value: CodeExpired()):
          emit(_codeRefused(RecoveryError.codeExpired));
        case Right(value: CodeAttemptsExceeded()):
          // This code is dead: resend is the way on (FR-034).
          emit(_codeRefused(RecoveryError.codeAttemptsExceeded));
        case Left(value: final failure):
          // Nothing was decided about the code, so it stays for Retry.
          emit(_failed(PasswordRecoveryBloc._errorOf(failure)));
      }
    } finally {
      _requesting = false;
    }
  }

  // FR-008: the boxes clear for the next try.
  PasswordRecoveryState _codeRefused(RecoveryError error) => state.copyWith(
    status: FormzSubmissionStatus.failure,
    error: error,
    code: const OtpInput.pure(),
  );

  Future<void> _onResendRequested(
    ResendRequested event,
    Emitter<PasswordRecoveryState> emit,
  ) async {
    final email = state.requestedEmail;
    final resendAt = state.resendAt;
    if (_requesting || state.isBusy) return;
    if (state.step != RecoveryStep.code || email == null) return;
    // The countdown is the server's own limit (FR-009).
    if (resendAt != null && _now().isBefore(resendAt)) return;

    _requesting = true;
    try {
      if (await _isOffline()) {
        emit(_failed(RecoveryError.offline));
        return;
      }
      emit(
        state.copyWith(
          status: FormzSubmissionStatus.inProgress,
          error: null,
          notice: null,
        ),
      );
      // The same email the live code went to, whatever A.6's field says.
      final result = await _requestCode(RequestCodeParams(email: email));
      if (isClosed) return;
      switch (result) {
        case Right(value: CodeSent() || CodeSentUnconfirmed()):
          emit(
            _waitingFor(PasswordRecoveryBloc.resendWait).copyWith(
              notice: RecoveryNotice.newCodeSent,
              code: const OtpInput.pure(),
            ),
          );
          _startCountdown();
        case Right(value: ResendTooSoon(:final seconds)):
          // The code in the boxes is still the live one: only the wait
          // moves, with no message (FR-034).
          emit(_waitingFor(Duration(seconds: seconds)));
          _startCountdown();
        case Left(value: final failure):
          emit(_failed(PasswordRecoveryBloc._errorOf(failure)));
      }
    } finally {
      _requesting = false;
    }
  }

  // The request is over and resend waits [wait] again.
  PasswordRecoveryState _waitingFor(Duration wait) {
    final resendAt = _now().add(wait);
    return state.copyWith(
      status: FormzSubmissionStatus.initial,
      resendAt: resendAt,
      resendRemaining: _remainingUntil(resendAt),
    );
  }

  void _onBackRequested(
    BackRequested event,
    Emitter<PasswordRecoveryState> emit,
  ) {
    // The pages ignore back while a request runs; so does the bloc, so a
    // reply can't land on a step the student has left (FR-033).
    if (_requesting || state.isBusy) return;
    // A.8 → A.7 (FR-016): the boxes empty and the accepted code goes, so
    // the next code is checked again; the countdown carries on.
    if (state.step == RecoveryStep.newPassword) {
      emit(_passwordsCleared().copyWith(step: RecoveryStep.code, error: null));
      return;
    }
    // Any other step ignores it, so every way of leaving A.7 or A.8 may
    // send it.
    if (state.step != RecoveryStep.code) return;
    // FR-010: the email and the countdown stay, so the same email doesn't
    // ask again; the code step's messages don't follow to A.6.
    emit(
      state.copyWith(
        step: RecoveryStep.email,
        status: FormzSubmissionStatus.initial,
        error: null,
        notice: null,
        code: const OtpInput.pure(),
      ),
    );
  }
}
