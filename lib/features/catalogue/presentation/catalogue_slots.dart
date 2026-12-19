import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/widgets.dart';

/// Places on the catalogue's screens where other features put their own
/// widgets and actions (spec 006, contracts/routing-and-slots.md §2).
///
/// The catalogue can't import apply, saved or compare (CLAUDE.md §4), so the
/// app layer wraps each catalogue page in one of these, built from those
/// features' widgets. Every slot is optional: without one, or without a
/// [CatalogueSlots] above the page, the screen renders as in spec 005, and
/// P.1's Apply does nothing.
class CatalogueSlots extends InheritedWidget {
  /// Creates the slots above [child].
  const CatalogueSlots({
    required super.child,
    this.programmeHeroAction,
    this.programmeBarLeading,
    this.onApply,
    this.universityCard,
    this.bottomOverlay,
    this.onProgrammeOpened,
    this.bellBadge,
    this.explorePrompts,
    super.key,
  });

  /// P.1: a button beside the hero's back button (compare, C.4).
  final Widget Function(BuildContext context, Programme programme)?
  programmeHeroAction;

  /// P.1: a button before Apply in the action bar (the heart, F.7).
  final Widget Function(BuildContext context, Programme programme)?
  programmeBarLeading;

  /// P.1: what Apply does (AP.1: pick the universities, or AP.2: switch).
  final Future<void> Function(BuildContext context, Programme programme)?
  onApply;

  /// U.7: a card under the stat tiles (AP.5's "In your application"). It
  /// brings its own gap above it, so it can build to nothing.
  final Widget Function(BuildContext context, int universityId)? universityCard;

  /// U.4, U.7, P.2 and P.1: a bar at the bottom of the screen (the
  /// selection bar, AP.5), above P.1's action bar.
  ///
  /// Leave it null while there is nothing to show, rather than building an
  /// empty widget: a scaffold with any bottom bar takes the bottom inset
  /// away from its body.
  final Widget Function(BuildContext context)? bottomOverlay;

  /// P.1: called once when the programme has loaded (a pending save from
  /// F.9 is carried out then).
  final void Function(BuildContext context, Programme programme)?
  onProgrammeOpened;

  /// U.1: wraps Explore's header so the app layer can give the bell the
  /// unread count (notifications, spec 008 N.5).
  ///
  /// It calls `buildHeader` with the count, or null for none (a guest, or
  /// nothing loaded yet). The catalogue can't import notifications, so the
  /// app layer owns where the count comes from. Use [bellBadgeOf] to read
  /// it.
  final Widget Function(
    BuildContext context,
    Widget Function(int? count) buildHeader,
  )?
  bellBadge;

  /// U.1: a widget that draws nothing but may open a sheet over Explore, the
  /// app layer's (the notifications pre-prompt, spec 008 N.6).
  ///
  /// Explore places it once, outside its scroll view, so scrolling never
  /// builds or drops it. It must not paint or take touches. Use
  /// [explorePromptsOf] to read it.
  final Widget Function(BuildContext context)? explorePrompts;

  /// The nearest slots above [context], or null when there are none.
  static CatalogueSlots? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CatalogueSlots>();

  /// The [bottomOverlay] built for [context], or null for none: a page
  /// passes it as its scaffold's `bottomNavigationBar`.
  static Widget? bottomOverlayOf(BuildContext context) =>
      maybeOf(context)?.bottomOverlay?.call(context);

  /// The [explorePrompts] built for [context], or null for none.
  static Widget? explorePromptsOf(BuildContext context) =>
      maybeOf(context)?.explorePrompts?.call(context);

  /// Explore's header built for [context]: through [bellBadge] when there is
  /// one, else with no count.
  static Widget bellBadgeOf(
    BuildContext context,
    Widget Function(int? count) buildHeader,
  ) {
    final slot = maybeOf(context)?.bellBadge;
    return slot == null ? buildHeader(null) : slot(context, buildHeader);
  }

  @override
  bool updateShouldNotify(CatalogueSlots oldWidget) =>
      !identical(programmeHeroAction, oldWidget.programmeHeroAction) ||
      !identical(programmeBarLeading, oldWidget.programmeBarLeading) ||
      !identical(onApply, oldWidget.onApply) ||
      !identical(universityCard, oldWidget.universityCard) ||
      !identical(bottomOverlay, oldWidget.bottomOverlay) ||
      !identical(onProgrammeOpened, oldWidget.onProgrammeOpened) ||
      !identical(bellBadge, oldWidget.bellBadge) ||
      !identical(explorePrompts, oldWidget.explorePrompts);
}
