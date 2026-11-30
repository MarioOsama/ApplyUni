import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The preview's bottom bar (D.15 – D.17; spec 007 US6): the type and its
/// details on the start side, and Replace at the end.
///
/// [text] is the localized "{type} · {meta}" line; it wraps rather than
/// clipping at large text sizes. [onReplace] draws the Replace button, which
/// only the passport's preview has; null draws only the line (an attachment,
/// or while the file opens). With [replaceEnabled] false
/// the button is drawn but takes no taps (a delete is running). The bar is
/// white, closes with
/// a Line hairline above it and pads the bottom inset itself.
class DocumentPreviewFooter extends StatelessWidget {
  /// Creates the footer showing [text].
  const DocumentPreviewFooter({
    required this.text,
    this.onReplace,
    this.replaceEnabled = true,
    super.key,
  });

  /// The line, such as "Passport · JPG · 8 October 2026".
  final String text;

  /// Starts replacing the document; null draws no button.
  final VoidCallback? onReplace;

  /// Whether Replace takes taps; false draws it disabled.
  final bool replaceEnabled;

  @override
  Widget build(BuildContext context) {
    final onReplace = this.onReplace;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
        ),
      ),
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.s12,
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        bottom: AppSpacing.s12 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: context.appText.caption.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
          ),
          if (onReplace != null) ...[
            SizedBox(width: AppSpacing.s12),
            AppButton.outline(
              label: context.l10n.documentsReplace,
              icon: AppIcons.repeat,
              expand: false,
              onPressed: replaceEnabled ? onReplace : null,
            ),
          ],
        ],
      ),
    );
  }
}
