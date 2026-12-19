import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// [SecureStorageService] backed by `flutter_secure_storage`.
class SecureStorageServiceImpl implements SecureStorageService {
  /// Creates the service. [storage] is injectable for tests; by default it
  /// uses the platform store with the Android and iOS options below.
  SecureStorageServiceImpl({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // Equal to the package default today; passed explicitly so the
            // intended options stay in force if that default changes.
            // ignore: avoid_redundant_argument_values
            aOptions: _androidOptions,
            iOptions: _iosOptions,
          );

  /// Key under which the session JWT is stored.
  static const String tokenKey = 'auth_token';

  /// Key under which the signed-in user's id is stored.
  static const String userIdKey = 'user_id';

  /// Key under which the signed-in student's details are stored as JSON.
  static const String sessionDetailsKey = 'session_details';

  /// Key under which the expired student's marker is stored.
  static const String expiredStudentMarkerKey = 'expired_student_marker';

  /// Key under which the known sign-in methods record is stored (spec 009).
  /// Kept out of [_sessionKeys]: it must survive sign-out and expiry.
  static const String knownSignInMethodsKey = 'known_sign_in_methods';

  // The keys that make up a session. The marker is kept apart: it must
  // survive an expiry (clear) and go only on an explicit sign-out (clearAll).
  static const List<String> _sessionKeys = [
    tokenKey,
    userIdKey,
    sessionDetailsKey,
  ];

  // `encryptedSharedPreferences` is deprecated in v10 (research R2); the v10
  // default Keystore ciphers are used instead. `resetOnError` wipes values
  // the keystore can no longer decrypt, so the session is simply absent.
  // The arguments match the v10 defaults; they are stated so a change to
  // the package defaults can't silently alter this behaviour.
  // ignore: use_named_constants
  static const AndroidOptions _androidOptions = AndroidOptions(
    // Explicit on purpose, see above.
    // ignore: avoid_redundant_argument_values
    resetOnError: true,
    // Explicit on purpose, see above.
    // ignore: avoid_redundant_argument_values
    migrateOnAlgorithmChange: true,
  );

  // Readable by background work after the first unlock, and never synced to
  // iCloud or migrated to another device.
  static const IOSOptions _iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
    // The default today; explicit so iCloud sync can't be turned on by a
    // package default change.
    // ignore: avoid_redundant_argument_values
    synchronizable: false,
  );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _read(tokenKey);

  @override
  Future<void> writeToken(String token) => _write(tokenKey, token);

  @override
  Future<String?> readUserId() => _read(userIdKey);

  @override
  Future<void> writeUserId(String userId) => _write(userIdKey, userId);

  @override
  Future<String?> readSessionDetails() => _read(sessionDetailsKey);

  @override
  Future<void> writeSessionDetails(String json) =>
      _write(sessionDetailsKey, json);

  @override
  Future<String?> readExpiredStudentMarker() => _read(expiredStudentMarkerKey);

  @override
  Future<void> writeExpiredStudentMarker(String marker) =>
      _write(expiredStudentMarkerKey, marker);

  @override
  Future<void> deleteExpiredStudentMarker() =>
      _delete(const [expiredStudentMarkerKey]);

  @override
  Future<String?> readKnownSignInMethods() => _read(knownSignInMethodsKey);

  @override
  Future<void> writeKnownSignInMethods(String json) =>
      _write(knownSignInMethodsKey, json);

  @override
  Future<void> clear() => _delete(_sessionKeys);

  @override
  Future<void> clearAll() =>
      _delete(const [..._sessionKeys, expiredStudentMarkerKey]);

  // Only our own keys: `deleteAll` would also wipe values other code may
  // store later. Every delete is attempted so a failure on one doesn't leave
  // the others behind.
  Future<void> _delete(List<String> keys) async {
    PlatformException? failure;
    for (final key in keys) {
      try {
        await _storage.delete(key: key);
      } on PlatformException catch (e) {
        failure ??= e;
      }
    }
    if (failure != null) throw CacheException(cause: failure);
  }

  Future<String?> _read(String key) async {
    try {
      return await _storage.read(key: key);
    } on PlatformException {
      // An unreadable store is treated as "no session" so the app can still
      // launch and send the user to login.
      return null;
    }
  }

  Future<void> _write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } on PlatformException catch (e) {
      throw CacheException(cause: e);
    }
  }
}
