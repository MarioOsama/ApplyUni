import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:apply_uni_app/core/widgets/src/field_counter.dart';
import 'package:apply_uni_app/core/widgets/src/field_message.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';

/// The shared body of `AppTextField` and `AppPhoneField` (C:TextField,
/// FR-019): the label, the field box, the valid check and the helper or
/// error message, with an optional [prefix] box before the field.
///
/// The frame, not the theme's `InputDecorator`, owns every visual state:
/// the theme keys borders off real focus, so a focus forced through
/// [ForcedInteractionState] would never reach it, and its faded disabled
/// border would fade twice under [AppStateTokens.disabledOpacity]. The
/// inner `TextField` is bare, with every decoration slot set so the theme
/// can't add a second outline. The label never floats, so it stays visible
/// while typing; screen readers get it as the field's own label.
class FieldFrame extends StatefulWidget {
  /// Creates the frame. The parameters mirror `AppTextField`'s; see there.
  const FieldFrame({
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.isValid = false,
    this.enabled = true,
    this.locked = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.focusNode,
    this.autofillHints,
    this.textDirection,
    this.prefix,
    this.onSubmitted,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.suffix,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
    super.key,
  });

  /// The label above the field, and the field's screen-reader label.
  final String label;

  /// The text being edited, or null for one the frame keeps internally.
  final TextEditingController? controller;

  /// The placeholder shown while the field is empty.
  final String? hint;

  /// The derived helper line under the field (R13). The error replaces it.
  final String? helperText;

  /// The error message. Non-null puts the field in its error state.
  final String? errorText;

  /// Whether to show the valid check at the end. Ignored on error.
  final bool isValid;

  /// False fades the frame and makes the field unfocusable.
  final bool enabled;

  /// Whether the value is read-only: a Ghost box with secondary text and a
  /// lock at the end, which takes no focus and no taps. Not faded.
  final bool locked;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button.
  final TextInputAction? textInputAction;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// The field's focus node, or null for one the frame owns.
  final FocusNode? focusNode;

  /// Autofill hints for the platform's autofill service.
  final Iterable<String>? autofillHints;

  /// Forces the input's direction (LTR for phone numbers, FR-045). A forced
  /// LTR input in an RTL app stays on the field's start side (right), so the
  /// input and its hint sit together; the frame aligns it, callers don't.
  final TextDirection? textDirection;

  /// A box at the start of the field row (the country code). The frame
  /// neither fades nor borders it.
  final Widget? prefix;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether to hide the text being typed (a password).
  final bool obscureText;

  /// Whether the keyboard may autocorrect. Off for passwords.
  final bool autocorrect;

  /// Whether the keyboard may suggest words. Off for passwords.
  final bool enableSuggestions;

  /// A widget at the end of the field, inside its border: the password
  /// field's eye toggle. It should be an [AppSizes.minTapTarget] box around
  /// an [AppIconSizes.row] glyph (see [fieldSuffixEndInset]). It is faded
  /// with the field and replaces the valid check.
  final Widget? suffix;

  /// The fewest lines a multi-line field shows, or null for the box's
  /// minimum height alone.
  final int? minLines;

  /// The most lines before the field scrolls: 1 is the single-line field,
  /// and anything else (null grows without limit) draws it as CT.1's text
  /// area.
  final int? maxLines;

  /// The most characters the field takes, enforced by the input. A
  /// multi-line field also shows a "count/max" counter under the box,
  /// unless an error or helper text takes that line.
  final int? maxLength;

  @override
  State<FieldFrame> createState() => _FieldFrameState();
}

class _FieldFrameState extends State<FieldFrame> {
  FocusNode? _ownedFocusNode;

