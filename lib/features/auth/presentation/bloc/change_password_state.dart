import 'package:apply_uni_app/features/auth/presentation/bloc/changed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/confirmed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'change_password_state.freezed.dart';

/// The fields on Change password.
enum ChangePasswordField {
  /// The current password.
  current,

  /// The new password.
  newPassword,

  /// The new password again.
  confirmation,
}

/// Why a change didn't go through (data-model §8).
enum ChangePasswordError {
  /// The current password is wrong; shown under its field (FR-021).
  wrongCurrent,

  /// The server refused the new password; shown under its field (FR-015).
  passwordRejected,

  /// The server refused more attempts for now (a 429, FR-034). The app's
  /// own 30 s wait is `waitRemaining`.
  tooManyAttempts,

  /// The device is offline; nothing was sent.
  offline,

  /// The server took too long.
  timeout,

  /// The server failed or answered something unexpected.
  server,

  /// Anything else.
  unknown,
}

/// The Change password form (A.15, data-model §8).
@Freezed(toStringOverride: false)
abstract class ChangePasswordState with _$ChangePasswordState {
  /// Creates a [ChangePasswordState].
  ///
  /// [touched] holds the fields whose messages are shown: left once, or
  /// all of them after a submit. [waitRemaining] is null unless the 30 s
  /// wait after five wrong current passwords is running (FR-024a).
  const factory ChangePasswordState({
    @Default(RequiredPasswordInput.pure()) RequiredPasswordInput current,
    @Default(ChangedPasswordInput.pure()) ChangedPasswordInput newPassword,
    @Default(ConfirmedPasswordInput.pure()) ConfirmedPasswordInput confirmation,
    @Default(<ChangePasswordField>{}) Set<ChangePasswordField> touched,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    ChangePasswordError? error,
    Duration? waitRemaining,
  }) = _ChangePasswordState;

  const ChangePasswordState._();

  /// Whether the 30 s wait is running.
  bool get isWaiting => waitRemaining != null;

  /// Whether a request runs.
  bool get isBusy => status.isInProgress;

  /// The current password's error, once touched.
  RequiredPasswordInputError? get currentError =>
      touched.contains(ChangePasswordField.current) ? current.error : null;

  /// The new password's error, once touched.
  ChangedPasswordInputError? get newPasswordError =>
      touched.contains(ChangePasswordField.newPassword)
      ? newPassword.error
      : null;

  /// The confirmation's error, once touched.
  ConfirmedPasswordInputError? get confirmationError =>
      touched.contains(ChangePasswordField.confirmation)
      ? confirmation.error
      : null;

  /// Whether the confirmation is typed and equals the new password.
  bool get passwordsMatch =>
      confirmation.value.isNotEmpty && confirmation.isValid;

  // The passwords are secrets (FR-032).
  @override
  String toString() =>
      'ChangePasswordState(status: $status, error: $error, '
      'waitRemaining: $waitRemaining)';
}
