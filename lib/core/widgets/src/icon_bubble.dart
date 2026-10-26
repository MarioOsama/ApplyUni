import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:flutter/widgets.dart';

/// A decorative icon centred on a filled square or circle: the EmptyState
/// bubble, and later the FieldTile and NotificationRow bubbles.
///
/// The exports draw the same shape several times with different sizes,
/// fills and borders (C:EmptyState 88 circle, C:NotificationRow 44 circle,
/// C:FieldTile 40 rounded square), so it lives here once with every value
/// passed in. Callers pass tokens: sizes from `AppSizes` and
/// `AppIconSizes`, colours from `AppColors` / `context.appColors`.
///
/// It is always decorative: the icon is excluded from semantics, because
/// the text next to the bubble already says what it means (FR-044). A
/// bubble that needs announcing belongs in a labelled control instead.
class IconBubble extends StatelessWidget {
  /// Creates a [size] × [size] bubble filled with [background], with [icon]
  /// at [iconSize] in [iconColor] in its centre.
  ///
  /// [borderRadius] null draws a circle. Give one (for example
  /// `AppRadii.bubbleBorder`) for a rounded square.
  ///
  /// With a [borderColor], a border is drawn inside the bubble, so the
  /// outer size stays [size] as in the export's `box-sizing: border-box`.
  /// Its width is [borderWidth], or `AppStrokes.hairline` when that is
  /// null, which is what every export draws.
  const IconBubble({
    required this.icon,
    required this.size,
    required this.iconSize,
    required this.background,
    required this.iconColor,
    this.borderColor,
    this.borderWidth,
    this.borderRadius,
    super.key,
  });

  /// The glyph, usually an `AppIcons` constant.
  final IconData icon;

  /// The bubble's width and height.
  final double size;

  /// The glyph's size.
  final double iconSize;

  /// The bubble's fill.
  final Color background;

  /// The glyph's colour.
  final Color iconColor;

  /// The border colour, or null for no border.
  final Color? borderColor;

  /// The border width; null means `AppStrokes.hairline`. Ignored without a
  /// [borderColor].
  final double? borderWidth;

  /// The corner radius, or null for a circle.
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final borderColor = this.borderColor;
    final radius = borderRadius;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: background,
            shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: radius,
            border: borderColor == null
                ? null
                : Border.all(
                    color: borderColor,
                    width: borderWidth ?? AppStrokes.hairline,
                  ),
          ),
          child: Center(
            child: Icon(icon, size: iconSize, color: iconColor),
          ),
        ),
      ),
    );
  }
}
