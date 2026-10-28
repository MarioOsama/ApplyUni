import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// The "— or —" line between Sign in's two buttons (A.5).
///
/// Decorative: screen readers skip it, since the two buttons say
/// everything.
class AuthOrDivider extends StatelessWidget {
  /// Creates the divider.
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(height: AppStrokes.hairline, color: AppColors.line),
    );
    return ExcludeSemantics(
      child: Row(
        children: [
          line,
          SizedBox(width: AppSpacing.s10),
          Text(
            context.l10n.authOrDivider,
            style: context.appText.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          SizedBox(width: AppSpacing.s10),
          line,
        ],
      ),
    );
  }
}
