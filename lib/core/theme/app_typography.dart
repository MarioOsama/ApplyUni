import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Cairo's weights by the names the design uses (data-model §2), so no
/// style or widget writes a raw `FontWeight`.
abstract final class AppFontWeights {
  /// 400.
  static const FontWeight regular = FontWeight.w400;

  /// 500.
  static const FontWeight medium = FontWeight.w500;

  /// 600.
  static const FontWeight semiBold = FontWeight.w600;

  /// 700.
  static const FontWeight bold = FontWeight.w700;

  /// 800.
  static const FontWeight extraBold = FontWeight.w800;

  /// 900.
  static const FontWeight black = FontWeight.w900;
}

/// Every text style the design names, with its design values (data-model
/// §2): the 16 named styles, the active tab, and the component styles the
/// exports use that the named scale lacks.
///
/// Sizes are in design points; [AppTypography] scales them. One table for
/// both languages keeps English and Arabic from drifting apart: they differ
/// only by [boostedInArabic].
enum AppTextRole {
  /// 38 / 900 / 1.15: the fee figure (T type.display).
  display(38, AppFontWeights.black, lineHeight: 1.15, boostedInArabic: true),

  /// 30 / 900 / 1.15: the confirmation title (T type.hero).
  hero(30, AppFontWeights.black, lineHeight: 1.15, boostedInArabic: true),

  /// 28 / 800 / 1.2: tab-root titles (T type.titleL).
  titleL(28, AppFontWeights.extraBold, lineHeight: 1.2, boostedInArabic: true),

  /// 24 / 800 / 1.25: the empty-state title (T type.title).
  title(24, AppFontWeights.extraBold, lineHeight: 1.25, boostedInArabic: true),

  /// 22 / 800 / 1.25: sub-screen titles (T type.titleS).
  titleS(22, AppFontWeights.extraBold, lineHeight: 1.25, boostedInArabic: true),

  /// 19 / 700 / 1.3: section headings (T type.heading).
  heading(19, AppFontWeights.bold, lineHeight: 1.3, boostedInArabic: true),

  /// 18 / 700: the primary button label (T type.button).
  button(18, AppFontWeights.bold, foregroundFromComponent: true),

  /// 17 / 700: the centred nav bar title (T type.navTitle).
  navTitle(17, AppFontWeights.bold),

  /// 15 / 400 / 1.5: the subtitle under a root or large nav bar title.
  /// S:NavBar.
  navSubtitle(
    15,
    AppFontWeights.regular,
    lineHeight: 1.5,
    boostedInArabic: true,
    foregroundFromComponent: true,
  ),

  /// 14 / 700: the modal nav bar's trailing action link. S:NavBar.
  navAction(14, AppFontWeights.bold, foregroundFromComponent: true),

  /// 16 / 700: group headings and list titles (T type.bodyStrong).
  bodyStrong(16, AppFontWeights.bold),

  /// 16 / 400: field values (T type.input).
  input(16, AppFontWeights.regular),

  /// 16 / 400 / 1.55: the text inside a multi-line field (spec 009, CT.1).
  inputMultiline(
    16,
    AppFontWeights.regular,
    lineHeight: 1.55,
    boostedInArabic: true,
  ),

  /// 15 / 700: list row titles (T type.rowTitle).
  rowTitle(15, AppFontWeights.bold),

  /// 15 / 400 / 1.6: paragraphs (T type.body).
  body(15, AppFontWeights.regular, lineHeight: 1.6, boostedInArabic: true),

  /// 14 / 600: links, chips and meta (T type.label).
  label(14, AppFontWeights.semiBold),

  /// 13 / 400: row subtitles (T type.caption).
  caption(13, AppFontWeights.regular),

  /// 12.5 / 700: status badges (T type.badge).
  badge(12.5, AppFontWeights.bold),

  /// 11 / 600: an inactive tab label (T type.tab).
  tab(11, AppFontWeights.semiBold, foregroundFromComponent: true),

  /// 11 / 700: the active tab label (T type.tab).
  tabActive(11, AppFontWeights.bold, foregroundFromComponent: true),

  /// 12 / 400: the UniversityCard stat label.
  meta(12, AppFontWeights.regular),

  /// 12 / 700: the neutral StatusBadge and the ListRow badge.
  badgeSmall(12, AppFontWeights.bold),

  /// 12.5 / 400: the outline StatTile label.
  statLabel(12.5, AppFontWeights.regular),

  /// 13.5 / 600: the TextField error message and ProgressSegments label.
  message(13.5, AppFontWeights.semiBold),

  /// 13.5 / 400 / 1.5: the error Banner body.
  bodySmall(
    13.5,
    AppFontWeights.regular,
    lineHeight: 1.5,
    boostedInArabic: true,
  ),

  /// 13.5 / 400 / 1.55: the info Banner body.
  bodySmallLoose(
    13.5,
    AppFontWeights.regular,
    lineHeight: 1.55,
    boostedInArabic: true,
  ),

  /// 14 / 400 / 1.45: the NotificationRow body.
  bodyNotification(
    14,
    AppFontWeights.regular,
    lineHeight: 1.45,
    boostedInArabic: true,
  ),

  /// 14 / 400 / 1.55: the tint Banner body and the TrackerTimeline note.
  bodyNote(14, AppFontWeights.regular, lineHeight: 1.55, boostedInArabic: true),

