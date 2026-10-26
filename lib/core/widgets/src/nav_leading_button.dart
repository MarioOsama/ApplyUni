import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The back or close control at the start of the back and modal nav bars
/// (S:NavBar).
///
/// The export draws it as a bare 44 circle (no fill) around a navy
/// `AppIconSizes.nav` glyph. It takes taps across `AppSizes.minTapTarget`
/// (FR-041); pressed, focused and disabled (no [onTap], contract rule 3)
/// are derived by [InteractiveSurface]. A directional [icon] such as
/// `AppIcons.chevronLeft` mirrors in Arabic, so back points right there.
class NavLeadingButton extends StatelessWidget {
  /// Creates the control showing [icon], announced as [semanticLabel].
  const NavLeadingButton({
    required this.icon,
    required this.semanticLabel,
    this.onTap,
    super.key,
  });

  /// The glyph: `AppIcons.chevronLeft` or `AppIcons.x`.
  final IconData icon;

  /// The localized label, `actionBack` or `actionClose`.
  final String semanticLabel;

  /// Called on tap. Null disables the control.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: const CircleBorder(),
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: SizedBox.square(
        dimension: AppSizes.floatingButton,
        child: Center(
          child: Icon(icon, size: AppIconSizes.nav, color: AppColors.navy),
        ),
      ),
    );
  }
}
