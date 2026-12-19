import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [PreferencesService] backed by `shared_preferences`.
class PreferencesServiceImpl implements PreferencesService {
  /// Creates the service over an already loaded [SharedPreferences], so the
  /// async `getInstance()` happens once in bootstrap and tests can pass a
  /// mock.
  PreferencesServiceImpl(this._prefs);

  /// Key under which the chosen language code (`'en'` or `'ar'`) is stored.
  static const String languageCodeKey = 'app_language';

  /// Key under which the first-launch flag is stored.
  static const String firstLaunchDoneKey = 'first_launch_done';

  /// Key under which the onboarding-seen flag is stored.
  static const String onboardingSeenKey = 'onboarding_seen';

  /// Key under which the guest-mode flag is stored.
  static const String guestModeKey = 'guest_mode';

  /// Key under which the count of wrong sign-in attempts is stored.
  static const String signInFailuresKey = 'sign_in_failures';

  /// Key under which the end of the sign-in wait (epoch ms) is stored.
  static const String signInWaitUntilKey = 'sign_in_wait_until';

  /// Key under which the count of wrong current passwords on Change
  /// password is stored (spec 004).
  static const String changePasswordFailuresKey = 'change_password_failures';

  /// Key under which the end of the change-password wait (epoch ms) is
  /// stored (spec 004).
  static const String changePasswordWaitUntilKey = 'change_password_wait_until';

  /// Key under which the notifications pre-prompt flag is stored (spec 008).
  static const String notificationsPrePromptShownKey =
      'notifications.prePromptShown';

  /// Key under which the "system question asked" flag is stored (spec 008).
  static const String notificationsAskedBeforeKey = 'notifications.askedBefore';

  /// Key under which the "push address in use" flag is stored (spec 008).
  static const String pushAddressInUseKey = 'notifications.addressInUse';

  /// Key under which the "push cancel owed" flag is stored (spec 008).
  static const String pushCancelOwedKey = 'notifications.cancelOwed';

  final SharedPreferences _prefs;

  // Values are read with `get` and type-checked because the typed getters
  // cast and would throw a `TypeError` on a value of the wrong type (e.g.
  // left by an older build); such a value is treated as absent instead.

  @override
  Future<String?> readLanguageCode() async {
    final value = _prefs.get(languageCodeKey);
    return value is String ? value : null;
  }

  @override
  Future<void> writeLanguageCode(String code) =>
      _write(() => _prefs.setString(languageCodeKey, code));

  @override
  Future<bool> isFirstLaunchDone() async {
    final value = _prefs.get(firstLaunchDoneKey);
    return value is bool && value;
  }

  @override
  Future<void> markFirstLaunchDone() =>
      _write(() => _prefs.setBool(firstLaunchDoneKey, true));

  @override
  Future<bool> isOnboardingSeen() async {
    final value = _prefs.get(onboardingSeenKey);
    return value is bool && value;
  }

  @override
  Future<void> markOnboardingSeen() =>
      _write(() => _prefs.setBool(onboardingSeenKey, true));

  @override
  Future<bool> isGuestMode() async {
    final value = _prefs.get(guestModeKey);
    return value is bool && value;
  }

  @override
  Future<void> setGuestMode({required bool value}) =>
      _write(() => _prefs.setBool(guestModeKey, value));

  @override
  Future<int> readSignInFailures() async {
    final value = _prefs.get(signInFailuresKey);
    return value is int ? value : 0;
  }

  @override
  Future<void> writeSignInFailures(int value) =>
      _write(() => _prefs.setInt(signInFailuresKey, value));

  @override
  Future<int?> readSignInWaitUntil() async {
    final value = _prefs.get(signInWaitUntilKey);
    return value is int ? value : null;
  }

  @override
  Future<void> writeSignInWaitUntil(int? epochMs) => _write(
    () => epochMs == null
        ? _prefs.remove(signInWaitUntilKey)
        : _prefs.setInt(signInWaitUntilKey, epochMs),
  );

  @override
  Future<int> readChangePasswordFailures() async {
    final value = _prefs.get(changePasswordFailuresKey);
    return value is int ? value : 0;
  }

  @override
  Future<void> writeChangePasswordFailures(int value) =>
      _write(() => _prefs.setInt(changePasswordFailuresKey, value));

  @override
  Future<int?> readChangePasswordWaitUntil() async {
    final value = _prefs.get(changePasswordWaitUntilKey);
    return value is int ? value : null;
  }

  @override
  Future<void> writeChangePasswordWaitUntil(int? epochMs) => _write(
    () => epochMs == null
        ? _prefs.remove(changePasswordWaitUntilKey)
        : _prefs.setInt(changePasswordWaitUntilKey, epochMs),
  );

  @override
  Future<bool> isNotificationsPrePromptShown() async {
    final value = _prefs.get(notificationsPrePromptShownKey);
    return value is bool && value;
  }

  @override
  Future<void> markNotificationsPrePromptShown() =>
      _write(() => _prefs.setBool(notificationsPrePromptShownKey, true));

  @override
  Future<void> clearNotificationsPrePromptShown() =>
      _write(() => _prefs.remove(notificationsPrePromptShownKey));

  @override
  Future<bool> isNotificationsAskedBefore() async {
    final value = _prefs.get(notificationsAskedBeforeKey);
    return value is bool && value;
  }

  @override
  Future<void> markNotificationsAskedBefore() =>
      _write(() => _prefs.setBool(notificationsAskedBeforeKey, true));

  @override
  Future<bool> isPushAddressInUse() async {
    final value = _prefs.get(pushAddressInUseKey);
    return value is bool && value;
  }

  @override
  Future<void> setPushAddressInUse({required bool value}) =>
      _write(() => _prefs.setBool(pushAddressInUseKey, value));

  @override
  Future<bool> isPushCancelOwed() async {
    final value = _prefs.get(pushCancelOwedKey);
    return value is bool && value;
  }

  @override
  Future<void> setPushCancelOwed({required bool value}) =>
      _write(() => _prefs.setBool(pushCancelOwedKey, value));

  // The plugin reports some failures by returning `false` rather than
  // throwing; both mean the value was not persisted.
  Future<void> _write(Future<bool> Function() write) async {
    final bool saved;
    try {
      saved = await write();
    } on Exception catch (e) {
      throw CacheException(cause: e);
    }
    if (!saved) throw const CacheException();
  }
}
