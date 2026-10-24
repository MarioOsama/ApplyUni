/// Encrypted storage for the session secrets: the JWT and the user id.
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

  /// Removes the token and the user id.
  ///
  /// Throws `CacheException` if either value could not be removed.
  Future<void> clear();
}