  /// 15 / 600: an unselected md Chip.
  chipMd(15, AppFontWeights.semiBold),

  /// 15 / 700: a selected md Chip.
  chipMdSelected(15, AppFontWeights.bold),

  /// 14 / 600: an unselected sm Chip.
  chipSm(14, AppFontWeights.semiBold),

  /// 14 / 700: a selected sm Chip.
  chipSmSelected(14, AppFontWeights.bold),

  /// 13 / 700: the tag Chip.
  tag(13, AppFontWeights.bold),

  /// 13 / 600: the neutral tag Chip.
  tagNeutral(13, AppFontWeights.semiBold),

  /// 16 / 700: the outline Button label.
  buttonSecondary(16, AppFontWeights.bold, foregroundFromComponent: true),

  /// 15 / 700: the text Button label.
  buttonText(15, AppFontWeights.bold, foregroundFromComponent: true),

  /// 17 / 700: the ActionBar contact button label.
  buttonContact(17, AppFontWeights.bold, foregroundFromComponent: true),

  /// 19 / 800: the outline StatTile value.
  statValue(19, AppFontWeights.extraBold),

  /// 16 / 800: the UniversityCard stat and the ListRow price.
  statValueSmall(16, AppFontWeights.extraBold),

  /// 16 / 700 / 1.35: the detail StatTile value.
  detailValue(16, AppFontWeights.bold, lineHeight: 1.35, boostedInArabic: true),

  /// 13 / 400 / 1.5: the fee StatTile note.
  feeNote(13, AppFontWeights.regular, lineHeight: 1.5, boostedInArabic: true),

  /// 17 / 700: the full UniversityCard name.
  cardName(17, AppFontWeights.bold),

  /// 16 / 600: an upcoming TrackerTimeline step.
  timelineStep(16, AppFontWeights.semiBold),

  /// 16 / 700: a done TrackerTimeline step.
  timelineStepDone(16, AppFontWeights.bold),

  /// 16 / 800: the current TrackerTimeline step.
  timelineStepCurrent(16, AppFontWeights.extraBold),

  /// 15 / 600 / 1.3: the FieldTile label.
  fieldTileLabel(
    15,
    AppFontWeights.semiBold,
    lineHeight: 1.3,
    boostedInArabic: true,
  ),

  /// 11 / 700: the large NavBar's bell badge count.
  bellCount(11, AppFontWeights.bold),

  /// 30 / 800 / 1.3: the title of the auth screens (A.2, A.3, A.5). Spec
  /// 003; not in the 002 scale.
  authTitle(
    30,
    AppFontWeights.extraBold,
    lineHeight: 1.3,
    boostedInArabic: true,
  ),

  /// 26 / 800: a digit in a code box (A.7). Spec 004; not in the 002 scale.
  otpDigit(26, AppFontWeights.extraBold),

  /// 21 / 800: the initials in the profile avatar (spec 009, PR.1).
  avatarInitials(21, AppFontWeights.extraBold);

  const AppTextRole(
    this.designSize,
    this.weight, {
    this.lineHeight,
    this.boostedInArabic = false,
    this.foregroundFromComponent = false,
  }) : assert(
         !boostedInArabic || lineHeight != null,
         'Only a style with a design line height can be boosted.',
       );

  /// The font size in design points, before scaling.
  final double designSize;

  /// The font weight.
  final FontWeight weight;

  /// The design line height, or null for the font's natural one, as the
  /// exports leave it (`line-height: normal`).
  final double? lineHeight;

  /// Whether Arabic adds [AppTypography.arabicLineHeightBoost]: true for
  /// every style with a design line height (FR-005, research R2).
  final bool boostedInArabic;

  /// Whether the style has no colour, because the component (or its
  /// Material theme) always sets the foreground: button and tab labels.
  final bool foregroundFromComponent;
}

/// Builds the English and Arabic text styles from one scale (research R2).
///
/// Both use Cairo. They are getters because sizes go through ScreenUtil,
/// which is only initialised at runtime, so read them inside the
/// `ScreenUtilInit` subtree.
abstract final class AppTypography {
  /// The one family for both languages (T font.family).
  static const String fontFamily = 'Cairo';

  /// What Arabic adds to the line height of the boosted styles: the top of
  /// the design's "+0.1 to +0.15" range, accepted by Maro (research R2).
  static const double arabicLineHeightBoost = 0.15;

  /// The English styles.
  static AppTextStyles get en => _build(lineHeightBoost: 0);

  /// The Arabic styles: [en] with [arabicLineHeightBoost] on the boosted
  /// styles' line heights and nothing else changed.
  static AppTextStyles get ar => _build(lineHeightBoost: arabicLineHeightBoost);

  static AppTextStyles _build({required double lineHeightBoost}) {
    return AppTextStyles((role) {
      final lineHeight = role.lineHeight;
      return TextStyle(
        fontFamily: fontFamily,
        fontSize: _scaledSize(role.designSize),
        fontWeight: role.weight,
        height: lineHeight != null && role.boostedInArabic
            ? lineHeight + lineHeightBoost
            : lineHeight,
        color: role.foregroundFromComponent ? null : AppColors.ink,
      );
    });
  }

  // The only `.sp` in the app (research R4). `.sp` follows the shorter
  // screen side, so on a 360 x 640 phone 18 would render at 14.4; the floor
  // keeps text at its design size or larger.
  static double _scaledSize(double designSize) =>
      math.max(designSize.sp, designSize);
}
