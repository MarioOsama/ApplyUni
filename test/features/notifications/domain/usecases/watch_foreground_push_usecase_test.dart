import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/push_message.dart';
import 'package:apply_uni_app/features/notifications/domain/repositories/push_repository.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/watch_foreground_push_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockPush extends Mock implements PushRepository {}

/// The pushes that arrive while the app is open (spec 008 T044, T045).
void main() {
  test("passes on the push service's foreground messages", () async {
    final push = _MockPush();
    final messages = StreamController<PushMessage>.broadcast();
    addTearDown(messages.close);
    when(() => push.foregroundMessages).thenAnswer((_) => messages.stream);
    final received = <PushMessage>[];

    final sub = WatchForegroundPushUseCase(push)(
      const NoParams(),
    ).listen(received.add);
    addTearDown(sub.cancel);
    const message = PushMessage(notificationId: 5, title: 'T', body: 'B');
    messages.add(message);
    await pumpEventQueue();

    expect(received, [message]);
  });
}
