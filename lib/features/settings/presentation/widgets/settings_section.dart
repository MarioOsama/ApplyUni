import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// A settings section: its small heading over a card of rows (PR.1, PR.2,
/// ST.1).
///
/// The heading is announced as a header, so a screen reader can jump
/// between sections. Every section of Settings is built on this.
class SettingsSection extends StatelessWidget {
  /// Creates a section titled [title] holding [rows].
  const SettingsSection({required this.title, required this.rows, super.key});

  /// The heading, such as "Account".
  final String title;

  /// The rows, top to bottom.
  final List<AppListCardRow> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s10,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s4),
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: context.appText.label.copyWith(
                fontWeight: AppFontWeights.bold,
                color: context.appColors.textSecondaryOnTint,
              ),
            ),
          ),
        ),
        AppListCard(rows: rows),
      ],
    );
  }
}
