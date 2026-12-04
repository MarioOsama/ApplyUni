/// Non-sensitive app preferences: the chosen language, the first-launch and
/// onboarding flags, guest mode, the device's sign-in and change-password
/// attempt counts, and the three notification flags (spec 008).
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

  /// Whether the notifications pre-prompt (N.6) has been shown, whatever the
  /// answer. `false` when nothing was saved or the stored value isn't a
  /// bool. Kept per installation: not cleared at sign-out (spec 008, DM §6).
  Future<bool> isNotificationsPrePromptShown();

  /// Records that the notifications pre-prompt has been shown.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> markNotificationsPrePromptShown();

  /// Forgets that the notifications pre-prompt (N.6) has been shown, so it is
  /// due again. Used only by the dev flavor's Dev tools (spec 008, R20).
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> clearNotificationsPrePromptShown();

  /// Whether the system's notification question has been asked on this
  /// installation (Android's "can it ask again?" rule, spec 008 R15).
  /// `false` when nothing was saved or the stored value isn't a bool. Not
  /// cleared at sign-out.
  Future<bool> isNotificationsAskedBefore();

  /// Records that the system's notification question has been asked.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> markNotificationsAskedBefore();

  /// Whether the current push address has been sent with a session and not
  /// cancelled since (spec 008 R7). `false` when nothing was saved or the
  /// stored value isn't a bool. The address itself is never stored.
  ///
  /// Not cleared at sign-out: only a successful cancel clears it.
  Future<bool> isPushAddressInUse();

  /// Sets or clears the "push address in use" flag.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> setPushAddressInUse({required bool value});

  /// Whether a sign-out still owes the push service a cancel of the address
  /// (spec 008 R7, "Cancel owed"). `false` when nothing was saved or the
  /// stored value isn't a bool.
  ///
  /// Separate from [isPushAddressInUse] so an expired session, which keeps
  /// its address (FR-031), is never mistaken for a sign-out whose cancel
  /// failed.
  Future<bool> isPushCancelOwed();

  /// Sets or clears the "push cancel owed" flag.
  ///
  /// Throws `CacheException` if the write fails.
  Future<void> setPushCancelOwed({required bool value});
}
