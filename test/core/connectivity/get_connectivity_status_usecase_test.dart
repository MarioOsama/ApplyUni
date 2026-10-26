import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockConnectivityService service;
  late GetConnectivityStatusUseCase useCase;

  setUp(() {
    service = MockConnectivityService();
    useCase = GetConnectivityStatusUseCase(service);
  });

  for (final status in ConnectivityStatus.values) {
    test('returns ${status.name}', () async {
      when(service.currentStatus).thenAnswer((_) async => status);

      expect(await useCase(const NoParams()), Right<Failure, Object>(status));
    });
  }

  test('a platform error becomes an unknown failure', () async {
    when(service.currentStatus).thenThrow(PlatformException(code: 'x'));

    expect(
      await useCase(const NoParams()),
      const Left<Failure, ConnectivityStatus>(Failure.unknown()),
    );
  });
}
