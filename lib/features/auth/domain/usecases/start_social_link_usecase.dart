import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';

/// Turns the pending sign-in that needs an account into one that links to an
/// existing account, keeping its token: "Link it instead" on Complete your
/// account (spec 009, FR-013), whose link step then takes over.
class StartSocialLinkUseCase {
  /// Creates the use case.
  const StartSocialLinkUseCase(this._pending);

  final PendingSocialSignInStore _pending;

  /// Replaces the pending sign-in by its link variant, naming [email], the
  /// one the account is believed to have (the provider's or the typed one).
  ///
  /// Returns false, changing nothing, when no pending sign-in waits.
  bool call(String email) {
    final pending = _pending.peek();
    if (pending == null) return false;
    _pending.set(
      PendingSocialSignIn(
        provider: pending.provider,
        idToken: pending.idToken,
        outcome: PendingNeedsLink(email.trim().toLowerCase()),
        hints: pending.hints,
        returnTo: pending.returnTo,
        appleAuthorizationCode: pending.appleAuthorizationCode,
      ),
    );
    return true;
  }
}
