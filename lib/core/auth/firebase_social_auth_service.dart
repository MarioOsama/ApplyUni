import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

// This is the only file that imports `firebase_auth` and `google_sign_in`
// (spec 009 rules). Everything else, tests included, goes through
// `SocialAuthService` or the two adapters below.

/// Which plugin raised a [SocialProviderException].
enum SocialErrorSource {
  /// The `google_sign_in` plugin.
  google,

  /// The `firebase_auth` plugin.
  firebase,
}

/// A plugin error reduced to its code, the only part that is safe to log.
///
/// The plugins' messages can carry the student's email (research R19), so the
/// adapters drop them and the service never sees them.
class SocialProviderException implements Exception {
  /// Creates the exception.
  const SocialProviderException(this.source, this.code);

  /// The plugin it came from.
  final SocialErrorSource source;

  /// The plugin's error code, for example `canceled` or
  /// `network-request-failed`.
  final String code;

  @override
  String toString() => 'SocialProviderException(${source.name}, $code)';
}

/// The user Firebase signed in, reduced to what the service needs.
class FirebaseSignInResult {
  /// Creates the result.
  const FirebaseSignInResult({
    required this.idToken,
    this.displayName,
    this.email,
    this.authorizationCode,
  });

  /// A fresh Firebase ID token.
  final String? idToken;

  /// The user's display name, when the provider gave one.
  final String? displayName;

  /// The user's email, when the provider gave one.
  final String? email;

  /// Apple's authorization code; null for Google.
  final String? authorizationCode;

  // Secrets and personal data stay out of any string that reaches a log.
  @override
  String toString() => 'FirebaseSignInResult(hidden)';
}

/// A thin wrapper around the `google_sign_in` plugin, so tests can fake it.
abstract interface class GoogleSignInAdapter {
  /// Prepares the plugin. The service calls it once per app run.
  Future<void> initialize();

  /// Shows the account chooser and returns the Google ID token, or null when
  /// Google gave none. Throws [SocialProviderException].
  Future<String?> authenticate();

  /// Signs out of Google. Throws [SocialProviderException].
  Future<void> signOut();
}

/// A thin wrapper around the `firebase_auth` plugin, so tests can fake it.
abstract interface class FirebaseAuthAdapter {
  /// Signs in with a Google ID token and returns the user with a fresh
  /// Firebase ID token. Throws [SocialProviderException].
  Future<FirebaseSignInResult> signInWithGoogle(String googleIdToken);

  /// Signs in with Apple's sheet and returns the user with a fresh Firebase
  /// ID token and Apple's authorization code. Throws
  /// [SocialProviderException].
  Future<FirebaseSignInResult> signInWithApple();

  /// Withdraws Apple's authorization. Throws [SocialProviderException].
  Future<void> revokeApple(String authorizationCode);

  /// Deletes the Firebase user the phone is signed in as. Throws
  /// [SocialProviderException], with the code `no-current-user` when nobody is
  /// signed in.
  Future<void> deleteCurrentUser();

  /// Signs out of Firebase. Throws [SocialProviderException].
  Future<void> signOut();
}

/// The Firebase-backed [SocialAuthService] (research R6, R7, R8, R18, R19).
class FirebaseSocialAuthService implements SocialAuthService {
  /// Creates the service.
  ///
  /// [google] and [firebase] default to the real plugins, which are touched
  /// only when a method runs, so building the service loads nothing.
  /// [platform] defaults to [defaultTargetPlatform].
  FirebaseSocialAuthService({
    required AppLogger logger,
    GoogleSignInAdapter? google,
    FirebaseAuthAdapter? firebase,
    TargetPlatform? platform,
  }) : _logger = logger,
       _google = google ?? const PluginGoogleSignInAdapter(),
       _firebase = firebase ?? const PluginFirebaseAuthAdapter(),
       _platform = platform;

  final AppLogger _logger;
  final GoogleSignInAdapter _google;
  final FirebaseAuthAdapter _firebase;
  final TargetPlatform? _platform;

  // The plugin must be initialised exactly once and awaited before any other
  // call; a failed attempt is forgotten so the next sign-in can retry.
  Future<void>? _googleInitialisation;

  @override
  List<SocialProvider> get available {
    final isIos = (_platform ?? defaultTargetPlatform) == TargetPlatform.iOS;
    return [SocialProvider.google, if (isIos) SocialProvider.apple];
  }

