import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/entities/store_link.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/get_app_version_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_notification_settings_usecase.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:flutter/foundation.dart';

/// Builds the [SettingsCubit] for a Profile tab, with its use cases from
/// get_it (the app layer composes the features, CLAUDE.md §4) and the store
/// page of the running platform (FR-049).
///
/// A signed-in student's cubit also reads and opens the notification
/// settings; a guest's ([withNotifications] false) never touches them. The
/// version is read at once, the notification status too; Rate shows only
/// when a store id is set.
SettingsCubit createSettingsCubit(
  LocaleCubit localeCubit, {
  required bool withNotifications,
}) {
  final cubit = SettingsCubit(
    localeCubit: localeCubit,
    getAppVersion: sl<GetAppVersionUseCase>(),
    getNotificationPermission: withNotifications
        ? sl<GetNotificationPermissionUseCase>()
        : null,
    openNotificationSettings: withNotifications
        ? sl<OpenNotificationSettingsUseCase>()
        : null,
    ratePage: StoreLink.ratePage(
      sl<AppContacts>(),
      isIos: defaultTargetPlatform == TargetPlatform.iOS,
    ),
  );
  unawaited(cubit.loadVersion());
  unawaited(cubit.refreshNotifications());
  return cubit;
}
