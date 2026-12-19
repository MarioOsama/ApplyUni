import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Shorthand access to the generated localizations from a [BuildContext].
extension ContextL10n on BuildContext {
  /// The [AppLocalizations] for the active locale.
  ///
  /// Non-nullable because `l10n.yaml` sets `nullable-getter: false`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
