import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

// testWidgets runs the body in a fake-async zone, so the debounce timers
// follow `tester.pump(duration)` instead of the wall clock. Every stream is
// listened to inside the body for that reason, and every subscription is
// cancelled at the end of the body: a timer left pending fails the test.

/// Cancels [subscription] inside a testWidgets body.
///
/// A cancel future can be the SDK's shared, already-completed null future,
/// which lives in the root zone. Awaiting it from the fake-async zone never
/// resumes, so the cancel isn't awaited and a pump flushes it instead.
Future<void> cancel(
  WidgetTester tester,
  StreamSubscription<Object?> subscription,
) {
  unawaited(subscription.cancel());
  return tester.pump();
}

void main() {
  late MockConnectivityService service;
  // Broadcast, like connectivity_plus's own stream, so the "two calls" case
  // can listen twice.
  late StreamController<ConnectivityStatus> changes;
  late WatchConnectivityUseCase watch;

  setUp(() {
    service = MockConnectivityService();
    changes = StreamController<ConnectivityStatus>.broadcast();
    when(() => service.onStatusChanged).thenAnswer((_) => changes.stream);
    when(
      () => service.currentStatus(),
    ).thenAnswer((_) async => ConnectivityStatus.online);
    watch = WatchConnectivityUseCase(service);
  });

  tearDown(() => changes.close());

  testWidgets('emits the current status immediately', (tester) async {
    when(
      () => service.currentStatus(),
    ).thenAnswer((_) async => ConnectivityStatus.offline);
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);

    // currentStatus is a Future: one pump flushes it, with no time passing.
    await tester.pump();
    expect(emitted, [ConnectivityStatus.offline]);

    await cancel(tester, sub);
  });

  testWidgets('ignores an offline -> online change shorter than 1 s', (
    tester,
  ) async {
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(milliseconds: 500));
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(seconds: 2));

    expect(emitted, [ConnectivityStatus.online]);
    await cancel(tester, sub);
  });

  testWidgets('emits offline once it has lasted 1 s', (tester) async {
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(milliseconds: 999));
    expect(emitted, [ConnectivityStatus.online]);

    await tester.pump(const Duration(milliseconds: 1));
    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);

    await cancel(tester, sub);
  });

  testWidgets('suppresses duplicates', (tester) async {
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();

    // Same as the initial value.
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(seconds: 2));
    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 2));
    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 2));

    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);
    await cancel(tester, sub);
  });

  testWidgets('an online -> offline -> online flap emits nothing new', (
    tester,
  ) async {
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(milliseconds: 300));
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(seconds: 2));

    // The debounced `online` equals the initial value, so `distinct` drops it.
    expect(emitted, [ConnectivityStatus.online]);
    await cancel(tester, sub);
  });

  testWidgets('restarts the 1 s window on each change', (tester) async {
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(milliseconds: 400));
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(milliseconds: 400));
    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(milliseconds: 999));
    expect(emitted, [ConnectivityStatus.online]);

    // 1 s after the last change, not after the first.
    await tester.pump(const Duration(milliseconds: 1));
    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);
    await cancel(tester, sub);
  });

  testWidgets('a repeated raw status does not restart the 1 s window', (
    tester,
  ) async {
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 1));
    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);

    // Reconnect, then the same status again as the network validates.
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(milliseconds: 600));
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(milliseconds: 399));
    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);

    // t + 1.0 s: emitted on time, not at t + 2.2 s.
    await tester.pump(const Duration(milliseconds: 1));
    expect(emitted, [
      ConnectivityStatus.online,
      ConnectivityStatus.offline,
      ConnectivityStatus.online,
    ]);

    // The repeat at t + 1.2 s emits nothing more.
    await tester.pump(const Duration(milliseconds: 200));
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(seconds: 2));
    expect(emitted, [
      ConnectivityStatus.online,
      ConnectivityStatus.offline,
      ConnectivityStatus.online,
    ]);
    await cancel(tester, sub);
  });

  testWidgets('offline, online, online emits online 1 s after the first '
      'online', (tester) async {
    when(
      () => service.currentStatus(),
    ).thenAnswer((_) async => ConnectivityStatus.offline);
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();
    expect(emitted, [ConnectivityStatus.offline]);

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(milliseconds: 300));
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(milliseconds: 600));
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(milliseconds: 399));
    expect(emitted, [ConnectivityStatus.offline]);

    // t = 1.3 s, 1 s after the first online.
    await tester.pump(const Duration(milliseconds: 1));
    expect(emitted, [ConnectivityStatus.offline, ConnectivityStatus.online]);

    await tester.pump(const Duration(seconds: 2));
    expect(emitted, [ConnectivityStatus.offline, ConnectivityStatus.online]);
    await cancel(tester, sub);
  });

  testWidgets('uses the injected debounce duration', (tester) async {
    watch = WatchConnectivityUseCase(
      service,
      debounce: const Duration(milliseconds: 200),
    );
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);
    await tester.pump();

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(milliseconds: 200));

    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);
    await cancel(tester, sub);
  });

  testWidgets('each call returns an independent, working stream', (
    tester,
  ) async {
    final first = <ConnectivityStatus>[];
    final second = <ConnectivityStatus>[];
    final stream1 = watch(const NoParams());
    final stream2 = watch(const NoParams());
    expect(identical(stream1, stream2), isFalse);

    final sub1 = stream1.listen(first.add);
    final sub2 = stream2.listen(second.add);
    await tester.pump();

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 1));
    expect(first, [ConnectivityStatus.online, ConnectivityStatus.offline]);
    expect(second, [ConnectivityStatus.online, ConnectivityStatus.offline]);

    // Cancelling one leaves the other running.
    await cancel(tester, sub1);
    changes.add(ConnectivityStatus.online);
    await tester.pump(const Duration(seconds: 1));
    expect(first, [ConnectivityStatus.online, ConnectivityStatus.offline]);
    expect(second, [
      ConnectivityStatus.online,
      ConnectivityStatus.offline,
      ConnectivityStatus.online,
    ]);

    await cancel(tester, sub2);
  });

  testWidgets('a new call after an earlier one was cancelled still works', (
    tester,
  ) async {
    // A route-scoped cubit per page: the lazy-singleton use case must serve
    // a new listener after the previous page's listener is gone.
    final sub1 = watch(const NoParams()).listen((_) {});
    await tester.pump();
    await cancel(tester, sub1);

    final emitted = <ConnectivityStatus>[];
    final sub2 = watch(const NoParams()).listen(emitted.add);
    await tester.pump();
    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 1));

    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);
    await cancel(tester, sub2);
  });

  testWidgets(
    'cancelling with a change pending leaves no timer and no listener',
    (tester) async {
      final emitted = <ConnectivityStatus>[];
      final sub = watch(const NoParams()).listen(emitted.add);
      await tester.pump();

      changes.add(ConnectivityStatus.offline);
      await tester.pump(const Duration(milliseconds: 500));
      expect(emitted, [ConnectivityStatus.online]);
      await cancel(tester, sub);

      expect(changes.hasListener, isFalse);
      // The body ends with the debounce window half-way through: had the
      // timer survived the cancel, testWidgets would fail this test with
      // "A Timer is still pending".
    },
  );

  testWidgets('skips the initial value when currentStatus throws', (
    tester,
  ) async {
    when(() => service.currentStatus()).thenThrow(
      PlatformException(code: 'unavailable'),
    );
    final emitted = <ConnectivityStatus>[];
    final errors = <Object>[];
    final sub = watch(
      const NoParams(),
    ).listen(emitted.add, onError: errors.add);
    await tester.pump();
    expect(emitted, isEmpty);

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 1));

    expect(emitted, [ConnectivityStatus.offline]);
    expect(errors, isEmpty);
    await cancel(tester, sub);
  });

  testWidgets('skips the initial value when currentStatus fails async', (
    tester,
  ) async {
    when(
      () => service.currentStatus(),
    ).thenAnswer((_) async => throw PlatformException(code: 'unavailable'));
    final emitted = <ConnectivityStatus>[];
    final errors = <Object>[];
    final sub = watch(
      const NoParams(),
    ).listen(emitted.add, onError: errors.add);
    await tester.pump();

    expect(emitted, isEmpty);
    expect(errors, isEmpty);
    await cancel(tester, sub);
  });

  testWidgets('a late initial value does not overwrite a newer change', (
    tester,
  ) async {
    final initial = Completer<ConnectivityStatus>();
    when(() => service.currentStatus()).thenAnswer((_) => initial.future);
    final emitted = <ConnectivityStatus>[];
    final sub = watch(const NoParams()).listen(emitted.add);

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 1));
    initial.complete(ConnectivityStatus.online);
    await tester.pump();

    expect(emitted, [ConnectivityStatus.offline]);
    await cancel(tester, sub);
  });

  testWidgets('forwards errors from the platform stream and keeps going', (
    tester,
  ) async {
    final emitted = <ConnectivityStatus>[];
    final errors = <Object>[];
    final sub = watch(
      const NoParams(),
    ).listen(emitted.add, onError: errors.add);
    await tester.pump();

    final error = PlatformException(code: 'boom');
    changes.addError(error);
    await tester.pump();
    expect(errors, [error]);

    changes.add(ConnectivityStatus.offline);
    await tester.pump(const Duration(seconds: 1));
    expect(emitted, [ConnectivityStatus.online, ConnectivityStatus.offline]);
    await cancel(tester, sub);
  });

  // A plain test on the real clock: in the fake-async zone, a done event
  // waits on a cancel future that never resumes, so it is never delivered.
  test(
    'closes when the platform stream ends, dropping a pending change',
    () async {
      watch = WatchConnectivityUseCase(
        service,
        debounce: const Duration(milliseconds: 20),
      );
      final emitted = <ConnectivityStatus>[];
      final done = Completer<void>();
      final sub = watch(
        const NoParams(),
      ).listen(emitted.add, onDone: done.complete);
      await Future<void>.delayed(Duration.zero);

      changes.add(ConnectivityStatus.offline);
      await changes.close();
      await done.future.timeout(const Duration(seconds: 5));
      // Well past the debounce: the dropped value must not arrive late.
      await Future<void>.delayed(const Duration(milliseconds: 60));

      expect(emitted, [ConnectivityStatus.online]);
      await sub.cancel();
    },
  );
}
