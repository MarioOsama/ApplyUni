import 'package:apply_uni_app/core/logging/app_logger.dart';

/// Per-student data that a feature keeps for the life of the app, and must
/// drop when the student leaves (spec 006, research R5).
///
/// A feature registers its scope with [UserDataCleaner] in its
/// `register…Dependencies`; auth calls the cleaner, so features never
/// depend on auth for this.
abstract interface class UserDataScope {
  /// The student signed out: drop everything that belongs to them.
  Future<void> onSignedOut();

  /// The session expired: drop what can't be shown without a session, and
  /// keep what the same student will want back after signing in again.
  Future<void> onSessionExpired();
}

/// Runs every registered [UserDataScope] when the student signs out or the
/// session expires (spec 006, data-model §6).
///
/// Scopes run one after another, in the order they were registered. One
/// that fails doesn't stop the others; its failure is logged by type only,
/// since an error's text can hold personal data. Never throws.
class UserDataCleaner {
  /// Creates a cleaner that logs failures to [logger].
  UserDataCleaner({required AppLogger logger}) : _logger = logger;

  final AppLogger _logger;
  final List<UserDataScope> _scopes = [];

  /// Adds [scope]; it runs on every later sign-out and expiry.
  void register(UserDataScope scope) => _scopes.add(scope);

  /// Tells every scope the student signed out.
  Future<void> signedOut() =>
      _runAll((scope) => scope.onSignedOut(), 'sign-out');

  /// Tells every scope the session expired.
  Future<void> sessionExpired() =>
      _runAll((scope) => scope.onSessionExpired(), 'session expiry');

  Future<void> _runAll(
    Future<void> Function(UserDataScope scope) run,
    String event,
  ) async {
    // A copy, so a scope registered while this runs waits for the next one.
    for (final scope in List.of(_scopes)) {
      try {
        await run(scope);
      } on Object catch (e) {
        _logger.warning(
          'Clearing ${scope.runtimeType} on $event failed: ${e.runtimeType}',
        );
      }
    }
  }
}
