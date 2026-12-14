import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// A row of Connected accounts (ST.4): the [tile], the method's [title] over
/// a [subtitle] (the account's email or the hint to connect), and a
/// [trailing] at the end, either "Connected", the Connect button or nothing.
///
/// The title wraps and the subtitle keeps one line, cut with "…", so a long
/// email never pushes the trailing out at large text scales. With [divider] a
/// hairline runs above the row, inset to start under the texts.
class ConnectedAccountRow extends StatelessWidget {
  /// Creates the row.
  const ConnectedAccountRow({
    required this.tile,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.divider = false,
    super.key,
  });

  /// The round tile before the texts.
  final Widget tile;

  /// The method's name.
  final String title;

  /// The second line, such as the account's email (bidi-isolated by the
  /// caller when it is one).
  final String subtitle;

  /// What comes at the end, or null for nothing.
  final Widget? trailing;

  /// Whether a hairline runs across the top, inset from the tile.
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final trailing = this.trailing;
    final inset = AppSpacing.cardPadding + AppSizes.logoRow + AppSpacing.s14;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (divider)
          Padding(
            padding: EdgeInsetsDirectional.only(start: inset),
            child: Divider(
              height: AppStrokes.hairline,
              thickness: AppStrokes.hairline,
              color: AppColors.line,
            ),
          ),
        Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.cardPadding,
            vertical: AppSpacing.s14,
          ),
          child: Row(
            spacing: AppSpacing.s14,
            children: [
              tile,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.rowTitle.copyWith(
                        color: context.appColors.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.caption.copyWith(color: AppColors.slate),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ],
    );
  }
}
