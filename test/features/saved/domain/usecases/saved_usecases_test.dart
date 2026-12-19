import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../saved_mocks.dart';
import '../../saved_samples.dart';

void main() {
  late MockSavedRepository repository;
  late MockGetConnectivityStatusUseCase connectivity;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(SavedSamples.optimistic(1));
  });

  setUp(() {
    repository = MockSavedRepository();
    connectivity = MockGetConnectivityStatusUseCase();
  });

  void connection(Either<Failure, ConnectivityStatus> status) =>
      when(() => connectivity(any())).thenAnswer((_) async => status);

  group('LoadSavedUseCase', () {
    test("passes refresh on and returns the repository's answer", () async {
      final rows = [SavedSamples.row(1)];
      when(
        () => repository.load(refresh: any(named: 'refresh')),
      ).thenAnswer((_) async => Right(rows));
      final load = LoadSavedUseCase(repository);

      expect(await load(const LoadSavedParams()), Right<Failure, Object>(rows));
      await load(const LoadSavedParams(refresh: true));

      verify(() => repository.load()).called(1);
      verify(() => repository.load(refresh: true)).called(1);
    });

    test('a failure comes back as the left side', () async {
      when(
        () => repository.load(refresh: any(named: 'refresh')),
      ).thenAnswer((_) async => const Left(Failure.network()));
      final result = await LoadSavedUseCase(repository)(
        const LoadSavedParams(),
      );
      expect(result.getLeft().toNullable(), const Failure.network());
    });
  });

  group('WatchSavedUseCase', () {
    test("streams the repository's states and reads the current one", () {
      final controller = Stream.value(const SavedLoading());
      when(() => repository.watch()).thenAnswer((_) => controller);
      when(() => repository.current).thenReturn(const SavedIdle());
      final watch = WatchSavedUseCase(repository);

      expect(watch.current, const SavedIdle());
      expect(watch(const NoParams()), emits(const SavedLoading()));
    });
  });

  group('SaveProgrammeUseCase', () {
    final row = SavedSamples.optimistic(9);

    setUp(() {
      when(
        () => repository.save(any(), at: any(named: 'at')),
      ).thenAnswer((_) async => const Right(SaveOutcome.saved));
    });

    test('online: saves at the position asked', () async {
      connection(const Right(ConnectivityStatus.online));
      final result = await SaveProgrammeUseCase(repository, connectivity)(
        SaveProgrammeParams(row, at: 2),
      );
      expect(result.getRight().toNullable(), SaveOutcome.saved);
      verify(() => repository.save(row, at: 2)).called(1);
    });

    test('the top by default', () async {
      connection(const Right(ConnectivityStatus.online));
      await SaveProgrammeUseCase(repository, connectivity)(
        SaveProgrammeParams(row),
      );
      verify(() => repository.save(row)).called(1);
    });

    test('offline: NetworkFailure, and the repository is never called '
        '(FR-023)', () async {
      connection(const Right(ConnectivityStatus.offline));
      final result = await SaveProgrammeUseCase(repository, connectivity)(
        SaveProgrammeParams(row),
      );
      expect(result.getLeft().toNullable(), const Failure.network());
      verifyNever(() => repository.save(any(), at: any(named: 'at')));
    });

    test("a connection it can't read is not offline: the request "
        'decides', () async {
      connection(const Left(Failure.unknown()));
      await SaveProgrammeUseCase(repository, connectivity)(
        SaveProgrammeParams(row),
      );
      verify(() => repository.save(row)).called(1);
    });

    test('programmeGone passes through', () async {
      connection(const Right(ConnectivityStatus.online));
      when(
        () => repository.save(any(), at: any(named: 'at')),
      ).thenAnswer((_) async => const Right(SaveOutcome.programmeGone));
      final result = await SaveProgrammeUseCase(repository, connectivity)(
        SaveProgrammeParams(row),
      );
      expect(result.getRight().toNullable(), SaveOutcome.programmeGone);
    });
  });

  group('RemoveSavedProgrammeUseCase', () {
    setUp(() {
      when(
        () => repository.remove(any()),
      ).thenAnswer((_) async => const Right(RemoveOutcome.removed));
    });

    test('online: removes the programme', () async {
      connection(const Right(ConnectivityStatus.online));
      final result = await RemoveSavedProgrammeUseCase(
        repository,
        connectivity,
      )(4);
      expect(result.getRight().toNullable(), RemoveOutcome.removed);
      verify(() => repository.remove(4)).called(1);
    });

    test('offline: NetworkFailure, and the repository is never called '
        '(FR-023)', () async {
      connection(const Right(ConnectivityStatus.offline));
      final result = await RemoveSavedProgrammeUseCase(
        repository,
        connectivity,
      )(4);
      expect(result.getLeft().toNullable(), const Failure.network());
      verifyNever(() => repository.remove(any()));
    });

    test("a connection it can't read is not offline", () async {
      connection(const Left(Failure.unknown()));
      await RemoveSavedProgrammeUseCase(repository, connectivity)(4);
      verify(() => repository.remove(4)).called(1);
    });
  });
}
