import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// A centred question and a link to the other auth form: "Already have an
/// account? Sign in" at the bottom of Create account (A.3).
///
/// The link keeps its 48 target; the question wraps above it when the line
/// doesn't fit.
class AuthSwitchLine extends StatelessWidget {
  /// Creates the line: [prompt], then the link [linkLabel].
  const AuthSwitchLine({
    required this.prompt,
    required this.linkLabel,
    required this.onTap,
    super.key,
  });

  /// The question, such as "Already have an account?".
  final String prompt;

  /// The link's text, such as "Sign in".
  final String linkLabel;

  /// Follows the link.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.s4,
      children: [
        Text(
          prompt,
          style: context.appText.input.copyWith(
            color: context.appColors.textPrimary,
          ),
        ),
        AppTextLink(label: linkLabel, onTap: onTap),
      ],
    );
  }
}
