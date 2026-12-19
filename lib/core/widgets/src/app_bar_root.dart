import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_large.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bar_frame.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bell_button.dart';
import 'package:apply_uni_app/core/widgets/src/nav_title_block.dart';
import 'package:flutter/material.dart';

/// The body of `AppAppBar.root` (S:NavBar `isRoot`): the Explore home's
/// header, with the logo, the language toggle and the bell above the title.
class AppBarRoot extends StatelessWidget {
  /// See `AppAppBar.root`.
  const AppBarRoot({
    required this.title,
    required this.languageLabel,
    required this.hasUnread,
    this.unreadCount,
    this.maxCount = AppBarLarge.defaultMaxCount,
    this.subtitle,
    this.onLanguage,
    this.onBell,
    this.bottom,
    super.key,
  });

  /// The full-colour logo bundled for this bar (T003), at 1x, 2x and 3x.
  static const AssetImage logo = AssetImage(
    'assets/images/brand/applyuni_logo_fullcolour.png',
  );

  /// See `AppAppBar.title`.
  final String title;

  /// See `AppAppBar.subtitle`.
  final String? subtitle;

  /// See `AppAppBar.languageLabel`.
  final String languageLabel;

  /// See `AppAppBar.onLanguage`.
  final VoidCallback? onLanguage;

  /// See `AppAppBar.onBell`.
  final VoidCallback? onBell;

  /// See `AppAppBar.hasUnread`.
  final bool hasUnread;

  /// See `AppAppBar.unreadCount`.
  final int? unreadCount;

  /// See `AppAppBar.maxCount`.
  final int maxCount;

  /// See `AppAppBar.bottom`.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return NavBarFrame(
      top: AppSizes.navTopRoot,
      horizontal: AppSpacing.screenMargin,
      bottom: AppSpacing.s20,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppImage(
                image: logo,
                width: AppSizes.navLogoWidth,
                height: AppSizes.navLogoHeight,
                borderRadius: BorderRadius.zero,
                // The whole mark, never cropped (as the export's
                // `height: auto`).
                fit: BoxFit.contain,
                semanticLabel: l10n.appTitle,
              ),
              SizedBox(width: AppSpacing.s8),
              // Flexible so a long language label ellipsizes instead of
              // pushing the bell off the screen.
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: _LanguageToggle(
                        label: languageLabel,
                        onTap: onLanguage,
                      ),
                    ),
                    SizedBox(width: AppSpacing.s8),
                    _bell(context),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.s16),
          NavTitleBlock(title: title, subtitle: subtitle),
          // U.1 spaces the header's blocks 16 apart (its flex gap).
          if (bottom case final bottom?) ...[
            SizedBox(height: AppSpacing.s16),
            bottom,
          ],
        ],
      ),
    );
  }

  // A count wins over the dot: N.5 draws the number on this bar's bell.
  Widget _bell(BuildContext context) {
    if ((unreadCount ?? 0) > 0 || !hasUnread) {
      return NavBellButton.counted(
        context,
        count: unreadCount,
        maxCount: maxCount,
        onTap: onBell,
      );
    }
    return NavBellButton(
      semanticLabel: context.l10n.notificationsUnreadLabel,
      onTap: onBell,
      dot: true,
    );
  }
}

/// The "EN · ع" pill that switches the app's language.
///
/// Drawn `chipSm` tall, as the export, with the hit area raised to
/// `AppSizes.minTapTarget` by [InteractiveSurface] (FR-041). Its Line
/// border on White is 1.19:1, under the 3:1 non-text minimum; it is kept
/// as designed, an accepted deviation (FR-040), since the navy label still
/// marks the control.
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: AppRadii.pillShape,
      onTap: onTap,
      semanticLabel: context.l10n.switchLanguageLabel,
      child: Container(
        constraints: BoxConstraints(minHeight: AppSizes.chipSm),
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s12),
        decoration: BoxDecoration(
          borderRadius: AppRadii.pillBorder,
          border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              // The label is a visual cue ("EN · ع"); the announced name is
              // "Switch language", and reading both would repeat it.
              child: ExcludeSemantics(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.appText.label.copyWith(
                    color: AppColors.navy,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
