import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:flutter/widgets.dart';

/// A rounded placeholder bar [fraction] of the width it is given.
class SkeletonBar extends StatelessWidget {
  /// Creates a bar.
  const SkeletonBar({
    required this.fraction,
    required this.height,
    required this.color,
    super.key,
  });

  /// The share of the available width, 0 to 1.
  final double fraction;

  /// The bar's height.
  final double height;

  /// The bar's tone: Line for strong bars, Skeleton Soft for soft ones.
  final Color color;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    widthFactor: fraction,
    alignment: AlignmentDirectional.centerStart,
    child: SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: AppRadii.pillBorder,
        ),
      ),
    ),
  );
}
