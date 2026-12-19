import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// [language] in its own name; English reads left to right in Arabic.
String appLanguageName(BuildContext context, AppLanguage language) =>
    switch (language) {
      AppLanguage.en => ltr(context.l10n.languageEnglish),
      AppLanguage.ar => context.l10n.languageArabic,
    };

/// The language sheet (ST.3, also G.8's place): option cards for the two
/// languages, the current one selected. Picking the other language switches
/// the app at once; picking the current one or dismissing the sheet changes
/// nothing. There is no Save.
///
/// Shared by the guest and the signed-in Profile tab, which both list the
/// Language row and provide the [SettingsCubit] it applies the pick through.
Future<void> pickAppLanguage(BuildContext context) async {
  final l10n = context.l10n;
  final settings = context.read<SettingsCubit>();
  final picked = await showAppOptionCardSheet<AppLanguage>(
    context,
    title: l10n.languageRowLabel,
    note: l10n.settingsLanguageSheetNote,
    items: [
      // The second line is always the English name, as ST.3 draws it.
      AppOptionCardItem(
        label: appLanguageName(context, AppLanguage.en),
        subLabel: l10n.languageEnglish,
        value: AppLanguage.en,
      ),
      AppOptionCardItem(
        label: appLanguageName(context, AppLanguage.ar),
        subLabel: l10n.languageArabicEnglishName,
        value: AppLanguage.ar,
      ),
    ],
    selected: settings.state.language,
    closeLabel: l10n.actionClose,
  );
  if (picked != null) unawaited(settings.selectLanguage(picked));
}
