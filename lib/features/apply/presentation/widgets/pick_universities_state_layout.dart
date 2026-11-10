import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// Places Pick universities' error or offline state as the catalogue's
/// screens do (U.9): at the top, inside the screen margins, scrolling
/// rather than overflowing at large text scales.
class PickUniversitiesStateLayout extends StatelessWidget {
  /// Lays out [child].
  const PickUniversitiesStateLayout({required this.child, super.key});

  /// The state.
  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.screenMargin,
      vertical: AppSpacing.sectionGap,
    ),
    child: child,
  );
}
