import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// The grey X that takes a programme out of the comparison (C.1, C.6).
///
/// It takes taps across [AppSizes.minTapTarget] and is announced as one
/// button named [label]. The design draws a bare 16 pt X; this keeps the
/// glyph and gives it the hit area. By default the glyph sits in the middle
/// of that area; with [cornerInset] it sits that far from the top end
/// corner, as in C.1's column head, where the area overlaps the logo.
class CompareRemoveButton extends StatelessWidget {
  /// Creates the button; [label] is what a screen reader announces.
  const CompareRemoveButton({
    required this.label,
    required this.onPressed,
    this.iconSize,
    this.cornerInset,
    this.sortKey,
    super.key,
  });

  /// What the button does, for screen readers.
  final String label;

  /// Called on tap.
  final VoidCallback onPressed;

  /// The glyph's size, or null for [AppIconSizes.inlineSmall], the column
  /// header's 16.
  final double? iconSize;

  /// The gap between the glyph and the top and end edges of the hit area,
  /// or null to centre the glyph.
  final double? cornerInset;

  /// Where a screen reader reads the button among its siblings, or null to
  /// leave it to their positions. The head sets it so the X is read after
  /// the university in both directions: it is at the end corner, which
  /// would otherwise read first in Arabic.
  final SemanticsSortKey? sortKey;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: label,
      sortKey: sortKey,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(
            AppStateTokens.pressedOverlayOnLight,
          ),
          child: SizedBox.square(
            dimension: AppSizes.minTapTarget,
            child: Align(
              alignment: cornerInset == null
                  ? Alignment.center
                  : AlignmentDirectional.topEnd,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  top: cornerInset ?? 0,
                  end: cornerInset ?? 0,
                ),
                child: Icon(
                  AppIcons.x,
                  size: iconSize ?? AppIconSizes.inlineSmall,
                  color: context.appColors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
