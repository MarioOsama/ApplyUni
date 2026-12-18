import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Component size tokens, scaled to the 402 x 874 design frame
/// (data-model §5).
///
/// Sizes follow the frame's width (`.w`), never its height, so short phones
/// don't shrink controls (research R4). Heights are meant as `minHeight`
/// constraints, not fixed heights: text at a 1.3 scale then grows the
/// control instead of clipping it. They are getters because ScreenUtil is
/// only initialised at runtime, so read them inside the `ScreenUtilInit`
/// subtree.
///
/// Sources: T = `docs/design/foundations/tokens.json`, F =
/// `Foundations.dc.html`, C:Name = `components/Name.dc.html`, S:Name =
/// `shell/Name.dc.html`.
abstract final class AppSizes {
  /// The smallest hit area of anything tappable: 48 logical pixels.
  ///
  /// Unscaled on purpose: `48.w` would be 43 on a 360-wide phone, under the
  /// CLAUDE.md §8 floor. The design uses 44 (T size.hitTarget); 48 is a
  /// deliberate deviation (R4).
  static const double minTapTarget = 48;

  /// The widest the app's content gets: 600 logical pixels.
  ///
  /// On a screen wider than this (an iPad or Android tablet) the whole app
  /// sits in a centred column of this width, and ScreenUtil scales from the
  /// column, not the screen, so the phone layout stops growing at about a
  /// large phone's size instead of stretching edge to edge. A phone is at
  /// most about 480 wide in portrait, so phones never reach it. Unscaled on
  /// purpose: it is a bound on the real screen, not a design size. Decided
  /// by Maro, 2026-12-18; applied by `AppCanvas`.
  static const double maxContentWidth = 600;

  /// Primary button min height: 56 at the design size. T size.button.
  static double get buttonHeight => 56.w;

  /// Secondary button min height: 52 at the design size.
  /// T size.buttonSecondary.
  static double get buttonSecondaryHeight => 52.w;

  /// Outlined icon button: 56 at the design size. C:Button (icon).
  static double get iconButton => 56.w;

  /// Floating icon button, visual size: 44 at the design size. Its hit area
  /// is still [minTapTarget]. C:Button (floating).
  static double get floatingButton => 44.w;

  /// The Google and Apple sign-in buttons' min height: 52 at the design
  /// size, above Apple's 44 minimum (spec 009, A.1/A.3/A.5). Like the other
  /// heights it is a minimum.
  static double get providerButtonHeight => 52.w;

  /// The "Signed in with Google" pill's min height: 26 at the design size
  /// (spec 009, A.17). A minimum: the label wraps taller at a large text
  /// scale. Not a tap target.
  static double get providerPillHeight => 26.w;

  /// The round tile behind each logo on Link account: 52 at the design size
  /// (spec 009, A.19). Not a tap target.
  static double get providerLinkTile => 52.w;

  /// The ApplyUni mark inside its tile on Link account: 36 at the design
  /// size (spec 009, A.19).
  static double get providerLinkMark => 36.w;

  /// Text field min height: 52 at the design size. T size.field.
  static double get fieldHeight => 52.w;

  /// Multi-line text field min height: 120 at the design size (spec 009,
  /// CT.1). Like [fieldHeight] it is a minimum: the box grows with its text.
  static double get textAreaHeight => 120.w;

  /// The profile avatar circle: 56 at the design size (spec 009, PR.1).
  static double get avatar => 56.w;

  /// The larger initials avatar at the top of Profile details (spec 009,
  /// PR.3): 80.
  static double get avatarLarge => 80.w;

  /// Phone field country-code box width: 96 at the design size.
  /// C:TextField.
  static double get prefixBoxWidth => 96.w;

  /// Medium chip min height: 40 at the design size. T size.chip, C:Chip.
  static double get chipMd => 40.w;

  /// Small chip min height: 36 at the design size. T size.chipSmall, C:Chip.
  static double get chipSm => 36.w;

  /// Tag min height: 28 at the design size. C:Chip (tag).
  static double get tagHeight => 28.w;

  /// Status badge height: 26 at the design size. C:StatusBadge.
  static double get badgeHeight => 26.w;

  /// Small (neutral) status badge height: 24 at the design size.
  /// C:StatusBadge.
  static double get badgeSmallHeight => 24.w;

  /// Closed status badge height: 28 at the design size. C:StatusBadge.
  static double get badgeClosedHeight => 28.w;

  /// University logo in a list row: 40 at the design size. T size.logoRow.
  static double get logoRow => 40.w;

