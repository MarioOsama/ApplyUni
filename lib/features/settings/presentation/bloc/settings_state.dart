import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_state.freezed.dart';

/// What the settings rows show that the app itself owns: the language, the
/// phone's notification permission and the app's version.
@freezed
abstract class SettingsState with _$SettingsState {
  /// The state with the app's current [language].
  ///
  /// [notificationsOn] is null until the permission is read (and for a guest,
  /// who has no Notifications row); [version] is null until it is read, or
  /// if the phone can't say.
  const factory SettingsState({
    required AppLanguage language,
    bool? notificationsOn,
    String? version,
  }) = _SettingsState;
}
