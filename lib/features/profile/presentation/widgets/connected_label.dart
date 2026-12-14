import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// "Connected" with its green check, at the end of a Connected accounts row
/// whose sign-in method opens the account (ST.4).
class ConnectedLabel extends StatelessWidget {
  /// Creates the label.
  const ConnectedLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final text = context.l10n.connectedStatus;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.s4,
      children: [
        ExcludeSemantics(
          child: Icon(
            AppIcons.circleCheck,
            size: AppIconSizes.inlineSmall,
            color: AppColors.success,
          ),
        ),
        Text(
          text,
          style: context.appText.badge.copyWith(color: AppColors.success),
        ),
      ],
    );
  }
}
