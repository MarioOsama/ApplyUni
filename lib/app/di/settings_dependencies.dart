import 'package:apply_uni_app/features/settings/data/contact_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/contact_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_contact_point_usecase.dart';
import 'package:get_it/get_it.dart';

/// Registers the settings feature's dependencies in [sl] (spec 009).
///
/// Holds the reach-us launcher (US8); the later stories add their use cases
/// and cubits. Like every `registerXDependencies`, it takes the locator as a
/// parameter so tests can pass a fresh one.
void registerSettingsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<ContactLauncher>(
      () => UrlContactLauncher(logger: sl()),
    )
    ..registerLazySingleton<OpenContactPointUseCase>(
      () => OpenContactPointUseCase(sl()),
    );
}
