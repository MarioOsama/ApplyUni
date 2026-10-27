import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What the language pill shows and does on Welcome, and on Sign in and
/// Create account when they are the first screen (A.1, A.10, FR-032).
abstract final class AuthLanguageSwitch {
  /// The language the pill switches to, in its own name ("العربية" while
  /// the app is in English).
  static String label(BuildContext context) =>
      Localizations.localeOf(context).languageCode == AppLanguage.ar.name
      ? context.l10n.languageEnglish
      : context.l10n.languageArabic;

  /// Switches the app between English and Arabic. [LocaleCubit] keeps the
  /// choice for later launches.
  static void toggle(BuildContext context) {
    final locale = context.read<LocaleCubit>();
    unawaited(
      locale.setLanguage(
        locale.state.language == AppLanguage.ar
            ? AppLanguage.en
            : AppLanguage.ar,
      ),
    );
  }
}
