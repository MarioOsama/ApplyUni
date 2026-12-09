import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'social_sign_in_state.freezed.dart';

/// Why a provider sign-in did not go through, as the page tells it apart
/// (spec 009, A.21 and A.22).
enum SocialSignInError {
  /// The phone or the server could not be reached (A.22).
  offline,

  /// The account isn't a student's: "Use your email and password" (A.21).
  studentsOnly,

  /// Firebase has an account with this email under another provider (A.21,
  /// naming it when [SocialSignInState.error]'s `otherMethod` is set).
  otherAccountExists,

  /// Anything else: the refusal, an unavailable provider, a server error, a
  /// timeout (A.21).
  failed,
}

/// Where the student goes next when the server needs more (spec 009).
enum SocialPendingStep {
  /// "Complete your account": no account has this provider yet.
  completeAccount,

  /// "Link account": a password account has the provider's email.
  linkAccount,
}

/// The Google and Apple sign-in on Welcome, Sign in and Create account
/// (data-model "State transitions").
///
/// It never holds the provider's token: the pending sign-in is kept in the
/// `PendingSocialSignInStore`, so a Bloc observer can't log it.
@Freezed(toStringOverride: false)
sealed class SocialSignInState with _$SocialSignInState {
  /// Nothing is happening; the buttons are enabled.
  const factory SocialSignInState.idle() = SocialSignInIdle;

  /// The provider's sheet is open or its token is with the server. The
  /// tapped button shows a spinner and every other control is disabled
  /// (A.16).
  const factory SocialSignInState.inProgress(SocialProvider provider) =
      SocialSignInInProgress;

  /// The phone is offline, so nothing was started and the buttons are
  /// disabled with the offline banner (FR-009, A.22). A later tap checks
  /// again.
  const factory SocialSignInState.disabled() = SocialSignInDisabled;

  /// The student is signed in and [session] is saved. The page reports it to
  /// `AuthBloc`.
  const factory SocialSignInState.done(Session session) = SocialSignInDone;

  /// The server needs more from the student; the page opens the route of
  /// [step].
  const factory SocialSignInState.pending(SocialPendingStep step) =
      SocialSignInPending;

  /// The sign-in did not go through and the student is signed out of the
  /// provider. [provider] fills the `{provider}` of the message.
  /// [otherMethod] is set only with [SocialSignInError.otherAccountExists],
  /// when the phone can offer the method the student probably used.
  const factory SocialSignInState.error(
    SocialSignInError reason, {
    required SocialProvider provider,
    SocialProvider? otherMethod,
  }) = SocialSignInErrored;

  const SocialSignInState._();

  /// Whether a flow is running or has handed over to another screen, so a
  /// new one must not start.
  bool get isBusy => this is SocialSignInInProgress;

  /// Whether the screen's own controls are disabled (A.16): while a sign-in
  /// runs, and while the screen hands over after it (a signed-in session is
  /// on its way to the router, a pending one opens its screen).
  bool get locksForm =>
      this is SocialSignInInProgress ||
      this is SocialSignInDone ||
      this is SocialSignInPending;

  // A session is personal data (CLAUDE.md §7).
  @override
  String toString() => switch (this) {
    SocialSignInIdle() => 'SocialSignInState.idle',
    SocialSignInInProgress(:final provider) =>
      'SocialSignInState.inProgress(${provider.id})',
    SocialSignInDisabled() => 'SocialSignInState.disabled',
    SocialSignInDone() => 'SocialSignInState.done',
    SocialSignInPending(:final step) => 'SocialSignInState.pending($step)',
    SocialSignInErrored(:final reason) => 'SocialSignInState.error($reason)',
  };
}
