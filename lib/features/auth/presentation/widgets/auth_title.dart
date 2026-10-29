import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';

/// The title of an auth form and the line under it: "Welcome back" on
/// Sign in (A.5), "Create your account" on Create account (A.3).
///
/// The title is a heading for screen readers.
class AuthTitle extends StatelessWidget {
  /// Creates the title [title] over [subtitle].
  const AuthTitle({
    required this.title,
    required this.subtitle,
    this.emphasis,
    super.key,
  });

  /// The screen's title.
  final String title;

  /// The line under it.
  final String subtitle;

  /// A part of [subtitle] shown bold, such as the email on the code step
  /// (A.7); its first occurrence is used.
  final String? emphasis;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s4,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.authTitle.copyWith(color: colors.textPrimary),
          ),
        ),
        _subtitle(text.body.copyWith(color: AppColors.navy)),
      ],
    );
  }

  Widget _subtitle(TextStyle style) {
    final emphasis = this.emphasis;
    final at = emphasis == null || emphasis.isEmpty
        ? -1
        : subtitle.indexOf(emphasis);
    if (emphasis == null || at < 0) return Text(subtitle, style: style);
    final end = at + emphasis.length;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: subtitle.substring(0, at)),
          TextSpan(
            text: emphasis,
            style: style.copyWith(fontWeight: AppFontWeights.bold),
          ),
          TextSpan(text: subtitle.substring(end)),
        ],
      ),
      style: style,
    );
  }
}
