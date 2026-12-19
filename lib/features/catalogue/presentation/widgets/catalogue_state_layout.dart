import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/widgets.dart';

/// Places a full-screen catalogue state (error, offline, empty, not found)
/// as the frames do: at the top of the body, inside the screen margins,
/// scrolling instead of overflowing at large text scales (U.10, U.12,
/// U.13).
///
/// It always scrolls, even when the state fits, so a `RefreshIndicator`
/// around it gets the pull (US1 #6, #7).
class CatalogueStateLayout extends StatelessWidget {
  /// Lays out [child].
  const CatalogueStateLayout({required this.child, super.key});

  /// The inset around a state: the screen margins, and the section gap
  /// above and below.
  static EdgeInsetsDirectional get padding => EdgeInsetsDirectional.symmetric(
    horizontal: AppSpacing.screenMargin,
    vertical: AppSpacing.sectionGap,
  );

  /// The state.
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        // At least the visible height, so a pull or a short body still
        // fills the screen.
        constraints: BoxConstraints(
          minWidth: constraints.maxWidth,
          minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
        ),
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}
