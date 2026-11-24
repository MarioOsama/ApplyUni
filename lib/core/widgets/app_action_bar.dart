import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_icon_button.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The three main-button looks of S:ActionBar.
enum _ActionBarVariant { primary, navy, contact }

/// The bar pinned at the bottom of a flow or detail screen (S:ActionBar,
/// FR-029), holding the screen's main action.
///
/// - [AppActionBar.primary]: the primary gradient button, with an optional
///   [icon] before its label (spec 006, F.2's compare icon).
/// - [AppActionBar.navy]: a navy button, to confirm a picker.
/// - [AppActionBar.contact]: a 56-tall navy outline with a message icon,
///   for "Contact ApplyUni".
///
/// Optional parts, each shown only when given:
/// - a save button (an outlined heart, announced "Save") before the main
///   button, when [onSave] is set, or the [leading] widget in its place;
/// - a secondary outline action below it, when [secondaryLabel] is set;
/// - a centred Slate caption at the bottom, when [caption] is set.
///
/// The bar is white with a top Line hairline and owns the bottom safe
/// area: below its content it pads the inset or [AppSpacing.s12], whichever
/// is larger, so a phone with no inset (3-button navigation) still keeps
/// the button off the screen edge. Host it where nothing else pads the
/// inset, such as `AppScaffold`'s action bar slot.
///
/// While [isLoading] the main button shows a spinner and ignores taps; it
/// keeps its size and colours (R13).
class AppActionBar extends StatelessWidget {
  /// A bar whose main action is the primary gradient button.
  const AppActionBar.primary({
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.onSave,
    this.leading,
    this.secondaryLabel,
    this.onSecondary,
    this.caption,
    super.key,
  }) : assert(
         leading == null || onSave == null,
         'Pass leading or onSave, not both',
       ),
       _variant = _ActionBarVariant.primary;

  /// A bar whose main action is a navy button, for confirming a picker.
  const AppActionBar.navy({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.onSave,
    this.leading,
    this.secondaryLabel,
    this.onSecondary,
    this.caption,
    super.key,
  }) : assert(
         leading == null || onSave == null,
         'Pass leading or onSave, not both',
       ),
       icon = null,
       _variant = _ActionBarVariant.navy;

  /// A bar whose main action is the navy outline contact button.
  const AppActionBar.contact({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.onSave,
    this.leading,
    this.secondaryLabel,
    this.onSecondary,
    this.caption,
    super.key,
  }) : assert(
         leading == null || onSave == null,
         'Pass leading or onSave, not both',
       ),
       icon = null,
       _variant = _ActionBarVariant.contact;

  /// The main button's label.
  final String label;

  /// Called when the main button is tapped. Null disables it.
  final VoidCallback? onPressed;

  /// An icon before the main button's label, or null for none. Only the
  /// primary and navy bars show it.
  final IconData? icon;

  /// Whether the main action is running: a spinner replaces its content and
  /// taps are ignored.
  final bool isLoading;

  /// Called when the save button is tapped. The save button shows only when
  /// this is set.
  final VoidCallback? onSave;

  /// A widget before the main button in place of the save button, such as
  /// another feature's own heart (spec 006, F.7), or null for none. Pass
  /// it or [onSave], not both.
  final Widget? leading;

  /// The secondary outline action's label. The action shows only when this
  /// is set.
  final String? secondaryLabel;

  /// Called when the secondary action is tapped. Null disables it.
  final VoidCallback? onSecondary;

  /// A short note under the buttons, for example "Free · about 3 minutes".
  final String? caption;

  final _ActionBarVariant _variant;

  @override
  Widget build(BuildContext context) {
    final onSave = this.onSave;
    final leading = this.leading;
    final secondaryLabel = this.secondaryLabel;
    final caption = this.caption;
    final main = switch (_variant) {
      _ActionBarVariant.primary => AppButton.primary(
        label: label,
        icon: icon,
        onPressed: onPressed,
        isLoading: isLoading,
      ),
      _ActionBarVariant.navy => AppButton.navy(
        label: label,
        icon: icon,
        onPressed: onPressed,
        isLoading: isLoading,
      ),
      _ActionBarVariant.contact => _ContactButton(
        label: label,
        onPressed: onPressed,
        isLoading: isLoading,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
        ),
      ),
      child: Padding(
        // The top adds the hairline, which the border paints over the box's
        // edge, so the s12 is measured below it as in the export.
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.screenMargin,
          end: AppSpacing.screenMargin,
          top: AppStrokes.hairline + AppSpacing.s12,
          bottom: math.max(
            MediaQuery.paddingOf(context).bottom,
            AppSpacing.s12,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            Row(
              spacing: AppSpacing.s10,
              children: [
                if (onSave != null)
                  AppIconButton.outlined(
                    icon: AppIcons.heart,
                    semanticLabel: context.l10n.actionSave,
                    onPressed: onSave,
                  )
                else
                  ?leading,
                Expanded(child: main),
              ],
            ),
            if (secondaryLabel != null)
              AppButton.outline(label: secondaryLabel, onPressed: onSecondary),
            if (caption != null)
              Text(
                caption,
                style: context.appText.caption.copyWith(color: AppColors.slate),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

/// The contact variant's main button: a 56-tall navy outline with a message
/// icon and the 17/700 `buttonContact` label.
///
/// Built here rather than as an `AppButton` variant: `AppButton.outline` is
/// the 52-tall secondary with a 16-pt label, and this bar is the only place
/// the export draws the taller one. It follows `AppButton`'s rules: the
/// height is a floor, the label wraps, and the states are derived.
class _ContactButton extends StatelessWidget {
  const _ContactButton({
    required this.label,
    required this.onPressed,
    required this.isLoading,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s8,
      children: [
        Icon(
          AppIcons.messageCircle,
          size: AppIconSizes.row,
          color: AppColors.navy,
        ),
        Flexible(
          child: Text(
            label,
            style: context.appText.buttonContact.copyWith(
              color: AppColors.navy,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    Widget button = InteractiveSurface(
      shape: AppRadii.pillShape,
      onTap: onPressed,
      semanticLabel: isLoading ? context.l10n.loadingLabel : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: AppSizes.buttonHeight),
        child: DecoratedBox(
          // The side is inside the pill, so the outer height stays the
          // token, like the export's `box-sizing: border-box`.
          decoration: ShapeDecoration(
            shape: AppRadii.pillShape.copyWith(
              side: BorderSide(
                color: AppColors.navy,
                width: AppStrokes.outline,
              ),
            ),
          ),
          child: Padding(
            // The export sets no side padding; this is AppButton.outline's,
            // so a long label never touches the border.
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s22 + AppStrokes.outline,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: isLoading ? _Loading(content: content) : content,
            ),
          ),
        ),
      ),
    );
    if (isLoading) {
      // Loading is not disabled: the button keeps its opacity (R13), so
      // input is blocked around the surface instead of dropping onPressed.
      button = IgnorePointer(child: ExcludeFocus(child: button));
    }
    return button;
  }
}

/// The spinner over the content, which stays laid out but hidden so the
/// button keeps its idle size, as in `AppButton`.
class _Loading extends StatelessWidget {
  const _Loading({required this.content});

  final Widget content;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: content,
        ),
        ExcludeSemantics(
          child: SizedBox.square(
            dimension: AppStateTokens.loadingIndicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: AppStateTokens.loadingStroke,
              color: AppColors.navy,
              // The theme's Line track would draw a ring inside the outline.
              backgroundColor: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }
}
