import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The selection bar (AP.5; spec 006 US2, FR-006): a navy bar with the
/// programme's name (two lines at most), "{n} of 5 universities" and
/// Review. A tap anywhere on it opens the selection sheet (AP.6).
///
/// It reads the [SelectionCubit] above it and builds to nothing with no
/// selection (US2 #5). It pads the bottom safe area itself, for a page that
/// hosts it as its scaffold's bottom bar; a host with its own bar below
/// (the tab bar, P.1's action bar) removes that inset first.
///
/// The bar is one button for screen readers: "Your application:
/// {programme}, {n} of 5 universities", with Review as its action hint.
class SelectionBar extends StatelessWidget {
  /// Creates the bar; [onContinue] is the sheet's Continue.
  const SelectionBar({this.onContinue, super.key});

  /// What the sheet's Continue does, or null to only close it.
  final SelectionContinue? onContinue;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SelectionCubit, SelectionState>(
      buildWhen: (before, after) => before.selection != after.selection,
      builder: (context, state) {
        final selection = state.selection;
        if (selection == null) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s8,
            ),
            child: _Bar(
              selection: selection,
              onTap: () => showSelectionSheet(context, onContinue: onContinue),
            ),
          ),
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.selection, required this.onTap});

  final Selection selection;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final name = ltr(selection.subject.name);
    return Semantics(
      container: true,
      button: true,
      label: l10n.applyBarLabel(name, selection.count),
      onTap: onTap,
      onTapHint: l10n.applyReview,
      excludeSemantics: true,
      child: Material(
        color: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: AppRadii.cardBorder),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          // No ripple, as the design system's controls: the derived
          // pressed overlay on a filled control only (002 R13).
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(
            AppStateTokens.pressedOverlayOnFilled,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.s14,
              end: AppSpacing.s10,
              top: AppSpacing.s10,
              bottom: AppSpacing.s10,
            ),
            child: Row(
              children: [
                Container(
                  width: AppSizes.logoRow,
                  height: AppSizes.logoRow,
                  decoration: BoxDecoration(
                    color: AppColors.onNavyTile,
                    borderRadius: AppRadii.bubbleBorder,
                  ),
                  child: Icon(
                    AppIcons.fileText,
                    size: AppIconSizes.row,
                    color: AppColors.white,
                  ),
                ),
                SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.navAction.copyWith(color: AppColors.white),
                      ),
                      Text(
                        // Interpolates the int itself: Western digits in
                        // both languages (tasks rule 6).
                        l10n.applyBarCount(selection.count),
                        style: text.statLabel.copyWith(
                          color: AppColors.onNavyMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: AppSpacing.s12),
                // The 40-tall white pill; a larger text scale grows it.
                ConstrainedBox(
                  constraints: BoxConstraints(minHeight: AppSizes.chipMd),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: AppRadii.pillBorder,
                    ),
                    child: Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.s16,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.applyReview,
                            style: text.rowTitle.copyWith(
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
