/// Reads the installed app's version (spec 009 US10, research R14).
// A contract the data layer implements, like the repositories.
// ignore: one_member_abstracts
abstract interface class AppVersionReader {
  /// The version and build, such as `1.0.0 (12)`. It may throw when the
  /// platform can't answer; the use case maps that to a failure.
  Future<String> read();
}
