import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The programme card at the top of the application form (AP.7): a cap,
/// the programme's name and "Sending to {n} universities".
class ApplyProgrammeCard extends StatelessWidget {
  /// Creates the card for [programme], going to [count] universities.
  const ApplyProgrammeCard({
    required this.programme,
    required this.count,
    super.key,
  });

  /// The programme's name, as the catalogue spells it.
  final String programme;

  /// How many universities the application goes to.
  final int count;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return AppCard(
      child: MergeSemantics(
        child: Row(
          children: [
            Icon(
              AppIcons.graduationCap,
              size: AppIconSizes.rowLarge,
              color: AppColors.navy,
            ),
            SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s4,
                children: [
                  // Programme names read left to right (tasks rule 6).
                  Text(
                    ltr(programme),
                    style: text.rowTitle.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                  Text(
                    context.l10n.applySendingTo(count),
                    style: text.caption.copyWith(color: AppColors.slate),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
