// What a Catalogue screens entry opens (spec 005, T074).

/// The 005 screens an entry opens.
enum PreviewScreen {
  /// U.1.
  explore,

  /// U.2.
  field,

  /// U.17.
  fields,

  /// U.4.
  universities,

  /// U.7.
  university,

  /// P.2.
  programmes,

  /// P.1.
  programme,

  /// P.6.
  apply,
}

/// A sheet the entry opens over its screen once it has loaded.
enum PreviewSheet {
  /// None.
  none,

  /// U.7's level sheet.
  level,

  /// G.3, the guest's "Sign in to apply".
  account,
}
