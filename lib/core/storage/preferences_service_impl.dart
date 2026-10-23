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
