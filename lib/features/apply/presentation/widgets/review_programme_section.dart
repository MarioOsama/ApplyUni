import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/programme_meta.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/review_section.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/widgets.dart';

/// Review's Programme section (AP.9): the programme's name over
/// "{field} · {level}"; Edit opens the selection sheet (AP.6).
class ReviewProgrammeSection extends StatelessWidget {
  /// Creates the section for [programme].
  const ReviewProgrammeSection({
    required this.programme,
    required this.labels,
    required this.onEdit,
    super.key,
  });

  /// The selection's programme.
  final Programme programme;

  /// The catalogue's level and field names, or [ProgrammeLabels.none].
  final ProgrammeLabels labels;

  /// Edit; null while sending.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return ReviewSection(
      title: context.l10n.applyProgrammeHeading,
      onEdit: onEdit,
      child: AppCard(
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ltr(programme.name),
                style: text.cardName.copyWith(color: AppColors.ink),
              ),
              SizedBox(height: AppSpacing.s4),
              Text(
                programmeMeta(context, programme, labels),
                style: text.caption.copyWith(color: AppColors.slate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
