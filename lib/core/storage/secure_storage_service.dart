/// Encrypted storage for the session secrets: the JWT, the user id, the
/// signed-in student's details and the expired-student marker.
///
/// CLAUDE.md §7 requires these to live only in secure storage, never in
/// shared preferences. Abstracted so the auth layer can be tested with a
/// mock instead of the platform plugin.
abstract class SecureStorageService {
  /// Reads the stored JWT, or `null` when there is none.
  ///
  /// Also returns `null` when the platform store can't be read, so a
  /// corrupted keystore means "no session" rather than a failed launch.
  Future<String?> readToken();

  /// Stores [token] as the session JWT.
  ///
  /// Throws `CacheException` if the platform store rejects the write.
  Future<void> writeToken(String token);

  /// Reads the stored user id, or `null` when there is none or the
  /// platform store can't be read.
  Future<String?> readUserId();

  /// Stores [userId] as the signed-in user's id.
  ///
  /// Throws `CacheException` if the platform store rejects the write.
  Future<void> writeUserId(String userId);

  /// Reads the stored session details (a JSON string with the student's
  /// names, email and the session expiry), or `null` when there are none or
  /// the platform store can't be read.
  ///
  /// Decoding is the auth layer's job; this service stores the string as
  /// given.
  Future<String?> readSessionDetails();

  /// Stores [json] as the session details.
  ///
  /// Throws `CacheException` if the platform store rejects the write.
  Future<void> writeSessionDetails(String json);

  /// Reads the marker of the student whose session expired, or `null` when
  /// there is none or the platform store can't be read.
  ///
  /// The marker is a one-way hash of the user id (spec 003, research R7). It
  /// outlives [clear] so the next sign-in can tell whether the same student
  /// came back.
  Future<String?> readExpiredStudentMarker();

  /// Stores [marker] as the expired-student marker.
  ///
  /// Throws `CacheException` if the platform store rejects the write.
  Future<void> writeExpiredStudentMarker(String marker);

  /// Removes the expired-student marker.
  ///
  /// Throws `CacheException` if it could not be removed.
  Future<void> deleteExpiredStudentMarker();

  /// Removes the session: the token, the user id and the session details.
  ///
  /// Keeps the expired-student marker, which [clearAll] also removes. Every
  /// delete is attempted; throws `CacheException` if any of them failed.
  Future<void> clear();

  /// Removes everything [clear] removes plus the expired-student marker, for
  /// an explicit sign-out.
  ///
  /// Every delete is attempted; throws `CacheException` if any of them
  /// failed.
  Future<void> clearAll();
}
