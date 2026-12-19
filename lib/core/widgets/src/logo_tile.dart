import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:flutter/material.dart';

/// A logo on a white tile with a Line hairline, as C:ListRow and
/// C:UniversityCard draw it, keeping its [size] while loading or after a
/// failure. Logos with transparent backgrounds sit on white, not the page.
///
/// The logo is fitted whole (contain), never cropped: a logo cut at its
/// edges is no longer the brand (spec clarification 2026-10-25). It is
/// decorative unless a [semanticLabel] is given (spec 005, FR-039).
class LogoTile extends StatelessWidget {
  /// Creates a [size] × [size] logo tile with [radius] corners.
  const LogoTile({
    required this.image,
    required this.size,
    required this.radius,
    this.semanticLabel,
    super.key,
  });

  /// The logo, or null for the placeholder.
  final ImageProvider? image;

  /// The tile's width and height, kept in every image state.
  final double size;

  /// The tile's corner radius.
  final Radius radius;

  /// What a screen reader announces for the logo, or null to leave it out.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.all(radius);
    return DecoratedBox(
      // In front, so a logo that fills its box never covers the hairline.
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: borderRadius,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: borderRadius,
        ),
        child: AppImage(
          image: image,
          width: size,
          height: size,
          borderRadius: borderRadius,
          fit: BoxFit.contain,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
}
