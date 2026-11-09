/// The web addresses the app uses outside the API: the pages it links to
/// (spec 003 FR-010) and where catalogue images live (spec 005).
///
/// Change an address here only: the app reads it from this class. The
/// addresses are the same in both languages and both flavors.
abstract final class AppLinks {
  /// The Terms, linked from Create account's consent line.
  static final Uri terms = Uri.parse('https://abeereducation.com/terms');

  /// The Privacy Policy, linked from Create account's consent line.
  static final Uri privacyPolicy = Uri.parse(
    'https://abeereducation.com/privacy-policy',
  );

  /// Where catalogue images live (spec 005, research R15). A university or
  /// programme image sent as a path without an address
  /// (`programs_images/x.jpg`) is resolved against it. The dev server's
  /// universities point here too, so both flavors use it. It ends with `/`
  /// so `resolve` keeps the `storage` segment.
  static final Uri catalogueStorage = Uri.parse(
    'https://abeereducation.com/storage/',
  );
}