  /// University logo on the compact card: 36 at the design size.
  /// C:UniversityCard.
  static double get logoCompact => 36.w;

  /// University logo on the full card: 44 at the design size.
  /// C:UniversityCard.
  static double get logoFull => 44.w;

  /// University logo in U.7's header: 56 at the design size (spec 005,
  /// Maro 2026-11-08).
  static double get logoHeader => 56.w;

  /// University logo in P.1's header: 48 at the design size (spec 005,
  /// Maro 2026-11-09).
  static double get logoProgramme => 48.w;

  /// University logo beside a back bar's title (P.2): 36 at the design
  /// size (spec 005, Maro 2026-11-08).
  static double get logoBar => 36.w;

  /// How far each logo in an overlapping stack covers the one before it:
  /// 10 at the design size, a little under a third of [logoBar]. MA.1's
  /// application card (spec 007).
  static double get logoStackOverlap => 10.w;

  /// Icon bubble: 44 at the design size. T size.iconBubble.
  static double get iconBubble => 44.w;

  /// The large round bubble at the top of the account-deletion screens: 64
  /// at the design size (spec 009, AD.1).
  static double get heroBubble => 64.w;

  /// The round bubble of a list item inside a card: 36 at the design size
  /// (spec 009, AD.1's "What gets deleted").
  static double get listItemBubble => 36.w;

  /// Field tile icon bubble: 40 at the design size. C:FieldTile.
  static double get fieldTileBubble => 40.w;

  /// Empty-state bubble: 88 at the design size. T size.emptyBubble.
  static double get emptyBubble => 88.w;

  /// Success bubble: 72 at the design size, the Raspberry check on
  /// Account created (A.4).
  static double get successBubble => 72.w;

  /// List row checkbox: 26 at the design size. C:ListRow.
  static double get checkbox => 26.w;

  /// List row trailing check: 24 at the design size. C:ListRow.
  static double get trailingCheck => 24.w;

  /// Tracker step dot: 28 at the design size. C:TrackerTimeline.
  static double get timelineDot => 28.w;

  /// Tracker connector line width: 3 at the design size. C:TrackerTimeline.
  static double get timelineConnector => 3.w;

  /// Halo ring around the current tracker step: 5 at the design size.
  /// C:TrackerTimeline.
  static double get timelineHalo => 5.w;

  /// Minimum length of a tracker connector between two steps: 20 at the
  /// design size. C:TrackerTimeline.
  static double get timelineConnectorMin => 20.w;

  /// Skeleton title bar height: 14 at the design size. C:SkeletonCard.
  static double get skeletonBarTitle => 14.w;

  /// Skeleton text bar height: 13 at the design size. C:SkeletonCard.
  static double get skeletonBar => 13.w;

  /// Skeleton secondary bar height: 11 at the design size. C:SkeletonCard.
  static double get skeletonBarSmall => 11.w;

  /// Width of the skeleton row's trailing block: 48 at the design size.
  /// C:SkeletonCard. Not the tap target, which is unscaled.
  static double get skeletonTrailingWidth => 48.w;

  /// Height of the skeleton row's trailing block: 16 at the design size.
  /// C:SkeletonCard.
  static double get skeletonTrailingHeight => 16.w;

  /// U.14's name bar: 20 at the design size (spec 005).
  static double get skeletonBarHeading => 20.w;

  /// U.14's "Programmes" heading bar: 18 at the design size (spec 005).
  static double get skeletonBarSection => 18.w;

  /// P.5's programme name bars: 26 at the design size (spec 005).
  static double get skeletonBarName => 26.w;

  /// P.5's fee figure bar: 30 at the design size (spec 005).
  static double get skeletonBarFigure => 30.w;

  /// U.14's place and description bars: 12 at the design size (spec 005).
  static double get skeletonBarLine => 12.w;

  /// Width of U.14's level-selector pill: 88 at the design size (spec
  /// 005); its height is [chipSm].
  static double get skeletonPillWidth => 88.w;

  /// Progress segment height: 6 at the design size. C:ProgressSegments.
  static double get progressSegment => 6.w;

  /// Step progress line height: 4 at the design size. The step header of
  /// How it works and Create account (A.2, A.3).
  static double get stepProgress => 4.w;

  /// Bottom sheet drag handle width: 36 at the design size (A.12, A.13).
  static double get sheetHandleWidth => 36.w;

  /// Bottom sheet drag handle height: 5 at the design size (A.12, A.13).
  static double get sheetHandleHeight => 5.w;

  /// Unread notification dot: 9 at the design size. C:NotificationRow.
  static double get unreadDot => 9.w;

