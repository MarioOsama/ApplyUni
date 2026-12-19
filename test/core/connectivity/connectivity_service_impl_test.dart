import 'package:apply_uni_app/core/connectivity/connectivity_service_impl.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockConnectivity connectivity;
  late ConnectivityServiceImpl service;

  setUp(() {
    connectivity = MockConnectivity();
    service = ConnectivityServiceImpl(connectivity: connectivity);
  });

  group('currentStatus', () {
    void stubCheck(List<ConnectivityResult> results) {
      when(
        () => connectivity.checkConnectivity(),
      ).thenAnswer((_) async => results);
    }

    test('returns offline for [none]', () async {
      stubCheck([ConnectivityResult.none]);

      expect(await service.currentStatus(), ConnectivityStatus.offline);
    });

    test('returns offline for an empty list', () async {
      stubCheck([]);

      expect(await service.currentStatus(), ConnectivityStatus.offline);
    });

    test('returns online for [wifi]', () async {
      stubCheck([ConnectivityResult.wifi]);

      expect(await service.currentStatus(), ConnectivityStatus.online);
    });

    test('returns online for [mobile, none]', () async {
      stubCheck([ConnectivityResult.mobile, ConnectivityResult.none]);

      expect(await service.currentStatus(), ConnectivityStatus.online);
    });

    test('reads checkConnectivity()', () async {
      stubCheck([ConnectivityResult.wifi]);

      await service.currentStatus();

      verify(() => connectivity.checkConnectivity()).called(1);
    });
  });

  group('onStatusChanged', () {
    test('maps each onConnectivityChanged event to a status', () {
      when(() => connectivity.onConnectivityChanged).thenAnswer(
        (_) => Stream.fromIterable([
          [ConnectivityResult.none],
          [],
          [ConnectivityResult.wifi],
          [ConnectivityResult.mobile, ConnectivityResult.none],
        ]),
      );

      expect(
        service.onStatusChanged,
        emitsInOrder(<Object>[
          ConnectivityStatus.offline,
          ConnectivityStatus.offline,
          ConnectivityStatus.online,
          ConnectivityStatus.online,
          emitsDone,
        ]),
      );
    });
  });
}
