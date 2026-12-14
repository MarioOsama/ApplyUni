import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:get_it/get_it.dart';

/// Registers the profile feature's dependencies in [sl] (spec 009).
///
/// The profile reads the signed-in student and the known sign-in methods
/// through auth's use cases (registered by `registerAuthDependencies`) and
/// follows the connectivity, so it needs `registerAuthDependencies` and the
/// connectivity registration first. Like every `registerXDependencies`, it
/// takes the locator as a parameter so tests can pass a fresh one.
void registerProfileDependencies(GetIt sl) {
  // A factory: each Profile screen reads its own copy and stops watching
  // the connectivity when it goes.
  sl
    ..registerFactory<ProfileCubit>(
      () => ProfileCubit(
        getStudent: sl(),
        getMethods: sl(),
        watchConnectivity: sl(),
      ),
    )
    // Connected accounts (US9). Its use cases are auth's, so this needs
    // `registerAuthDependencies` first, and the ticker and the clock.
    ..registerFactory<ConnectedAccountsCubit>(
      () => ConnectedAccountsCubit(
        getMethods: sl(),
        startConnect: sl(),
        connectProvider: sl(),
        discard: sl(),
        getAttempts: sl(),
        getConnectivity: sl(),
        ticker: sl<Ticker>(),
        now: sl<DateTime Function()>(),
      ),
    );
}
