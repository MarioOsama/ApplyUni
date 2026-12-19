import 'package:apply_uni_app/core/extensions/context_l10n.dart';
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
import 'package:apply_uni_app/features/applications/presentation/widgets/application_logo_stack.dart';
import 'package:flutter/material.dart';

/// One application on MA.1: the programme, its field and level, the
/// universities' logos and count, and the day it was sent (spec 007 US1).
///
/// The whole card is one tap target that opens the application ([onTap]).
/// There is no status of any kind (spec 007). [labels] arrive after the
/// list, so a card with none yet shows the programme, the logos and the
/// date alone, and gains its second line when they come.
class ApplicationCard extends StatelessWidget {
  /// Creates the card for [application].
  const ApplicationCard({
    required this.application,
    required this.onTap,
    this.labels = ApplicationLabels.none,
    super.key,
  });

  /// The application to draw.
  final ApplicationSummary application;

  /// Its field and level, or [ApplicationLabels.none] while they load or
  /// when the catalogue has none.
  final ApplicationLabels labels;

  /// Called when the card is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    final locale = Localizations.localeOf(context);
    final name = application.programmeName;
    // A programme with no name in the reply still has a card.
    final title = name == null ? l10n.applicationsUnavailable : isolate(name);
    final line = labels.lineFor(locale);
    final count = application.universities.length;
    final countText = l10n.applicationsUniversityCount(count);
    final sentText = l10n.applicationsSentOn(
      formatLongDay(application.sentOn, locale),
    );

    // One item for a screen reader, read from the programme down.
    final spoken = [
      title,
      ?line,
      if (count > 0) countText,
      sentText,
    ].map(withoutIsolates).join('. ');

    return Semantics(
      container: true,
      button: true,
      label: spoken,
      onTap: onTap,
      excludeSemantics: true,
      child: AppCard(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyStrong,
                  ),
                ),
                SizedBox(width: AppSpacing.s8),
                // Mirrors in Arabic: AppIcons.chevronRight matches the text
                // direction.
                Icon(
                  AppIcons.chevronRight,
                  size: AppIconSizes.row,
                  color: colors.textSecondary,
                ),
              ],
            ),
            if (line != null) ...[
              SizedBox(height: AppSpacing.s4),
              Text(
                line,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyNote.copyWith(color: colors.textSecondary),
              ),
            ],
            SizedBox(height: AppSpacing.s14),
            // Wraps instead of overflowing: at a large text scale on a small
            // phone the date drops under the count.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s12,
              runSpacing: AppSpacing.s6,
              children: [
                if (count > 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ApplicationLogoStack(
                        universities: application.universities,
                      ),
                      SizedBox(width: AppSpacing.s12),
                      Flexible(child: Text(countText, style: text.label)),
                    ],
                  ),
                Text(
                  sentText,
                  style: text.bodyNote.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
