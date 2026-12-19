import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The trailing Raspberry Deep text action of a nav bar, such as "Mark all
/// read" on the modal bar or "Cancel" on the large one (spec 006, F.2).
///
/// One line with an ellipsis; its hit area is at least
/// `AppSizes.minTapTarget` (FR-041), and without [onTap] it is disabled
/// (contract rule 3). The visible text is its screen-reader label.
class NavActionLink extends StatelessWidget {
  /// Creates the link showing [label], calling [onTap].
  const NavActionLink({required this.label, required this.onTap, super.key});

  /// The link's text, which is also its screen-reader label.
  final String label;

  /// Called on a tap, or null to disable the link.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.pillBorder),
      onTap: onTap,
      child: ContentText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.appText.navAction.copyWith(
          color: AppColors.raspberryDeep,
        ),
      ),
    );
  }
}
