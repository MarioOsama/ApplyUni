import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_preferences_repository.dart';

/// The [AuthPreferencesRepository] over the device's preferences.
///
/// Nothing here throws. A failed write is logged as a type only: at worst a
/// flag or an attempt count is lost, which is no reason to fail a sign-in
/// or a password change.
class AuthPreferencesRepositoryImpl implements AuthPreferencesRepository {
  /// Creates the repository. [now] is the clock an ended wait is judged by.
  const AuthPreferencesRepositoryImpl({
    required AuthLocalDataSource local,
    required AppLogger logger,
    required DateTime Function() now,
  }) : _local = local,
       _logger = logger,
       _now = now;

  final AuthLocalDataSource _local;
  final AppLogger _logger;
  final DateTime Function() _now;

  @override
  Future<void> continueAsGuest() =>
      _quietly('guest mode', () => _local.setGuestMode(value: true));

  @override
  Future<void> leaveGuestMode() =>
      _quietly('guest mode', () => _local.setGuestMode(value: false));

  @override
  Future<void> markOnboardingSeen() =>
      _quietly('onboarding', _local.markOnboardingSeen);

  @override
  Future<SignInAttempts> readAttempts() async {
    final failures = await _local.readSignInFailures();
    var waitUntil = await _local.readSignInWaitUntil();
    if (waitUntil != null && !_now().isBefore(waitUntil)) {
      waitUntil = null;
      await _quietly('attempts', () => _local.writeSignInWaitUntil(null));
    }
    return SignInAttempts(failures: failures, waitUntil: waitUntil);
  }

  @override
  Future<SignInAttempts> recordFailure(DateTime now) async {
    final failures = await _local.readSignInFailures() + 1;
    if (failures < SignInAttempts.maxFailures) {
      await _quietly('attempts', () => _local.writeSignInFailures(failures));
      return SignInAttempts(failures: failures);
    }
    final waitUntil = now.add(SignInAttempts.wait);
    await _quietly('attempts', () async {
      await _local.writeSignInWaitUntil(waitUntil);
      await _local.writeSignInFailures(0);
    });
    return SignInAttempts(waitUntil: waitUntil);
  }

  @override
  Future<void> clearAttempts() => _quietly('attempts', () async {
    await _local.writeSignInFailures(0);
    await _local.writeSignInWaitUntil(null);
  });

  @override
  Future<ChangePasswordAttempts> readChangeAttempts() async {
    final failures = await _local.readChangePasswordFailures();
    var waitUntil = await _local.readChangePasswordWaitUntil();
    if (waitUntil != null && !_now().isBefore(waitUntil)) {
      waitUntil = null;
      await _quietly(
        'change attempts',
        () => _local.writeChangePasswordWaitUntil(null),
      );
    }
    return ChangePasswordAttempts(failures: failures, waitUntil: waitUntil);
  }

  @override
  Future<ChangePasswordAttempts> recordChangeFailure(DateTime now) async {
    final failures = await _local.readChangePasswordFailures() + 1;
    if (failures < ChangePasswordAttempts.maxFailures) {
      await _quietly(
        'change attempts',
        () => _local.writeChangePasswordFailures(failures),
      );
      return ChangePasswordAttempts(failures: failures);
    }
    final waitUntil = now.add(ChangePasswordAttempts.wait);
    await _quietly('change attempts', () async {
      await _local.writeChangePasswordWaitUntil(waitUntil);
      await _local.writeChangePasswordFailures(0);
    });
    return ChangePasswordAttempts(waitUntil: waitUntil);
  }

  @override
  Future<void> clearChangeAttempts() => _quietly('change attempts', () async {
    await _local.writeChangePasswordFailures(0);
    await _local.writeChangePasswordWaitUntil(null);
  });

  Future<void> _quietly(String what, Future<void> Function() write) async {
    try {
      await write();
    } on Object catch (e) {
      _logger.warning('Could not save $what: ${e.runtimeType}');
    }
  }
}
