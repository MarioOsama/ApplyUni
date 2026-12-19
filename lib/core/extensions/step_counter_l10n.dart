import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';

/// The "n / m" step count, drawn the same way in both languages.
extension StepCounterL10n on AppLocalizations {
  /// [stepCounter] laid out left to right, so "1 / 2" is drawn "1 / 2" in
  /// Arabic too.
  ///
  /// In an RTL paragraph the spaced slash is neutral and takes the
  /// paragraph's direction, so the plain string is drawn "2 / 1". The LRI
  /// isolate ([ltr]) fixes that for every place that shows a count (the step
  /// header and the modal bars), and English is drawn as before. The marks
  /// draw nothing; a screen-reader label made from this string should pass
  /// through [withoutIsolates].
  String stepCounterLtr(int step, int total) => ltr(stepCounter(step, total));
}
