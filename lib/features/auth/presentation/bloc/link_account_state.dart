import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:formz/formz.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'link_account_state.freezed.dart';

/// The fields on Link account and Link your existing account.
enum LinkField {
  /// The email: locked on Link account, typed on Link your existing account.
  email,

  /// The password.
  password,
}

/// Why a link didn't go through, shown above the button. A wrong password
/// has its own place under the field ([LinkAccountState.wrongPassword]).
enum LinkError {
  /// The device is offline; nothing was sent.
  offline,

  /// The server took too long.
  timeout,

  /// The provider account is linked to another ApplyUni account (FR-023).
  linkedElsewhere,

  /// The provider's sheet failed or was refused when asking again.
  providerFailed,

  /// Anything else: "We couldn't link your account".
  general,
}

/// Where the page goes when the cubit is done with the form.
enum LinkExit {
  /// Linked: the page reports `AuthEvent.signedIn` with the session, and the
  /// guard opens the return location.
  signedIn,

  /// The provider turned out to have no account after all (asked again after
  /// the token expired): the page opens Complete your account in place of
  /// this screen.
  completeAccount,

  /// "Forgot password?": the pending sign-in was dropped and the page opens
  /// spec 004's recovery with [LinkAccountState.email] filled in.
  forgotPassword,

  /// The student backed out: the pending sign-in is dropped and the page
  /// closes.
  left,
}

/// The state of Link account (A.19, A.20) and Link your existing account
/// (A.23; data-model "State transitions").
///
/// It never holds the provider's token: the pending sign-in is kept in the
/// `PendingSocialSignInStore`, so a Bloc observer can't log it.
@Freezed(toStringOverride: false)
abstract class LinkAccountState with _$LinkAccountState {
  /// Creates a [LinkAccountState].
  ///
  /// [emailLocked] is true on Link account, where [email] is the account's
  /// own, shown and not editable. [touched] holds the fields whose messages
  /// are shown. [wrongPassword] is true after the server said the password
  /// (or the typed email) is wrong. [waitRemaining] is null unless the
  /// sign-in's 30-second wait is running. [expired] is true once the server
  /// refused the token: what was typed is kept and the student continues
  /// with the provider again. [switching] is true while that runs.
  ///
  /// The outcome, in memory only: [exit] says where the page goes, with
  /// [session] for [LinkExit.signedIn].
  const factory LinkAccountState({
    @Default(SocialProvider.google) SocialProvider provider,
    @Default(EmailInput.pure()) EmailInput email,
    @Default(true) bool emailLocked,
    @Default(RequiredPasswordInput.pure()) RequiredPasswordInput password,
    @Default(<LinkField>{}) Set<LinkField> touched,
    @Default(FormzSubmissionStatus.initial) FormzSubmissionStatus status,
    @Default(false) bool wrongPassword,
    LinkError? error,
    Duration? waitRemaining,
    @Default(false) bool expired,
    @Default(false) bool switching,
    LinkExit? exit,
    Session? session,
  }) = _LinkAccountState;

  const LinkAccountState._();

  /// Whether the 30-second wait is running.
  bool get isWaiting => waitRemaining != null;

  /// Whether a request or the provider's sheet is running, so the form is
  /// disabled and nothing else starts.
  bool get isBusy => status.isInProgress || switching;

  /// Whether "Link and sign in" may be tapped: the password and, when it is
  /// typed, the email are filled in (A.23's rule).
  bool get canSubmit =>
      password.value.isNotEmpty &&
      (emailLocked || email.value.trim().isNotEmpty);

  /// The email's error, once shown; never for a locked email.
  EmailInputError? get emailError =>
      !emailLocked && touched.contains(LinkField.email) ? email.error : null;

  // The email, the password and the session are personal data (FR-037).
  @override
  String toString() =>
      'LinkAccountState(provider: ${provider.id}, status: $status, '
      'wrongPassword: $wrongPassword, error: $error, '
      'waitRemaining: $waitRemaining, expired: $expired, exit: $exit)';
}