  @override
  Future<SocialSignInResult> signIn(SocialProvider provider) async {
    if (!available.contains(provider)) {
      return const SocialFailed(SocialFailureReason.unavailable);
    }
    try {
      final signedIn = switch (provider) {
        SocialProvider.google => await _signInWithGoogle(),
        SocialProvider.apple => await _firebase.signInWithApple(),
      };
      final idToken = signedIn.idToken;
      if (idToken == null || idToken.isEmpty) {
        _logWarning('Sign-in gave no ID token', provider, 'no-id-token');
        return const SocialFailed(SocialFailureReason.unknown);
      }
      return SocialSignedIn(
        provider: provider,
        idToken: idToken,
        hints: _hintsFrom(signedIn),
        appleAuthorizationCode: provider == SocialProvider.apple
            ? signedIn.authorizationCode
            : null,
      );
    } on SocialProviderException catch (e) {
      return _resultFor(e, provider);
    } on Object catch (e) {
      // Only the type: the object's own text can hold the email.
      _logWarning('Sign-in failed', provider, e.runtimeType.toString());
      return const SocialFailed(SocialFailureReason.unknown);
    }
  }

  Future<FirebaseSignInResult> _signInWithGoogle() async {
    await _ensureGoogleInitialised();
    final googleIdToken = await _google.authenticate();
    if (googleIdToken == null || googleIdToken.isEmpty) {
      throw const SocialProviderException(
        SocialErrorSource.google,
        'no-id-token',
      );
    }
    return _firebase.signInWithGoogle(googleIdToken);
  }

  Future<void> _ensureGoogleInitialised() async {
    final pending = _googleInitialisation ??= _google.initialize();
    try {
      await pending;
    } on Object {
      _googleInitialisation = null;
      rethrow;
    }
  }

  @override
  Future<bool> revokeApple(String authorizationCode) async {
    try {
      await _firebase.revokeApple(authorizationCode);
      return true;
    } on SocialProviderException catch (e) {
      _logWarning('Apple revoke failed', SocialProvider.apple, e.code);
    } on Object catch (e) {
      _logWarning(
        'Apple revoke failed',
        SocialProvider.apple,
        e.runtimeType.toString(),
      );
    }
    return false;
  }

  @override
  Future<bool> deleteSignedInUser() async {
    try {
      await _firebase.deleteCurrentUser();
      return true;
    } on SocialProviderException catch (e) {
      _logDeleteUserWarning(e.code);
    } on Object catch (e) {
      // Only the type: the object's own text can hold the email.
      _logDeleteUserWarning(e.runtimeType.toString());
    }
    return false;
  }

  @override
  Future<void> signOut() async {
    // Both are tried: a failure in one must not leave the other signed in.
    try {
      await _firebase.signOut();
    } on SocialProviderException catch (e) {
      _logSignOutWarning(e.code);
    } on Object catch (e) {
      _logSignOutWarning(e.runtimeType.toString());
    }
    try {
      await _google.signOut();
    } on SocialProviderException catch (e) {
      _logSignOutWarning(e.code);
    } on Object catch (e) {
      _logSignOutWarning(e.runtimeType.toString());
    }
  }

  void _logSignOutWarning(String code) =>
      _logger.warning('Social sign-out failed ($code)');

  void _logDeleteUserWarning(String code) =>
      _logger.warning('Firebase user deletion failed ($code)');

  void _logWarning(String what, SocialProvider provider, String code) =>
      _logger.warning('$what (${provider.id}, $code)');

  SocialSignInResult _resultFor(
    SocialProviderException e,
    SocialProvider provider,
  ) {
    final reason = _reasonFor(e);
    // Cancel is a normal outcome (FR-004): never logged above debug.
    if (reason == null) {
      _logger.debug('Sign-in cancelled (${provider.id})');
      return const SocialCancelled();
    }
    _logWarning('Sign-in failed', provider, e.code);
    return SocialFailed(reason);
  }

