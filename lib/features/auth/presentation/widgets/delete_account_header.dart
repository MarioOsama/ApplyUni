import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';

/// The top of the account-deletion screens: a round [icon] bubble, the
/// [title] and the [body] under it (spec 009, AD.1 and AD.3 to AD.5b).
///
/// AD.1 draws a blush bubble with a raspberry trash can ([warning]); the
/// confirmation steps draw a white bubble with a hairline and a navy shield.
/// The title is a heading for screen readers.
class DeleteAccountHeader extends StatelessWidget {
  /// Creates the header.
  const DeleteAccountHeader({
    required this.icon,
    required this.title,
    required this.body,
    this.warning = false,
    super.key,
  });

  /// The glyph in the bubble.
  final IconData icon;

  /// The screen's title.
  final String title;

  /// The line under it.
  final String body;

  /// Whether the bubble is the blush warning one (AD.1) instead of the white
  /// shield one.
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s10,
      children: [
        IconBubble(
          icon: icon,
          size: warning ? AppSizes.heroBubble : AppSizes.avatar,
          iconSize: warning ? AppIconSizes.heroBubble : AppIconSizes.rowLarge,
          background: warning ? AppColors.blush : AppColors.white,
          iconColor: warning ? AppColors.raspberryDeep : AppColors.navy,
          borderColor: warning ? null : AppColors.line,
        ),
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.titleL.copyWith(color: colors.textPrimary),
          ),
        ),
        Text(body, style: text.body.copyWith(color: AppColors.navy)),
      ],
    );
  }
}
