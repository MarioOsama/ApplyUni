import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/otp_input_formatter.dart';
import 'package:flutter/material.dart';

/// A one-time code as a row of single-digit boxes (A.7, spec 004
/// contracts/shared-components.md).
///
/// One real [TextField] holds the code, so paste, the platform's
/// one-time-code autofill, delete and screen readers all work as for any
/// field. It lies on top of the boxes, transparent, so a tap or a long
/// press on any box reaches it. The boxes are painted from the field
/// tokens: the box being typed has the focused border and the caret, and
/// [hasError] gives every box the error border.
///
/// Input keeps Western digits only, at most [length]; a paste replaces the
/// code when it holds exactly [length] digits (`OtpInputFormatter`). The
/// boxes are always left to right, in both languages (FR-005).
class AppOtpField extends StatefulWidget {
  /// Creates a code field of [length] boxes showing [value].
  const AppOtpField({
    required this.length,
    required this.value,
    required this.onChanged,
    this.onCompleted,
    this.enabled = true,
    this.hasError = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = true,
    super.key,
  });

  /// The number of boxes and digits.
  final int length;

  /// The digits entered so far. The field follows it, so the owner can
  /// clear it.
  final String value;

  /// Called with the digits after every edit.
  final ValueChanged<String> onChanged;

  /// Called once when an edit fills the last box.
  final ValueChanged<String>? onCompleted;

  /// False locks the field and fades the boxes (while a check runs).
  final bool enabled;

  /// Whether every box shows the error border.
  final bool hasError;

  /// What screen readers call the field, such as "Code".
  final String? semanticLabel;

  /// The field's focus node, or null for one the field owns.
  final FocusNode? focusNode;

  /// Whether the field takes focus when it first shows.
  final bool autofocus;

  @override
  State<AppOtpField> createState() => _AppOtpFieldState();
}

class _AppOtpFieldState extends State<AppOtpField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );
  FocusNode? _ownedFocusNode;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(AppOtpField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownedFocusNode)?.removeListener(
        _handleFocusChange,
      );
      if (widget.focusNode != null) {
        _ownedFocusNode?.dispose();
        _ownedFocusNode = null;
      }
      _focusNode.addListener(_handleFocusChange);
    }
    // The owner cleared or replaced the code; only a real difference is
    // copied, so typing doesn't move the caret.
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _ownedFocusNode?.dispose();
    _controller.dispose();
    super.dispose();
  }

  // The boxes show focus, which the TextField doesn't report upward.
  void _handleFocusChange() => setState(() {});

  void _handleChanged(String text) {
    widget.onChanged(text);
    if (text.length == widget.length) widget.onCompleted?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final length = widget.length;
    final value = widget.value;
    final next = math.min(value.length + 1, length);
    final semanticLabel = widget.semanticLabel;
    return Directionality(
      // FR-005: the code reads left to right in Arabic too.
      textDirection: TextDirection.ltr,
      child: Opacity(
        opacity: widget.enabled ? 1 : AppStateTokens.disabledOpacity,
        // A Stack, not a LayoutBuilder, so forms that size to their
        // content (IntrinsicHeight) can hold it.
        child: Stack(
          children: [
            ExcludeSemantics(child: _boxes(context)),
            Positioned.fill(
              // One node with the field's own actions (paste, tap to edit):
              // "Code", the digits so far, and the next box.
              child: Semantics(
                label: semanticLabel,
                hint: context.l10n.otpDigitOf(next, length),
                child: _input(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The row of boxes.
  ///
  /// A box is [AppSizes.otpBoxWidth] wide, never under the 48 tap target.
  /// The gaps are flexible, up to the designed s8: when six boxes don't fit
  /// with it, the gaps narrow instead, so a 360-wide phone at text scale
  /// 1.3 doesn't overflow.
  Widget _boxes(BuildContext context) {
    final value = widget.value;
    final focused = widget.enabled && _focusNode.hasFocus;
    // The box being typed: the next empty one, or the last when full.
    final current = math.min(value.length, widget.length - 1);
    final box = math.max(AppSizes.minTapTarget, AppSizes.otpBoxWidth);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) Flexible(child: SizedBox(width: AppSpacing.s8)),
          _OtpBox(
            width: box,
            digit: i < value.length ? value[i] : null,
            isCurrent: focused && i == current,
            showCaret: focused && i == value.length,
            hasError: widget.hasError,
          ),
        ],
      ],
    );
  }

  Widget _input(BuildContext context) {
    // Transparent: the boxes show the code. The selection is hidden too;
    // the long-press menu (Paste) still works.
    const hidden = Colors.transparent;
    return TextSelectionTheme(
      data: const TextSelectionThemeData(
        selectionColor: hidden,
        selectionHandleColor: hidden,
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        autofocus: widget.autofocus,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.oneTimeCode],
        inputFormatters: [OtpInputFormatter(widget.length)],
        onChanged: _handleChanged,
        autocorrect: false,
        enableSuggestions: false,
        showCursor: false,
        // One line that never scrolls, so a drag over the boxes scrolls
        // the page. Positioned.fill still sizes it to the boxes, so any of
        // them takes a tap.
        scrollPhysics: const NeverScrollableScrollPhysics(),
        style: const TextStyle(color: hidden),
        decoration: const InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
        ),
      ),
    );
  }
}

/// One painted box of [AppOtpField].
class _OtpBox extends StatelessWidget {
  const _OtpBox({
    required this.width,
    required this.digit,
    required this.isCurrent,
    required this.showCaret,
    required this.hasError,
  });

  final double width;
  final String? digit;
  final bool isCurrent;
  final bool showCaret;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (borderColor, borderWidth) = hasError
        ? (colors.errorBorder, AppStrokes.error)
        : isCurrent
        ? (AppColors.navy, AppStrokes.focus)
        : (AppColors.lineStrong, AppStrokes.hairline);
    final digit = this.digit;
    return Container(
      width: width,
      constraints: BoxConstraints(
        minHeight: math.max(AppSizes.otpBoxHeight, AppSizes.minTapTarget),
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: hasError ? colors.errorSurface : AppColors.white,
        borderRadius: AppRadii.fieldBorder,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: digit != null
          ? Text(
              digit,
              style: context.appText.otpDigit.copyWith(
                color: colors.textPrimary,
              ),
            )
          : showCaret
          ? SizedBox(
              width: AppStrokes.caret,
              height: AppSizes.otpCaretHeight,
              child: ColoredBox(color: colors.primary),
            )
          : null,
    );
  }
}
