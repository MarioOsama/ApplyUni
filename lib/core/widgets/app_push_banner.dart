import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_shadows.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The banner shown over the current screen when a push arrives while the
/// app is open (spec 008, N.8).
///
/// A rounded card with the ApplyUni mark, the notification's [title] on one
/// line and its [body] on up to two, both cut with an ellipsis. Tapping it
/// calls [onTap]; swiping it up calls [onDismissed]. It fills its parent's
/// width and never positions or times itself: the host places it under the
/// status bar, hides it after a few seconds and must remove it from the tree
/// when [onDismissed] is called (a swiped-away [Dismissible] that stays in
/// the tree is an error).
///
/// [title] and [body] come from the server as written, so each is laid out
/// in its own direction (research R8) whatever the app's language is.
/// [semanticLabel] is what a screen reader announces first, for example
/// "New notification: Document needed"; the caller passes it in because
/// shared components don't read feature strings. The title is not read a
/// second time, the body follows it, and the mark is decorative.
class AppPushBanner extends StatelessWidget {
  /// Creates a banner.
  const AppPushBanner({
    required this.title,
    required this.body,
    required this.semanticLabel,
    required this.onTap,
    required this.onDismissed,
    super.key,
  });

  /// The ApplyUni mark, from the design export (`applyuni-mark.png`).
  static const AssetImage mark = AssetImage(
    'assets/images/brand/applyuni_mark.png',
  );

  /// The notification's headline, as the server sent it.
  final String title;

  /// The notification's text, as the server sent it; empty for a push that
  /// has none, which leaves out the second line.
  final String body;

  /// The localized announcement, "New notification: {title}".
  final String semanticLabel;

  /// Called when the banner is tapped.
  final VoidCallback onTap;

  /// Called after the banner is swiped up and off.
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final shape = RoundedRectangleBorder(
      borderRadius: AppRadii.pushBannerBorder,
    );
    return FillWidth(
      child: Dismissible(
        key: const ValueKey('app-push-banner-dismissible'),
        direction: DismissDirection.up,
        // Nothing below it moves up to fill the gap: the banner floats.
        resizeDuration: null,
        onDismissed: (_) => onDismissed(),
        child: InteractiveSurface(
          onTap: onTap,
          shape: shape,
          semanticLabel: semanticLabel,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: AppColors.pushBannerSurface,
              shape: shape,
              shadows: AppShadows.pushBanner,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s14,
                vertical: AppSpacing.s12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppImage(
                    image: mark,
                    width: AppSizes.pushBannerMark,
                    height: AppSizes.pushBannerMark,
                    borderRadius: AppRadii.logoBorder,
                    fit: BoxFit.contain,
                  ),
                  SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // The label above already says the title.
                        ExcludeSemantics(
                          child: ContentText(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.rowTitle.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        // A push with a title only has no second line.
                        if (body.isNotEmpty)
                          ContentText(
                            body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyNotification.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
