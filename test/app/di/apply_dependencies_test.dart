import 'package:apply_uni_app/app/di/apply_dependencies.dart';
import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_programme_labels_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/toggle_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/apply/apply_samples.dart';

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
    registerCatalogueDependencies(locator);
    registerApplyDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the store and repository are one instance each', () {
    expect(
      identical(locator<SelectionStore>(), locator<SelectionStore>()),
      isTrue,
    );
    expect(locator<SelectionRepository>(), isA<SelectionRepositoryImpl>());
    expect(
      identical(locator<SelectionRepository>(), locator<SelectionRepository>()),
      isTrue,
    );
  });

  test('every use case resolves; FindOfferings is one instance (it keeps '
      'what it found, R15)', () {
    expect(locator<StartSelectionUseCase>(), isNotNull);
    expect(locator<ToggleUniversityUseCase>(), isNotNull);
    expect(locator<RemoveUniversityUseCase>(), isNotNull);
    expect(locator<WatchSelectionUseCase>(), isNotNull);
    expect(locator<ClearSelectionUseCase>(), isNotNull);
    expect(locator<RefreshSelectionUseCase>(), isNotNull);
    expect(locator<GetProgrammeLabelsUseCase>(), isNotNull);
    expect(
      identical(
        locator<FindOfferingsUseCase>(),
        locator<FindOfferingsUseCase>(),
      ),
      isTrue,
    );
  });

  test('each screen gets its own cubit', () async {
    final a = locator<PickUniversitiesCubit>();
    final b = locator<PickUniversitiesCubit>();
    expect(identical(a, b), isFalse);
    final c = locator<ApplyStarterCubit>();
    final d = locator<ApplyStarterCubit>();
    expect(identical(c, d), isFalse);
    final e = locator<SelectionCubit>();
    final f = locator<SelectionCubit>();
    expect(identical(e, f), isFalse);
    await Future.wait([
      a.close(),
      b.close(),
      c.close(),
      d.close(),
      e.close(),
      f.close(),
    ]);
  });

  test('signing out clears the selection; expiry keeps it (R5)', () async {
    final repository = locator<SelectionRepository>()
      ..start(ApplySamples.selection());
    await locator<UserDataCleaner>().sessionExpired();
    expect(repository.current, isNotNull);
    await locator<UserDataCleaner>().signedOut();
    expect(repository.current, isNull);
  });
}
