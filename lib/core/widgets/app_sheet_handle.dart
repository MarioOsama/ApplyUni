import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// The grip at the top of a bottom sheet (A.12, A.13): a lineStrong pill,
/// 8 below the sheet's edge. Decorative: the sheet's close control is what
/// screen readers use.
///
/// Public since spec 006 (it was `src/`'s `SheetHandle`): the features'
/// own sheets (AP.2, AP.6) draw the same grip.
class AppSheetHandle extends StatelessWidget {
  /// Creates the handle.
  const AppSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(top: AppSpacing.s8),
        child: Center(
          child: Container(
            width: AppSizes.sheetHandleWidth,
            height: AppSizes.sheetHandleHeight,
            decoration: const BoxDecoration(
              color: AppColors.lineStrong,
              borderRadius: AppRadii.pillBorder,
            ),
          ),
        ),
      ),
    );
  }
}
