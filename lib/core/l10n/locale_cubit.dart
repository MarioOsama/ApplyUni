import 'dart:ui';

import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/l10n/resolve_initial_language_usecase.dart';
import 'package:apply_uni_app/core/l10n/set_language_usecase.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the app's UI language.
///
/// One of the two global blocs (CLAUDE.md §4): it sits above
/// `MaterialApp.router`, whose `locale` comes from this state. It starts in
/// English until [init] resolves the real start language.
class LocaleCubit extends Cubit<LocaleState> {
  /// Creates the cubit in English.
  LocaleCubit({
    required ResolveInitialLanguageUseCase resolveInitialLanguage,
    required SetLanguageUseCase setLanguage,
    required AppLogger logger,
  }) : _resolveInitialLanguage = resolveInitialLanguage,
       _setLanguage = setLanguage,
       _logger = logger,
       super(const LocaleState());

  final ResolveInitialLanguageUseCase _resolveInitialLanguage;
  final SetLanguageUseCase _setLanguage;
  final AppLogger _logger;

  /// Switches to the start language for [deviceLocales], the device's
  /// preferred locales in order.
  ///
  /// The resolved language isn't saved: only an explicit choice is
  /// (research R7).
  Future<void> init(List<Locale> deviceLocales) async {
    final language = await _resolveInitialLanguage(deviceLocales);
    emit(state.copyWith(language: language));
  }

  /// Switches to [language], the user's explicit choice, and saves it.
  ///
  /// The state changes before the save so the UI switches instantly. If the
  /// save fails, the app stays in [language] for this session and a warning
  /// is logged; the next launch then falls back to the start-language rule.
  Future<void> setLanguage(AppLanguage language) async {
    emit(state.copyWith(language: language));
    final result = await _setLanguage(language);
    result.match(
      // The failure type is enough to diagnose this; no user data is logged.
      (failure) => _logger.warning(
        'Could not save the language choice: ${failure.runtimeType}',
      ),
      (_) {},
    );
  }
}
