import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/widgets.dart';

/// The "1 / 2" pill on a PDF preview (D.16): the page being read and how
/// many there are, on a navy pill.
///
/// The digits are Western in both languages and the text always reads left
/// to right, so the page comes first in Arabic too. It is not a control, and
/// a screen reader hears it as a live region as the page changes.
class PdfPagePill extends StatelessWidget {
  /// Creates the pill for [page] of [pages].
  const PdfPagePill({required this.page, required this.pages, super.key});

  /// The page in view, counting from 1.
  final int page;

  /// How many pages the file has.
  final int pages;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.documentsPreviewPage(page, pages);
    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.navy,
          borderRadius: AppRadii.pillBorder,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s8,
          ),
          child: Text(
            ltr(label),
            textDirection: TextDirection.ltr,
            style: context.appText.bodyStrong.copyWith(color: AppColors.white),
          ),
        ),
      ),
    );
  }
}
