import 'package:equatable/equatable.dart';

/// A social provider the phone can remember for an account (spec 009,
/// research R4).
///
/// A domain enum with the Firebase provider ids as its wire form, so the
/// domain needs no Firebase or `core/auth` type. The data layer stores
/// [providerId].
enum KnownProvider {
  /// Google (`google.com`).
  google('google.com'),

  /// Apple (`apple.com`).
  apple('apple.com');

  const KnownProvider(this.providerId);

  /// The Firebase provider id stored in the record.
  final String providerId;

  /// The provider with [id], or `null` for an id this version doesn't know.
  static KnownProvider? fromProviderId(String id) {
    for (final provider in values) {
      if (provider.providerId == id) return provider;
    }
    return null;
  }
}

/// How the signed-in student can sign in, for the chips on Profile and the
/// rows of Connected accounts (spec 009, data-model "KnownSignInMethods").
class SignInMethods extends Equatable {
  /// Creates a [SignInMethods].
  const SignInMethods({
    this.password = true,
    this.google = false,
    this.apple = false,
  });

  /// Whether the account has a password (the session's `hasPassword`).
  final bool password;

  /// Whether this phone has seen the account sign in with Google.
  final bool google;

  /// Whether this phone has seen the account sign in with Apple.
  final bool apple;

  /// Whether [provider] is known for the account.
  bool has(KnownProvider provider) => switch (provider) {
    KnownProvider.google => google,
    KnownProvider.apple => apple,
  };

  @override
  List<Object?> get props => [password, google, apple];
}
