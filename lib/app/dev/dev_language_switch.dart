import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A dev-flavor control that switches the app language between English and
/// Arabic, to check both locales and both text directions quickly.
///
/// Reads and writes the app-wide [LocaleCubit] provided above it, so the
/// whole shell switches, not just one subtree (research R11). It lives in
/// `lib/app/dev/`, which prod never compiles; the settings screen (spec 010)
/// gives users the real language choice.
class DevLanguageSwitch extends StatelessWidget {
  /// Creates a [DevLanguageSwitch].
  const DevLanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.watch<LocaleCubit>().state.language;

    return Semantics(
      container: true,
      label: l10n.languageSwitchLabel,
      child: SegmentedButton<AppLanguage>(
        // Padded explicitly: the theme default shrink-wraps on desktop, and
        // every target must stay at least 48 x 48 (CLAUDE.md §8).
        style: SegmentedButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        segments: [
          ButtonSegment(
            value: AppLanguage.en,
            label: Text(l10n.languageEnglish),
          ),
          ButtonSegment(
            value: AppLanguage.ar,
            label: Text(l10n.languageArabic),
          ),
        ],
        selected: {language},
        onSelectionChanged: (selection) => unawaited(
          context.read<LocaleCubit>().setLanguage(selection.single),
        ),
      ),
    );
  }
}
