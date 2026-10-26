import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/color_swatch_parts.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/deviations_material_parts.dart';
import 'package:apply_uni_app/app/dev/gallery/sections/deviations_parts.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The gallery's "Deviations" section (FR-040 to FR-043): where the build
/// differs from the Claude Design export, with the numbers that justify it.
class DeviationsSection extends StatelessWidget {
  /// Creates the section.
  const DeviationsSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Deviations';

  @override
  Widget build(BuildContext context) {
    return const GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'Primary gradient: export vs adopted, white "Apply now"',
          tag: GalleryTag.deviation,
          child: GradientPair(),
        ),
        GallerySpecimen(
          label: 'Slate vs Slate Dark on Ghost and Blush',
          tag: GalleryTag.deviation,
          child: SlateMatrix(),
        ),
        GallerySpecimen(
          label: '44 visual control, 48 hit area outlined',
          tag: GalleryTag.deviation,
          child: _HitAreaSample(),
        ),
        GallerySpecimen(
          label: 'lineStrong and control borders, accepted low contrast',
          tag: GalleryTag.deviation,
          child: _BorderContrastSample(),
        ),
        GallerySpecimen(
          label: 'SnackBar',
          tag: GalleryTag.derived,
          child: SnackBarSample(),
        ),
        GallerySpecimen(
          label: 'AlertDialog',
          tag: GalleryTag.derived,
          child: AlertDialogSample(),
        ),
        GallerySpecimen(
          label: 'Bottom sheet',
          tag: GalleryTag.derived,
          child: BottomSheetSample(),
        ),
        GallerySpecimen(
          label: 'Radio, Switch and Checkbox',
          tag: GalleryTag.derived,
          child: SelectionControlsSample(),
        ),
        GallerySpecimen(
          label: 'Scrollbar',
          tag: GalleryTag.derived,
          child: ScrollbarSample(),
        ),
      ],
    );
  }
}

class _HitAreaSample extends StatelessWidget {
  const _HitAreaSample();

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return Row(
      children: [
        // The outer box is the 48 hit area; the inner outline is the 44
        // visual circle the design draws.
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.raspberry,
              width: AppStrokes.hairline,
            ),
          ),
          child: SizedBox(
            width: AppSizes.minTapTarget,
            height: AppSizes.minTapTarget,
            child: Center(
              child: AppIconButton.floating(
                icon: AppIcons.heart,
                semanticLabel: 'Save',
                onPressed: () {},
              ),
            ),
          ),
        ),
        SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text(
            'Visual ${AppSizes.floatingButton.toStringAsFixed(0)}, '
            'hit area ${AppSizes.minTapTarget.toStringAsFixed(0)}',
            style: text.meta,
          ),
        ),
      ],
    );
  }
}

class _BorderContrastSample extends StatelessWidget {
  const _BorderContrastSample();

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: AppRadii.fieldBorder,
            border: Border.all(
              color: AppColors.lineStrong,
              width: AppStrokes.hairline,
            ),
          ),
          child: SizedBox(height: AppSizes.fieldHeight),
        ),
        SizedBox(height: AppSpacing.s4),
        Text(
          'lineStrong on white '
          '${ratioLabel(contrastRatio(AppColors.lineStrong, AppColors.white))}'
          ', on ghost '
          '${ratioLabel(contrastRatio(AppColors.lineStrong, AppColors.ghost))}',
          style: text.meta,
        ),
        SizedBox(height: AppSpacing.s12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadii.tagBorder,
              border: Border.all(
                color: AppColors.control,
                width: AppStrokes.checkbox,
              ),
            ),
            child: SizedBox(
              width: AppSizes.checkbox,
              height: AppSizes.checkbox,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s4),
        Text(
          'control on white '
          '${ratioLabel(contrastRatio(AppColors.control, AppColors.white))}',
          style: text.meta,
        ),
      ],
    );
  }
}
