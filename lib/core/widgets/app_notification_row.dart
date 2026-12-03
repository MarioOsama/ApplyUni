import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// The icon bubble's tone on an [AppNotificationRow] (C:NotificationRow).
enum AppNotificationTone {
  /// Action needed: a navy icon on the apricot (Plumage 2) bubble, one of
  /// the two plumage uses FR-003 allows outside the tracker.
  apricot,

  /// Information: a navy icon on a white bubble with a Blush Line hairline
  /// when unread, or on a borderless Ghost bubble when read.
  plain,
}

/// Joins the body and the university name, as the export does.
///
/// Punctuation, not words, so it is the same in both languages and needs
/// no translation.
const String _universitySeparator = ' · ';

/// One notification in the in-app list (C:NotificationRow, FR-025).
///
/// A full-width row: the icon bubble, then the title with the time at the
/// end, and the body below. An [unread] row sits on Blush with a Raspberry
/// dot at its end; a read one sits on White with no dot. The optional
/// [university] is appended to the body, isolated so an Arabic name in an
/// English body (or the reverse) keeps its own order (research R8).
///
/// It fills its parent's width, which must be bounded (a vertical list).
/// Title and body wrap rather than being cut off. With [onTap], pressed and
/// focused are derived by `InteractiveSurface` (FR-051), the focus ring
/// drawn inside the row since a full-width row has no room around it.
/// Without [onTap] the row is plain content: not dimmed, not announced as
/// disabled (contract rule 3). A [highlighted] row, the one a push opened
/// (spec 008, N.3), gets a Raspberry ring inside its bounds. Either way a
/// screen reader reads the title, time and body as one item, ending with the
/// localized "Unread" on an unread row; the bubble is decorative.
class AppNotificationRow extends StatelessWidget {
  /// Creates a notification row.
  const AppNotificationRow({
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.tone,
    required this.unread,
    this.university,
    this.highlighted = false,
    this.onTap,
    super.key,
  });

  /// The headline, for example "We couldn't reach you".
  final String title;

  /// The message under the title.
  final String body;

  /// When it arrived, already formatted by the caller (for example "1h").
  final String time;

  /// The bubble's glyph, usually an `AppIcons` constant.
  final IconData icon;

  /// The bubble's tone: [AppNotificationTone.apricot] when the student must
  /// act.
  final AppNotificationTone tone;

  /// Whether the student hasn't opened it yet: a Blush row with a dot.
  final bool unread;

  /// A catalogue name appended to [body], or null (or empty) for none.
  final String? university;

  /// Whether the row is outlined by a Raspberry ring: the notification a
  /// push opened (spec 008, N.3). Purely visual: a screen reader still reads
  /// the title, time, body and "Unread" as before.
  final bool highlighted;

  /// Called when the row is tapped, or null for a row that isn't tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final filled = ColoredBox(
      color: unread ? AppColors.blush : AppColors.white,
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenMargin,
          vertical: AppSpacing.s14,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bubble(context),
            SizedBox(width: AppSpacing.s12),
            Expanded(child: _texts(context)),
            // Read rows draw no dot and keep no gap for it, as in the
            // export, so the text takes the full width.
            if (unread) ...[
              SizedBox(width: AppSpacing.s12),
              _unreadDot(context),
            ],
          ],
        ),
      ),
    );
    final row = highlighted
        ? DecoratedBox(
            // Foreground, so the ring sits over the fill; a Border paints
            // inside the box, so it never falls off the screen's sides.
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              border: Border.fromBorderSide(
                BorderSide(
                  color: context.appColors.primary,
                  width: AppStrokes.highlightRing,
                ),
              ),
            ),
            child: filled,
          )
        : filled;

    final onTap = this.onTap;
    return FillWidth(
      child: onTap == null
          // Still one item for a screen reader, but with no tap action and
          // no enabled state, so it isn't announced as disabled.
          ? Semantics(container: true, child: row)
          : InteractiveSurface(
              onTap: onTap,
              // Full bleed with square corners, as in the export.
              shape: const RoundedRectangleBorder(),
              // It opens what the notification is about, like a list row.
              button: false,
              // Rows sit edge to edge across the screen, so a ring outside
              // the row would fall off the sides and under the next row.
              insetFocusRing: true,
              child: row,
            ),
    );
  }

  /// The title with the time at its end, over the body.
  Widget _texts(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    final university = this.university;
    final hasUniversity = university != null && university.isNotEmpty;
    return Column(
      // Under a loose height (a Column of rows) the row must still hug its
      // text, not fill the screen.
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              // Server text, laid out in its own direction (FR-006).
              child: ContentText(
                title,
                style: text.rowTitle.copyWith(color: colors.textPrimary),
              ),
            ),
            SizedBox(width: AppSpacing.s8),
            Text(
              time,
              // Slate misses AA on Blush (4.38:1), so unread rows use Slate
              // Dark (FR-042, research R6).
              style: text.caption.copyWith(
                color: unread
                    ? colors.textSecondaryOnTint
                    : colors.textSecondary,
              ),
            ),
          ],
        ),
        ContentText(
          hasUniversity
              ? '$body$_universitySeparator${isolate(university)}'
              : body,
          style: text.bodyNotification.copyWith(color: AppColors.navy),
        ),
      ],
    );
  }

  /// The Raspberry dot, carrying the localized "Unread" for screen readers.
  Widget _unreadDot(BuildContext context) {
    return Padding(
      // Lines the dot up with the title's first line.
      padding: EdgeInsetsDirectional.only(top: AppSpacing.s8),
      // The dot is the row's last child, so its label ends the merged
      // announcement, after the body. Colour alone would leave the unread
      // state unannounced (spec clarification 2026-10-25).
      child: Semantics(
        label: context.l10n.notificationUnreadLabel,
        child: SizedBox.square(
          dimension: AppSizes.unreadDot,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.appColors.primary,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _bubble(BuildContext context) {
    final size = AppSizes.iconBubble;
    // The export's plain glyph is 19; one bubble token keeps them alike
    // (data-model §5).
    final iconSize = AppIconSizes.bubble;
    return switch (tone) {
      // Navy on Plumage 2 is 6.76:1 (research R6).
      AppNotificationTone.apricot => IconBubble(
        icon: icon,
        size: size,
        iconSize: iconSize,
        background: context.appColors.warning,
        iconColor: AppColors.navy,
      ),
      // A white bubble would vanish into a white row, so read rows switch
      // to Ghost and drop the border.
      AppNotificationTone.plain => IconBubble(
        icon: icon,
        size: size,
        iconSize: iconSize,
        background: unread ? AppColors.white : AppColors.ghost,
        iconColor: AppColors.navy,
        borderColor: unread ? AppColors.blushLine : null,
      ),
    };
  }
}
