import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [MarkNotificationReadUseCase] is asked.
class MarkNotificationReadParams extends Equatable {
  /// Creates the params for the notification [id].
  const MarkNotificationReadParams(this.id);

  /// The server's id of the notification to mark read.
  final int id;

  @override
  List<Object?> get props => [id];
}

/// Marks a notification as read (spec 008 US2, FR-008, FR-009).
///
/// The shared feed counts it read at once, so the badge drops before the
/// server answers; the repository then sends the request. A `Right` makes
/// the mark final; a `Left` puts the notification back to unread and is
/// returned as it is, for the screen to word (research R3). Nothing is
/// queued: a failed mark is not retried here.
class MarkNotificationReadUseCase
    implements UseCase<Unit, MarkNotificationReadParams> {
  /// Creates the use case.
  const MarkNotificationReadUseCase({
    required NotificationsFeed feed,
    required NotificationsRepository repository,
  }) : _feed = feed,
       _repository = repository;

  final NotificationsFeed _feed;
  final NotificationsRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(MarkNotificationReadParams params) async {
    final id = params.id;
    _feed.markReadOptimistic(id);
    final result = await _repository.markRead(id);
    result.fold((_) => _feed.rollbackRead(id), (_) => _feed.confirmRead(id));
    return result;
  }
}
