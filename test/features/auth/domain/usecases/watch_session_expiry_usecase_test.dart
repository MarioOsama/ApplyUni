import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test("passes the repository's expiry stream through", () async {
    final auth = MockAuthRepository();
    final controller = StreamController<void>();
    addTearDown(controller.close);
    when(() => auth.sessionExpired).thenAnswer((_) => controller.stream);

    final events = <void>[];
    final subscription = WatchSessionExpiryUseCase(
      auth,
    )(const NoParams()).listen(events.add);
    addTearDown(subscription.cancel);

    controller
      ..add(null)
      ..add(null);
    await pumpEventQueue();

    expect(events, hasLength(2));
  });
}
