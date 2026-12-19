import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The text-button variants of C:Button, and the destructive fill drawn for
/// spec 009's account deletion (AD.1 to AD.7).
enum _ButtonVariant { primary, navy, outline, text, destructive }

/// A labelled button (C:Button, FR-016): the page's main action, a
/// secondary action, or a quiet text action.
///
/// - [AppButton.primary]: the Raspberry Deep → Raspberry gradient (FR-043).
/// - [AppButton.navy]: a navy fill.
/// - [AppButton.outline]: a navy outline, for the second action.
/// - [AppButton.text]: navy text with no fill. It is a button, not a link,
///   so it is navy as C:Button draws it, not the theme's raspberry link
///   colour.
/// - [AppButton.destructive]: a solid Raspberry Deep fill with a white label,
///   for an action that can't be undone (spec 009, AD.1 to AD.7).
///
/// The design heights are floors: at a large text scale a long label wraps
/// and the button grows rather than clipping it. With [expand] it fills the
/// width its parent allows; otherwise it is as wide as its content.
///
/// The derived states (FR-051, research R13) come from
/// [InteractiveSurface]: pressed, focus ring and, when [onPressed] is null,
/// disabled. While [isLoading], a spinner replaces the label and icon, the
/// button keeps its size and colours, ignores taps and is announced as a
/// disabled "Loading" button.
class AppButton extends StatelessWidget {
  /// The main action: the primary gradient with a white label.
  const AppButton.primary({
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.busyLabel,
    super.key,
  }) : _variant = _ButtonVariant.primary;

  /// A filled navy button with a white label.
  const AppButton.navy({
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.busyLabel,
    super.key,
  }) : _variant = _ButtonVariant.navy;

  /// A navy outline with a navy label, for a secondary action.
  const AppButton.outline({
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.busyLabel,
    super.key,
  }) : _variant = _ButtonVariant.outline;

  /// Navy text with no fill or border, for a quiet action.
  const AppButton.text({
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.busyLabel,
    super.key,
  }) : _variant = _ButtonVariant.text;

  /// A filled Raspberry Deep button with a white label, for an action that
  /// can't be undone, such as deleting the account (spec 009, AD.1).
  const AppButton.destructive({
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.semanticLabel,
    this.busyLabel,
    super.key,
  }) : _variant = _ButtonVariant.destructive;

  /// The visible label.
  final String label;

  /// Called on tap. Null disables the button.
  final VoidCallback? onPressed;

  /// An optional icon before the label, usually an `AppIcons` constant.
  final IconData? icon;

  /// Whether the action is running: a spinner replaces the content and
  /// taps are ignored, at the same size and colours. Screen readers hear
  /// "Loading", disabled.
  final bool isLoading;

  /// Whether the button fills the available width (true) or hugs its
  /// content (false).
  final bool expand;

  /// What a screen reader says instead of [label], when the label alone is
  /// ambiguous (for example "Apply to Istanbul University" for "Apply").
  final String? semanticLabel;

  /// What the button says while [isLoading], such as "Deleting…": a spinner
  /// before this text replaces the content (AD.6), and screen readers hear
  /// it. Without it only the spinner shows, and they hear "Loading".
  final String? busyLabel;

  final _ButtonVariant _variant;

  bool get _filled =>
      _variant == _ButtonVariant.primary ||
      _variant == _ButtonVariant.navy ||
      _variant == _ButtonVariant.destructive;

  TextStyle _labelStyle(AppTextStyles text) => switch (_variant) {
    _ButtonVariant.primary ||
    _ButtonVariant.navy ||
    _ButtonVariant.destructive => text.button,
    _ButtonVariant.outline => text.buttonSecondary,
    _ButtonVariant.text => text.buttonText,
  };

  double get _paddingX => switch (_variant) {
    _ButtonVariant.primary ||
    _ButtonVariant.navy ||
    _ButtonVariant.destructive => AppSpacing.s24,
    // The export's `box-sizing: border-box` puts the 22 padding inside
    // the border, which the decoration paints over this padding.
    _ButtonVariant.outline => AppSpacing.s22 + AppStrokes.outline,
    _ButtonVariant.text => 0.0,
  };

