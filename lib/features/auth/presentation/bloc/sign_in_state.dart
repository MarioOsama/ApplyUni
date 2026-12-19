import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sign_in_state.freezed.dart';

/// The fields on Sign in.
enum SignInField {
  /// The email field.
  email,

  /// The password field.
  password,
}

/// Why a sign-in didn't go through, shown above the button.
enum SignInError {
  /// The email or password is wrong; the same message for an unknown email
  /// (FR-013).
  invalidCredentials,

  /// The server refused more attempts for now.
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

/// The note shown once at the top of Sign in.
enum SignInBanner {
  /// The session ended (A.10).
  expired,

  /// The account was created but its sign-in failed (research R3).
  accountCreated,

  /// The password was reset but its sign-in failed (spec 004 FR-019).
  passwordUpdated,
}

/// The Sign in form (data-model §8).
@Freezed(toStringOverride: false)
abstract class SignInState with _$SignInState {
  /// Creates a [SignInState].
  ///
  /// [touched] holds the fields whose messages are shown: left once, or
  /// all of them after a submit (FR-008). [waitRemaining] is null unless
  /// the 30-second wait is running (FR-044). [session] is set on success,
  /// in memory only, for the page to hand to `AuthBloc`.
  const factory SignInState({
    @Default(EmailInput.pure()) EmailInput email,
    @Default(RequiredPasswordInput.pure()) RequiredPasswordInput password,
    @Default(<SignInField>{}) Set<SignInField> touched,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    SignInError? error,
    Duration? waitRemaining,
    SignInBanner? banner,
    Session? session,
  }) = _SignInState;

  const SignInState._();

  /// Whether the 30-second wait is running.
  bool get isWaiting => waitRemaining != null;

  /// The email's error, once the student has left the field or submitted.
  EmailInputError? get emailError =>
      touched.contains(SignInField.email) ? email.error : null;

  /// The password's error, once the student has left the field or
  /// submitted.
  RequiredPasswordInputError? get passwordError =>
      touched.contains(SignInField.password) ? password.error : null;

  // The email, the password and the session are personal data (FR-037).
  @override
  String toString() =>
      'SignInState(status: $status, error: $error, '
      'waitRemaining: $waitRemaining)';
}