  // The counter reads the text, so the frame needs a controller even when
  // the caller passes none.
  TextEditingController? _ownedController;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  TextEditingController get _controller =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  bool get _multiline => widget.maxLines != 1;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(FieldFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A caller's controller replaces the one the frame made.
    final owned = _ownedController;
    if (widget.controller != null && owned != null) {
      owned.dispose();
      _ownedController = null;
    }
    if (oldWidget.focusNode == widget.focusNode) return;
    (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(
      _handleFocusChange,
    );
    if (widget.focusNode != null) {
      _ownedFocusNode?.dispose();
      _ownedFocusNode = null;
    }
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _ownedFocusNode?.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  // The border follows focus, which the TextField doesn't report upward.
  void _handleFocusChange() => setState(() {});

  // A tap on the box's padding. Once focused, the keyboard may have been
  // dismissed (Android back) with focus kept, so show it again.
  void _handleBoxTap() {
    if (_focusNode.hasFocus) {
      unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.show'));
    } else {
      _focusNode.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    final enabled = widget.enabled;
    final errorText = widget.errorText;
    final hasError = errorText != null;
    final focused =
        enabled &&
        !widget.locked &&
        (_focusNode.hasFocus ||
            ForcedInteractionState.of(context).contains(WidgetState.focused));

    // Every faded part gets its own Opacity, leaving out [prefix]: the
    // country-code box fades itself when it is disabled (a picker through
    // InteractiveSurface, a fixed code through its own Opacity), and one
    // shared Opacity would fade it twice.
    Widget fade(Widget child) => Opacity(
      opacity: enabled ? 1 : AppStateTokens.disabledOpacity,
      child: child,
    );

    final label = ExcludeSemantics(
      // Read once, as the field's own label (see the Semantics below).
      child: Text(
        widget.label,
        style: text.caption.copyWith(
          // C:TextField bolds the label on error. Slate Dark, not the
          // export's Slate, because fields sit on Ghost (R6).
          fontWeight: hasError ? AppFontWeights.bold : AppFontWeights.semiBold,
          color: hasError ? colors.error : colors.textSecondaryOnTint,
        ),
      ),
    );

    final (borderColor, borderWidth) = hasError
        ? (colors.errorBorder, AppStrokes.error)
        : focused
        ? (AppColors.navy, AppStrokes.focus)
        : (AppColors.lineStrong, AppStrokes.hairline);
    final suffix = widget.suffix;
    final showValid =
        widget.isValid && !hasError && suffix == null && !widget.locked;

    final box = Semantics(
      container: true,
      label: widget.label,
      readOnly: widget.locked,
      validationResult: hasError
          ? SemanticsValidationResult.invalid
          : showValid
          ? SemanticsValidationResult.valid
          : SemanticsValidationResult.none,
      child: GestureDetector(
        // The bare input is one line tall; this lets a tap anywhere in the
        // 52 box, padding included, focus it.
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: enabled && !widget.locked ? _handleBoxTap : null,
        child: Container(
          constraints: BoxConstraints(
            minHeight: _multiline ? textAreaMinHeight : fieldMinHeight,
          ),
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.s16,
            end: suffix == null ? AppSpacing.s16 : fieldSuffixEndInset,
            // A single line is centred in its box; a text area starts at
            // the top, with the design's s12 above and below.
            top: _multiline ? AppSpacing.s12 : 0,
            bottom: _multiline ? AppSpacing.s12 : 0,
          ),
          decoration: BoxDecoration(
            color: hasError
                ? colors.errorSurface
                : widget.locked
                ? AppColors.ghost
                : AppColors.white,
            borderRadius: AppRadii.fieldBorder,
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          child: Row(
            crossAxisAlignment: _multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Expanded(child: _input(context)),
              if (showValid) ...[
                // The export spreads value and check apart with no set gap;
                // s8 keeps a long value off the icon (derived).
                SizedBox(width: AppSpacing.s8),
                Icon(
                  AppIcons.check,
                  size: AppIconSizes.inline,
                  color: colors.success,
                  semanticLabel: context.l10n.validLabel,
                ),
              ],
              ?suffix,
              if (widget.locked) ...[
                SizedBox(width: AppSpacing.s8),
                ExcludeSemantics(
                  child: Icon(
                    AppIcons.lock,
                    size: AppIconSizes.inline,
                    color: colors.textSecondaryOnTint,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    final prefix = widget.prefix;
    final row = prefix == null
        ? fade(box)
        // Both boxes share fieldMinHeight and the input style, so they line
        // up without IntrinsicHeight, which would take the TextField's 48
        // intrinsic and make this field taller than a plain one.
        : Row(
            children: [
              prefix,
              SizedBox(width: AppSpacing.s8),
              Expanded(child: fade(box)),
            ],
          );

    final hasMessage = hasError || widget.helperText != null;
    final maxLength = widget.maxLength;
    // CT.1 draws the count where a message would go: an error or helper
    // text takes that line, and the input still enforces the limit.
    final showCounter = _multiline && maxLength != null && !hasMessage;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        fade(label),
        SizedBox(height: AppSpacing.s4),
        row,
        if (hasMessage) ...[
          SizedBox(height: AppSpacing.s4),
          fade(
            FieldMessage(errorText: errorText, helperText: widget.helperText),
          ),
        ],
        if (showCounter) ...[
          SizedBox(height: AppSpacing.s4),
          fade(
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => FieldCounter(
                length: _controller.text.characters.length,
                maxLength: maxLength,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _input(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      enabled: widget.enabled,
      readOnly: widget.locked,
      // A locked value takes no focus, so no caret or keyboard appears.
      canRequestFocus: !widget.locked,
      enableInteractiveSelection: !widget.locked,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      obscureText: widget.obscureText,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      autofillHints: widget.autofillHints,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      maxLength: widget.maxLength,
      // The frame draws the counter under the box; the input's own would
      // sit inside it.
      buildCounter:
          (
            context, {
            required currentLength,
            required isFocused,
            required maxLength,
          }) => null,
      textAlignVertical: _multiline ? TextAlignVertical.top : null,
      textDirection: widget.textDirection,
      // Forcing LTR makes `start` mean left, so ask for the app's start side.
      textAlign:
          widget.textDirection == TextDirection.ltr &&
              Directionality.of(context) == TextDirection.rtl
          ? TextAlign.right
          : TextAlign.start,
      style: (_multiline ? text.inputMultiline : text.input).copyWith(
        color: widget.locked ? colors.textSecondaryOnTint : colors.textPrimary,
      ),
      // FR-019's raspberry caret, set here so it holds under any theme.
      cursorColor: colors.primary,
      decoration: InputDecoration(
        hintText: widget.hint,
        // Slate Dark on the blush error fill, where Slate misses AA (R6).
        hintStyle: (_multiline ? text.inputMultiline : text.input).copyWith(
          color: widget.errorText != null
              ? colors.textSecondaryOnTint
              : colors.textSecondary,
        ),
        // Bare on purpose: the frame draws the box (see the class doc).
        isCollapsed: true,
        filled: false,
        contentPadding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
      ),
    );
  }
}
