import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_state.freezed.dart';

/// What the settings rows show that the app itself owns.
///
/// Later stories add the notification status and the version here.
@freezed
abstract class SettingsState with _$SettingsState {
  /// The state with the app's current [language].
  const factory SettingsState({required AppLanguage language}) = _SettingsState;
}
