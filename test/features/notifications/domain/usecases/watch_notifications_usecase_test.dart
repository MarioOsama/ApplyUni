import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notifications_snapshot.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/notifications_feed.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_notifications_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFeed extends Mock implements NotificationsFeed {}

void main() {
  test("passes on the feed's stream", () async {
    final feed = _MockFeed();
    final controller = StreamController<NotificationsSnapshot>.broadcast();
    addTearDown(controller.close);
    when(() => feed.changes).thenAnswer((_) => controller.stream);

    final stream = WatchNotificationsUseCase(feed)(const NoParams());
    final received = <NotificationsSnapshot>[];
    final subscription = stream.listen(received.add);
    addTearDown(subscription.cancel);

    const snapshot = NotificationsSnapshot(
      status: NotificationsLoadStatus.loading,
    );
    controller.add(snapshot);
    await Future<void>.delayed(Duration.zero);

    expect(received, [snapshot]);
  });
}
