import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/notifications/data/datasources/notifications_remote_data_source.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:fpdart/fpdart.dart';

/// The [NotificationsRepository] over the `Notifications` endpoints (spec
/// 008, contracts/notifications-api.md).
///
/// It keeps nothing: the shared copy lives in the `NotificationsStore`.
/// Nothing here throws, and only exception types and counts are logged,
/// never a title or a text (FR-033).
class NotificationsRepositoryImpl implements NotificationsRepository {
  /// Creates the repository.
  const NotificationsRepositoryImpl({
    required NotificationsRemoteDataSource remote,
    required AppLogger logger,
  }) : _remote = remote,
       _logger = logger;

  final NotificationsRemoteDataSource _remote;
  final AppLogger _logger;

  @override
  Future<Either<Failure, List<AppNotification>>> load() async {
    try {
      final list = await _remote.list();
      if (list.skipped > 0) {
        // The list shape was captured on dev on 2026-12-05 (spec 008 R2); a
        // count of skipped items is the first sign that it has changed.
        _logger.warning('Notifications: skipped ${list.skipped} items');
      }
      return Right(list.toEntities());
    } on Object catch (e) {
      _logger.warning('Notifications load failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> markRead(int id) async {
    try {
      await _remote.markRead(id);
      return const Right(unit);
    } on Object catch (e) {
      _logger.warning('Notification mark-read failed: ${e.runtimeType}');
      return Left(_failureOf(e));
    }
  }

  static Failure _failureOf(Object e) => switch (e) {
    // Nothing passes a cancel token to these calls; treated as unknown rather
    // than let the mapper throw.
    RequestCancelledException() => const Failure.unknown(),
    AppException() => mapExceptionToFailure(e),
    _ => const Failure.unknown(),
  };
}
