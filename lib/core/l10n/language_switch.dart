import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What a language pill shows and does: on Welcome, on Sign in and Create
/// account when they are the first screen (003 A.1, A.10, FR-032), and on
/// Explore (005 US10).
///
/// It lives in `core/` so features other than auth can use it without
/// importing auth's presentation (CLAUDE.md §4).
abstract final class LanguageSwitch {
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
