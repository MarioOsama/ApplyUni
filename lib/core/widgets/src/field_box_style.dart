import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:flutter/painting.dart';

// The field box values shared by the field frame and the phone field's
// country-code box, so the two boxes can't drift apart.

/// The field box's minimum height: [AppSizes.fieldHeight], floored at
/// [AppSizes.minTapTarget] because the box is the field's hit area and 52
/// scaled to a 360-wide phone is under 48 (R4, FR-041).
double get fieldMinHeight =>
    math.max(AppSizes.fieldHeight, AppSizes.minTapTarget);

/// A multi-line field box's minimum height: [AppSizes.textAreaHeight],
/// floored at [fieldMinHeight] like it.
double get textAreaMinHeight =>
    math.max(AppSizes.textAreaHeight, fieldMinHeight);

/// The field box's end padding when it holds a suffix (the password eye).
///
/// A suffix is an [AppSizes.minTapTarget] box around an [AppIconSizes.row]
/// glyph. Shrinking the padding by the target's overhang keeps the glyph
/// [AppSpacing.s16] from the border, where the export draws it, while the
/// target reaches into the padding. Floored at zero on narrow phones.
double get fieldSuffixEndInset => math.max(
  0,
  AppSpacing.s16 - (AppSizes.minTapTarget - AppIconSizes.row) / 2,
);

/// The resting field box (C:TextField default): white, a lineStrong
/// hairline and r14.
///
/// The phone field's country-code box keeps this look in every state, as
/// the export draws it: only the main field turns blush on error.
BoxDecoration fieldRestingDecoration() => BoxDecoration(
  color: AppColors.white,
  borderRadius: AppRadii.fieldBorder,
  border: Border.all(color: AppColors.lineStrong, width: AppStrokes.hairline),
);
