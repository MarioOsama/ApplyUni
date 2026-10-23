import 'dart:ui';

import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/language_repository.dart';

/// Picks the language the app starts in.
///
/// The rule (data-model.md, "AppLanguage"):
///
/// 1. A valid saved choice wins.
/// 2. Otherwise, Arabic if the device's first preferred locale is Arabic
///    (any region).
/// 3. Otherwise English.
///
/// The result is never saved, so until the user picks a language the device
/// rule is re-evaluated on each launch (research R7).
// Not a UseCase subclass: it never fails, so an Either would only force
// callers to handle a Left that can't happen.
class ResolveInitialLanguageUseCase {
  /// Creates the use case over [_repository].
  const ResolveInitialLanguageUseCase(this._repository);

  final LanguageRepository _repository;

  /// Resolves the start language from the saved choice and [deviceLocales],
  /// the device's preferred locales in order.
  ///
  /// A failure to read the saved choice counts as "nothing saved", so the
  /// app still starts in a sensible language.
  Future<AppLanguage> call(List<Locale> deviceLocales) async {
    final saved = (await _repository.readSaved()).getOrElse((_) => null);
    if (saved != null) return saved;

    // Only the first preferred locale counts: a user who lists English
    // first and Arabic second expects English.
    final first = deviceLocales.isEmpty ? null : deviceLocales.first;
    return first?.languageCode == AppLanguage.ar.name
        ? AppLanguage.ar
        : AppLanguage.en;
  }
}
