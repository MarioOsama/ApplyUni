import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [LoadNotificationsUseCase] is asked.
class LoadNotificationsParams extends Equatable {
  /// Creates the params; [force] skips the store's 30 s throttle.
  const LoadNotificationsParams({this.force = false});

  /// Whether to ask the server even when the list was loaded a moment ago
  /// (the list opened, pull to refresh).
  final bool force;

  @override
  List<Object?> get props => [force];
}

/// Loads the student's notifications through the shared store (spec 008
/// US1, FR-005, FR-007).
///
/// The `Right` side is the store's snapshot after the load, with its items
/// set: the screen reads the list from it, and `loadedAt` tells it whether
/// the list is a new one. A failed load is the `Left` side, even when the
/// store still holds the items of an earlier load; the screen decides
/// whether to keep showing them.
class LoadNotificationsUseCase
    implements UseCase<NotificationsSnapshot, LoadNotificationsParams> {
  /// Creates the use case.
  const LoadNotificationsUseCase(this._feed);

  final NotificationsFeed _feed;

  @override
  Future<Either<Failure, NotificationsSnapshot>> call(
    LoadNotificationsParams params,
  ) async {
    await _feed.refresh(force: params.force);
    final snapshot = _feed.current;
    if (snapshot.status == NotificationsLoadStatus.failure) {
      return Left(snapshot.failure ?? const Failure.unknown());
    }
    // No items and no failure: the store was cleared (the student left)
    // while the load ran, so there is no list to show.
    if (snapshot.items == null) return const Left(Failure.unknown());
    return Right(snapshot);
  }
}
