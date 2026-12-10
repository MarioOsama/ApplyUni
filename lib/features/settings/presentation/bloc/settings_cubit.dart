import 'dart:async';

import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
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
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates the cubit showing [localeCubit]'s current language.
  SettingsCubit({required LocaleCubit localeCubit})
    : _localeCubit = localeCubit,
      super(SettingsState(language: localeCubit.state.language)) {
    _subscription = localeCubit.stream.listen(_onLocale);
  }

  final LocaleCubit _localeCubit;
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

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
