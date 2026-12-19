import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The top of the onboarding and auth screens (A.2, A.3, A.5): a back
/// control and, on the numbered steps, an "n / m" count over a progress
/// line, or a plain [endLabel] naming where back leads (A.15's "Profile",
/// spec 004).
///
/// It sits directly under the status bar; the page keeps it clear of the
/// top inset, as `AppScaffold` does when there is no nav bar. The back
/// chevron mirrors in Arabic, so it points right there.
///
/// The line is the design's single navy fill on a Line track, not
/// `AppProgressSegments`, which is the multi-colour application tracker.
class AppStepHeader extends StatelessWidget {
  /// Creates the header. Give both [step] and [total], or neither, and
  /// not with an [endLabel].
  const AppStepHeader({
    this.onBack,
    this.step,
    this.total,
    this.endLabel,
    super.key,
  }) : assert(
         (step == null) == (total == null),
         'Give both step and total, or neither.',
       ),
       assert(
         endLabel == null || step == null,
         'A header shows a step count or an end label, not both.',
       );

  /// Goes back. Null disables the control.
  final VoidCallback? onBack;

  /// The current step, 1-based; null hides the count and the line.
  final int? step;

  /// The number of steps; null hides the count and the line.
  final int? total;

  /// Text at the end side, in the count's style, with no line under it;
  /// null shows nothing there. It wraps rather than being cut off.
  final String? endLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final endLabel = this.endLabel;
    final endStyle = context.appText.navAction.copyWith(
      color: context.appColors.textSecondary,
    );
    // Records, so each branch reads both values without `!`.
    final progress = switch ((step, total)) {
      (final int step, final int total) when total > 0 => (
        step.clamp(0, total),
        total,
      ),
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(
            top: AppSizes.navTopSub,
            start: AppSpacing.s16,
            end: AppSpacing.s16,
          ),
          child: Row(
            children: [
              _BackButton(label: l10n.actionBack, onTap: onBack),
              if (endLabel != null) ...[
                SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(end: AppSpacing.s6),
                    child: Text(
                      endLabel,
                      textAlign: TextAlign.end,
                      style: endStyle,
                    ),
                  ),
                ),
              ] else
                const Spacer(),
              if (progress case (final step, final total))
                Padding(
                  padding: EdgeInsetsDirectional.only(end: AppSpacing.s6),
                  child: Semantics(
                    // "2 of 3" reads better than "2 slash 3".
                    label: l10n.stepOfTotal(step, total),
                    excludeSemantics: true,
                    child: Text(
                      l10n.stepCounterLtr(step, total),
                      style: endStyle,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (progress case (final step, final total))
          Padding(
            padding: EdgeInsetsDirectional.only(
              top: AppSpacing.s14,
              start: AppSpacing.screenMargin,
              end: AppSpacing.screenMargin,
            ),
            child: _ProgressLine(fraction: step / total),
          ),
      ],
    );
  }
}

/// The 44 Ghost circle with a back chevron, taking taps across 48.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: const CircleBorder(),
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        width: AppSizes.floatingButton,
        height: AppSizes.floatingButton,
        decoration: const BoxDecoration(
          color: AppColors.ghost,
          shape: BoxShape.circle,
        ),
        child: Icon(
          AppIcons.chevronLeft,
          size: AppIconSizes.rowLarge,
          color: AppColors.navy,
        ),
      ),
    );
  }
}

/// A Line track filled in navy from the start side up to [fraction]. The
/// count above it already tells screen readers the step.
class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.stepProgress,
      decoration: const BoxDecoration(
        color: AppColors.line,
        borderRadius: AppRadii.pillBorder,
      ),
      alignment: AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: fraction,
        heightFactor: 1,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: AppRadii.pillBorder,
          ),
        ),
      ),
    );
  }
}
