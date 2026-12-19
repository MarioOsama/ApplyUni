import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';

/// Gives up the waiting Google or Apple sign-in: back from "Complete your
/// account" or "Link account" (spec 009 FR-016). Nothing was created, so it
/// only drops the pending sign-in and signs out of the provider.
///
/// Never throws: the service swallows its own errors.
class DiscardSocialSignInUseCase {
  /// Creates the use case.
  const DiscardSocialSignInUseCase(this._pending, this._service);

  final PendingSocialSignInStore _pending;
  final SocialAuthService _service;

  /// Drops the pending sign-in and signs out of the provider.
  Future<void> call() async {
    _pending.clear();
    await _service.signOut();
  }
}
