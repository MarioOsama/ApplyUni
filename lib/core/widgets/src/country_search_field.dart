import 'dart:async';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The country sheet's search field (A.13): a borderless Ghost box with a
/// search glyph and a placeholder, no label.
///
/// The placeholder is also the field's screen-reader label. The field's
/// box is its hit area, at least `fieldMinHeight` tall: the bare input is
/// one line, so a tap anywhere in the box focuses it, as in the field frame
/// (spec 003, T071).
class CountrySearchField extends StatefulWidget {
  /// Creates the field, calling [onChanged] on every edit.
  const CountrySearchField({
    required this.hint,
    required this.onChanged,
    super.key,
  });

  /// The placeholder, such as "Search country or code".
  final String hint;

  /// Called with the text on every edit.
  final ValueChanged<String> onChanged;

  @override
  State<CountrySearchField> createState() => _CountrySearchFieldState();
}

class _CountrySearchFieldState extends State<CountrySearchField> {
  final FocusNode _focusNode = FocusNode();

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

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
    return Semantics(
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: _handleBoxTap,
        child: _box(colors, text),
      ),
    );
  }

  Widget _box(AppColorsExtension colors, AppTextStyles text) {
    return Container(
      constraints: BoxConstraints(minHeight: fieldMinHeight),
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.ghost,
        borderRadius: AppRadii.fieldBorder,
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.search,
            size: AppIconSizes.row,
            color: colors.textSecondary,
          ),
          SizedBox(width: AppSpacing.s10),
          Expanded(
            child: TextField(
              focusNode: _focusNode,
              onChanged: widget.onChanged,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              style: text.input.copyWith(color: colors.textPrimary),
              cursorColor: colors.primary,
              decoration: InputDecoration(
                hintText: widget.hint,
                // Slate Dark: Slate misses AA on Ghost (spec 002 R6).
                hintStyle: text.input.copyWith(
                  color: colors.textSecondaryOnTint,
                ),
                // Bare, as in the field frame: the box is drawn above.
                isCollapsed: true,
                filled: false,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
