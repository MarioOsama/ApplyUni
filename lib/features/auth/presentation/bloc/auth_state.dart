import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

/// Why the student is signed out, for the banner on Sign in (or the toast on
/// Welcome, for [accountDeleted]).
enum UnauthReason {
  /// No reason to show: a first launch, or a cold start with no session.
  none,

  /// The student signed out.
  signedOut,

  /// The server ended the session (FR-020).
  expired,

  /// The account was created but its sign-in failed (research R3).
  accountCreated,

  /// The password was reset but the sign-in with it failed (spec 004
  /// FR-019).
  passwordReset,

  /// The student deleted their account (spec 009): Welcome opens and says
  /// so once, instead of Sign in.
  accountDeleted,
}

/// The app's session, held by the global `AuthBloc` (data-model §7).
///
/// The router's guard reads it to decide where each location leads.
@Freezed(toStringOverride: false)
sealed class AuthState with _$AuthState {
  /// No session. [prefillEmail] is set only with
  /// [UnauthReason.accountCreated] and [UnauthReason.passwordReset], and
  /// lives in memory only.
  const factory AuthState.unauthenticated({
    @Default(UnauthReason.none) UnauthReason reason,
    String? prefillEmail,
  }) = Unauthenticated;

  /// Browsing without an account.
  const factory AuthState.guest() = Guest;

  /// Signed in as [student].
  ///
  /// [isNewAccount] keeps Account created on screen until the student
  /// moves on. [returnAllowed] is false when a different student signed in
  /// after an expiry, so the last student's screen isn't reopened (FR-028).
  const factory AuthState.authenticated({
    required Student student,
    @Default(false) bool isNewAccount,
    @Default(true) bool returnAllowed,
  }) = Authenticated;

  const AuthState._();

  /// Whether a student is signed in.
  bool get isSignedIn => this is Authenticated;

  /// Whether the app is in guest mode.
  bool get isGuest => this is Guest;

  /// The signed-in student, or `null`.
  Student? get student => switch (this) {
    Authenticated(:final student) => student,
    Unauthenticated() || Guest() => null,
  };

  // The email and the student are personal data (FR-037); the rest is not.
  @override
  String toString() => switch (this) {
    Unauthenticated(:final reason) => 'AuthState.unauthenticated($reason)',
    Guest() => 'AuthState.guest()',
    Authenticated(:final isNewAccount, :final returnAllowed) =>
      'AuthState.authenticated(isNewAccount: $isNewAccount, '
          'returnAllowed: $returnAllowed)',
  };
}
