import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'locale_state.freezed.dart';

/// The app's current UI language, held by `LocaleCubit`.
@freezed
abstract class LocaleState with _$LocaleState {
  /// Creates a [LocaleState]; [language] defaults to English, the app's
  /// default language.
  const factory LocaleState({
    @Default(AppLanguage.en) AppLanguage language,
  }) = _LocaleState;
}
