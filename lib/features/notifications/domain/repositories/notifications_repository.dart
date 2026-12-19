import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/app_notification.dart';
import 'package:fpdart/fpdart.dart';

/// The student's notifications on the server (spec 008, data-model §1).
///
/// No method throws: a transport or server problem is a `Failure`.
abstract interface class NotificationsRepository {
  /// Loads the list, in the order the server sent it.
  Future<Either<Failure, List<AppNotification>>> load();

  /// Marks the notification [id] as read.
  Future<Either<Failure, Unit>> markRead(int id);
}
