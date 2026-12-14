import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/settings/data/link_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/get_app_version_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_link_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_notification_settings_usecase.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';

import 'fake_url_launcher.dart';
import 'mocks.dart';

/// What `registerFakeSettings` installed, for a test to steer and read.
class FakeSettings {
  /// Creates the handle.
  FakeSettings({
    required this.platform,
    required this.permission,
    required this.openSettings,
    required this.version,
  });

  /// The fake `url_launcher` platform: what Privacy, Terms and Rate opened.
  final FakeUrlLauncher platform;

  /// The notification permission use case: stub it to change the row.
  final MockGetNotificationPermissionUseCase permission;

  /// The use case behind a tap on the Notifications row.
  final MockOpenNotificationSettingsUseCase openSettings;

  /// The version use case.
  final MockGetAppVersionUseCase version;
}

/// Registers in [sl] what a Profile tab's settings rows read (spec 009
/// US10): the contact set (with [contacts], so a test can set store ids),
/// the real link use case over a fake `url_launcher` platform, and mocks for
/// the notification permission, its settings and the version.
///
/// Call it inside a test or `setUp` (it installs the platform with a
/// tear-down), and reset the locator in a tear-down.
FakeSettings registerFakeSettings(
  GetIt sl, {
  AppContacts contacts = AppContacts.standard,
  NotificationPermission permission = NotificationPermission.granted,
  String version = '1.0.0 (12)',
}) {
  registerFallbackValue(const NoParams());
  final platform = installFakeUrlLauncher();
  // A harness that registered these already (and a test that asks again)
  // shares them, so the test steers the ones the page reads.
  if (!sl.isRegistered<AppContacts>()) {
    sl.registerLazySingleton<AppContacts>(() => contacts);
  }
  if (!sl.isRegistered<OpenLinkUseCase>()) {
    sl.registerLazySingleton<OpenLinkUseCase>(
      () => const OpenLinkUseCase(UrlLinkLauncher()),
    );
  }
  if (!sl.isRegistered<GetNotificationPermissionUseCase>()) {
    final getPermission = MockGetNotificationPermissionUseCase();
    when(() => getPermission(any())).thenAnswer((_) async => Right(permission));
    sl.registerLazySingleton<GetNotificationPermissionUseCase>(
      () => getPermission,
    );
  }
  if (!sl.isRegistered<OpenNotificationSettingsUseCase>()) {
    final openSettings = MockOpenNotificationSettingsUseCase();
    when(() => openSettings(any())).thenAnswer((_) async => const Right(unit));
    sl.registerLazySingleton<OpenNotificationSettingsUseCase>(
      () => openSettings,
    );
  }
  if (!sl.isRegistered<GetAppVersionUseCase>()) {
    final getVersion = MockGetAppVersionUseCase();
    when(() => getVersion(any())).thenAnswer((_) async => Right(version));
    sl.registerLazySingleton<GetAppVersionUseCase>(() => getVersion);
  }
  return FakeSettings(
    platform: platform,
    // The registered ones are the mocks above, whoever registered them.
    permission:
        sl<GetNotificationPermissionUseCase>()
            as MockGetNotificationPermissionUseCase,
    openSettings:
        sl<OpenNotificationSettingsUseCase>()
            as MockOpenNotificationSettingsUseCase,
    version: sl<GetAppVersionUseCase>() as MockGetAppVersionUseCase,
  );
}
