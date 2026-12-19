import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';

/// Reads the Google or Apple sign-in that is waiting for the student to
/// finish it, for the screens that do so (spec 009, "Complete your account",
/// "Link account"). It leaves it in place.
class GetPendingSocialSignInUseCase {
  /// Creates the use case.
  const GetPendingSocialSignInUseCase(this._pending);

  final PendingSocialSignInStore _pending;

  /// The pending sign-in, or null when none waits.
  PendingSocialSignIn? call() => _pending.peek();
}
