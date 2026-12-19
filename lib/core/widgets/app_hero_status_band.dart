import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/src/status_bar_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Keeps the status bar readable over a page whose `AppAppBar.hero`
/// scrolls away with it (U.7, P.1; spec 005, Maro 2026-11-09).
///
/// The hero sits under the status bar with light icons over its photo.
/// Once the hero has scrolled far enough that the page's white content
/// reaches the status bar, a white band the height of the top inset fades
/// in over it and the icons turn dark; scrolling back up fades it out and
/// the hero's light icons return.
///
/// [child] is the scroll view (or a `RefreshIndicator` around it) whose
/// first item is the hero, starting at the top of the screen. Only its own
/// vertical scrolling counts, not nested scroll views. The band takes no
/// taps and is hidden from screen readers.
class AppHeroStatusBand extends StatefulWidget {
  /// Creates the band over [child].
  const AppHeroStatusBand({required this.child, super.key});

  /// The page's scroll view, hero first.
  final Widget child;

  @override
  State<AppHeroStatusBand> createState() => _AppHeroStatusBandState();
}

class _AppHeroStatusBandState extends State<AppHeroStatusBand> {
  bool _covered = false;

  bool _onScroll(ScrollNotification notification) {
    final metrics = notification.metrics;
    if (notification.depth != 0 || metrics.axis != Axis.vertical) {
      return false;
    }
    // The hero's white sheet edge reaching the status bar's bottom.
    final top = MediaQuery.paddingOf(context).top;
    final covered =
        metrics.pixels >= AppSizes.hero - AppSizes.heroSheetEdge - top;
    if (covered != _covered) setState(() => _covered = covered);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final band = IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedOpacity(
          opacity: _covered ? 1 : 0,
          duration: AppMotion.stateChange,
          child: const ColoredBox(color: AppColors.white),
        ),
      ),
    );
    return Stack(
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: widget.child,
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: top,
          // Over the hero's own light region only while the band shows, so
          // the hero's light icons apply again once it is back.
          child: _covered
              ? AnnotatedRegion<SystemUiOverlayStyle>(
                  value: StatusBarStyles.darkIcons,
                  child: band,
                )
              : band,
        ),
      ],
    );
  }
}
