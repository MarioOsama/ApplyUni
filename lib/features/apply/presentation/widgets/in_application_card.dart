import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// U.7's "In your application" card (AP.5; spec 006 US2 #3, FR-006): the
/// selection's programme, "In your application" and Remove, on a university
/// that is in the selection.
///
/// It reads the [SelectionCubit] above it and builds to nothing for any
/// other university, or with no selection (US2 #5). It brings the gap
/// above it, since U.7 places it straight under the stat tiles.
class InApplicationCard extends StatelessWidget {
  /// Creates the card for the university with [universityId].
  const InApplicationCard({required this.universityId, super.key});

  /// The university U.7 shows.
  final int universityId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectionCubit, SelectionState>(
      buildWhen: (before, after) =>
          before.contains(universityId) != after.contains(universityId) ||
          before.selection?.subject != after.selection?.subject,
      builder: (context, state) {
        final selection = state.selection;
        if (selection == null || !selection.contains(universityId)) {
          return const SizedBox.shrink();
        }
        final text = context.appText;
        final l10n = context.l10n;
        return Padding(
          padding: EdgeInsetsDirectional.only(top: AppSpacing.s16),
          child: Container(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s14,
              vertical: AppSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: AppColors.blush,
              borderRadius: AppRadii.fieldBorder,
              border: Border.all(
                color: AppColors.blushLine,
                width: AppStrokes.hairline,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  AppIcons.circleCheck,
                  size: AppIconSizes.rowLarge,
                  color: AppColors.raspberryDeep,
                ),
                SizedBox(width: AppSpacing.s12),
                Expanded(
                  // One item for screen readers: the programme, then
                  // "In your application".
                  child: MergeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ltr(selection.subject.name),
                          style: text.rowTitle.copyWith(color: AppColors.ink),
                        ),
                        Text(
                          l10n.applyInApplication,
                          style: text.caption.copyWith(color: AppColors.navy),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.s12),
                AppTextLink(
                  label: l10n.applyRemove,
                  onTap: () =>
                      context.read<SelectionCubit>().remove(universityId),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
