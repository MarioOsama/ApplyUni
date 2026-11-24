import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// A section of Review (AP.9): its heading with Edit at the end, then
/// [child].
class ReviewSection extends StatelessWidget {
  /// Creates the section titled [title].
  const ReviewSection({
    required this.title,
    required this.onEdit,
    required this.child,
    super.key,
  });

  /// The heading, such as "Programme".
  final String title;

  /// Edit; null while sending, which dims it (AP.10).
  final VoidCallback? onEdit;

  /// The section's card.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.appText.heading.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.s12),
            AppTextLink(
              label: l10n.applyEdit,
              semanticLabel: l10n.applyEditSection(title),
              onTap: onEdit,
            ),
          ],
        ),
        SizedBox(height: AppSpacing.s12),
        child,
      ],
    );
  }
}
