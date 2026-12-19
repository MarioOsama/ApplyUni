import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Icon size tokens, scaled to the 402 x 874 design frame (data-model §5).
///
/// Icon sizes are dimensions, so they follow the frame's width (`.w`), as
/// research R4 sets. They are getters because ScreenUtil is only
/// initialised at runtime, so read them inside the `ScreenUtilInit` subtree.
///
/// Sources: T = `docs/design/foundations/tokens.json` (`icons.sizes`),
/// C:Name = `components/Name.dc.html`.
abstract final class AppIconSizes {
  /// Tab bar icon: 24 at the design size. T icons.sizes.tab.
  static double get tab => 24.w;

  /// Nav bar icon: 24 at the design size. T icons.sizes.nav.
  static double get nav => 24.w;

  /// Large row icon: 22 at the design size, the top of T icons.sizes.row
  /// (20–22). C:Banner, C:Button (icon and floating glyph), C:ListRow
  /// (leading icon).
  static double get rowLarge => 22.w;

  /// Row icon and trailing chevron: 20 at the design size, the bottom of
  /// T icons.sizes.row (20–22). C:ListRow.
  static double get row => 20.w;

  /// Icon inside a bubble: 20 at the design size. The exports use 19–20;
  /// one token keeps the bubbles consistent. C:FieldTile, C:StatTile,
  /// C:NotificationRow.
  static double get bubble => 20.w;

  /// Inline icon, such as the text button's leading icon: 18 at the design
  /// size, the top of T icons.sizes.inline (15–18). The filled and outline
  /// buttons use [row]. C:Button, C:Banner.
  static double get inline => 18.w;

  /// Small inline icon: 16 at the design size, inside T icons.sizes.inline
  /// (15–18). C:ListRow.
  static double get inlineSmall => 16.w;

  /// Smallest inline icon: 15 at the design size, the bottom of
  /// T icons.sizes.inline (15–18). C:ListRow.
  static double get inlineTiny => 15.w;

  /// Empty-state icon: 36 at the design size. C:EmptyState, and the check
  /// in Account created's success bubble (A.4).
  static double get empty => 36.w;

  /// The Google and Apple logos on the sign-in buttons: 19 at the design
  /// size (spec 009, A.1/A.3/A.5).
  static double get providerLogo => 19.w;

  /// 14 at the design size: the provider logo inside the "Signed in with
  /// Google" pill of Complete your account (spec 009, A.17).
  static double get providerPillLogo => 14.w;

  /// 24 at the design size: the provider's logo in its circle on Link
  /// account (spec 009, A.19).
  static double get providerLinkLogo => 24.w;

  /// 22 at the design size: the link icon between the two logos on Link
  /// account (spec 009, A.19).
  static double get providerLinkIcon => 22.w;

  /// The glyph in the large bubble of the account-deletion screens: 28 at
  /// the design size (spec 009, AD.1).
  static double get heroBubble => 28.w;
}
