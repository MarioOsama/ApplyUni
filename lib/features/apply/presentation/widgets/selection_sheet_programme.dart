import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/programme_meta.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/material.dart';

/// The programme card at the top of the selection sheet (AP.6): a cap, the
/// programme's name over "{field} · {level}", and Change.
class SelectionSheetProgramme extends StatelessWidget {
  /// Creates the card for [programme], named with [labels].
  const SelectionSheetProgramme({
    required this.programme,
    required this.labels,
    required this.onChange,
    super.key,
  });

  /// The selection's programme.
  final Programme programme;

  /// The catalogue's level and field names, or [ProgrammeLabels.none].
  final ProgrammeLabels labels;

  /// "Change": goes to find another programme (US3 #4).
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: AppColors.ghost,
        borderRadius: AppRadii.fieldBorder,
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.graduationCap,
            size: AppIconSizes.rowLarge,
            color: AppColors.navy,
          ),
          SizedBox(width: AppSpacing.s12),
          Expanded(
            child: MergeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ltr(programme.name),
                    style: text.rowTitle.copyWith(color: AppColors.ink),
                  ),
                  Text(
                    programmeMeta(context, programme, labels),
                    style: text.caption.copyWith(color: AppColors.slate),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: AppSpacing.s12),
          AppTextLink(label: context.l10n.applyChange, onTap: onChange),
        ],
      ),
    );
  }
}
