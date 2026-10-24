import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockWatchConnectivityUseCase watchConnectivity;
  late StreamController<ConnectivityStatus> statuses;

  ConnectivityCubit buildCubit() =>
      ConnectivityCubit(watchConnectivity: watchConnectivity);

  setUp(() {
    watchConnectivity = MockWatchConnectivityUseCase();
    statuses = StreamController<ConnectivityStatus>();
    when(
      () => watchConnectivity(const NoParams()),
    ).thenAnswer((_) => statuses.stream);
  });

  // Not awaited: a single-subscription controller's close() only completes
  // once a listener has received the done event.
  tearDown(() => unawaited(statuses.close()));

  test('ConnectivityState defaults to online', () {
    expect(const ConnectivityState().status, ConnectivityStatus.online);
  });

  test('starts online and subscribes in the constructor', () async {
    final cubit = buildCubit();

    expect(cubit.state, const ConnectivityState());
    expect(statuses.hasListener, isTrue);
    verify(() => watchConnectivity(const NoParams())).called(1);

    await cubit.close();
  });

  blocTest<ConnectivityCubit, ConnectivityState>(
    'emits a ConnectivityState for each status',
    build: buildCubit,
    act: (_) async {
      statuses
        ..add(ConnectivityStatus.offline)
        ..add(ConnectivityStatus.online);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => const [
      ConnectivityState(status: ConnectivityStatus.offline),
      ConnectivityState(),
    ],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    // Cubit always lets its first emit through, even when it equals the
    // starting state; after that, equal states are dropped. The banner's
    // buildWhen ignores the no-op.
    'emits an initial online once, then drops repeats',
    build: buildCubit,
    act: (_) async {
      statuses
        ..add(ConnectivityStatus.online)
        ..add(ConnectivityStatus.online);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => const [ConnectivityState()],
  );

  blocTest<ConnectivityCubit, ConnectivityState>(
    'ignores stream errors and keeps the last state',
    build: buildCubit,
    act: (_) async {
      statuses
        ..add(ConnectivityStatus.offline)
        ..addError(PlatformException(code: 'boom'));
      await Future<void>.delayed(Duration.zero);
      statuses.add(ConnectivityStatus.online);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => const [
      ConnectivityState(status: ConnectivityStatus.offline),
      ConnectivityState(),
    ],
    errors: () => isEmpty,
  );

  test('close() cancels the subscription', () async {
    final cubit = buildCubit();
    expect(statuses.hasListener, isTrue);

    await cubit.close();

    expect(statuses.hasListener, isFalse);
    expect(cubit.isClosed, isTrue);
  });
}
