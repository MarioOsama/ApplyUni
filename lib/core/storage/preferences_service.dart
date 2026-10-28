/// Non-sensitive app preferences: the chosen language, the first-launch and
/// onboarding flags, guest mode, and the device's sign-in and
/// change-password attempt counts.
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

  /// Whether the student has reached Sign in or Create account once, so
  /// Welcome no longer opens by itself. `false` when nothing was saved or
  /// the stored value isn't a bool.
  Future<bool> isOnboardingSeen();

  /// Records that onboarding has been seen.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> markOnboardingSeen();

  /// Whether the app was last left in guest mode. `false` when nothing was
  /// saved or the stored value isn't a bool.
  Future<bool> isGuestMode();

  /// Turns guest mode on or off.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> setGuestMode({required bool value});

  /// Reads the number of wrong sign-in attempts in a row on this device, or
  /// `0` when nothing was saved or the stored value isn't an int.
  Future<int> readSignInFailures();

  /// Saves [value] as the number of wrong sign-in attempts in a row.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> writeSignInFailures(int value);

  /// Reads when the sign-in wait ends, in milliseconds since the epoch, or
  /// `null` when there is no wait or the stored value isn't an int.
  Future<int?> readSignInWaitUntil();

  /// Saves [epochMs] as the end of the sign-in wait; `null` removes it.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> writeSignInWaitUntil(int? epochMs);

  /// Reads the number of wrong current passwords in a row on Change
  /// password, or `0` when nothing was saved or the stored value isn't an
  /// int (spec 004, FR-024a).
  Future<int> readChangePasswordFailures();

  /// Saves [value] as the number of wrong current passwords in a row.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> writeChangePasswordFailures(int value);

  /// Reads when the change-password wait ends, in milliseconds since the
  /// epoch, or `null` when there is no wait or the stored value isn't an
  /// int.
  Future<int?> readChangePasswordWaitUntil();

  /// Saves [epochMs] as the end of the change-password wait; `null` removes
  /// it.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> writeChangePasswordWaitUntil(int? epochMs);
}
