import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/new_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/otp_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'password_recovery_state.freezed.dart';

/// Who the reset flow is for (contracts/recovery-routing.md §1).
enum RecoveryMode {
  /// Opened from Sign in, without a session.
  public,

  /// Opened from Change password for the signed-in student (FR-027): the
  /// account's email is fixed (see `emailFixed`) and the flow ends on
  /// Profile.
  ownAccount,
}

/// The step the flow is on.
enum RecoveryStep {
  /// A.6: the email to send a code to.
  email,

  /// A.7: the emailed code.
  code,

  /// A.8: the new password.
  newPassword,

  /// A.9: password updated, signed in.
  done,
}

/// The fields of the flow whose messages show once left (as 003).
enum RecoveryField {
  /// The email on A.6.
  email,

  /// The new password on A.8.
  newPassword,

  /// Its confirmation on A.8.
  confirmation,
}

/// Why a step didn't go through, shown in a banner.
enum RecoveryError {
  /// The device is offline; nothing was sent.
  offline,

  /// The server took too long.
  timeout,

  /// The server failed or answered something unexpected.
  server,

  /// Anything else.
  unknown,

  /// The code isn't the one sent.
  codeInvalid,

  /// The code is too old.
  codeExpired,

  /// Too many wrong codes: a new code is needed (FR-034).
  codeAttemptsExceeded,

  /// The server refused the new password itself (FR-015).
  passwordRejected,

  /// The server limited requests (a 429, FR-034).
  tooManyAttempts,
}

/// A one-off confirmation on the code step.
enum RecoveryNotice {
  /// A new code was sent after a resend.
  newCodeSent,
}

/// How a run of the flow ends, for the page to act on once (T032). The
/// page reads what it needs from the state before it adds `FlowExited`,
/// which drops everything.
enum RecoveryExit {
  /// The password was reset but signing in with it failed: Sign in opens
  /// with `requestedEmail` and a note (FR-019). Also the end of an
  /// own-account reset for an email the student typed, which may not be
  /// the signed-in account's: the session is ended and the student signs
  /// in again (Maro, 2026-10-29).
  signInFailed,

  /// Continue on A.9: the page hands `session` to `AuthBloc` (FR-018).
  continued,
}

/// The reset flow's state, one per run of the flow (data-model §7).
@Freezed(toStringOverride: false)
abstract class PasswordRecoveryState with _$PasswordRecoveryState {
  /// Creates a [PasswordRecoveryState].
  ///
  /// [requestedEmail] is the email the live code was sent to, already
  /// normalized; [acceptedCode] is the code the server accepted.
  /// [resendAt] is when a new code may be requested, and [resendRemaining]
  /// the time left until then, read from the clock on every tick; both stay
  /// null when no countdown runs. [session] is set when the reset signed the
  /// student in, in memory only, for A.9 to hand to `AuthBloc`. [exit] is
  /// set once, when the flow ends in a way the page must act on.
  /// [emailFixed] is set for the signed-in student's own account when it
  /// has an email: the student can't change it. An account without one
  /// (`Student.empty`) types it instead (Maro, 2026-10-29).
  const factory PasswordRecoveryState({
    @Default(RecoveryMode.public) RecoveryMode mode,
    @Default(RecoveryStep.email) RecoveryStep step,
    @Default(EmailInput.pure()) EmailInput email,
    String? requestedEmail,
    @Default(OtpInput.pure()) OtpInput code,
    String? acceptedCode,
    @Default(NewPasswordInput.pure()) NewPasswordInput newPassword,
    @Default(ConfirmedPasswordInput.pure()) ConfirmedPasswordInput confirmation,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    RecoveryError? error,
    RecoveryNotice? notice,
    DateTime? resendAt,
    Duration? resendRemaining,
    Session? session,
    RecoveryExit? exit,
    @Default(<RecoveryField>{}) Set<RecoveryField> touched,
    @Default(false) bool emailFixed,
  }) = _PasswordRecoveryState;

  const PasswordRecoveryState._();

  /// Whether a request is running: the pages lock their controls and
  /// ignore back.
  bool get isBusy => status.isInProgress;

  /// The email's error, once the student has left the field or submitted.
  EmailInputError? get emailError =>
      touched.contains(RecoveryField.email) ? email.error : null;

  /// The new password's error, once the student has left the field or
  /// submitted.
  NewPasswordInputError? get newPasswordError =>
      touched.contains(RecoveryField.newPassword) ? newPassword.error : null;

  /// The confirmation's error, once the student has left the field or
  /// submitted.
  ConfirmedPasswordInputError? get confirmationError =>
      touched.contains(RecoveryField.confirmation) ? confirmation.error : null;

  /// Whether both passwords are typed and the same, for "Passwords match".
  bool get passwordsMatch =>
      confirmation.value.isNotEmpty && confirmation.isValid;

  // The email, the code, the passwords and the session are personal data
  // or secrets (FR-032).
  @override
  String toString() =>
      'PasswordRecoveryState(mode: $mode, step: $step, status: $status, '
      'error: $error, notice: $notice, resendRemaining: $resendRemaining, '
      'exit: $exit)';
}
