import 'package:apply_uni_app/core/widgets/app_logo_tile.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_back.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_hero.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_large.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_modal.dart';
import 'package:apply_uni_app/core/widgets/src/app_bar_root.dart';
import 'package:flutter/material.dart';

enum _AppAppBarVariant { root, large, back, modal, hero }

/// The nav bar at the top of every screen (S:NavBar, FR-028), in the
/// design's five variants:
///
/// - [AppAppBar.root]: the Explore home. Logo, language toggle and bell
///   with an unread dot, over a large title.
/// - [AppAppBar.large]: other tab roots. A large title, with an optional
///   bell showing the unread count.
/// - [AppAppBar.back]: list sub-screens. Back, a title and an optional
///   count.
/// - [AppAppBar.modal]: flows and details. Back or close, a centred
///   title, and an optional action link.
/// - [AppAppBar.hero]: a photo header with floating back, share and save.
///
/// It is a plain widget for `AppScaffold.navBar`, not a Material `AppBar`.
/// It owns the top safe area: the white header (or the hero photo) runs
/// under the status bar and pads its content below it, and it sets the
/// status-bar icons for what it paints, dark on white and light on the
/// photo (FR-037).
///
/// Text comes from the caller; the controls' screen-reader labels (Back,
/// Close, Share, Save, Notifications, Switch language) come from
/// `context.l10n`. Every control takes taps across at least 48 × 48
/// (FR-041) and is disabled when its callback is null (contract rule 3).
/// Pressed and focused are derived (FR-051).
class AppAppBar extends StatelessWidget {
  /// The Explore home's header: the logo, a [languageLabel] pill (such as
  /// "EN · ع") and the bell, above [title] and an optional [subtitle].
  ///
  /// The bell shows an unread dot when [hasUnread], or, when [unreadCount]
  /// is above zero, that count (printed "{maxCount}+" above [maxCount]; the
  /// count wins over the dot, as spec 008's N.5 draws it). A null [onBell]
  /// shows the bell disabled; a null [onLanguage] disables the toggle.
  /// [bottom] goes under the title, inside the white header (U.1's search
  /// field).
  const AppAppBar.root({
    required String this.title,
    required String this.languageLabel,
    required this.hasUnread,
    this.unreadCount,
    this.maxCount = AppBarLarge.defaultMaxCount,
    this.subtitle,
    this.onLanguage,
    this.onBell,
    this.bottom,
    super.key,
  }) : onBack = null,
       trailing = null,
       close = false,
       actionLabel = null,
       onAction = null,
       photo = null,
       photoLabel = null,
       onShare = null,
       onSave = null,
       heroAction = null,
       bottomFullWidth = false,
       logo = null,
       _variant = _AppAppBarVariant.root;

  /// A tab root's header: [title] and an optional [subtitle], with a bell
  /// when [onBell] is given.
  ///
  /// The bell's badge shows [unreadCount] when it is above zero, printed
  /// "{maxCount}+" above [maxCount] (99 by default); screen readers still
  /// hear the real count.
  ///
  /// With [actionLabel] the header ends with a text action instead (the
  /// Saved tab's "Cancel" while picking programmes to compare, spec 006
  /// F.2), calling [onAction]; it is not drawn together with a bell.
  const AppAppBar.large({
    required String this.title,
    this.subtitle,
    this.onBell,
    this.unreadCount,
    this.maxCount = AppBarLarge.defaultMaxCount,
    this.actionLabel,
    this.onAction,
    super.key,
  }) : assert(
         actionLabel == null || onBell == null,
         'A large bar ends with a bell or an action link, not both.',
       ),
       languageLabel = null,
       onLanguage = null,
       hasUnread = false,
       onBack = null,
       trailing = null,
       close = false,
       photo = null,
       photoLabel = null,
       onShare = null,
       onSave = null,
       heroAction = null,
       bottom = null,
       bottomFullWidth = false,
       logo = null,
       _variant = _AppAppBarVariant.large;

  /// A list sub-screen's header: a back control, [title], and an optional
  /// short [trailing] text such as a result count ("28"). [bottom] goes
  /// under that row, inside the white header (U.4's search field, U.2's
  /// level chips). With [bottomFullWidth] it spans the screen edge to edge
  /// and insets itself, as a sideways-scrolling chip row must (U.2).
  ///
  /// [logo] and [subtitle] make it a university's sub-screen header (P.2):
  /// the logo tile after back, then the title over the subtitle ("APU ·
  /// 30 programmes"; Maro 2026-11-08).
  const AppAppBar.back({
    required String this.title,
    this.onBack,
    this.trailing,
    this.subtitle,
    this.logo,
    this.bottom,
    this.bottomFullWidth = false,
    super.key,
  }) : languageLabel = null,
       onLanguage = null,
       onBell = null,
       hasUnread = false,
       unreadCount = null,
       maxCount = AppBarLarge.defaultMaxCount,
       close = false,
       actionLabel = null,
       onAction = null,
       photo = null,
       photoLabel = null,
       onShare = null,
       onSave = null,
       heroAction = null,
       _variant = _AppAppBarVariant.back;