  /// Null means the student cancelled.
  static SocialFailureReason? _reasonFor(SocialProviderException e) {
    switch (e.source) {
      case SocialErrorSource.google:
        return switch (e.code) {
          'canceled' => null,
          // No Play services or credential provider, no screen to show, or
          // the Google client is not configured: nothing to retry.
          'providerConfigurationError' ||
          'clientConfigurationError' ||
          'uiUnavailable' => SocialFailureReason.unavailable,
          _ => SocialFailureReason.unknown,
        };
      case SocialErrorSource.firebase:
        return switch (e.code) {
          // Apple's sheet says `canceled`; Firebase's web flow says
          // `web-context-canceled`.
          'canceled' ||
          'cancelled' ||
          'web-context-canceled' ||
          'popup-closed-by-user' => null,
          'network-request-failed' => SocialFailureReason.network,
          // R8: Firebase refuses a second provider for the same email.
          'account-exists-with-different-credential' =>
            SocialFailureReason.otherAccountExists,
          // The provider is not enabled in the Firebase project, or the
          // platform can't run it.
          'operation-not-allowed' ||
          'unsupported-platform' ||
          'missing-client-identifier' => SocialFailureReason.unavailable,
          _ => SocialFailureReason.unknown,
        };
    }
  }

  static ProviderHints _hintsFrom(FirebaseSignInResult user) {
    final name = user.displayName?.trim() ?? '';
    final space = name.indexOf(' ');
    final first = space < 0 ? name : name.substring(0, space);
    final last = space < 0 ? '' : name.substring(space + 1).trim();
    final email = user.email?.trim() ?? '';
    return ProviderHints(
      firstName: first.isEmpty ? null : first,
      lastName: last.isEmpty ? null : last,
      email: email.isEmpty ? null : email,
    );
  }
}

/// The real `google_sign_in` plugin behind [GoogleSignInAdapter].
class PluginGoogleSignInAdapter implements GoogleSignInAdapter {
  /// Creates the adapter.
  const PluginGoogleSignInAdapter();

  @override
  Future<void> initialize() {
    // No `serverClientId` is passed, on purpose (spec 009 R6). The
    // google_sign_in_android 7.2.11 plugin reads the `default_web_client_id`
    // string that the Google services Gradle plugin generates from the
    // flavor's google-services.json (its web client, type 3;
    // GoogleSignInPlugin.java, getGoogleServicesJsonServerClientId;
    // google_sign_in_android.dart, init). iOS reads CLIENT_ID from the
    // flavor's GoogleService-Info.plist. Works on dev (checked on a device,
    // 009 T089); prod's files carry both since 2026-12-17.
    return _guard(GoogleSignIn.instance.initialize);
  }

  @override
  Future<String?> authenticate() async {
    final account = await _guard(GoogleSignIn.instance.authenticate);
    return account.authentication.idToken;
  }

  @override
  Future<void> signOut() => _guard(GoogleSignIn.instance.signOut);

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on GoogleSignInException catch (e) {
      throw SocialProviderException(SocialErrorSource.google, e.code.name);
    }
  }
}

/// The real `firebase_auth` plugin behind [FirebaseAuthAdapter].
class PluginFirebaseAuthAdapter implements FirebaseAuthAdapter {
  /// Creates the adapter.
  const PluginFirebaseAuthAdapter();

  @override
  Future<FirebaseSignInResult> signInWithGoogle(String googleIdToken) {
    return _guard(() async {
      final credential = GoogleAuthProvider.credential(idToken: googleIdToken);
      final result = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      return _resultOf(result);
    });
  }

  @override
  Future<FirebaseSignInResult> signInWithApple() {
    return _guard(() async {
      final provider = AppleAuthProvider()
        ..addScope('email')
        ..addScope('name');
      final result = await FirebaseAuth.instance.signInWithProvider(provider);
      return _resultOf(result);
    });
  }

  @override
  Future<void> revokeApple(String authorizationCode) => _guard(
    () => FirebaseAuth.instance.revokeTokenWithAuthorizationCode(
      authorizationCode,
    ),
  );

  @override
  Future<void> deleteCurrentUser() => _guard(() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const SocialProviderException(
        SocialErrorSource.firebase,
        'no-current-user',
      );
    }
    await user.delete();
  });

  @override
  Future<void> signOut() => _guard(FirebaseAuth.instance.signOut);

  Future<FirebaseSignInResult> _resultOf(UserCredential result) async {
    final user = result.user;
    // `true` forces a refresh: the server must get a token that is new, and
    // under five minutes old for the deletion re-check (FR-026).
    final idToken = await user?.getIdToken(true);
    return FirebaseSignInResult(
      idToken: idToken,
      displayName: user?.displayName,
      email: user?.email,
      authorizationCode: result.additionalUserInfo?.authorizationCode,
    );
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on FirebaseAuthException catch (e) {
      throw SocialProviderException(SocialErrorSource.firebase, e.code);
    }
  }
}
