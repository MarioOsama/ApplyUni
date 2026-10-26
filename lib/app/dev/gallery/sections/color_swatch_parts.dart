import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/widgets.dart';

const int _rgbMask = 0xFFFFFF;
const int _hexDigits = 6;
const double _luminanceOffset = 0.05;

/// `#RRGGBB` of an opaque [color], read from the token itself so the
/// gallery never repeats a hex literal. Isolated LTR, or the `#` jumps to
/// the far end in the Arabic gallery.
String hexOf(Color color) {
  final rgb = color.toARGB32() & _rgbMask;
  return ltr(
    '#${rgb.toRadixString(16).padLeft(_hexDigits, '0').toUpperCase()}',
  );
}

/// The WCAG contrast ratio of two opaque colours: the same formula the
/// widget tests use, so the gallery and the tests cannot disagree.
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + _luminanceOffset) /
      (math.min(la, lb) + _luminanceOffset);
}

/// A ratio as text, such as `4.12:1`, isolated LTR like [hexOf].
String ratioLabel(double ratio) => ltr('${ratio.toStringAsFixed(2)}:1');

/// A colour chip with its [name] and hex underneath.
class ColorSwatchTile extends StatelessWidget {
  /// Creates a swatch of [color], or of [gradient] when one is given.
  const ColorSwatchTile({
    required this.name,
    required this.color,
    this.gradient,
    super.key,
  });

  /// The token name.
  final String name;

  /// The colour shown, and the source of the hex.
  final Color color;

  /// Painted instead of [color] when set (the primary gradient role).
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return SizedBox(
      width: AppSizes.photoFull,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The hairline keeps near-white tokens (ghost, blush) visible on
          // the ghost page.
          DecoratedBox(
            decoration: BoxDecoration(
              color: gradient == null ? color : null,
              gradient: gradient,
              borderRadius: AppRadii.fieldBorder,
              border: Border.all(
                color: AppColors.lineStrong,
                width: AppStrokes.hairline,
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              height: AppSizes.buttonHeight,
            ),
          ),
          SizedBox(height: AppSpacing.s4),
          Text(name, style: text.label),
          Text(hexOf(color), style: text.meta),
        ],
      ),
    );
  }
}
