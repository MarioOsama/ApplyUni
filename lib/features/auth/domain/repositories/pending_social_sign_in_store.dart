import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';

/// Holds the one Google or Apple sign-in that is waiting for the student to
/// finish it (spec 009, contracts/ui-routes.md "In-flow guard").
///
/// Memory only: a restart empties it, and sign-out and expiry clear it. The
/// token inside is a secret, so nothing persists or logs it.
abstract interface class PendingSocialSignInStore {
  /// Keeps [pending], replacing any earlier one.
  void set(PendingSocialSignIn pending);

  /// The pending sign-in, left in place, or `null`.
  PendingSocialSignIn? peek();

  /// The pending sign-in, which is cleared by the call, or `null`.
  PendingSocialSignIn? take();

  /// Drops the pending sign-in.
  void clear();
}
