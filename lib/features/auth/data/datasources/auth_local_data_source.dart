import 'dart:convert';

import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:apply_uni_app/core/storage/secure_storage_service.dart';
import 'package:apply_uni_app/features/auth/data/datasources/jwt_claims.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';

/// What the device stores for auth (data-model §5): the session in secure
/// storage, and the device-level flags in preferences.
///
/// Writes throw `CacheException` when the platform store rejects them; the
/// repositories decide what that means.
class AuthLocalDataSource {
  /// Creates the data source over the two stores.
  const AuthLocalDataSource(this._secure, this._preferences);

  final SecureStorageService _secure;
  final PreferencesService _preferences;

  /// Saves [session]: the token, the user id, and the student's details
  /// with the expiry as `session_details` JSON. The user id is stored once,
  /// on its own; the student gets it back from there when read.
  ///
  /// `phoneNumber` joined the details in spec 006; details stored before
  /// then have no such key and read back with no phone. `hasPassword` joined
  /// them in spec 009; details stored before then read back as `true`.
  Future<void> saveSession(Session session) async {
    await _secure.writeToken(session.token);
    await _secure.writeUserId(session.userId);
    await _secure.writeSessionDetails(
      jsonEncode({
        'firstName': session.student.firstName,
        'lastName': session.student.lastName,
        'email': session.student.email,
        'phoneNumber': session.student.phoneNumber,
        'hasPassword': session.student.hasPassword,
        'expiresAt': session.expiresAt?.toUtc().toIso8601String(),
      }),
    );
  }

  /// The stored session, or `null` when there is no token or the store
  /// can't be read (US3 #4).
  ///
  /// A readable token with unreadable details is still a session
  /// (data-model §6): its student is [Student.empty], and its expiry and
  /// user id come from the token's claims.
  Future<Session?> readSession() async {
    try {
      final token = await _secure.readToken();
      if (token == null || token.isEmpty) return null;
      final userId = await _secure.readUserId() ?? readUserId(token) ?? '';
      final details = _SessionDetails.decode(
        await _secure.readSessionDetails(),
      );
      final student = details?.student ?? Student.empty;
      return Session(
        token: token,
        userId: userId,
        expiresAt: details == null ? readExpiry(token) : details.expiresAt,
        student: Student(
          firstName: student.firstName,
          lastName: student.lastName,
          email: student.email,
          phoneNumber: student.phoneNumber,
          userId: userId,
          hasPassword: student.hasPassword,
        ),
      );
    } on Object {
      return null;
    }
  }

  /// The known sign-in methods record as stored (JSON), or `null`.
  Future<String?> readKnownSignInMethods() => _secure.readKnownSignInMethods();

  /// Stores the known sign-in methods record. Throws `CacheException` when
  /// the platform store rejects it.
  Future<void> writeKnownSignInMethods(String json) =>
      _secure.writeKnownSignInMethods(json);

  /// Removes the session and keeps the expired-student marker.
  Future<void> clearSession() => _secure.clear();

  /// Removes the session and the expired-student marker.
  Future<void> clearEverything() => _secure.clearAll();

  /// The expired-student marker, or `null`.
  Future<String?> readExpiredMarker() => _secure.readExpiredStudentMarker();

  /// Stores [marker] as the expired-student marker.
  Future<void> writeExpiredMarker(String marker) =>
      _secure.writeExpiredStudentMarker(marker);

  /// Removes the expired-student marker.
  Future<void> deleteExpiredMarker() => _secure.deleteExpiredStudentMarker();

  /// Whether the app was last left in guest mode.
  Future<bool> isGuestMode() => _preferences.isGuestMode();

  /// Turns guest mode on or off.
  Future<void> setGuestMode({required bool value}) =>
      _preferences.setGuestMode(value: value);

  /// Whether onboarding has been seen.
  Future<bool> isOnboardingSeen() => _preferences.isOnboardingSeen();

  /// Whether this install has completed a launch: `false` on the first
  /// launch after an install, when preferences start empty.
  Future<bool> isFirstLaunchDone() => _preferences.isFirstLaunchDone();

  /// Records that onboarding has been seen.
  Future<void> markOnboardingSeen() => _preferences.markOnboardingSeen();

  /// Wrong sign-in attempts in a row.
  Future<int> readSignInFailures() => _preferences.readSignInFailures();

  /// Saves the wrong sign-in attempts in a row.
  Future<void> writeSignInFailures(int value) =>
      _preferences.writeSignInFailures(value);

  /// When the sign-in wait ends, or `null`.
  Future<DateTime?> readSignInWaitUntil() async {
    final epochMs = await _preferences.readSignInWaitUntil();
    return epochMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(epochMs, isUtc: true);
  }

  /// Saves when the sign-in wait ends; `null` removes it.
  Future<void> writeSignInWaitUntil(DateTime? until) =>
      _preferences.writeSignInWaitUntil(until?.millisecondsSinceEpoch);

  /// Wrong current passwords in a row on Change password (spec 004).
  Future<int> readChangePasswordFailures() =>
      _preferences.readChangePasswordFailures();

  /// Saves the wrong current passwords in a row.
  Future<void> writeChangePasswordFailures(int value) =>
      _preferences.writeChangePasswordFailures(value);

  /// When the change-password wait ends, or `null`.
  Future<DateTime?> readChangePasswordWaitUntil() async {
    final epochMs = await _preferences.readChangePasswordWaitUntil();
    return epochMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(epochMs, isUtc: true);
  }

  /// Saves when the change-password wait ends; `null` removes it.
  Future<void> writeChangePasswordWaitUntil(DateTime? until) =>
      _preferences.writeChangePasswordWaitUntil(until?.millisecondsSinceEpoch);
}

/// The decoded `session_details`.
class _SessionDetails {
  const _SessionDetails(this.student, this.expiresAt);

  final Student student;
  final DateTime? expiresAt;

  /// Decodes [json], or returns `null` when it is missing or isn't the
  /// shape [AuthLocalDataSource.saveSession] writes.
  static _SessionDetails? decode(String? json) {
    if (json == null) return null;
    final Object? decoded;
    try {
      decoded = jsonDecode(json);
    } on FormatException {
      return null;
    }
    if (decoded case {
      'firstName': final String firstName,
      'lastName': final String lastName,
      'email': final String email,
      'expiresAt': final String? expiresAt,
    }) {
      // Optional: missing in details stored before spec 006.
      final phone = decoded['phoneNumber'];
      // Optional: missing in details stored before spec 009 (research R3).
      final hasPassword = decoded['hasPassword'];
      final student = Student(
        firstName: firstName,
        lastName: lastName,
        email: email,
        phoneNumber: phone is String && phone.isNotEmpty ? phone : null,
        // Only an explicit false counts; anything else reads as a password
        // account.
        hasPassword: hasPassword != false,
      );
      if (expiresAt == null) return _SessionDetails(student, null);
      final parsed = DateTime.tryParse(expiresAt);
      return parsed == null ? null : _SessionDetails(student, parsed.toUtc());
    }
    return null;
  }
}
