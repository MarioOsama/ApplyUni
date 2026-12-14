import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/entities/connect_provider.dart';
import 'package:apply_uni_app/features/auth/domain/entities/provider_sign_in_result.dart';

/// Opens the provider's sheet for Connect on Connected accounts (spec 009,
/// US9, FR-041): the first step, before the password.
///
/// A cancel or a failure signs the phone out of the provider; a sign-in is
/// handed back as a [ConnectGrant] and the provider stays signed in until the
/// connection ends (`ConnectProviderUseCase`) or is abandoned
/// (`DiscardSocialSignInUseCase`). Never throws.
class StartConnectProviderUseCase {
  /// Creates the use case.
  const StartConnectProviderUseCase(this._service);

  final SocialAuthService _service;

  /// The providers this phone offers: Google everywhere, Apple on iPhone.
  List<SocialProvider> get available => _service.available;

  /// Asks [provider] for a fresh ID token.
  Future<ConnectStartResult> call(SocialProvider provider) async {
    final signedIn = await _service.signIn(provider);
    switch (signedIn) {
      case SocialSignedIn():
        return ConnectStartReady(
          ConnectGrant(
            provider: signedIn.provider,
            idToken: signedIn.idToken,
            providerEmail: signedIn.hints.email,
          ),
        );
      case SocialCancelled():
        await _service.signOut();
        return const ConnectStartCancelled();
      case SocialFailed(:final reason):
        await _service.signOut();
        return ConnectStartFailed(switch (reason) {
          SocialFailureReason.network => SocialSignInFailure.network,
          SocialFailureReason.otherAccountExists =>
            SocialSignInFailure.otherAccountExists,
          SocialFailureReason.unavailable => SocialSignInFailure.unavailable,
          SocialFailureReason.unknown => SocialSignInFailure.unknown,
        });
    }
  }
}
