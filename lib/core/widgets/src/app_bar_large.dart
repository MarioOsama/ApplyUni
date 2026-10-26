import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bar_frame.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bell_button.dart';
import 'package:apply_uni_app/core/widgets/src/nav_title_block.dart';
import 'package:flutter/material.dart';

/// The body of `AppAppBar.large` (S:NavBar `isLarge`): a tab root's title
/// and subtitle, with an optional bell that shows the unread count.
class AppBarLarge extends StatelessWidget {
  /// See `AppAppBar.large`.
  const AppBarLarge({
    required this.title,
    this.subtitle,
    this.onBell,
    this.unreadCount,
    super.key,
  });

  /// The largest count the badge prints; above it, it prints "99+" (Maro,
  /// 2026-10-26). The badge has room for three characters at most.
  static const int maxShownCount = 99;

  /// See `AppAppBar.title`.
  final String title;

  /// See `AppAppBar.subtitle`.
  final String? subtitle;

  /// See `AppAppBar.onBell`. Null hides the bell, as the export's
  /// `showBell`.
  final VoidCallback? onBell;

  /// See `AppAppBar.unreadCount`.
  final int? unreadCount;

  @override
  Widget build(BuildContext context) {
    final onBell = this.onBell;
    return NavBarFrame(
      top: AppSizes.navTopRoot,
      horizontal: AppSpacing.screenMargin,
      bottom: AppSpacing.s16,
      child: Row(
        // The export lines the bell up with the bottom of the title block.
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: NavTitleBlock(title: title, subtitle: subtitle),
          ),
          if (onBell != null) ...[
            // Not in the export (space-between), which never meets a title
            // long enough to touch the bell.
            SizedBox(width: AppSpacing.s8),
            _bell(context, onBell),
          ],
        ],
      ),
    );
  }

  Widget _bell(BuildContext context, VoidCallback onBell) {
    final l10n = context.l10n;
    final count = unreadCount ?? 0;
    if (count <= 0) {
      return NavBellButton(
        semanticLabel: l10n.notificationsLabel,
        onTap: onBell,
      );
    }
    // `int.toString()` keeps Western digits in Arabic too, as the l10n
    // label does.
    final shown = count > maxShownCount ? '$maxShownCount+' : '$count';
    return NavBellButton(
      // The real count, even when the badge is capped.
      semanticLabel: l10n.notificationsUnreadCount(count),
      onTap: onBell,
      badge: shown,
    );
  }
}
