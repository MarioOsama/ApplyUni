import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// Explore's white header (U.1): the APPLYUNI logo, the "EN · ع" language
/// toggle and the bell, over "Find your programme" and its sub-line, with
/// [search] at the bottom.
///
/// It is `AppAppBar.root`, as the frames draw it (Maro, 2026-11-07). The
/// bell never shows an unread dot: notifications are spec 010 (FR-031).
class ExploreHeader extends StatelessWidget {
  /// Creates the header.
  const ExploreHeader({this.onLanguage, this.onBell, this.search, super.key});

  /// Switches the app's language (US10); null disables the toggle.
  final VoidCallback? onLanguage;

  /// Opens notifications (US8); null disables the bell.
  final VoidCallback? onBell;

  /// The search entry under the title, or null for none.
  final Widget? search;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppAppBar.root(
      title: l10n.exploreTitle,
      subtitle: l10n.exploreSubtitle,
      languageLabel: l10n.exploreLanguageToggle,
      hasUnread: false,
      onLanguage: onLanguage,
      onBell: onBell,
      bottom: search,
    );
  }
}
