import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_state.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/offering_row.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/offerings_limit_note.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/pick_universities_heading.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/show_more_row.dart';
import 'package:flutter/widgets.dart';

/// Pick universities' loaded list (AP.3 / AP.4): the programme and how many
/// universities offer it, AP.4's note at the limit, the rows with "Show {n}
/// more", and the note when no other university offers it (US1 #2 – #4).
class PickUniversitiesList extends StatelessWidget {
  /// Creates the list for [state].
  const PickUniversitiesList({
    required this.state,
    required this.onToggle,
    required this.onShowMore,
    super.key,
  });

  /// The loaded screen.
  final PickUniversitiesState state;

  /// A tick or untick on a row.
  final ValueChanged<Offering> onToggle;

  /// "Show {n} more".
  final VoidCallback onShowMore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subject = state.subject;
    if (subject == null) return const SizedBox.shrink();
    final count = state.offerings.length;
    final alone = count == 1;
    return ListView(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenMargin,
        vertical: AppSpacing.sectionGap,
      ),
      children: [
        PickUniversitiesHeading(
          programme: subject.name,
          line: [
            l10n.applyOfferCount(count),
            if (state.limitReached)
              l10n.applyPickHintShort
            else
              l10n.applyPickHint,
          ].join(' '),
        ),
        SizedBox(height: AppSpacing.s16),
        if (state.limitReached) ...[
          const OfferingsLimitNote(),
          SizedBox(height: AppSpacing.s16),
        ],
        AppListCard(
          rows: [
            for (final offering in state.visible)
              OfferingRow.of(
                context,
                key: ValueKey(offering.universityId),
                offering: offering,
                subject: subject,
                checked: state.picked.contains(offering.universityId),
                isStart: offering.universityId == state.startUniversityId,
                onChanged: _canChange(offering)
                    ? (_) => onToggle(offering)
                    : null,
              ),
            if (state.hiddenCount > 0)
              ShowMoreRow.of(
                context,
                count: state.hiddenCount,
                onTap: onShowMore,
              ),
          ],
        ),
        if (alone) ...[
          SizedBox(height: AppSpacing.s16),
          AppBanner.tint(
            title: l10n.applyNoOtherTitle,
            body: l10n.applyNoOtherBody(
              isolate(state.offerings.single.universityName),
            ),
          ),
        ],
      ],
    );
  }

  // At the limit only the ticked rows can change (AP.4).
  bool _canChange(Offering offering) =>
      !state.limitReached || state.picked.contains(offering.universityId);
}
