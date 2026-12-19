import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The preview's top bar (D.15 – D.19; spec 007 US6): close at the start,
/// the file name over its type in the middle, delete at the end.
///
/// It is white, paints through the status bar's inset like the app's nav
/// bars, and closes with a Line hairline. The name is one line, always left
/// to right, cut with an ellipsis. With no [name] (a link, before its file is
/// found) [typeLabel] is the only line.
///
/// [onDelete] draws the trash button, for every file; null leaves its place
/// empty, so the title stays centred. With [canDelete] false the button is
/// drawn but takes no taps (no file yet, a delete running, or the
/// passport's replacement uploading), as the list's trash is.
class DocumentPreviewBar extends StatelessWidget {
  /// Creates the bar.
  const DocumentPreviewBar({
    required this.typeLabel,
    required this.onClose,
    this.name,
    this.onDelete,
    this.canDelete = true,
    super.key,
  });

  /// The file's type, "Passport" or "Attachment" (or the screen's own title
  /// while a link's file is being found).
  final String typeLabel;

  /// The file's name, or null while it is not known.
  final String? name;

  /// Closes the preview.
  final VoidCallback onClose;

  /// Deletes the document; null draws no trash button.
  final VoidCallback? onDelete;

  /// Whether the trash takes taps; false draws it disabled. Ignored without
  /// [onDelete].
  final bool canDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final name = this.name;
    final onDelete = this.onDelete;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Dark icons over the white bar; only the status bar is set, so the
      // navigation bar keeps its own look.
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border(
            bottom: BorderSide(
              color: AppColors.line,
              width: AppStrokes.hairline,
            ),
          ),
        ),
        padding: EdgeInsetsDirectional.only(
          top: MediaQuery.paddingOf(context).top + AppSizes.navTopSub,
          start: AppSpacing.s16,
          end: AppSpacing.s16,
          bottom: AppSpacing.s12,
        ),
        child: Row(
          children: [
            AppBareIconButton(
              icon: AppIcons.x,
              color: AppColors.navy,
              label: l10n.documentsClosePreview,
              onPressed: onClose,
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (name != null)
                      Text(
                        ltr(name),
                        // The paragraph is left to right too, so a long name
                        // ends in its ellipsis on the right, where a Latin
                        // name ends.
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.navTitle.copyWith(
                          color: context.appColors.textPrimary,
                        ),
                      ),
                    Text(
                      typeLabel,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: name == null
                          ? text.navTitle.copyWith(
                              color: context.appColors.textPrimary,
                            )
                          : text.caption.copyWith(
                              color: context.appColors.textSecondary,
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (onDelete == null)
              // The trash's place, so the title stays centred.
              const SizedBox.square(dimension: AppSizes.minTapTarget)
            else
              AppBareIconButton(
                icon: AppIcons.trash2,
                color: AppColors.navy,
                label: l10n.documentsPreviewDeleteLabel,
                onPressed: canDelete ? onDelete : null,
              ),
          ],
        ),
      ),
    );
  }
}
