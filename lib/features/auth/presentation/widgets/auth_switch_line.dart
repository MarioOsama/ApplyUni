import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// A centred question and a link: "Already have an account? Sign in" at
/// the bottom of Create account (A.3), and "Not ready? Continue as guest"
/// above it.
///
/// The link to the other form is a Raspberry Deep [AppTextLink]; a [quiet]
/// one, which leaves the forms, is a navy `AppButton.text`, as A.3 draws
/// "Continue as guest".
///
/// The link keeps its 48 target; the question wraps above it when the line
/// doesn't fit.
class AuthSwitchLine extends StatelessWidget {
  /// Creates the line: [prompt], then the link [linkLabel].
  const AuthSwitchLine({
    required this.prompt,
    required this.linkLabel,
    required this.onTap,
    this.quiet = false,
    super.key,
  });

  /// The question, such as "Already have an account?".
  final String prompt;

  /// The link's text, such as "Sign in".
  final String linkLabel;

  /// Follows the link; null disables it.
  final VoidCallback? onTap;

  /// Whether the link is the navy text button rather than a link.
  final bool quiet;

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
        if (quiet)
          AppButton.text(label: linkLabel, onPressed: onTap, expand: false)
        else
          AppTextLink(label: linkLabel, onTap: onTap),
      ],
    );
  }
}
