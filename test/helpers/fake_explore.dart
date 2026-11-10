import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import '../features/catalogue/catalogue_mocks.dart';
import '../features/catalogue/catalogue_samples.dart';

/// Explore as the fake shows it: loaded, with the sample overview.
final ExploreState fakeExploreState = ExploreState(
  status: CatalogueStatus.success,
  overview: CatalogueSamples.overview(),
);

/// Registers an [ExploreCubit] in [locator] (the app's `sl` by default)
/// that shows a loaded Explore and never asks the server.
///
/// For tests that land on Explore but check something else: the router,
/// the shell, the auth flows, the audits. Explore itself is tested in
/// `explore_page_test.dart`. Undo it with [unregisterFakeExplore].
void registerFakeExplore([GetIt? locator]) {
  (locator ?? sl).registerFactory<ExploreCubit>(() {
    final cubit = MockExploreCubit();
    whenListen(
      cubit,
      const Stream<ExploreState>.empty(),
      initialState: fakeExploreState,
    );
    when(cubit.load).thenAnswer((_) async {});
    // All fields (U.17) starts its own cubit on Explore's level.
    when(
      () => cubit.load(levelId: any(named: 'levelId')),
    ).thenAnswer((_) async {});
    when(cubit.refresh).thenAnswer((_) async {});
    when(() => cubit.selectLevel(any())).thenReturn(null);
    when(() => cubit.applyReturnedLevel(any())).thenReturn(null);
    return cubit;
  });
}

/// Removes what [registerFakeExplore] registered, if it is there.
Future<void> unregisterFakeExplore([GetIt? locator]) async {
  final l = locator ?? sl;
  if (l.isRegistered<ExploreCubit>()) await l.unregister<ExploreCubit>();
}
