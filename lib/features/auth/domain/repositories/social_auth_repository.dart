import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:fpdart/fpdart.dart';

/// Google and Apple sign-in against the server: signing in with a provider's
/// ID token, completing an account, and linking to a password account (spec
/// 009, contracts/account-api.md).
///
/// No method throws. A reply the server gave is an outcome on the right;
/// transport problems and field errors are core `Failure`s on the left.
abstract interface class SocialAuthRepository {
  /// Sends [idToken], the fresh Firebase ID token of a sign-in with
  /// [provider], to `Auth/social-login`.
  ///
  /// Carries this phone's push address under spec 008's rules. A
  /// [SocialLoginSignedIn] has saved the session and added [provider] to the
  /// phone's record of the account's sign-in methods.
  Future<Either<Failure, SocialLoginOutcome>> socialLogin(
    SocialProvider provider,
    String idToken,
  );

  /// Creates a student account from the provider sign-in (`Auth/create` with
  /// [idToken] and no password). The reply signs the student in, so an
  /// [AccountCompleted] has saved the session and added [provider] to the
  /// phone's record.
  ///
  /// [email] is the provider's or the one the student typed; it is sent in
  /// lower case. The push address goes along under spec 008's rules. When the
  /// server says the provider account is registered already, it signs in with
  /// the same token and answers with that result.
  Future<Either<Failure, CompleteAccountOutcome>> completeAccount({
    required SocialProvider provider,
    required String idToken,
    required String firstName,
    required String lastName,
    required String email,
    required String phoneE164,
  });

  /// Links [provider] to the password account of the sign-in, with that
  /// account's [password], and signs in (`Auth/social-link`, no bearer).
  /// [email] is sent only when the account's email is not the one the
  /// provider's token carries (A.23's typed one), since the server finds the
  /// account by the token's email otherwise.
  ///
  /// A [LinkSignedIn] has saved the session, carried this phone's push
  /// address under spec 008's rules, and added [provider] to the phone's
  /// record. A repeated link answers as a sign-in too.
  Future<Either<Failure, LinkOutcome>> link({
    required SocialProvider provider,
    required String idToken,
    required String password,
    String? email,
  });

  /// Links [provider] to the signed-in student's account with the
  /// session's bearer token (Connected accounts, spec 009 US9), proving it
  /// with that account's [password].
  ///
  /// The account's own email is read from the session. [providerEmail] is the
  /// one the provider's token carries, when the provider shared one: the
  /// account's email is sent only when it differs (or none was shared).
  ///
  /// Partly PROVISIONAL (spec 009 R2, Connect with a session): "linked to
  /// another user" is captured and the 200 was checked on the device; "already
  /// linked to this account" is not captured. It is mapped as [link] is. A
  /// [LinkSignedIn] has replaced the session with the reply's and added
  /// [provider] to the phone's record; so has a [LinkAlreadyLinked]. No push
  /// address is sent. Without a session it answers `Failure.unauthorized`.
  Future<Either<Failure, LinkOutcome>> connect({
    required SocialProvider provider,
    required String idToken,
    required String password,
    String? providerEmail,
  });
}
