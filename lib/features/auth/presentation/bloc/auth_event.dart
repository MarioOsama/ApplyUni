import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_event.freezed.dart';

/// What can change the app's session (data-model §7).
@Freezed(toStringOverride: false)
sealed class AuthEvent with _$AuthEvent {
  /// Sign in succeeded with [session], already saved.
  const factory AuthEvent.signedIn(Session session) = AuthSignedIn;

  /// Create account and its sign-in succeeded with [session], already
  /// saved.
  const factory AuthEvent.accountCreated(Session session) = AuthAccountCreated;

  /// The account with [email] was created but its sign-in failed.
  const factory AuthEvent.createdButSignInFailed(String email) =
      AuthCreatedButSignInFailed;

  /// The password of the account with [email] was reset, but signing in
  /// with it failed, or the app doesn't keep that sign-in (spec 004
  /// FR-019, FR-027).
  const factory AuthEvent.passwordResetButSignInFailed(String email) =
      AuthPasswordResetButSignInFailed;

  /// The student moved on from Account created.
  const factory AuthEvent.welcomeAcknowledged() = AuthWelcomeAcknowledged;

  /// Sign in took the session-expired or account-created notice (or Welcome
  /// took the account-deleted one), so the next screen opens without it.
  const factory AuthEvent.signInNoticeShown() = AuthSignInNoticeShown;

  /// The student tapped "Continue as guest" (FR-030).
  const factory AuthEvent.guestRequested() = AuthGuestRequested;

  /// The student confirmed signing out (A.12).
  const factory AuthEvent.signOutRequested() = AuthSignOutRequested;

  /// The account was deleted on the server and the device is already
  /// cleaned up (spec 009, US4): the session ends with no logout request,
  /// and Welcome shows the confirmation.
  const factory AuthEvent.accountDeleted() = AuthAccountDeleted;

  /// The server rejected the current session. Internal: `AuthBloc` adds it
  /// from the expiry stream; pages never send it.
  const factory AuthEvent.sessionExpired() = AuthSessionExpired;

  // Lets the variants extend this class, so they inherit toString.
  const AuthEvent._();

  // Sessions and emails are secrets and personal data (FR-037).
  @override
  String toString() => switch (this) {
    AuthSignedIn() => 'AuthEvent.signedIn(…)',
    AuthAccountCreated() => 'AuthEvent.accountCreated(…)',
    AuthCreatedButSignInFailed() => 'AuthEvent.createdButSignInFailed(…)',
    AuthPasswordResetButSignInFailed() =>
      'AuthEvent.passwordResetButSignInFailed(…)',
    AuthWelcomeAcknowledged() => 'AuthEvent.welcomeAcknowledged()',
    AuthSignInNoticeShown() => 'AuthEvent.signInNoticeShown()',
    AuthGuestRequested() => 'AuthEvent.guestRequested()',
    AuthSignOutRequested() => 'AuthEvent.signOutRequested()',
    AuthAccountDeleted() => 'AuthEvent.accountDeleted()',
    AuthSessionExpired() => 'AuthEvent.sessionExpired()',
  };
}
