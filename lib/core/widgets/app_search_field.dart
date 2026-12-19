import 'dart:async';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A search field: a Ghost box with a search glyph and a placeholder, no
/// label (spec 005 U.1, U.4–U.6; the country sheet's A.13 field).
///
/// It has two modes:
///
/// - **Live** ([onChanged]): the student types, and [onChanged] runs on
///   every edit. There is no debounce here: the screen's bloc debounces.
///   With a [clearLabel], a × button shows while there is text; it clears
///   the text and calls `onChanged('')`.
/// - **Entry** ([onTap], no [onChanged]): it looks the same at rest but
///   can't be edited. The whole box is one button, announced with the
///   [hint], that opens another screen (U.1 opens U.4).
///
/// [outlined] draws the frames' Line border, which turns navy while the
/// field has focus. The country sheet passes false: its box has no border.
///
/// The placeholder is also the screen-reader label. The box is the hit
/// area, at least `fieldMinHeight` tall: a tap anywhere in it focuses the
/// field, as in the field frame (spec 003, T071).
class AppSearchField extends StatefulWidget {
  /// Creates a search field. Pass [onChanged] for the live mode, or only
  /// [onTap] for the entry mode.
  const AppSearchField({
    required this.hint,
    this.onChanged,
    this.onTap,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.clearLabel,
    this.textDirection,
    this.outlined = true,
    super.key,
  }) : assert(
         onChanged != null || onTap != null,
         'Pass onChanged (live) or onTap (entry).',
       );

  /// The placeholder, such as "Search universities by name". It is also
  /// the field's screen-reader label.
  final String hint;

  /// Live mode: called with the text on every edit.
  final ValueChanged<String>? onChanged;

  /// Entry mode, when [onChanged] is null: called when the box is tapped.
  final VoidCallback? onTap;

  /// Holds the text. The field makes its own when null.
  final TextEditingController? controller;

  /// The field's focus. The field makes its own when null.
  final FocusNode? focusNode;

  /// Whether the live field takes focus, and raises the keyboard, when it
  /// first appears.
  final bool autofocus;

  /// The × button's screen-reader label, such as "Clear search". With
  /// null there is no × button.
  final String? clearLabel;

  /// The direction of the typed text; null follows the app's direction.
  final TextDirection? textDirection;

  /// Whether the box has a border (Line at rest, navy with focus).
  final bool outlined;

  bool get _isEntry => onChanged == null;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_rebuild);
    _focusNode.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldController =
        oldWidget.controller ?? (_ownController ??= TextEditingController());
    final oldFocus = oldWidget.focusNode ?? (_ownFocusNode ??= FocusNode());
    if (!identical(oldController, _controller)) {
      oldController.removeListener(_rebuild);
      _controller.addListener(_rebuild);
    }
    if (!identical(oldFocus, _focusNode)) {
      oldFocus.removeListener(_rebuild);
      _focusNode.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_rebuild);
    _focusNode.removeListener(_rebuild);
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  // The × and the border follow the text and the focus.
  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _handleBoxTap() {
    if (_focusNode.hasFocus) {
      unawaited(SystemChannels.textInput.invokeMethod<void>('TextInput.show'));
    } else {
      _focusNode.requestFocus();
    }
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    if (widget._isEntry) {
      return InteractiveSurface(
        shape: RoundedRectangleBorder(borderRadius: AppRadii.fieldBorder),
        onTap: widget.onTap,
        semanticLabel: widget.hint,
        child: ExcludeSemantics(child: _box(context, entry: true)),
      );
    }
    return Semantics(
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _handleBoxTap,
        child: _box(context, entry: false),
      ),
    );
  }

  Widget _box(BuildContext context, {required bool entry}) {
    final colors = context.appColors;
    final focused = !entry && _focusNode.hasFocus;
    final clearLabel = widget.clearLabel;
    final showClear =
        !entry && clearLabel != null && _controller.text.isNotEmpty;
    return Container(
      constraints: BoxConstraints(minHeight: fieldMinHeight),
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.s16,
        end: showClear ? fieldSuffixEndInset : AppSpacing.s16,
      ),
      decoration: BoxDecoration(
        color: AppColors.ghost,
        borderRadius: AppRadii.fieldBorder,
        border: widget.outlined
            ? Border.all(
                color: focused ? AppColors.navy : AppColors.line,
                width: focused ? AppStrokes.focus : AppStrokes.hairline,
              )
            : null,
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.search,
            size: AppIconSizes.row,
            color: focused && widget.outlined
                ? AppColors.navy
                : colors.textSecondary,
          ),
          SizedBox(width: AppSpacing.s10),
          Expanded(child: entry ? _hint(context) : _input(context)),
          if (showClear) _ClearButton(label: clearLabel, onTap: _clear),
        ],
      ),
    );
  }

  Widget _hint(BuildContext context) {
    final text = context.appText;
    return Text(
      widget.hint,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.input.copyWith(color: context.appColors.textSecondaryOnTint),
    );
  }

  Widget _input(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      autofocus: widget.autofocus,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      textDirection: widget.textDirection,
      autocorrect: false,
      style: text.input.copyWith(color: colors.textPrimary),
      cursorColor: colors.primary,
      decoration: InputDecoration(
        hintText: widget.hint,
        // Slate Dark: Slate misses AA on Ghost (spec 002 R6).
        hintStyle: text.input.copyWith(color: colors.textSecondaryOnTint),
        // Bare, as in the field frame: the box is drawn around it.
        isCollapsed: true,
        // Not the theme's field height: the box has it, and inside it the
        // text would sit at the top of a second 52-tall box.
        constraints: const BoxConstraints(),
        filled: false,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    );
  }
}

/// The × button: an [AppSizes.minTapTarget] square around a Slate glyph.
class _ClearButton extends StatelessWidget {
  const _ClearButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: const CircleBorder(),
      onTap: onTap,
      semanticLabel: label,
      child: SizedBox.square(
        dimension: AppSizes.minTapTarget,
        child: Center(
          child: Icon(
            AppIcons.circleX,
            size: AppIconSizes.row,
            color: context.appColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
