import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// The input of a provider sign-in.
class SocialSignInParams extends Equatable {
  /// Creates the params.
  const SocialSignInParams({
    required this.provider,
    this.returnTo,
    this.chooseAnother = false,
  });

  /// The provider whose button was tapped.
  final SocialProvider provider;

  /// Where a guest goes after signing in (their `from`), kept with the
  /// pending sign-in so the later screens can honour it.
  final String? returnTo;

  /// Whether to sign out of the provider first, so its sheet asks which
  /// account to use instead of reusing the last one: "Not you? Use another
  /// account" (spec 009 FR-015).
  final bool chooseAnother;

  @override
  List<Object?> get props => [provider, returnTo, chooseAnother];
}

/// Signs the student in with Google or Apple (spec 009, US1).
///
/// 1. Opens the provider's sheet; a cancel sends nothing.
/// 2. Sends the fresh ID token to the server.
/// 3. Signs out of the provider after every outcome but the two that wait
///    for the student: "Complete your account" and "Link account" still need
///    the provider's session, and the token stays in memory for them
///    (FR-008).
/// 4. For those two, keeps the pending sign-in.
///
/// Every failure is a [ProviderFailed] result, so this never returns a
/// `Left` and never throws.
class SocialSignInUseCase {
  /// Creates the use case.
  const SocialSignInUseCase(
    this._service,
    this._repository,
    this._preferences,
    this._pending,
  );

  final SocialAuthService _service;
  final SocialAuthRepository _repository;
  final AuthPreferencesRepository _preferences;
  final PendingSocialSignInStore _pending;

  /// The providers this phone offers.
  List<SocialProvider> get available => _service.available;

  /// Runs the sign-in for [params].
  Future<ProviderSignInResult> call(SocialSignInParams params) async {
    if (params.chooseAnother) await _service.signOut();
    final signedIn = await _service.signIn(params.provider);
    switch (signedIn) {
      case SocialCancelled():
        await _service.signOut();
        return const ProviderCancelled();
      case SocialFailed(:final reason):
        await _service.signOut();
        return ProviderFailed(_failureOf(reason));
      case SocialSignedIn():
        return _sendToServer(signedIn, params);
    }
  }

  Future<ProviderSignInResult> _sendToServer(
    SocialSignedIn signedIn,
    SocialSignInParams params,
  ) async {
    final result = await _repository.socialLogin(
      signedIn.provider,
      signedIn.idToken,
    );
    switch (result) {
      case Right(value: SocialLoginSignedIn(:final session)):
        // A new session ends guest mode, as a password sign-in does. The
        // password attempt count isn't touched: this isn't a password.
        await _preferences.leaveGuestMode();
        await _service.signOut();
        return ProviderSignedIn(session);
      case Right(value: SocialLoginNeedsAccount(:final hints)):
        _pending.set(
          PendingSocialSignIn(
            provider: signedIn.provider,
            idToken: signedIn.idToken,
            outcome: const PendingNeedsAccount(),
            hints: _merged(hints, signedIn.hints),
            returnTo: params.returnTo,
            appleAuthorizationCode: signedIn.appleAuthorizationCode,
          ),
        );
        return const ProviderNeedsAccount();
      case Right(value: SocialLoginNeedsLink(:final email)):
        _pending.set(
          PendingSocialSignIn(
            provider: signedIn.provider,
            idToken: signedIn.idToken,
            outcome: PendingNeedsLink(email),
            hints: signedIn.hints,
            returnTo: params.returnTo,
            appleAuthorizationCode: signedIn.appleAuthorizationCode,
          ),
        );
        return const ProviderNeedsLink();
      case Right(value: SocialLoginRefused()):
        await _service.signOut();
        return const ProviderFailed(SocialSignInFailure.refused);
      case Right(value: SocialLoginStudentsOnly()):
        await _service.signOut();
        return const ProviderFailed(SocialSignInFailure.studentsOnly);
      case Left(value: final failure):
        await _service.signOut();
        return ProviderFailed(_failureOfServer(failure));
    }
  }

  /// What the server read from the token wins, and what the provider said
  /// fills the gaps: Apple sends a name on the first sign-in only.
  static ProviderHints _merged(
    ProviderHints server,
    ProviderHints provider,
  ) => ProviderHints(
    firstName: _firstFilled(server.firstName, provider.firstName),
    lastName: _firstFilled(server.lastName, provider.lastName),
    email: _firstFilled(server.email, provider.email),
  );

  static String? _firstFilled(String? first, String? second) =>
      first != null && first.trim().isNotEmpty ? first : second;

  static SocialSignInFailure _failureOf(SocialFailureReason reason) =>
      switch (reason) {
        SocialFailureReason.network => SocialSignInFailure.network,
        SocialFailureReason.otherAccountExists =>
          SocialSignInFailure.otherAccountExists,
        SocialFailureReason.unavailable => SocialSignInFailure.unavailable,
        SocialFailureReason.unknown => SocialSignInFailure.unknown,
      };

  static SocialSignInFailure _failureOfServer(Failure failure) =>
      switch (failure) {
        NetworkFailure() => SocialSignInFailure.network,
        TimeoutFailure() => SocialSignInFailure.timeout,
        ServerFailure() ||
        ValidationFailure() ||
        UnauthorizedFailure() => SocialSignInFailure.server,
        CacheFailure() || UnknownFailure() => SocialSignInFailure.unknown,
      };
}