  /// The width this button needs to show [label] on one line, at the
  /// current text scale and direction: the label's own width plus the
  /// button's horizontal padding (an [icon] is not counted).
  ///
  /// For layouts that put buttons side by side only when none of the
  /// labels would wrap.
  double singleLineWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: _labelStyle(context.appText)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width + 2 * _paddingX;
  }

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final foreground = _filled ? AppColors.white : AppColors.navy;
    final textStyle = _labelStyle(text).copyWith(color: foreground);
    final minHeight = switch (_variant) {
      _ButtonVariant.primary ||
      _ButtonVariant.navy ||
      _ButtonVariant.destructive => AppSizes.buttonHeight,
      _ButtonVariant.outline => AppSizes.buttonSecondaryHeight,
      // C:Button draws the text button at a 44 minimum, the same visual
      // floor as the floating button; the hit area is still minTapTarget.
      _ButtonVariant.text => AppSizes.floatingButton,
    };
    final paddingX = _paddingX;
    final isText = _variant == _ButtonVariant.text;

    final content = _Content(
      label: label,
      icon: icon,
      style: textStyle,
      iconColor: foreground,
      iconSize: isText ? AppIconSizes.inline : AppIconSizes.row,
      gap: isText ? AppSpacing.s6 : AppSpacing.s8,
      // A caller's semanticLabel replaces the label instead of being read
      // before it.
      excludeLabelSemantics: semanticLabel != null,
    );

    final visual = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: DecoratedBox(
        decoration: _decoration(),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: paddingX),
          // Factors of 1 keep the content's own size; the min height and
          // FillWidth's tight width then centre it, without the box growing
          // to the screen's height the way a plain Center would.
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: isLoading
                ? _Loading(
                    content: content,
                    color: foreground,
                    busyLabel: busyLabel,
                    style: textStyle,
                  )
                : content,
          ),
        ),
      ),
    );

    Widget button = InteractiveSurface(
      shape: AppRadii.pillShape,
      filled: _filled,
      onTap: onPressed,
      semanticLabel: semanticLabel,
      child: visual,
    );
    if (isLoading) {
      // Loading looks enabled: the button keeps its colours and opacity
      // (R13), so input is blocked around the surface rather than by
      // dropping its callback, which would dim it. IgnorePointer also drops
      // the semantic tap. Screen readers still hear it as disabled: the
      // surface's own node (always enabled while it has a callback) is
      // replaced by one that says "Loading", disabled.
      button = Semantics(
        container: true,
        button: true,
        enabled: false,
        label: busyLabel ?? context.l10n.loadingLabel,
        child: ExcludeSemantics(
          child: IgnorePointer(child: ExcludeFocus(child: button)),
        ),
      );
    }
    return expand ? FillWidth(child: button) : button;
  }

  ShapeDecoration _decoration() {
    return switch (_variant) {
      _ButtonVariant.primary => const ShapeDecoration(
        gradient: AppGradients.primary,
        shape: AppRadii.pillShape,
      ),
      _ButtonVariant.navy => const ShapeDecoration(
        color: AppColors.navy,
        shape: AppRadii.pillShape,
      ),
      _ButtonVariant.destructive => const ShapeDecoration(
        color: AppColors.raspberryDeep,
        shape: AppRadii.pillShape,
      ),
      // The side is inside the pill, so the outer height stays the token,
      // like the export's `box-sizing: border-box`.
      _ButtonVariant.outline => ShapeDecoration(
        shape: AppRadii.pillShape.copyWith(
          side: BorderSide(color: AppColors.navy, width: AppStrokes.outline),
        ),
      ),
      _ButtonVariant.text => const ShapeDecoration(shape: AppRadii.pillShape),
    };
  }
}

/// The optional leading icon and the label.
///
/// A `Row`, not a `WidgetSpan` in the label: a `WidgetSpan` scales with the
/// text, which would draw the icon and gap 1.3 times their tokens at a 1.3
/// text scale, while every other icon in the system keeps its size. The
/// label is a loose `Flexible` in a min-size row, so it wraps when the
/// width is bounded and still lays out when it is not (a content-width
/// button inside a `Row`).
class _Content extends StatelessWidget {
  const _Content({
    required this.label,
    required this.icon,
    required this.style,
    required this.iconColor,
    required this.iconSize,
    required this.gap,
    required this.excludeLabelSemantics,
  });

  final String label;
  final IconData? icon;
  final TextStyle style;
  final Color iconColor;
  final double iconSize;
  final double gap;
  final bool excludeLabelSemantics;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final text = Text(label, style: style, textAlign: TextAlign.center);
    return ExcludeSemantics(
      excluding: excludeLabelSemantics,
      child: icon == null
          ? text
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: iconSize, color: iconColor),
                SizedBox(width: gap),
                Flexible(child: text),
              ],
            ),
    );
  }
}

/// The spinner over the content, which stays laid out but invisible so
/// the button keeps its idle size in every language and text scale.
class _Loading extends StatelessWidget {
  const _Loading({
    required this.content,
    required this.color,
    required this.busyLabel,
    required this.style,
  });

  final Widget content;
  final Color color;
  final String? busyLabel;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final busyLabel = this.busyLabel;
    if (busyLabel != null) {
      // AD.6: the spinner before the busy text, as the frame draws it.
      return ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: AppStateTokens.loadingIndicatorSize,
              child: CircularProgressIndicator(
                strokeWidth: AppStateTokens.loadingStroke,
                color: color,
                backgroundColor: Colors.transparent,
              ),
            ),
            SizedBox(width: AppSpacing.s8),
            Flexible(
              child: Text(
                busyLabel,
                style: style,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }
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
              color: color,
              // The theme's Line track would draw a ring on the fill.
              backgroundColor: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }
}
