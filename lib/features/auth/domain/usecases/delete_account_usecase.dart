import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account.dart';
import 'package:apply_uni_app/features/auth/domain/entities/delete_account_result.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// How the student proves it is them on Confirm it's you.
enum DeleteAccountMethod {
  /// The account's password (AD.3).
  password,

  /// The password, then a fresh Apple sign-in (AD.5b).
  passwordAndApple,

  /// A fresh sign-in with a provider (AD.5).
  provider,
}

/// The input of a deletion.
class DeleteAccountParams extends Equatable {
  /// Proves with the [password] alone.
  const DeleteAccountParams.password(String this.password)
    : method = DeleteAccountMethod.password,
      provider = null;

  /// Proves with the [password], then signs in with Apple.
  const DeleteAccountParams.passwordAndApple(String this.password)
    : method = DeleteAccountMethod.passwordAndApple,
      provider = SocialProvider.apple;

  /// Proves with a fresh sign-in with [provider].
  const DeleteAccountParams.provider(SocialProvider this.provider)
    : method = DeleteAccountMethod.provider,
      password = null;

  /// How the student proves it.
  final DeleteAccountMethod method;

  /// The typed password, or null for a provider proof.
  final String? password;

  /// The provider to sign in with, or null for a password proof.
  final SocialProvider? provider;

  @override
  List<Object?> get props => [method, password, provider];

  // The password is a secret (FR-062).
  @override
  String toString() => 'DeleteAccountParams(${method.name})';
}

/// Deletes the signed-in student's account (spec 009, US4, FR-026 to
/// FR-030).
///
/// - A provider proof asks the provider for a fresh token right before the
///   request, so it is under 5 minutes old (FR-026). The Apple step of
///   AD.5b comes after the password was typed and before the request (R7).
/// - A closed sheet is [DeleteAccountCancelled], with nothing sent.
/// - The phone signs out of the provider after every outcome but a deletion
///   (which the repository finishes itself): a refused password or account,
///   a failure, a cancel.
/// - It keeps the change-password count, which deletion shares with Change
///   password and not with Sign in (the plan's Storage): a wrong password
///   counts one failure, a deletion clears the count (as a sign-out does).
class DeleteAccountUseCase
    implements UseCase<DeleteAccountResult, DeleteAccountParams> {
  /// Creates the use case. [now] is the clock a failure is recorded at.
  const DeleteAccountUseCase(
    this._auth,
    this._preferences,
    this._service, {
    required this.now,
  });

  final AuthRepository _auth;
  final AuthPreferencesRepository _preferences;
  final SocialAuthService _service;

  /// The current time.
  final DateTime Function() now;

  /// The providers this phone offers.
  List<SocialProvider> get available => _service.available;

  @override
  Future<Either<Failure, DeleteAccountResult>> call(
    DeleteAccountParams params,
  ) async {
    final provider = params.provider;
    final password = params.password;
    final DeleteAccountProof proof;
    var signedInWithProvider = false;
    if (params.method == DeleteAccountMethod.password && password != null) {
      proof = DeleteWithPassword(password);
    } else if (provider != null) {
      final signedIn = await _service.signIn(provider);
      switch (signedIn) {
        case SocialCancelled():
          await _service.signOut();
          return const Right(DeleteAccountCancelled());
        case SocialFailed(:final reason):
          await _service.signOut();
          return Right(DeleteAccountProviderFailed(_failureOf(reason)));
        case SocialSignedIn():
          signedInWithProvider = true;
          proof = password == null
              ? DeleteWithProvider(
                  provider: signedIn.provider,
                  idToken: signedIn.idToken,
                  appleCode: signedIn.appleAuthorizationCode,
                )
              : DeleteWithPasswordAndApple(
                  password: password,
                  appleCode: signedIn.appleAuthorizationCode,
                );
      }
    } else {
      return const Left(Failure.unknown());
    }

    final result = await _auth.deleteAccount(proof);
    switch (result) {
      case Right(value: DeleteAccountOutcome.deleted):
        await _preferences.clearChangeAttempts();
        return const Right(DeleteAccountDone());
      case Right(value: DeleteAccountOutcome.wrongPassword):
        await _preferences.recordChangeFailure(now());
        if (signedInWithProvider) await _service.signOut();
        return const Right(DeleteAccountWrongPassword());
      case Right(value: DeleteAccountOutcome.wrongAccount):
        await _service.signOut();
        return const Right(DeleteAccountWrongAccount());
      case Left(value: final failure):
        if (signedInWithProvider) await _service.signOut();
        return Left(failure);
    }
  }

  static SocialSignInFailure _failureOf(SocialFailureReason reason) =>
      switch (reason) {
        SocialFailureReason.network => SocialSignInFailure.network,
        SocialFailureReason.otherAccountExists =>
          SocialSignInFailure.otherAccountExists,
        SocialFailureReason.unavailable => SocialSignInFailure.unavailable,
        SocialFailureReason.unknown => SocialSignInFailure.unknown,
      };
}
