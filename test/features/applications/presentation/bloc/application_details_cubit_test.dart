import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_lookup.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_labels_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_application_usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/get_university_rows_usecase.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../applications_mocks.dart';
import '../../applications_samples.dart';

final ApplicationDetails _details = ApplicationDetails(
  summary: ApplicationsSamples.application(id: 25, universityCount: 2),
);
const List<UniversityRowInfo> _rows = [
  UniversityRowInfo(name: 'APU', fee: r'5800$', opensDetails: true),
  UniversityRowInfo(opensDetails: false),
];
const ApplicationLabels _labels = ApplicationsSamples.accounting;

void main() {
  late MockGetApplicationUseCase getApplication;
  late MockGetApplicationLabelsUseCase getLabels;
  late MockGetUniversityRowsUseCase getRows;
  late MockGetConnectivityStatusUseCase getConnectivity;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(const GetApplicationParams(1));
    registerFallbackValue(const GetApplicationLabelsParams(departmentId: 1));
    registerFallbackValue(const GetUniversityRowsParams([]));
  });

  setUp(() {
    getApplication = MockGetApplicationUseCase();
    getLabels = MockGetApplicationLabelsUseCase();
    getRows = MockGetUniversityRowsUseCase();
    getConnectivity = MockGetConnectivityStatusUseCase();
    when(
      () => getConnectivity(any()),
    ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
    when(
      () => getApplication(any()),
    ).thenAnswer((_) async => Right(ApplicationFound(_details)));
    when(() => getLabels(any())).thenAnswer((_) async => const Right(_labels));
    when(() => getRows(any())).thenAnswer((_) async => const Right(_rows));
  });

  ApplicationDetailsCubit build() => ApplicationDetailsCubit(
    getApplication: getApplication,
    getLabels: getLabels,
    getRows: getRows,
    getConnectivity: getConnectivity,
  );

  void answerApplication(Either<Failure, ApplicationLookup> result) =>
      when(() => getApplication(any())).thenAnswer((_) async => result);

  group('load', () {
    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'found: loaded at once, then the labels and the rows',
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => [
        const ApplicationDetailsState.loading(),
        ApplicationDetailsState.loaded(details: _details),
        ApplicationDetailsState.loaded(details: _details, labels: _labels),
        ApplicationDetailsState.loaded(
          details: _details,
          labels: _labels,
          rows: _rows,
        ),
      ],
      verify: (_) {
        verify(() => getApplication(const GetApplicationParams(25))).called(1);
        verify(
          () => getLabels(
            const GetApplicationLabelsParams(departmentId: 7, programmeId: 900),
          ),
        ).called(1);
        verify(
          () => getRows(GetUniversityRowsParams(_details.summary.universities)),
        ).called(1);
      },
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'not found: the not-found state, and nothing else is asked',
      setUp: () => answerApplication(const Right(ApplicationNotFound())),
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => const [
        ApplicationDetailsState.loading(),
        ApplicationDetailsState.notFound(),
      ],
      verify: (_) {
        verifyNever(() => getLabels(any()));
        verifyNever(() => getRows(any()));
      },
    );

    for (final raw in [
      null,
      '',
      'abc',
      '-1',
      '1.5',
      '1234567890',
      ' 1',
      '1 ',
    ]) {
      blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
        'the id ${raw == null ? 'null' : "'$raw'"} is not found, with no call',
        build: build,
        act: (cubit) => cubit.load(raw),
        expect: () => const [ApplicationDetailsState.notFound()],
        verify: (_) {
          verifyNever(() => getApplication(any()));
          verifyNever(() => getConnectivity(any()));
        },
      );
    }

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'nine digits is a valid id',
      build: build,
      act: (cubit) => cubit.load('999999999'),
      verify: (_) => verify(
        () => getApplication(const GetApplicationParams(999999999)),
      ).called(1),
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'a server failure is the failure state',
      setUp: () =>
          answerApplication(const Left(Failure.server(statusCode: 500))),
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => const [
        ApplicationDetailsState.loading(),
        ApplicationDetailsState.failure(Failure.server(statusCode: 500)),
      ],
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'a timeout is a failure, not offline',
      setUp: () => answerApplication(const Left(Failure.timeout())),
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => const [
        ApplicationDetailsState.loading(),
        ApplicationDetailsState.failure(Failure.timeout()),
      ],
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'a lost connection in the answer is offline',
      setUp: () => answerApplication(const Left(Failure.network())),
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => const [
        ApplicationDetailsState.loading(),
        ApplicationDetailsState.offline(),
      ],
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'a phone that is offline is offline, with no request',
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => const [
        ApplicationDetailsState.loading(),
        ApplicationDetailsState.offline(),
      ],
      verify: (_) => verifyNever(() => getApplication(any())),
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'a 401 stays on loading: the session handler takes over',
      setUp: () => answerApplication(const Left(Failure.unauthorized())),
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => const [ApplicationDetailsState.loading()],
    );
  });

  group('labels and rows arrive later', () {
    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'the rows first, then the labels',
      setUp: () {
        final labels = Completer<Either<Failure, ApplicationLabels>>();
        when(() => getLabels(any())).thenAnswer((_) => labels.future);
        Timer(Duration.zero, () => labels.complete(const Right(_labels)));
      },
      build: build,
      act: (cubit) => cubit.load('25'),
      wait: const Duration(milliseconds: 5),
      expect: () => [
        const ApplicationDetailsState.loading(),
        ApplicationDetailsState.loaded(details: _details),
        ApplicationDetailsState.loaded(details: _details, rows: _rows),
        ApplicationDetailsState.loaded(
          details: _details,
          labels: _labels,
          rows: _rows,
        ),
      ],
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'a lookup that has nothing shows no labels but still counts as arrived',
      setUp: () => when(
        () => getLabels(any()),
      ).thenAnswer((_) async => const Right(ApplicationLabels.none)),
      build: build,
      act: (cubit) => cubit.load('25'),
      verify: (cubit) {
        final state = cubit.state as ApplicationDetailsLoaded;
        expect(state.labels, ApplicationLabels.none);
        expect(state.rows, _rows);
      },
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'a lookup that throws is dropped: the rest still arrives',
      setUp: () {
        when(() => getRows(any())).thenAnswer((_) async => throw Exception());
      },
      build: build,
      act: (cubit) => cubit.load('25'),
      expect: () => [
        const ApplicationDetailsState.loading(),
        ApplicationDetailsState.loaded(details: _details),
        ApplicationDetailsState.loaded(details: _details, labels: _labels),
      ],
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'no universities: the rows are an empty list, and no rows call is made',
      setUp: () => answerApplication(
        Right(
          ApplicationFound(
            ApplicationDetails(
              summary: ApplicationsSamples.application(
                id: 25,
                universityCount: 0,
              ),
            ),
          ),
        ),
      ),
      build: build,
      act: (cubit) => cubit.load('25'),
      verify: (cubit) {
        final state = cubit.state as ApplicationDetailsLoaded;
        expect(state.rows, isEmpty);
        expect(state.rows, isNotNull);
        verifyNever(() => getRows(any()));
        // Only the field is looked up: no programme to read a level from.
        verify(
          () => getLabels(const GetApplicationLabelsParams(departmentId: 7)),
        ).called(1);
      },
    );
  });

  group('late answers', () {
    test('an answer after close is dropped: no emit, no error', () async {
      final answer = Completer<Either<Failure, ApplicationLookup>>();
      when(() => getApplication(any())).thenAnswer((_) => answer.future);
      final cubit = build();
      final states = <ApplicationDetailsState>[];
      cubit.stream.listen(states.add);

      final loading = cubit.load('25');
      await Future<void>.delayed(Duration.zero);
      await cubit.close();
      answer.complete(Right(ApplicationFound(_details)));
      await loading;
      await Future<void>.delayed(Duration.zero);

      expect(states, [const ApplicationDetailsState.loading()]);
      verifyNever(() => getLabels(any()));
      verifyNever(() => getRows(any()));
    });

    test('labels and rows after close are dropped', () async {
      final labels = Completer<Either<Failure, ApplicationLabels>>();
      final rows = Completer<Either<Failure, List<UniversityRowInfo>>>();
      when(() => getLabels(any())).thenAnswer((_) => labels.future);
      when(() => getRows(any())).thenAnswer((_) => rows.future);
      final cubit = build();
      final states = <ApplicationDetailsState>[];
      cubit.stream.listen(states.add);

      await cubit.load('25');
      await cubit.close();
      labels.complete(const Right(_labels));
      rows.complete(const Right(_rows));
      await Future<void>.delayed(Duration.zero);

      expect(states, [
        const ApplicationDetailsState.loading(),
        ApplicationDetailsState.loaded(details: _details),
      ]);
    });

    test('an older load that answers late is dropped', () async {
      final first = Completer<Either<Failure, ApplicationLookup>>();
      when(
        () => getApplication(const GetApplicationParams(1)),
      ).thenAnswer((_) => first.future);
      final other = ApplicationDetails(
        summary: ApplicationsSamples.application(id: 2, universityCount: 0),
      );
      when(
        () => getApplication(const GetApplicationParams(2)),
      ).thenAnswer((_) async => Right(ApplicationFound(other)));
      final cubit = build();
      addTearDown(cubit.close);

      final slow = cubit.load('1');
      await Future<void>.delayed(Duration.zero);
      await cubit.load('2');
      first.complete(Right(ApplicationFound(_details)));
      await slow;
      await Future<void>.delayed(Duration.zero);

      expect((cubit.state as ApplicationDetailsLoaded).details, other);
    });
  });

  group('retry', () {
    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'reads the last id again, through loading',
      setUp: () =>
          answerApplication(const Left(Failure.server(statusCode: 500))),
      build: build,
      act: (cubit) async {
        await cubit.load('25');
        answerApplication(Right(ApplicationFound(_details)));
        await cubit.retry();
      },
      verify: (cubit) {
        verify(() => getApplication(const GetApplicationParams(25))).called(2);
        expect(cubit.state, isA<ApplicationDetailsLoaded>());
      },
      expect: () => [
        const ApplicationDetailsState.loading(),
        const ApplicationDetailsState.failure(Failure.server(statusCode: 500)),
        const ApplicationDetailsState.loading(),
        ApplicationDetailsState.loaded(details: _details),
        ApplicationDetailsState.loaded(details: _details, labels: _labels),
        ApplicationDetailsState.loaded(
          details: _details,
          labels: _labels,
          rows: _rows,
        ),
      ],
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'after offline, retries once the phone is back',
      setUp: () => when(
        () => getConnectivity(any()),
      ).thenAnswer((_) async => const Right(ConnectivityStatus.offline)),
      build: build,
      act: (cubit) async {
        await cubit.load('25');
        when(
          () => getConnectivity(any()),
        ).thenAnswer((_) async => const Right(ConnectivityStatus.online));
        await cubit.retry();
      },
      verify: (cubit) => expect(cubit.state, isA<ApplicationDetailsLoaded>()),
    );

    blocTest<ApplicationDetailsCubit, ApplicationDetailsState>(
      'after an invalid id, retry is still not found with no call',
      build: build,
      act: (cubit) async {
        await cubit.load('abc');
        await cubit.retry();
      },
      verify: (_) => verifyNever(() => getApplication(any())),
    );
  });
}
