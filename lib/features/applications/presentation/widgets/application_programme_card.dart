import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/long_day_format.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_labels_text.dart';
import 'package:flutter/widgets.dart';

/// The programme card at the top of one application's details (MA.2; spec
/// 007 US2): the programme's name, its field and level, and the day it was
/// sent.
///
/// It is plain content: the card does not open anything. [labels] arrive
/// after the application, so a card with none yet shows the name and the
/// date alone, and gains the "field · level" line when they come. There is
/// no status of any kind (spec 007).
class ApplicationProgrammeCard extends StatelessWidget {
  /// Creates the card for [application].
  const ApplicationProgrammeCard({
    required this.application,
    this.labels,
    super.key,
  });

  /// The application to draw.
  final ApplicationSummary application;

  /// Its field and level, or null while they load or when the catalogue
  /// has none.
  final ApplicationLabels? labels;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context);
    final name = application.programmeName?.trim();
    // A programme with no name in the reply still has a card. The name is
    // an LTR isolate, as programme names are everywhere in the app.
    final title = name == null || name.isEmpty
        ? l10n.applicationsUnavailable
        : ltr(name);
    final line = labels?.lineFor(locale);
    final sentText = l10n.applicationsDetailSentOn(
      formatLongDay(application.sentOn, locale),
    );

    // One item for a screen reader, read from the programme down.
    final spoken = [title, ?line, sentText].map(withoutIsolates).join('. ');

    return Semantics(
      container: true,
      label: spoken,
      excludeSemantics: true,
      child: AppCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: text.title.copyWith(color: colors.textPrimary),
            ),
            if (line != null) ...[
              SizedBox(height: AppSpacing.s6),
              Text(
                line,
                style: text.bodyNote.copyWith(color: colors.textSecondary),
              ),
            ],
            SizedBox(height: AppSpacing.s14),
            Row(
              children: [
                Icon(
                  AppIcons.calendar,
                  size: AppIconSizes.inline,
                  color: AppColors.navy,
                ),
                SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Text(
                    sentText,
                    style: text.bodyNote.copyWith(color: AppColors.navy),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
