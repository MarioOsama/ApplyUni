import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The notifications bell of the root and large nav bars (S:NavBar).
///
/// A 44 Ghost circle with a navy bell. No `AppIconButton` variant draws a
/// Ghost circle (floating is white, outlined is 56), and only the nav bars
/// use this one, so it lives here rather than growing that public API. It
/// still takes taps across `AppSizes.minTapTarget` (FR-041), and pressed,
/// focused and disabled (no [onTap]) are derived by [InteractiveSurface].
///
/// It shows at most one indicator: the root bar's unread [dot], or the
/// large bar's count [badge]. Neither is announced on its own: the
/// [semanticLabel] already says whether, and how many, notifications are
/// unread, and the badge may be capped ("99+") where the label is not.
class NavBellButton extends StatelessWidget {
  /// Creates the bell, announced as [semanticLabel].
  const NavBellButton({
    required this.semanticLabel,
    this.onTap,
    this.dot = false,
    this.badge,
    super.key,
  }) : assert(
         !dot || badge == null,
         'The bell shows either the unread dot or a count badge.',
       );

  /// The bell of a bar that shows the unread [count] (S:NavBar `isLarge`,
  /// and the root bar once notifications are on, spec 008 N.5).
  ///
  /// A count of zero or less, or none, draws the plain bell. Above
  /// [maxCount] the badge prints "{maxCount}+", and a screen reader still
  /// hears the real count. `int.toString()` keeps Western digits in Arabic
  /// too, as the l10n label does.
  factory NavBellButton.counted(
    BuildContext context, {
    required int? count,
    required int maxCount,
    required VoidCallback? onTap,
  }) {
    final l10n = context.l10n;
    final unread = count ?? 0;
    if (unread <= 0) {
      return NavBellButton(
        semanticLabel: l10n.notificationsLabel,
        onTap: onTap,
      );
    }
    return NavBellButton(
      semanticLabel: l10n.notificationsUnreadCount(unread),
      onTap: onTap,
      badge: unread > maxCount ? '$maxCount+' : '$unread',
    );
  }

  /// What a screen reader announces, including the unread state.
  final String semanticLabel;

  /// Called on tap. Null disables the bell.
  final VoidCallback? onTap;

  /// Whether to show the root bar's unread dot.
  final bool dot;

  /// The large bar's count, as it should be printed, or null for none.
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    return InteractiveSurface(
      shape: const CircleBorder(),
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: SizedBox.square(
        dimension: AppSizes.floatingButton,
        child: Stack(
          // The export positions the indicators past the circle's edge;
          // a scaled-up badge may grow further out.
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.ghost,
                ),
              ),
            ),
            Center(
              child: Icon(
                AppIcons.bell,
                size: AppIconSizes.rowLarge,
                color: AppColors.navy,
              ),
            ),
            if (dot)
              PositionedDirectional(
                top: AppSpacing.s8,
                end: AppSpacing.s10,
                child: const _UnreadDot(),
              ),
            if (badge != null)
              PositionedDirectional(
                top: AppSpacing.s4,
                end: AppSpacing.s2,
                child: _CountBadge(badge),
              ),
          ],
        ),
      ),
    );
  }
}

/// The root bar's Raspberry unread dot with its ring.
///
/// The ring is the bell's own Ghost, as in the export, so it reads as a
/// cut-out separating the dot from the glyph.
///
/// The export's dot is a 9 fill with a 2 border in content-box sizing, so
/// it is 13 across. Flutter paints a border inside its box, so the box is
/// the fill plus the ring on both sides, and the fill stays `unreadDot`.
class _UnreadDot extends StatelessWidget {
  const _UnreadDot();

  @override
  Widget build(BuildContext context) {
    final ring = AppStrokes.dotRing;
    return SizedBox.square(
      dimension: AppSizes.unreadDot + 2 * ring,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.raspberry,
          border: Border.all(color: AppColors.ghost, width: ring),
        ),
      ),
    );
  }
}

/// The large bar's Raspberry Deep count pill.
///
/// `bellBadge` is a minimum on both axes: a two- or three-character count
/// widens it (with `s4` side padding, which the export lacks and needs
/// for "12" or "99+"), and a large text scale grows it rather than
/// clipping the digits.
class _CountBadge extends StatelessWidget {
  const _CountBadge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        minWidth: AppSizes.bellBadge,
        minHeight: AppSizes.bellBadge,
      ),
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s4),
      decoration: const BoxDecoration(
        color: AppColors.raspberryDeep,
        borderRadius: AppRadii.pillBorder,
      ),
      alignment: Alignment.center,
      // Excluded: the bell's label carries the real count.
      child: ExcludeSemantics(
        child: Text(
          text,
          // A count is never mirrored: "99+" must not read "+99" in Arabic.
          textDirection: TextDirection.ltr,
          maxLines: 1,
          style: context.appText.bellCount.copyWith(color: AppColors.white),
        ),
      ),
    );
  }
}
