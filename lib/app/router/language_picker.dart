import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// [language] in its own name; English reads left to right in Arabic.
String appLanguageName(BuildContext context, AppLanguage language) =>
    switch (language) {
      AppLanguage.en => ltr(context.l10n.languageEnglish),
      AppLanguage.ar => context.l10n.languageArabic,
    };

/// The language sheet (G.8, ST.3): picking the other language switches the
/// app at once; picking the current one or dismissing the sheet changes
/// nothing. There is no Save.
///
/// Shared by the guest and the signed-in Profile tab, which both list the
/// Language row.
Future<void> pickAppLanguage(BuildContext context) async {
  final l10n = context.l10n;
  final locale = context.read<LocaleCubit>();
  final current = locale.state.language;
  final picked = await showAppPickerSheet<AppLanguage>(
    context,
    title: l10n.languageRowLabel,
    message: l10n.languageSheetBody,
    items: [
      for (final language in AppLanguage.values)
        AppPickerItem(
          label: appLanguageName(context, language),
          value: language,
        ),
    ],
    selected: current,
    closeLabel: l10n.actionClose,
  );
  if (picked != null && picked != current) {
    unawaited(locale.setLanguage(picked));
  }
}
