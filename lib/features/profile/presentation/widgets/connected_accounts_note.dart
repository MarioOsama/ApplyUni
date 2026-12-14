import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// A short note under the Connected accounts card: a Slate info icon and
/// the [text] (ST.4's "can't be removed in the app", and the provider-only
/// account's reason for no Connect button).
class ConnectedAccountsNote extends StatelessWidget {
  /// Creates the note.
  const ConnectedAccountsNote({required this.text, super.key});

  /// The note's words.
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s10,
        children: [
          ExcludeSemantics(
            child: Icon(
              AppIcons.info,
              size: AppIconSizes.row,
              color: AppColors.slate,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: context.appText.bodySmall.copyWith(
                color: AppColors.slateDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
