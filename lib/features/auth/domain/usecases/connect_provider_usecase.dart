import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/social_auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What the student typed in the connect sheet, with the sign-in it links.
class ConnectProviderParams extends Equatable {
  /// Creates the params.
  const ConnectProviderParams({required this.grant, required this.password});

  /// The provider sign-in made just before.
  final ConnectGrant grant;

  /// The ApplyUni password, exactly as typed.
  final String password;

  @override
  List<Object?> get props => [grant, password];

  // Both are secrets (FR-062).
  @override
  String toString() => 'ConnectProviderParams(…)';
}

/// Links the provider sign-in of a [ConnectGrant] to the signed-in student's
/// account (spec 009, US9, FR-041 to FR-043).
///
/// It keeps the device's attempt count with Change password's and Delete
/// account's, not Sign in's (the plan's Storage): a wrong password counts one
/// failure, and a connection clears the count.
///
/// The phone signs out of the provider after every end of the connection:
/// connected (or already connected), the provider's account used by another
/// user, a refused token. It does not after a wrong password or a failure,
/// because the sheet stays open and tries again with the same token; the
/// cubit signs out (`DiscardSocialSignInUseCase`) when the sheet closes.
/// Unlike a sign-in, it never touches guest mode.
class ConnectProviderUseCase
    implements UseCase<LinkOutcome, ConnectProviderParams> {
  /// Creates the use case. [now] is the clock a failure is recorded at.
  const ConnectProviderUseCase(
    this._repository,
    this._preferences,
    this._service, {
    required this.now,
  });

  final SocialAuthRepository _repository;
  final AuthPreferencesRepository _preferences;
  final SocialAuthService _service;

  /// The current time.
  final DateTime Function() now;

  @override
  Future<Either<Failure, LinkOutcome>> call(
    ConnectProviderParams params,
  ) async {
    final grant = params.grant;
    final result = await _repository.connect(
      provider: grant.provider,
      idToken: grant.idToken,
      password: params.password,
      providerEmail: grant.providerEmail,
    );
    switch (result) {
      case Right(value: LinkSignedIn() || LinkAlreadyLinked()):
        await _preferences.clearChangeAttempts();
        await _service.signOut();
      case Right(value: LinkWrongPassword()):
        await _preferences.recordChangeFailure(now());
      case Right(value: LinkLinkedElsewhere() || LinkRefused()):
        await _service.signOut();
      case Left():
        break;
    }
    return result;
  }
}
