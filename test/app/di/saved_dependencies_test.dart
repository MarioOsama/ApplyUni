import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/di/saved_dependencies.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/saved/data/datasources/saved_remote_data_source.dart';
import 'package:apply_uni_app/features/saved/data/repositories/saved_repository_impl.dart';
import 'package:apply_uni_app/features/saved/data/saved_store.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_fetch.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/repositories/saved_repository.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/saved/saved_samples.dart';

void main() {
  late GetIt locator;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    locator = GetIt.asNewInstance();
    final env = Env.fromMap(const {
      'FLAVOR': 'dev',
      'API_BASE_URL': 'https://api.example.com',
    }, expected: Flavor.dev);
    registerCoreDependencies(
      locator,
      env,
      await SharedPreferences.getInstance(),
    );
    registerNetworkDependencies(locator, env);
    registerConnectivityDependencies(locator);
    registerSavedDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the store, data source and repository are one instance each', () {
    expect(identical(locator<SavedStore>(), locator<SavedStore>()), isTrue);
    expect(locator<SavedRemoteDataSource>(), isNotNull);
    expect(locator<SavedRepository>(), isA<SavedRepositoryImpl>());
    expect(
      identical(locator<SavedRepository>(), locator<SavedRepository>()),
      isTrue,
    );
  });

  test('every use case resolves', () {
    expect(locator<LoadSavedUseCase>(), isNotNull);
    expect(locator<WatchSavedUseCase>(), isNotNull);
    expect(locator<SaveProgrammeUseCase>(), isNotNull);
    expect(locator<RemoveSavedProgrammeUseCase>(), isNotNull);
  });

  test('the heart cubit is a factory with the programme id as parameter: '
      'a new one each time, following the shared list', () async {
    final first = locator<HeartCubit>(param1: 23);
    final second = locator<HeartCubit>(param1: 23);
    addTearDown(first.close);
    addTearDown(second.close);
    expect(identical(first, second), isFalse);
    expect(first.state, const HeartState());

    // The store's list reaches it: loaded with the programme → filled.
    await locator<SavedStore>().load(
      () async => Right(SavedFetch([SavedSamples.row(23)])),
    );
    await pumpEventQueue();
    expect(first.state, const HeartState(saved: true, enabled: true));
    expect(second.state, const HeartState(saved: true, enabled: true));
  });

  test('the Saved cubit is a factory: a new one each time, over the shared '
      'list', () async {
    final first = locator<SavedCubit>();
    final second = locator<SavedCubit>();
    addTearDown(first.close);
    addTearDown(second.close);
    expect(identical(first, second), isFalse);
    expect(first.state.status, SavedListStatus.loading);

    await locator<SavedStore>().load(
      () async => Right(SavedFetch([SavedSamples.row(23)])),
    );
    await pumpEventQueue();
    expect(first.state.status, SavedListStatus.loaded);
    expect(second.state.programmes, [SavedSamples.row(23)]);
  });

  test('the store is a registered UserDataScope: sign-out and expiry '
      'clear it (R5)', () async {
    final store = locator<SavedStore>();
    for (final clear in [
      locator<UserDataCleaner>().signedOut,
      locator<UserDataCleaner>().sessionExpired,
    ]) {
      await store.load(() async => Right(SavedFetch([SavedSamples.row(1)])));
      expect(store.current, isA<SavedLoaded>());
      await clear();
      expect(store.current, isA<SavedIdle>());
    }
  });
}
