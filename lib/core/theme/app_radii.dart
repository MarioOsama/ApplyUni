import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Corner radius tokens from the Claude Design foundations (spec 002
/// data-model §4), scaled to the 402 x 874 design frame.
///
/// Each radius has a [Radius] form and a `…Border` [BorderRadius] form on
/// every corner. They scale with `.r` (research R4) and are getters because
/// ScreenUtil is only initialised at runtime, so read them inside the
/// `ScreenUtilInit` subtree.
abstract final class AppRadii {
  /// 6 at the design size: the neutral StatusBadge and the ListRow badge
  /// (Foundations, C:StatusBadge, C:ListRow).
  static Radius get badgeSmall => Radius.circular(6.r);

  /// 7 at the design size (`radius.badge`): the rose and apricot
  /// StatusBadge.
  static Radius get badge => Radius.circular(7.r);

  /// 8 at the design size (`radius.tag`): tags, the checkbox, the closed
  /// badge and the compact logo.
  static Radius get tag => Radius.circular(8.r);

  /// 10 at the design size (`radius.logo`, 9–12; the exports use 10): the
  /// ListRow logo and the full-card logo.
  static Radius get logo => Radius.circular(10.r);

  /// U.7's header logo tile: 14 at the design size (spec 005).
  static Radius get logoHeader => Radius.circular(14.r);

  /// A back bar's logo tile (P.2): 9 at the design size (spec 005).
  static Radius get logoBar => Radius.circular(9.r);

  /// P.1's header logo tile: 12 at the design size (spec 005, Maro
  /// 2026-11-09).
  static Radius get logoProgramme => Radius.circular(12.r);

  /// 12 at the design size: the FieldTile bubble, the offline banner, stat
  /// cells and the tracker note (Foundations).
  static Radius get bubble => Radius.circular(12.r);

  /// 14 at the design size (`radius.field`, `radius.tile`): text fields,
  /// the prefix box and the StatTile.
  static Radius get field => Radius.circular(14.r);

  /// 16 at the design size (`radius.card`): cards, error and info banners,
  /// and the fee tile.
  static Radius get card => Radius.circular(16.r);

  /// 18 at the design size (`radius.cardLarge`): the full UniversityCard,
  /// the SkeletonCard and the TrackerTimeline.
  static Radius get cardLarge => Radius.circular(18.r);

  /// 24 at the design size (`radius.sheet`): the hero sheet edge and bottom
  /// sheets.
  static Radius get sheet => Radius.circular(24.r);

  /// 22 at the design size: the in-app push banner (spec 008, N.8, a
  /// Claude-drawn frame). Not a tokens.json radius.
  static Radius get pushBanner => Radius.circular(22.r);

  /// A fully rounded end (`radius.pill`, 999): buttons, chips, progress
  /// segments and dots.
  ///
  /// Not scaled: 999 only has to exceed half of any control's height, and
  /// Flutter clamps it to a stadium shape.
  static const Radius pill = Radius.circular(999);

  /// [pushBanner] on every corner.
  static BorderRadius get pushBannerBorder => BorderRadius.all(pushBanner);

  /// [badgeSmall] on every corner.
  static BorderRadius get badgeSmallBorder => BorderRadius.all(badgeSmall);

  /// [badge] on every corner.
  static BorderRadius get badgeBorder => BorderRadius.all(badge);

  /// [tag] on every corner.
  static BorderRadius get tagBorder => BorderRadius.all(tag);

  /// [logo] on every corner.
  static BorderRadius get logoBorder => BorderRadius.all(logo);

  /// [bubble] on every corner.
  static BorderRadius get bubbleBorder => BorderRadius.all(bubble);

  /// [field] on every corner.
  static BorderRadius get fieldBorder => BorderRadius.all(field);

  /// [card] on every corner.
  static BorderRadius get cardBorder => BorderRadius.all(card);

  /// [cardLarge] on every corner.
  static BorderRadius get cardLargeBorder => BorderRadius.all(cardLarge);

  /// [sheet] on every corner.
  static BorderRadius get sheetBorder => BorderRadius.all(sheet);

  /// [pill] on every corner.
  static const BorderRadius pillBorder = BorderRadius.all(pill);

  /// The pill as a shape, for themes and `ShapeDecoration`s that take an
  /// [OutlinedBorder] rather than a [BorderRadius].
  static const StadiumBorder pillShape = StadiumBorder();
}
