import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'delete_account_state.freezed.dart';

/// How Confirm it's you asks for the proof (spec 009, US4).
enum DeleteAccountMode {
  /// The account has a password: AD.3.
  password,

  /// The account has a password and this phone knows it is linked to Apple:
  /// AD.3, then AD.5b.
  passwordAndApple,

  /// The account has no password: sign in again with its provider (AD.5).
  provider,
}

/// Why a deletion didn't go through.
enum DeleteAccountError {
  /// The password is wrong: AD.4, under the field.
  wrongPassword,

  /// The provider sign-in wasn't the account's (US4 5a).
  wrongAccount,

  /// The phone is offline; nothing was sent (AD.9).
  offline,

  /// The server failed, took too long or answered something unexpected, so
  /// nothing changed (AD.7).
  failed,
}

/// Confirm it's you (AD.3 to AD.7, AD.5b).
@Freezed(toStringOverride: false)
abstract class DeleteAccountState with _$DeleteAccountState {
  /// Creates a [DeleteAccountState]. [mode] is null until the account's
  /// sign-in methods are read from the phone.
  const factory DeleteAccountState({
    DeleteAccountMode? mode,
    // The provider to sign in with: Apple in AD.5b, the account's in AD.5.
    SocialProvider? provider,
    @Default(RequiredPasswordInput.pure()) RequiredPasswordInput password,
    @Default(false) bool passwordTouched,
    // AD.5b: the password is typed and Apple's sheet is next.
    @Default(false) bool appleStep,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    DeleteAccountError? error,
    Duration? waitRemaining,
  }) = _DeleteAccountState;

  const DeleteAccountState._();

  /// Whether a request, or the provider's sheet before it, is running: the
  /// whole screen is locked (AD.6, FR-028).
  bool get isBusy => status.isInProgress;

  /// Whether the account is deleted; the page reports it to `AuthBloc`.
  bool get isDeleted => status.isSuccess;

  /// Whether the 30 s wait after five wrong passwords is running.
  bool get isWaiting => waitRemaining != null;

  /// The password's empty-field error, once touched.
  RequiredPasswordInputError? get passwordError =>
      passwordTouched ? password.error : null;

  // The password is a secret (FR-062).
  @override
  String toString() =>
      'DeleteAccountState(mode: $mode, step: ${appleStep ? 'apple' : 'main'}, '
      'status: $status, error: $error, waitRemaining: $waitRemaining)';
}
