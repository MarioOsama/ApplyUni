/// The web pages the app links to (spec 003 FR-010).
///
/// Change an address here only: the screens read it from this class. The
/// pages are the same in both languages.
abstract final class AppLinks {
  /// The Terms, linked from Create account's consent line.
  static final Uri terms = Uri.parse('https://abeereducation.com/terms');

  /// The Privacy Policy, linked from Create account's consent line.
  static final Uri privacyPolicy = Uri.parse(
    'https://abeereducation.com/privacy-policy',
  );
}
