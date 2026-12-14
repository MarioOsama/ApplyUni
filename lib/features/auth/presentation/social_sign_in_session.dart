import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/pending_social_sign_in_store.dart';

export 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';

/// Holds at most one [PendingSocialSignIn] for the life of the app, in memory
/// only (spec 009, contracts/ui-routes.md "In-flow guard").
///
/// The "Complete your account", "Link account" and "Link existing" routes read
/// it, and redirect to Sign in when it is empty. It is cleared on success,
/// cancel, back out, sign-out and expiry; a restart empties it by nature.
///
/// As a [UserDataScope] it is cleared by `UserDataCleaner`.
class SocialSignInSession implements UserDataScope, PendingSocialSignInStore {
  PendingSocialSignIn? _pending;

  @override
  // ignore: a verb reads better than a setter at call sites.
  void set(PendingSocialSignIn pending) => _pending = pending;

  @override
  PendingSocialSignIn? peek() => _pending;

  @override
  PendingSocialSignIn? take() {
    final pending = _pending;
    _pending = null;
    return pending;
  }

  @override
  void clear() => _pending = null;

  @override
  Future<void> onSignedOut() async => clear();

  @override
  Future<void> onSessionExpired() async => clear();

  @override
  String toString() =>
      'SocialSignInSession(${_pending == null ? 'empty' : 'pending'})';
}
