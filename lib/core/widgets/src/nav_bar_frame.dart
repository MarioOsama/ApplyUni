import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/status_bar_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The white header every nav bar except the hero sits in (S:NavBar root,
/// large, back and modal).
///
/// The exports start the white at the very top of the screen and pad the
/// status bar inside it (`padding-top` 62 or 58 = the 54 status bar +
/// [top]). So the frame reads the top safe-area inset itself and paints
/// white through it; the page scaffold adds no outer `SafeArea`.
///
/// The side and bottom padding differ per variant in the export (root
/// 20 / 20, large 20 / 16, back 16 / 14, modal 16 / 12), so the variant
/// passes them. A `hairline` Line border always closes the header, outside
/// the padding as in the CSS box model.
///
/// It sets dark status-bar icons over the white (FR-037).
class NavBarFrame extends StatelessWidget {
  /// Creates the header around [child], padded by the top inset plus
  /// [top], [horizontal] on both sides and [bottom] below.
  const NavBarFrame({
    required this.child,
    required this.top,
    required this.horizontal,
    required this.bottom,
    super.key,
  });

  /// The variant's content.
  final Widget child;

  /// The padding below the top safe area: `AppSizes.navTopRoot` on tab
  /// roots, `AppSizes.navTopSub` on sub-screens.
  final double top;

  /// The padding on the start and end sides.
  final double horizontal;

  /// The padding above the bottom hairline.
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: StatusBarStyles.darkIcons,
      child: FillWidth(
        // A Container, not a DecoratedBox: it adds the border's width to
        // the padding, so the content never overlaps the hairline.
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            border: Border(
              bottom: BorderSide(
                color: AppColors.line,
                width: AppStrokes.hairline,
              ),
            ),
          ),
          padding: EdgeInsetsDirectional.only(
            top: MediaQuery.paddingOf(context).top + top,
            start: horizontal,
            end: horizontal,
            bottom: bottom,
          ),
          child: child,
        ),
      ),
    );
  }
}
