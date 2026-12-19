import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_icon_button.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/status_bar_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The body of `AppAppBar.hero` (S:NavBar `isHero`): a university's photo
/// header with floating back, share and save buttons.
///
/// The photo is `AppSizes.hero` tall from the very top of the screen,
/// under the status bar, as the export draws it; only the button row is
/// pushed down by the top safe area. A missing, loading or broken photo
/// shows `AppImage`'s placeholder at the same height (R9). The status-bar
/// icons are light over the photo's navy scrim (FR-037).
class AppBarHero extends StatelessWidget {
  /// See `AppAppBar.hero`.
  const AppBarHero({
    this.photo,
    this.photoLabel,
    this.onBack,
    this.onShare,
    this.onSave,
    this.action,
    super.key,
  });

  /// See `AppAppBar.photo`.
  final ImageProvider? photo;

  /// See `AppAppBar.photoLabel`.
  final String? photoLabel;

  /// See `AppAppBar.onBack`.
  final VoidCallback? onBack;

  /// See `AppAppBar.onShare`.
  final VoidCallback? onShare;

  /// See `AppAppBar.onSave`.
  final VoidCallback? onSave;

  /// See `AppAppBar.heroAction`.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onShare = this.onShare;
    final onSave = this.onSave;
    final action = this.action;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: StatusBarStyles.lightIcons,
      child: FillWidth(
        child: SizedBox(
          height: AppSizes.hero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Decorative without a label (002 FR-044); labelled on the
              // catalogue's pages (005 FR-039).
              AppImage(
                image: photo,
                width: double.infinity,
                height: AppSizes.hero,
                borderRadius: BorderRadius.zero,
                semanticLabel: photoLabel,
              ),
              DecoratedBox(
                decoration: BoxDecoration(gradient: AppShadows.heroScrim),
              ),
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + AppSizes.navTopSub,
                start: AppSpacing.s16,
                end: AppSpacing.s16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back keeps the floating default glyph, 22 as in the
                    // export.
                    AppIconButton.floating(
                      icon: AppIcons.chevronLeft,
                      semanticLabel: l10n.actionBack,
                      onPressed: onBack,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: AppSpacing.s8,
                      children: [
                        ?action,
                        if (onShare != null)
                          AppIconButton.floating(
                            icon: AppIcons.share,
                            semanticLabel: l10n.actionShare,
                            onPressed: onShare,
                            iconSize: AppIconSizes.row,
                          ),
                        if (onSave != null)
                          AppIconButton.floating(
                            icon: AppIcons.heart,
                            semanticLabel: l10n.actionSave,
                            onPressed: onSave,
                            iconSize: AppIconSizes.row,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                height: AppSizes.heroSheetEdge,
                // The page below starts on white; this lip rounds into it.
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
