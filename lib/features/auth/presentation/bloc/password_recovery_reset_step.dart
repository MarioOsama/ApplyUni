part of 'password_recovery_bloc.dart';

/// The new-password step (A.8) and the end of the flow (A.9),
/// data-model §7. Every request shares the bloc's in-flight flag.
extension _ResetStep on PasswordRecoveryBloc {
  /// The server's key for the new password in a validation reply
  /// (`reset_weak_password_400.json`), lower-cased.
  static const String _newPasswordKey = 'newpassword';

  void _onNewPasswordChanged(
    NewPasswordChanged event,
    Emitter<PasswordRecoveryState> emit,
  ) {
    if (state.step != RecoveryStep.newPassword || state.isBusy) return;
    // The confirmation follows the first field, so "Passwords match"
    // stays true to both. Typing again answers the last message.
    emit(
      state.copyWith(
        newPassword: NewPasswordInput.dirty(event.password),
        confirmation: state.confirmation.against(event.password),
        status: FormzSubmissionStatus.initial,
        error: null,
      ),
    );
  }

  void _onConfirmationChanged(
    ConfirmationChanged event,
    Emitter<PasswordRecoveryState> emit,
  ) {
    if (state.step != RecoveryStep.newPassword || state.isBusy) return;
    emit(
      state.copyWith(
        confirmation: ConfirmedPasswordInput.dirty(
          password: state.newPassword.value,
          value: event.confirmation,
        ),
        status: FormzSubmissionStatus.initial,
        error: null,
      ),
    );
  }

  Future<void> _onNewPasswordSubmitted(
    NewPasswordSubmitted event,
    Emitter<PasswordRecoveryState> emit,
  ) async {
    final email = state.requestedEmail;
    final code = state.acceptedCode;
    if (_requesting || state.isBusy) return;
    if (state.step != RecoveryStep.newPassword) return;
    if (email == null || code == null) return;
    // Both messages show from now on; nothing is sent until both pass.
    emit(
      state.copyWith(
        touched: {
          ...state.touched,
          RecoveryField.newPassword,
          RecoveryField.confirmation,
        },
      ),
    );
    if (!state.newPassword.isValid || !state.confirmation.isValid) return;

    _requesting = true;
    try {
      if (await _isOffline()) {
        emit(_failed(RecoveryError.offline));
        return;
      }
      emit(
        state.copyWith(status: FormzSubmissionStatus.inProgress, error: null),
      );
      final result = await _resetPassword(
        ResetPasswordParams(
          email: email,
          code: code,
          // Exactly as typed: spaces may be part of it.
          newPassword: state.newPassword.value,
        ),
      );
      if (isClosed) return;
      switch (result) {
        case Right(value: PasswordResetAndSignedIn())
            when state.mode == RecoveryMode.ownAccount && !state.emailFixed:
          // A typed email may be another account's: the app doesn't keep a
          // session that may not be the signed-in student's, and the
          // student signs in again (Maro, 2026-10-29).
          emit(
            state.copyWith(
              status: FormzSubmissionStatus.success,
              exit: RecoveryExit.signInFailed,
            ),
          );
        case Right(value: PasswordResetAndSignedIn(:final session)):
          // AuthBloc hears of it only from A.9's Continue, or the guard
          // would leave the flow before A.9 shows (research R3).
          emit(
            state.copyWith(
              step: RecoveryStep.done,
              status: FormzSubmissionStatus.success,
              session: session,
            ),
          );
        case Right(value: PasswordResetButSignInFailed()):
          // The email is `requestedEmail`: the one the reset was for.
          emit(
            state.copyWith(
              status: FormzSubmissionStatus.success,
              exit: RecoveryExit.signInFailed,
            ),
          );
        case Right(value: ResetCodeRejected(:final reason)):
          // FR-014: back to the code step with the code's message, the
          // boxes and both passwords empty.
          emit(
            _passwordsCleared().copyWith(
              step: RecoveryStep.code,
              status: FormzSubmissionStatus.failure,
              error: _rejectionOf(reason),
            ),
          );
        case Left(value: final ValidationFailure failure)
            when failure.hasFieldErrorsOnly(const {_newPasswordKey}):
          // FR-015: the server refused the password itself; the field gets
          // a message of ours, never the server's.
          emit(_failed(RecoveryError.passwordRejected));
        case Left(value: final failure):
          emit(_failed(PasswordRecoveryBloc._errorOf(failure)));
      }
    } finally {
      _requesting = false;
    }
  }

  void _onContinueRequested(
    ContinueRequested event,
    Emitter<PasswordRecoveryState> emit,
  ) {
    // Once: a second tap, or back right after Continue, does nothing.
    if (state.step != RecoveryStep.done || state.session == null) return;
    if (state.exit != null) return;
    emit(state.copyWith(exit: RecoveryExit.continued));
  }

  /// The state with the code step's input and both passwords dropped:
  /// leaving A.8 for A.7 means a new code (FR-014, FR-016).
  PasswordRecoveryState _passwordsCleared() => state.copyWith(
    code: const OtpInput.pure(),
    acceptedCode: null,
    newPassword: const NewPasswordInput.pure(),
    confirmation: const ConfirmedPasswordInput.pure(),
    status: FormzSubmissionStatus.initial,
    notice: null,
    touched: {
      for (final field in state.touched)
        if (field == RecoveryField.email) field,
    },
  );

  static RecoveryError _rejectionOf(VerifyCodeOutcome reason) =>
      switch (reason) {
        CodeExpired() => RecoveryError.codeExpired,
        CodeAttemptsExceeded() => RecoveryError.codeAttemptsExceeded,
        // An accepted code is never a rejection; read it as a wrong one.
        CodeInvalid() || CodeAccepted() => RecoveryError.codeInvalid,
      };
}
