import 'package:apply_uni_app/features/settings/data/app_version_reader.dart';
import 'package:apply_uni_app/features/settings/data/contact_launcher.dart';
import 'package:apply_uni_app/features/settings/data/link_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/app_version_reader.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/contact_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/link_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/get_app_version_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_contact_point_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_link_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_notification_settings_usecase.dart';
import 'package:get_it/get_it.dart';

/// Registers the settings feature's dependencies in [sl] (spec 009).
///
/// Holds the reach-us launcher (US8), and the link launcher, the app version
/// and the notification-settings use cases of the settings rows (US10). The
/// `SettingsCubit` follows the app's `LocaleCubit`, so the app layer builds
/// it (`createSettingsCubit`) from these. Like every
/// `registerXDependencies`, it takes the locator as a parameter so tests can
/// pass a fresh one.
void registerSettingsDependencies(GetIt sl) {
  sl
    ..registerLazySingleton<ContactLauncher>(
      () => UrlContactLauncher(logger: sl()),
    )
    ..registerLazySingleton<OpenContactPointUseCase>(
      () => OpenContactPointUseCase(sl()),
    )
    ..registerLazySingleton<LinkLauncher>(UrlLinkLauncher.new)
    ..registerLazySingleton<OpenLinkUseCase>(() => OpenLinkUseCase(sl()))
    ..registerLazySingleton<AppVersionReader>(PackageInfoAppVersionReader.new)
    ..registerLazySingleton<GetAppVersionUseCase>(
      () => GetAppVersionUseCase(sl()),
    )
    ..registerLazySingleton<OpenNotificationSettingsUseCase>(
      () => OpenNotificationSettingsUseCase(sl()),
    );
}
