import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Sweeps the skeleton shimmer across [child] while content loads
/// (FR-027, research R14).
///
/// The shimmer paints through [child]'s opaque pixels, replacing their
/// colours with the Line → Skeleton Soft sweep. Wrap only the placeholder
/// shapes, never a card's white fill or border, or they turn grey too.
///
/// It renders [child] unchanged, with no animation, when [enabled] is false
/// or the platform asks for reduced motion
/// (`MediaQuery.disableAnimations`). The shapes then keep their own two
/// tones, as the static export draws them.
class AppShimmer extends StatelessWidget {
  /// Creates a shimmer over [child].
  const AppShimmer({required this.child, this.enabled = true, super.key});

  /// The placeholder shapes to animate.
  final Widget child;

  /// Whether to animate. When false, [child] is shown as is.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    // Returned unwrapped rather than through Shimmer(enabled: false), which
    // would still mask the shapes with a frozen frame of the sweep.
    if (!enabled || MediaQuery.disableAnimationsOf(context)) return child;
    final colors = context.appColors;
    return Shimmer.fromColors(
      baseColor: colors.shimmerBase,
      highlightColor: colors.shimmerHighlight,
      // Equal to the package default today, but the token is the source of
      // truth: a retuned period must not depend on the package's default.
      // ignore: avoid_redundant_argument_values
      period: AppMotion.shimmerPeriod,
      // The sweep follows the reading direction.
      direction: Directionality.of(context) == TextDirection.rtl
          ? ShimmerDirection.rtl
          : ShimmerDirection.ltr,
      child: child,
    );
  }
}
