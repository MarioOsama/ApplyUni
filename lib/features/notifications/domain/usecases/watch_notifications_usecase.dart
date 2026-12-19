import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';

/// Tells the list every time the shared notifications change (spec 008 US1):
/// a load by a push or a resume, a read mark, a sign-out.
class WatchNotificationsUseCase
    implements StreamUseCase<NotificationsSnapshot, NoParams> {
  /// Creates the use case.
  const WatchNotificationsUseCase(this._feed);

  final NotificationsFeed _feed;

  @override
  Stream<NotificationsSnapshot> call(NoParams params) => _feed.changes;
}
