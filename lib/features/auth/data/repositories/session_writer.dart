import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/network/session_expired_notifier.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/domain/entities/session.dart';

/// Saves a new session the way every sign-in does: password, account
/// creation and, since spec 009, Google and Apple.
///
/// One place keeps those paths alike, so a half-written session is cleared
/// the same way and the expiry latch is re-armed the same way.
class SessionWriter {
  /// Creates the writer.
  const SessionWriter({
    required AuthLocalDataSource local,
    required SessionExpiredNotifier sessionExpiredNotifier,
    required AppLogger logger,
  }) : _local = local,
       _sessionExpiredNotifier = sessionExpiredNotifier,
       _logger = logger;

  final AuthLocalDataSource _local;
  final SessionExpiredNotifier _sessionExpiredNotifier;
  final AppLogger _logger;

  /// Writes [session] and re-arms the expiry latch, so the next expiry is
  /// heard. A write that fails clears what was written and rethrows, so no
  /// half a session is left behind.
  Future<void> save(Session session) async {
    try {
      await _local.saveSession(session);
    } on Object {
      await clearQuietly();
      rethrow;
    }
    _sessionExpiredNotifier.reset();
  }

  /// The stored session, or `null` when there is none: Connected accounts
  /// sends its token as the bearer of `social-link` (spec 009 US9).
  Future<Session?> readCurrent() => _local.readSession();

  /// Clears the stored session; never throws, and logs the type only.
  Future<void> clearQuietly() async {
    try {
      await _local.clearSession();
    } on Object catch (e) {
      _logger.warning('Clearing a partial session failed: ${e.runtimeType}');
    }
  }
}
