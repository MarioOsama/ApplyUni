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

/// What the student confirmed on Complete your account.
class CompleteSocialAccountParams extends Equatable {
  /// Creates the params.
  const CompleteSocialAccountParams({
    required this.firstName,
    required this.lastName,
    required this.phoneE164,
    this.email,
  });

  /// The first name, trimmed.
  final String firstName;

  /// The last name, trimmed.
  final String lastName;

  /// The phone number in E.164 form.
  final String phoneE164;

  /// The email the student typed, used only when the provider shared none
  /// (spec 009 FR-017); null otherwise.
  final String? email;

  @override
  List<Object?> get props => [firstName, lastName, phoneE164, email];

  // Every field is personal data (FR-037).
  @override
  String toString() => 'CompleteSocialAccountParams(…)';
}

/// Creates the student account of the pending provider sign-in (spec 009,
/// US2, FR-012).
///
/// - Created: the student leaves guest mode, the pending sign-in is dropped,
///   and the phone signs out of the provider, since the app keeps its own
///   session (FR-008).
/// - The email already has an account: the pending sign-in becomes a link
///   one, with the token kept, for Link account.
/// - Anything else leaves the pending sign-in as it was, so the form can try
///   again or ask for a fresh token.
///
/// Without a pending sign-in that needs an account, or without any email, it
/// answers an unknown failure and sends nothing.
class CompleteSocialAccountUseCase
    implements UseCase<CompleteAccountOutcome, CompleteSocialAccountParams> {
  /// Creates the use case.
  const CompleteSocialAccountUseCase(
    this._repository,
    this._preferences,
    this._pending,
    this._service,
  );

  final SocialAuthRepository _repository;
  final AuthPreferencesRepository _preferences;
  final PendingSocialSignInStore _pending;
  final SocialAuthService _service;

  @override
  Future<Either<Failure, CompleteAccountOutcome>> call(
    CompleteSocialAccountParams params,
  ) async {
    final pending = _pending.peek();
    if (pending == null || pending.outcome is! PendingNeedsAccount) {
      return const Left(Failure.unknown());
    }
    final provided = pending.hints.email?.trim() ?? '';
    final email = provided.isNotEmpty ? provided : params.email?.trim() ?? '';
    if (email.isEmpty) return const Left(Failure.unknown());

    final result = await _repository.completeAccount(
      provider: pending.provider,
      idToken: pending.idToken,
      firstName: params.firstName,
      lastName: params.lastName,
      email: email,
      phoneE164: params.phoneE164,
    );
    switch (result) {
      case Right(value: AccountCompleted()):
        // A new session ends guest mode, as a password sign-up does.
        await _preferences.leaveGuestMode();
        _pending.clear();
        await _service.signOut();
      case Right(value: CompleteEmailTaken()):
        _pending.set(
          PendingSocialSignIn(
            provider: pending.provider,
            idToken: pending.idToken,
            outcome: PendingNeedsLink(email.toLowerCase()),
            hints: pending.hints,
            returnTo: pending.returnTo,
            appleAuthorizationCode: pending.appleAuthorizationCode,
          ),
        );
      case Right() || Left():
        break;
    }
    return result;
  }
}
