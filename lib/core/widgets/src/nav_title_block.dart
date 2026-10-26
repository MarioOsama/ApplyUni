import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// The `titleL` title and optional slate subtitle of the root and large nav
/// bars (S:NavBar).
///
/// Both wrap rather than cut off, as the export does: a tab-root title is
/// short, and the full text matters more than a fixed bar height. The
/// title is announced as a heading so screen-reader users can jump to it.
class NavTitleBlock extends StatelessWidget {
  /// Creates the block with [title] over an optional [subtitle].
  const NavTitleBlock({required this.title, this.subtitle, super.key});

  /// The screen's title.
  final String title;

  /// The line under the title, or null for none.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final subtitle = this.subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: text.titleL.copyWith(color: colors.textPrimary),
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle,
            style: text.navSubtitle.copyWith(color: colors.textSecondary),
          ),
      ],
    );
  }
}