  /// The ApplyUni mark on the in-app push banner: 38 at the design size
  /// (spec 008, N.8).
  static double get pushBannerMark => 38.w;

  /// Bell badge on the root nav bar: 18 at the design size. S:NavBar.
  static double get bellBadge => 18.w;

  /// Tab bar min height above the bottom safe area: 50 at the design size.
  ///
  /// T layout.tabBar is 84 including the 34 home-indicator inset
  /// (T layout.homeIndicatorInset); the inset comes from the device's safe
  /// area instead, so it is not part of the token.
  static double get tabBarContent => 50.w;

  /// Width of one tab bar item: 84 at the design size. S:TabBar.
  static double get tabItemWidth => 84.w;

  /// Nav bar top padding below the safe area on tab roots: 8 at the design
  /// size. T layout.navTop is 62 including the 54 status bar
  /// (T layout.statusBar), which the safe area supplies.
  static double get navTopRoot => 8.w;

  /// Nav bar top padding below the safe area on sub-screens: 4 at the
  /// design size. T layout.navTop is 58 including the 54 status bar.
  static double get navTopSub => 4.w;

  /// Hero image height: 260 at the design size. F sizes, S:NavBar (hero).
  static double get hero => 260.w;

  /// Height of the white, top-rounded sheet edge along the hero's bottom:
  /// 24 at the design size. S:NavBar (hero).
  static double get heroSheetEdge => 24.w;

  /// Compact university card width: 250 at the design size.
  /// C:UniversityCard.
  static double get cardCompactWidth => 250.w;

  /// Compact university card photo height: 110 at the design size.
  /// C:UniversityCard.
  static double get photoCompact => 110.w;

  /// Full university card photo height: 128 at the design size.
  /// C:UniversityCard.
  static double get photoFull => 128.w;

  /// Logo width on the root nav bar: 140 at the design size. S:NavBar.
  static double get navLogoWidth => 140.w;

  /// Logo height on the root nav bar: 49 at the design size, the bundled
  /// asset's 140 x 49 ratio. S:NavBar.
  static double get navLogoHeight => 49.w;

  /// Logo width on Welcome's top row: 132 at the design size (A.1). Its
  /// height follows the bundled asset's ratio.
  static double get welcomeLogoWidth => 132.w;

  /// Logo height on Welcome's top row: [welcomeLogoWidth] at the bundled
  /// asset's 140 x 49 ratio.
  static double get welcomeLogoHeight => (132 * 49 / 140).w;

  /// The white circle on Welcome's picture: 168 at the design size (A.1).
  static double get welcomeMarkCircle => 168.w;

  /// The ApplyUni mark inside [welcomeMarkCircle]: 112 at the design size.
  static double get welcomeMark => 112.w;

  /// Height of Welcome's location chip: 32 at the design size (A.1).
  static double get welcomeChip => 32.w;

  /// Height and width of an onboarding step dot: 6 at the design size (A.1).
  static double get stepDot => 6.w;

  /// Width of the current onboarding step dot: 20 at the design size.
  static double get stepDotCurrent => 20.w;

  /// The numbered circle of a How it works step: 32 at the design size
  /// (A.2).
  static double get stepNumber => 32.w;

  /// Width of a code box on the code step: 48 at the design size (A.7,
  /// spec 004). `AppOtpField` floors it at [minTapTarget] and narrows the
  /// gaps instead when six boxes don't fit.
  static double get otpBoxWidth => 48.w;

  /// Height of a code box: 60 at the design size (A.7).
  static double get otpBoxHeight => 60.w;

  /// Height of the caret in the code box being typed: 26 at the design
  /// size (A.7).
  static double get otpCaretHeight => 26.w;

  /// Width of the comparison's label column: 86 at the design size (spec
  /// 006, C.1). Unscaled on purpose, like [compareColumnMin]: the labels are
  /// text, which never shrinks below its design size, so a column that
  /// shrank with the screen would wrap "Programme" mid-word. It is a
  /// minimum: the table widens the column until its longest label word
  /// fits (`CompareColumnWidths`).
  static const double compareLabelWidth = 86;

  /// The narrowest a programme column of the comparison gets before the
  /// table scrolls sideways (spec 006, C.1, research R10).
  ///
  /// Unscaled, so a 360 pt phone does not fit three columns while the 402
  /// design frame does: three of them and the label column (about 95 pt
  /// once "Programme" fits) need 359 pt, and the table's card is 360 pt
  /// wide at 402 and 322 pt at 360. A longer word widens its column.
  static const double compareColumnMin = 88;
}
