import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';

/// The bubble tones of C:EmptyState, and the success one of spec 009's
/// CT.5.
enum AppEmptyTone {
  /// A Blush bubble with a Raspberry Deep icon: an empty list or a
  /// placeholder, where nothing went wrong.
  blush,

  /// A white bubble with a Line border and a navy icon: errors and
  /// offline, where the brand colour would read as a warning.
  neutral,

  /// A Success Tint bubble with a Success icon: a done state, such as
  /// "Message sent" (spec 009, CT.5).
  success,
}

/// A centred message for a screen with nothing to show (C:EmptyState,
/// FR-026): an icon bubble, a title, a body and up to two actions.
///
/// Actions are optional: none (a tab placeholder), a primary, or a primary
/// and a secondary. Each label comes with its callback, and a secondary
/// needs a primary; both are asserted. With no actions the state ends at
/// the body, with no gap left below it.
///
/// It does not scroll: the page around it does (`AppScaffold`), so it can
/// sit in a scroll view or be centred in a fixed area. The error and
/// offline presets are `AppErrorState` and `AppOfflineState`.
class AppEmptyState extends StatelessWidget {
  /// Creates an empty state.
  const AppEmptyState({
    required this.icon,
    required this.title,
    required this.body,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.tone = AppEmptyTone.blush,
    super.key,
  }) : assert(
         (primaryLabel == null) == (onPrimary == null),
         'primaryLabel and onPrimary are given together or not at all.',
       ),
       assert(
         (secondaryLabel == null) == (onSecondary == null),
         'secondaryLabel and onSecondary are given together or not at all.',
       ),
       assert(
         secondaryLabel == null || primaryLabel != null,
         'A secondary action needs a primary action.',
       );

  /// The bubble's glyph, usually an `AppIcons` constant.
  final IconData icon;

  /// The headline, for example "Nothing saved yet".
  final String title;

  /// What the student can do about it.
  final String body;

  /// The primary action's label, shown as an `AppButton.primary`.
  final String? primaryLabel;

  /// Called by the primary action.
  final VoidCallback? onPrimary;

  /// The secondary action's label, shown as an `AppButton.outline` below
  /// the primary.
  final String? secondaryLabel;

  /// Called by the secondary action.
  final VoidCallback? onSecondary;

  /// The bubble's colours.
  final AppEmptyTone tone;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final primaryLabel = this.primaryLabel;
    final secondaryLabel = this.secondaryLabel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconBubble(
          icon: icon,
          size: AppSizes.emptyBubble,
          iconSize: AppIconSizes.empty,
          background: switch (tone) {
            AppEmptyTone.blush => AppColors.blush,
            AppEmptyTone.neutral => AppColors.white,
            AppEmptyTone.success => AppColors.successTint,
          },
          iconColor: switch (tone) {
            AppEmptyTone.blush => AppColors.raspberryDeep,
            AppEmptyTone.neutral => AppColors.navy,
            AppEmptyTone.success => AppColors.success,
          },
          borderColor: tone == AppEmptyTone.neutral ? AppColors.line : null,
        ),
        SizedBox(height: AppSpacing.s14),
        // Its own node, so the header role marks the title and not the
        // page it would otherwise merge into.
        Semantics(
          container: true,
          header: true,
          child: Text(title, style: text.title, textAlign: TextAlign.center),
        ),
        SizedBox(height: AppSpacing.s14),
        // Navy as C:EmptyState draws it: it passes AA on Ghost, unlike the
        // Slate that R6 moves to Slate Dark (Maro, 2026-10-25).
        Text(
          body,
          style: text.body.copyWith(color: AppColors.navy),
          textAlign: TextAlign.center,
        ),
        if (primaryLabel != null) ...[
          // The export's 14 column gap plus the actions' 10 top margin.
          SizedBox(height: AppSpacing.s24),
          AppButton.primary(label: primaryLabel, onPressed: onPrimary),
          if (secondaryLabel != null) ...[
            SizedBox(height: AppSpacing.s10),
            AppButton.outline(label: secondaryLabel, onPressed: onSecondary),
          ],
        ],
      ],
    );
  }
}
