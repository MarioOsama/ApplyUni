import 'dart:async';

import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_permission.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/get_notification_permission_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/get_app_version_usecase.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_notification_settings_usecase.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The state behind the settings rows (spec 009), shared by the signed-in
/// and the guest Profile tab.
///
/// The language is the app's own [LocaleCubit], passed in: the global cubit
/// stays the single owner of the choice (it applies it at once and saves
/// it), and this cubit only follows it, so the row can never disagree with
/// the app. The screen that provides this cubit closes it, which ends the
/// subscription.
///
/// A guest's tab passes no notification use cases: a guest has no
/// Notifications row (FR-058), so the phone's permission is never read for
/// them.
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates the cubit showing [localeCubit]'s current language.
  ///
  /// [ratePage] is the store page Rate ApplyUni opens, or null while there is
  /// none, which hides the row (FR-049).
  SettingsCubit({
    required LocaleCubit localeCubit,
    required GetAppVersionUseCase getAppVersion,
    GetNotificationPermissionUseCase? getNotificationPermission,
    OpenNotificationSettingsUseCase? openNotificationSettings,
    this.ratePage,
  }) : _localeCubit = localeCubit,
       _getAppVersion = getAppVersion,
       _getNotificationPermission = getNotificationPermission,
       _openNotificationSettings = openNotificationSettings,
       super(SettingsState(language: localeCubit.state.language)) {
    _subscription = localeCubit.stream.listen(_onLocale);
  }

  /// The store page Rate ApplyUni opens; null hides the row.
  final Uri? ratePage;

  final LocaleCubit _localeCubit;
  final GetAppVersionUseCase _getAppVersion;
  final GetNotificationPermissionUseCase? _getNotificationPermission;
  final OpenNotificationSettingsUseCase? _openNotificationSettings;
  late final StreamSubscription<LocaleState> _subscription;

  void _onLocale(LocaleState locale) {
    emit(state.copyWith(language: locale.language));
  }

  /// Applies the language picked in the sheet.
  ///
  /// Picking the language the app already shows changes nothing (research
  /// R15): the sheet just closes. Any other pick switches every screen at
  /// once and is saved by [LocaleCubit.setLanguage].
  Future<void> selectLanguage(AppLanguage language) async {
    if (language == state.language) return;
    await _localeCubit.setLanguage(language);
  }

  /// Reads the app's version once (R14); later calls do nothing. A phone
  /// that can't answer leaves the version empty.
  Future<void> loadVersion() async {
    if (state.version != null) return;
    final result = await _getAppVersion(const NoParams());
    if (isClosed) return;
    result.fold((_) {}, (version) => emit(state.copyWith(version: version)));
  }

  /// Reads the phone's notification permission again (R13): On when it is
  /// granted, Off otherwise. The row calls it on resume, so a change made in
  /// the phone's settings shows when the student comes back.
  Future<void> refreshNotifications() async {
    final getPermission = _getNotificationPermission;
    if (getPermission == null) return;
    final result = await getPermission(const NoParams());
    if (isClosed) return;
    result.fold(
      (_) {},
      (permission) => emit(
        state.copyWith(
          notificationsOn: permission == NotificationPermission.granted,
        ),
      ),
    );
  }

  /// Opens the phone's notification settings for the app (FR-046).
  Future<void> openNotificationSettings() async {
    await _openNotificationSettings?.call(const NoParams());
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
