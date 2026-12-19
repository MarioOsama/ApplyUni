import 'package:apply_uni_app/core/auth/social_auth_service.dart';

/// The provider's brand name as screens print it.
extension SocialProviderName on SocialProvider {
  /// "Google" or "Apple": always in Latin letters, in every language, as the
  /// providers' button guidelines require and the `{provider}` placeholders
  /// of the sign-in strings expect.
  String get brandName => switch (this) {
    SocialProvider.google => 'Google',
    SocialProvider.apple => 'Apple',
  };
}
