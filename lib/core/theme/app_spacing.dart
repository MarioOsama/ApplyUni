import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Spacing tokens from the Claude Design foundations (spec 002 data-model
/// §3), scaled to the 402 x 874 design frame.
///
/// They scale with `.w` so they follow the frame's width and are unaffected
/// by short screens (research R4). They are getters because ScreenUtil is
/// only initialised at runtime, so read them inside the `ScreenUtilInit`
/// subtree.
abstract final class AppSpacing {
  /// 2 at the design size: icon nudges (C:Banner) and the large nav bar's
  /// bell badge inset (S:NavBar).
  static double get s2 => 2.w;

  /// 4 at the design size (`space.gap`): segment gaps, label to field.
  static double get s4 => 4.w;

  /// 6 at the design size (`space.gap`): the tag gap and the back NavBar
  /// gap.
  static double get s6 => 6.w;

  /// 8 at the design size (`space.gap`): the chip gap and the stat grid.
  static double get s8 => 8.w;

  /// 10 at the design size (`space.gap`): the tile grid and button stacks.
  static double get s10 => 10.w;

  /// 12 at the design size (`space.gap`): logo to text, and card stacks.
  static double get s12 => 12.w;

  /// 14 at the design size (`space.gap`): the row's horizontal padding.
  static double get s14 => 14.w;

  /// 16 at the design size (`space.gap`): card padding and block gaps.
  static double get s16 => 16.w;

  /// 18 at the design size: the md Chip's horizontal padding and the
  /// TrackerTimeline's top and step gap (C:Chip, C:TrackerTimeline).
  static double get s18 => 18.w;

  /// 20 at the design size (`space.screenMargin`).
  static double get s20 => 20.w;

  /// 22 at the design size: the outline Button's horizontal padding
  /// (C:Button).
  static double get s22 => 22.w;

  /// 24 at the design size: the section gap and the primary Button's
  /// horizontal padding (C:Button).
  static double get s24 => 24.w;

  /// 48 at the design size: the air above a result screen's bubble (CT.5),
  /// twice the section gap.
  static double get s48 => 48.w;

  // The aliases below name the roles tokens.json gives. Where it gives a
  // range (cardPadding 14–16, rowPadding 12–14 x 14–16, sectionGap 18–24),
  // the alias is the common value and a component whose export differs
  // uses the exact step instead.

  /// The screen's side margin (`space.screenMargin`, 20).
  static double get screenMargin => s20;

  /// The padding inside a card (`space.cardPadding`, 16).
  static double get cardPadding => s16;

  /// A list row's horizontal padding (`space.rowPadding`, 14).
  static double get rowPaddingX => s14;

  /// A list row's vertical padding (`space.rowPadding`, 12).
  static double get rowPaddingY => s12;

  /// The gap between page sections (`space.sectionGap`, 24).
  static double get sectionGap => s24;
}