  /// A flow's or detail's header: back (or close, with [close]), [title]
  /// centred on the bar, and an optional [actionLabel] link calling
  /// [onAction], or a plain [trailing] text such as a step count ("1 / 2",
  /// spec 006 AP.7 and AP.9), not both.
  const AppAppBar.modal({
    required String this.title,
    this.onBack,
    this.close = false,
    this.actionLabel,
    this.onAction,
    this.trailing,
    super.key,
  }) : assert(
         actionLabel == null || trailing == null,
         'A modal bar ends with an action link or a plain text, not both.',
       ),
       subtitle = null,
       languageLabel = null,
       onLanguage = null,
       onBell = null,
       hasUnread = false,
       unreadCount = null,
       maxCount = AppBarLarge.defaultMaxCount,
       photo = null,
       photoLabel = null,
       onShare = null,
       onSave = null,
       heroAction = null,
       bottom = null,
       bottomFullWidth = false,
       logo = null,
       _variant = _AppAppBarVariant.modal;

  /// A photo header: [photo] under the design's scrim, a floating back
  /// button, and share and save buttons shown only when [onShare] and
  /// [onSave] are given, after [heroAction] when there is one. A null
  /// [photo] keeps the header's height with a placeholder. The photo is
  /// announced as [photoLabel] when one is given.
  const AppAppBar.hero({
    this.photo,
    this.photoLabel,
    this.onBack,
    this.onShare,
    this.onSave,
    this.heroAction,
    super.key,
  }) : title = null,
       subtitle = null,
       languageLabel = null,
       onLanguage = null,
       onBell = null,
       hasUnread = false,
       unreadCount = null,
       maxCount = AppBarLarge.defaultMaxCount,
       trailing = null,
       close = false,
       actionLabel = null,
       onAction = null,
       bottom = null,
       bottomFullWidth = false,
       logo = null,
       _variant = _AppAppBarVariant.hero;

  /// The screen's title; null only on [AppAppBar.hero].
  final String? title;

  /// The line under a root, large or back title, or null for none.
  final String? subtitle;

  /// [AppAppBar.back]'s logo tile after the back control (P.2), or null
  /// for none.
  final AppLogoTile? logo;

  /// The language toggle's text on [AppAppBar.root], for example
  /// "EN · ع". It is announced as "Switch language".
  final String? languageLabel;

  /// Called when the language toggle is tapped. Null disables it.
  final VoidCallback? onLanguage;

  /// Called when the bell is tapped. On [AppAppBar.root] null disables the
  /// bell; on [AppAppBar.large] null hides it.
  final VoidCallback? onBell;

  /// Whether [AppAppBar.root]'s bell shows its unread dot.
  final bool hasUnread;

  /// The unread count on the bell of [AppAppBar.large] and
  /// [AppAppBar.root], or null for none.
  final int? unreadCount;

  /// The largest count the bell's badge prints; above it, it prints
  /// "{maxCount}+". Defaults to 99.
  final int maxCount;

  /// Called by the back (or close) control. Null disables it.
  final VoidCallback? onBack;

  /// [AppAppBar.back]'s and [AppAppBar.modal]'s short trailing text, such
  /// as a count or a step, or null.
  final String? trailing;

  /// Whether [AppAppBar.modal] leads with close (an X) instead of back.
  final bool close;

  /// The trailing action link text of [AppAppBar.modal] and
  /// [AppAppBar.large], or null for none.
  final String? actionLabel;

  /// Called by the action link. Null disables it.
  final VoidCallback? onAction;

  /// [AppAppBar.hero]'s photo, or null for the placeholder.
  final ImageProvider? photo;

  /// What a screen reader announces for [photo], or null to leave it out.
  final String? photoLabel;

  /// Called by the hero's share button; null hides the button.
  final VoidCallback? onShare;

  /// Called by the hero's save button; null hides the button.
  final VoidCallback? onSave;

  /// [AppAppBar.hero]'s own floating button before share and save, such
  /// as another feature's compare button (spec 006, C.4), or null for none.
  final Widget? heroAction;

  /// What [AppAppBar.root] and [AppAppBar.back] show at the bottom of the
  /// white header, above its hairline: a search field or a chip row, laid
  /// out at the header's full content width. Null for none; the bar is
  /// then exactly as before.
  final Widget? bottom;

  /// Whether [AppAppBar.back]'s [bottom] spans the full screen width,
  /// insetting itself, instead of the header's content width.
  final bool bottomFullWidth;

  final _AppAppBarVariant _variant;

  @override
  Widget build(BuildContext context) {
    // Safe: each constructor below sets the fields its variant reads as
    // required non-null parameters.
    return switch (_variant) {
      _AppAppBarVariant.root => AppBarRoot(
        title: title!,
        subtitle: subtitle,
        languageLabel: languageLabel!,
        onLanguage: onLanguage,
        onBell: onBell,
        hasUnread: hasUnread,
        unreadCount: unreadCount,
        maxCount: maxCount,
        bottom: bottom,
      ),
      _AppAppBarVariant.large => AppBarLarge(
        title: title!,
        subtitle: subtitle,
        onBell: onBell,
        unreadCount: unreadCount,
        maxCount: maxCount,
        actionLabel: actionLabel,
        onAction: onAction,
      ),
      _AppAppBarVariant.back => AppBarBack(
        title: title!,
        onBack: onBack,
        trailing: trailing,
        subtitle: subtitle,
        logo: logo,
        bottom: bottom,
        bottomFullWidth: bottomFullWidth,
      ),
      _AppAppBarVariant.modal => AppBarModal(
        title: title!,
        onBack: onBack,
        close: close,
        actionLabel: actionLabel,
        onAction: onAction,
        trailing: trailing,
      ),
      _AppAppBarVariant.hero => AppBarHero(
        photo: photo,
        photoLabel: photoLabel,
        onBack: onBack,
        onShare: onShare,
        onSave: onSave,
        action: heroAction,
      ),
    };
  }
}
