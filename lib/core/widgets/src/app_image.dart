import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:flutter/widgets.dart';

/// A logo or photo that keeps its box whatever happens to the image
/// (research R9).
///
/// Network images are slow or missing in practice, so while [image] loads,
/// when it fails and when it is null, a Ghost box with a Line hairline
/// border fills the same [width] × [height]. The layout never jumps and
/// never shows a broken-image icon (spec edge case "missing or broken
/// network images").
///
/// Images come in as an [ImageProvider] so features pass `NetworkImage`,
/// and tests and the gallery pass in-memory or failing providers.
class AppImage extends StatelessWidget {
  /// Creates an [AppImage].
  ///
  /// Pass `double.infinity` as [width] to fill the parent's width, as card
  /// photos do. Pass `BorderRadius.zero` for square corners.
  const AppImage({
    required this.image,
    required this.width,
    required this.height,
    required this.borderRadius,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    super.key,
  });

  /// The image to show, or null to show only the placeholder.
  final ImageProvider? image;

  /// The width of the box, kept in every state.
  final double width;

  /// The height of the box, kept in every state.
  final double height;

  /// The corner radius of both the image and the placeholder.
  final BorderRadiusGeometry borderRadius;

  /// What a screen reader announces, or null for a decorative image
  /// (FR-044). The label stays in every state, so it is still announced
  /// while the placeholder shows.
  final String? semanticLabel;

  /// How the image fills the box. Photos keep the default cover, which
  /// crops to fill; logos pass `BoxFit.contain`, as in the exports, so no
  /// part of a mark is cut. The placeholder fills the box either way.
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = _AppImagePlaceholder(borderRadius: borderRadius);
    final provider = image;

    final box = SizedBox(
      width: width,
      height: height,
      child: provider == null
          ? placeholder
          : ClipRRect(
              borderRadius: borderRadius,
              child: Image(
                image: provider,
                width: width,
                height: height,
                fit: fit,
                // Semantics live on the outer box: the error path returns the
                // errorBuilder's widget without the Image's own semantics.
                excludeFromSemantics: true,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
                    frame == null && !wasSynchronouslyLoaded
                    ? placeholder
                    : child,
                errorBuilder: (context, error, stackTrace) => placeholder,
              ),
            ),
    );

    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: box);
    return Semantics(image: true, label: label, child: box);
  }
}

/// The Ghost box with a Line hairline border that stands in for the image.
class _AppImagePlaceholder extends StatelessWidget {
  const _AppImagePlaceholder({required this.borderRadius});

  final BorderRadiusGeometry borderRadius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.ghost,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: borderRadius,
      ),
      child: const SizedBox.expand(),
    );
  }
}
