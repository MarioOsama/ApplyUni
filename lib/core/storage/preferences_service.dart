/// Non-sensitive app preferences: the chosen language and whether the
/// first launch has completed.
///
/// Secrets never go here (CLAUDE.md §7); they belong in
/// `SecureStorageService`. Abstracted so repositories and bootstrap can be
/// tested with a mock instead of the platform plugin.
abstract class PreferencesService {
  /// Reads the saved language code, or `null` when none was saved or the
  /// stored value isn't a string.
  ///
  /// Returns the raw stored string. Checking that it is a supported
  /// language (`'en'` or `'ar'`) is the language repository's job.
  Future<String?> readLanguageCode();

  /// Saves [code] as the user's explicit language choice.
  ///
  /// The value is stored as given; the language repository only passes
  /// supported codes. Throws `CacheException` if the write fails.
  Future<void> writeLanguageCode(String code);

  /// Whether the app has completed its first launch. `false` when nothing
  /// was saved or the stored value isn't a bool.
  Future<bool> isFirstLaunchDone();

  /// Records that the first launch has completed.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> markFirstLaunchDone();
}
