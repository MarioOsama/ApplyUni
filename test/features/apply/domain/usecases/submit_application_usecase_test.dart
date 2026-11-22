import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../apply_mocks.dart';

final ApplyParams _params = ApplyParams(
  fullName: 'Layla Hassan',
  phoneE164: '+201012345678',
  departmentId: 1,
  countryCode: 'EG',
  items: const [
    ApplyItem(programmeId: 29, universityId: 1),
    ApplyItem(programmeId: 272, universityId: 5),
  ],
);

void main() {
  late MockApplyRepository repository;
  late MockGetConnectivityStatusUseCase connectivity;
  late SubmitApplicationUseCase submit;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(_params);
  });

  setUp(() {
    repository = MockApplyRepository();
    connectivity = MockGetConnectivityStatusUseCase();
    submit = SubmitApplicationUseCase(repository, connectivity);
    when(() => repository.submit(_params)).thenAnswer(
      (_) async => Right(
        ApplicationSent(applicationId: 1, universityIds: const [1, 5]),
      ),
    );
  });

  void connection(Either<Failure, ConnectivityStatus> status) =>
      when(() => connectivity(any())).thenAnswer((_) async => status);

  test('online: sends once and returns what the server said', () async {
    connection(const Right(ConnectivityStatus.online));
    final result = await submit(_params);
    expect(result.getRight().toNullable(), isA<ApplicationSent>());
    verify(() => repository.submit(_params)).called(1);
  });

  test('offline: NotSentOffline, and nothing is sent (AP.12)', () async {
    connection(const Right(ConnectivityStatus.offline));
    expect(
      await submit(_params),
      const Right<Failure, ApplyOutcome>(NotSentOffline()),
    );
    verifyNever(() => repository.submit(any()));
  });

  test(
    "a connection it can't read isn't offline: the request decides",
    () async {
      connection(const Left(Failure.unknown()));
      await submit(_params);
      verify(() => repository.submit(_params)).called(1);
    },
  );

  test('a failure of the send comes back as it is', () async {
    connection(const Right(ConnectivityStatus.online));
    when(
      () => repository.submit(_params),
    ).thenAnswer((_) async => const Left(Failure.timeout()));
    expect(
      await submit(_params),
      const Left<Failure, ApplyOutcome>(TimeoutFailure()),
    );
  });
}
