import 'package:apply_uni_app/app/di/catalogue_dependencies.dart';
import 'package:apply_uni_app/app/di/compare_dependencies.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/env.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/replace_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/catalogue/catalogue_samples.dart';
import '../../features/compare/compare_samples.dart';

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
    // The replace use case reads the catalogue's GetProgrammeUseCase.
    registerCatalogueDependencies(locator);
    registerCompareDependencies(locator);
  });

  tearDown(() => locator.reset());

  test('the store and the repository are one instance each', () {
    expect(
      identical(locator<ComparisonStore>(), locator<ComparisonStore>()),
      isTrue,
    );
    expect(locator<ComparisonRepository>(), isA<ComparisonRepositoryImpl>());
    expect(
      identical(
        locator<ComparisonRepository>(),
        locator<ComparisonRepository>(),
      ),
      isTrue,
    );
  });

  test('every use case resolves', () {
    expect(locator<AddToComparisonUseCase>(), isNotNull);
    expect(locator<RemoveFromComparisonUseCase>(), isNotNull);
    expect(locator<WatchComparisonUseCase>(), isNotNull);
    expect(locator<UpdateComparedProgrammeUseCase>(), isNotNull);
    expect(locator<ReplaceComparisonUseCase>(), isNotNull);
  });

  test('the use cases share the store: an add reaches the watcher', () async {
    final seen = <int>[];
    locator<WatchComparisonUseCase>()(const NoParams()).listen(
      (comparison) => seen.add(comparison.length),
    );

    await locator<AddToComparisonUseCase>()(CatalogueSamples.programme());

    expect(seen, [1]);
    expect(locator<ComparisonStore>().current.length, 1);
  });

  test('the compare button cubit is a factory over the shared store', () async {
    final first = locator<CompareButtonCubit>();
    final second = locator<CompareButtonCubit>();
    addTearDown(first.close);
    addTearDown(second.close);
    expect(identical(first, second), isFalse);

    await first.toggle(CatalogueSamples.programme());

    // The other one follows the same comparison.
    expect(second.state.ids, [CatalogueSamples.programme().id]);
    expect(first.state.effect, isA<CompareAdded>());
  });

  test('the compare page cubit is a factory over the shared store', () async {
    locator<ComparisonStore>().set(CompareSamples.comparison([1, 2]));
    final first = locator<CompareCubit>();
    final second = locator<CompareCubit>();
    addTearDown(first.close);
    addTearDown(second.close);
    expect(identical(first, second), isFalse);

    // It starts from what the store holds, and follows it.
    expect(first.state.entries.map((e) => e.id), [1, 2]);
    await locator<RemoveFromComparisonUseCase>()(1);
    expect(second.state.entries.map((e) => e.id), [2]);
  });

  test("the Saved tab's picks cubit is a factory, idle at first", () async {
    final first = locator<ComparePicksCubit>();
    final second = locator<ComparePicksCubit>();
    addTearDown(first.close);
    addTearDown(second.close);
    expect(identical(first, second), isFalse);
    expect(first.state, const ComparePicksState.idle());
  });

  test('sign-out and expiry leave the comparison alone (R4)', () async {
    final store = locator<ComparisonStore>()
      ..set(CompareSamples.comparison([1, 2]));

    await locator<UserDataCleaner>().signedOut();
    await locator<UserDataCleaner>().sessionExpired();

    expect(store.current, CompareSamples.comparison([1, 2]));
  });
}
