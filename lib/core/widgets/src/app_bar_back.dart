import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bar_frame.dart';
import 'package:apply_uni_app/core/widgets/src/nav_leading_button.dart';
import 'package:flutter/material.dart';

/// The body of `AppAppBar.back` (S:NavBar `isBack`): a back control, the
/// title, and an optional trailing count, for list sub-screens.
class AppBarBack extends StatelessWidget {
  /// See `AppAppBar.back`.
  const AppBarBack({
    required this.title,
    this.onBack,
    this.trailing,
    this.bottom,
    this.bottomFullWidth = false,
    super.key,
  });

  /// See `AppAppBar.title`.
  final String title;

  /// See `AppAppBar.onBack`.
  final VoidCallback? onBack;

  /// See `AppAppBar.trailing`.
  final String? trailing;

  /// See `AppAppBar.bottom`.
  final Widget? bottom;

  /// See `AppAppBar.bottomFullWidth`.
  final bool bottomFullWidth;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final trailing = this.trailing;
    final row = Row(
      children: [
        NavLeadingButton(
          icon: AppIcons.chevronLeft,
          semanticLabel: context.l10n.actionBack,
          onTap: onBack,
        ),
        SizedBox(width: AppSpacing.s6),
        Expanded(
          child: Semantics(
            header: true,
            // The export lets a long title wrap (no nowrap), so it is
            // never cut off.
            child: Text(
              title,
              // `heading` keeps its 1.3 line height (the export's 1.25 is
              // 0.05 off, accepted by Maro); only the weight differs.
              style: text.heading.copyWith(
                color: colors.textPrimary,
                fontWeight: AppFontWeights.extraBold,
              ),
            ),
          ),
        ),
        if (trailing != null) ...[
          SizedBox(width: AppSpacing.s6),
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s4,
            ),
            child: Text(
              trailing,
              maxLines: 1,
              style: text.label.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ],
    );
    final bottom = this.bottom;
    if (bottom != null && bottomFullWidth) {
      // U.2: the header has no side padding; the row keeps the bar's 16 and
      // the chips inset themselves, so they scroll to the screen edges.
      return NavBarFrame(
        top: AppSizes.navTopSub,
        horizontal: 0,
        bottom: AppSpacing.s14,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s16,
              ),
              child: row,
            ),
            SizedBox(height: AppSpacing.s12),
            bottom,
          ],
        ),
      );
    }
    return NavBarFrame(
      top: AppSizes.navTopSub,
      horizontal: AppSpacing.s16,
      bottom: AppSpacing.s14,
      child: bottom == null
          ? row
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row,
                // U.4: 12 under the row, and the field inset 4 more than
                // the bar's 16, so it lines up with the 20 screen margin.
                SizedBox(height: AppSpacing.s12),
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.s4,
                  ),
                  child: bottom,
                ),
              ],
            ),
    );
  }
}
