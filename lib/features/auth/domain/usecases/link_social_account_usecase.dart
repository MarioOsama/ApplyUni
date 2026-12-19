import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What the student typed on Link account or Link your existing account.
class LinkSocialAccountParams extends Equatable {
  /// Creates the params.
  const LinkSocialAccountParams({required this.password, this.email});

  /// The account's password, exactly as typed.
  final String password;

  /// The account's email as the student typed it (A.23), or null on Link
  /// account, where the account is the one the server named.
  final String? email;

  @override
  List<Object?> get props => [password, email];

  // Both are personal data (FR-037).
  @override
  String toString() => 'LinkSocialAccountParams(…)';
}

/// Links the pending provider sign-in to the student's password account and
/// signs them in (spec 009, US3, FR-018 to FR-023).
///
/// It keeps the device's attempt count with the sign-in's own, so the 5
/// wrong passwords in a row and the 30-second wait are the ones of Sign in
/// (clarify; the plan's "Wrong-password waits share existing counters"):
///
/// - Linked: the student leaves guest mode, the count is cleared, the
///   pending sign-in is dropped and the phone signs out of the provider,
///   since the app keeps its own session (FR-008).
/// - A wrong password counts one failure.
/// - Anything else changes nothing and leaves the pending sign-in as it was,
///   so the form can try again or ask the provider for a fresh token.
///
/// Without a pending sign-in that needs a link it answers an unknown failure
/// and sends nothing.
class LinkSocialAccountUseCase
    implements UseCase<LinkOutcome, LinkSocialAccountParams> {
  /// Creates the use case. [now] is the clock a failure is recorded at.
  const LinkSocialAccountUseCase(
    this._repository,
    this._preferences,
    this._pending,
    this._service, {
    required this.now,
  });

  final SocialAuthRepository _repository;
  final AuthPreferencesRepository _preferences;
  final PendingSocialSignInStore _pending;
  final SocialAuthService _service;

  /// The current time.
  final DateTime Function() now;

  @override
  Future<Either<Failure, LinkOutcome>> call(
    LinkSocialAccountParams params,
  ) async {
    final pending = _pending.peek();
    final outcome = pending?.outcome;
    if (pending == null || outcome is! PendingNeedsLink) {
      return const Left(Failure.unknown());
    }

    final result = await _repository.link(
      provider: pending.provider,
      idToken: pending.idToken,
      password: params.password,
      email: _emailToSend(params, outcome, pending),
    );
    switch (result) {
      case Right(value: LinkSignedIn()):
        await _preferences.leaveGuestMode();
        await _preferences.clearAttempts();
        _pending.clear();
        await _service.signOut();
      case Right(value: LinkWrongPassword()):
        await _preferences.recordFailure(now());
      case Right() || Left():
        break;
    }
    return result;
  }

  // The server finds the account by the token's email unless one is sent. So
  // the typed email goes along, and so does the one Complete your account
  // asked for when the provider shared none, or the account's own when it
  // differs from the token's.
  static String? _emailToSend(
    LinkSocialAccountParams params,
    PendingNeedsLink outcome,
    PendingSocialSignIn pending,
  ) {
    final typed = params.email?.trim();
    if (typed != null && typed.isNotEmpty) return typed.toLowerCase();
    final named = outcome.email.trim().toLowerCase();
    final shared = pending.hints.email?.trim().toLowerCase();
    return named.isNotEmpty && named != shared ? named : null;
  }
}
