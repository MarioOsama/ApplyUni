import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/widgets.dart';

/// "{field} · {level}" under a programme's name, on the selection sheet
/// (AP.6) and on Review (AP.9).
///
/// The level is named in the app's language as Explore names it; until the
/// catalogue's list is read it is the English name the programme carries.
String programmeMeta(
  BuildContext context,
  Programme programme,
  ProgrammeLabels labels,
) {
  final level = labels.levelOf(programme);
  final levelName = level == null
      ? ltr(programme.level.name)
      : Localizations.localeOf(context).languageCode == 'ar'
      ? isolate(level.arabicName)
      : level.nameEn;
  return context.l10n.applyProgrammeMeta(
    ltr(labels.fieldOf(programme)),
    levelName,
  );
}
