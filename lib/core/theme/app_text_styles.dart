import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The design's named and component text styles, carried on the theme so
/// widgets read the locale's set through `context.appText`.
///
/// A [ThemeExtension] because Material's [TextTheme] has 15 slots and the
/// design has more styles than that, and because the names should match the
/// design for review (research R5). [AppTypography.en] and
/// [AppTypography.ar] build it; [toTextTheme] maps it onto the Material
/// slots for plain Material widgets.
@immutable
class AppTextStyles extends ThemeExtension<AppTextStyles> {
  /// Builds the set by asking [styleFor] for each [AppTextRole], so no role
  /// can be left out.
  AppTextStyles(TextStyle Function(AppTextRole role) styleFor)
    : _styles = List.unmodifiable(AppTextRole.values.map(styleFor));

  // Indexed by AppTextRole.index; the constructor fills every role.
  final List<TextStyle> _styles;

  /// The style for [role], for code that walks every role (tests, the
  /// gallery's type specimen).
  TextStyle operator [](AppTextRole role) => _styles[role.index];

  /// 38 / 900 / 1.15: the fee figure (T type.display).
  TextStyle get display => this[AppTextRole.display];

  /// 30 / 900 / 1.15: the confirmation title (T type.hero).
  TextStyle get hero => this[AppTextRole.hero];

  /// 28 / 800 / 1.2: tab-root titles (T type.titleL).
  TextStyle get titleL => this[AppTextRole.titleL];

  /// 24 / 800 / 1.25: the empty-state title (T type.title).
  TextStyle get title => this[AppTextRole.title];

  /// 22 / 800 / 1.25: sub-screen titles (T type.titleS).
  TextStyle get titleS => this[AppTextRole.titleS];

  /// 19 / 700 / 1.3: section headings (T type.heading).
  TextStyle get heading => this[AppTextRole.heading];

  /// 18 / 700: the primary button label (T type.button).
  TextStyle get button => this[AppTextRole.button];

  /// 17 / 700: the centred nav bar title (T type.navTitle).
  TextStyle get navTitle => this[AppTextRole.navTitle];

  /// 15 / 400 / 1.5: the subtitle under a root or large nav bar title.
  /// S:NavBar.
  TextStyle get navSubtitle => this[AppTextRole.navSubtitle];

  /// 14 / 700: the modal nav bar's trailing action link. S:NavBar.
  TextStyle get navAction => this[AppTextRole.navAction];

  /// 16 / 700: group headings and list titles (T type.bodyStrong).
  TextStyle get bodyStrong => this[AppTextRole.bodyStrong];

  /// 16 / 400: field values (T type.input).
  TextStyle get input => this[AppTextRole.input];

  /// 16 / 400 / 1.55: the text inside a multi-line field (spec 009, CT.1).
  TextStyle get inputMultiline => this[AppTextRole.inputMultiline];

  /// 15 / 700: list row titles (T type.rowTitle).
  TextStyle get rowTitle => this[AppTextRole.rowTitle];

  /// 15 / 400 / 1.6: paragraphs (T type.body).
  TextStyle get body => this[AppTextRole.body];

  /// 14 / 600: links, chips and meta (T type.label).
  TextStyle get label => this[AppTextRole.label];

  /// 13 / 400: row subtitles (T type.caption).
  TextStyle get caption => this[AppTextRole.caption];

  /// 12.5 / 700: status badges (T type.badge).
  TextStyle get badge => this[AppTextRole.badge];

  /// 11 / 600: an inactive tab label (T type.tab).
  TextStyle get tab => this[AppTextRole.tab];

  /// 11 / 700: the active tab label (T type.tab).
  TextStyle get tabActive => this[AppTextRole.tabActive];

  /// 12 / 400: the UniversityCard stat label.
  TextStyle get meta => this[AppTextRole.meta];

  /// 12 / 700: the neutral StatusBadge and the ListRow badge.
  TextStyle get badgeSmall => this[AppTextRole.badgeSmall];

  /// 12.5 / 400: the outline StatTile label.
  TextStyle get statLabel => this[AppTextRole.statLabel];

  /// 13.5 / 600: the TextField error message and ProgressSegments label.
  TextStyle get message => this[AppTextRole.message];

  /// 13.5 / 400 / 1.5: the error Banner body.
  TextStyle get bodySmall => this[AppTextRole.bodySmall];

  /// 13.5 / 400 / 1.55: the info Banner body.
  TextStyle get bodySmallLoose => this[AppTextRole.bodySmallLoose];

  /// 14 / 400 / 1.45: the NotificationRow body.
  TextStyle get bodyNotification => this[AppTextRole.bodyNotification];

  /// 14 / 400 / 1.55: the tint Banner body and the TrackerTimeline note.
  TextStyle get bodyNote => this[AppTextRole.bodyNote];

  /// 15 / 600: an unselected md Chip.
  TextStyle get chipMd => this[AppTextRole.chipMd];

  /// 15 / 700: a selected md Chip.
  TextStyle get chipMdSelected => this[AppTextRole.chipMdSelected];

  /// 14 / 600: an unselected sm Chip.
  TextStyle get chipSm => this[AppTextRole.chipSm];

  /// 14 / 700: a selected sm Chip.
  TextStyle get chipSmSelected => this[AppTextRole.chipSmSelected];

  /// 13 / 700: the tag Chip.
  TextStyle get tag => this[AppTextRole.tag];

  /// 13 / 600: the neutral tag Chip.
  TextStyle get tagNeutral => this[AppTextRole.tagNeutral];

  /// 16 / 700: the outline Button label.
  TextStyle get buttonSecondary => this[AppTextRole.buttonSecondary];

  /// 15 / 700: the text Button label.
  TextStyle get buttonText => this[AppTextRole.buttonText];

  /// 17 / 700: the ActionBar contact button label.
  TextStyle get buttonContact => this[AppTextRole.buttonContact];

  /// 19 / 800: the outline StatTile value.
  TextStyle get statValue => this[AppTextRole.statValue];

  /// 16 / 800: the UniversityCard stat and the ListRow price.
  TextStyle get statValueSmall => this[AppTextRole.statValueSmall];

  /// 16 / 700 / 1.35: the detail StatTile value.
  TextStyle get detailValue => this[AppTextRole.detailValue];

  /// 13 / 400 / 1.5: the fee StatTile note.
  TextStyle get feeNote => this[AppTextRole.feeNote];

  /// 17 / 700: the full UniversityCard name.
  TextStyle get cardName => this[AppTextRole.cardName];

  /// 16 / 600: an upcoming TrackerTimeline step.
  TextStyle get timelineStep => this[AppTextRole.timelineStep];

  /// 16 / 700: a done TrackerTimeline step.
  TextStyle get timelineStepDone => this[AppTextRole.timelineStepDone];

  /// 16 / 800: the current TrackerTimeline step.
  TextStyle get timelineStepCurrent => this[AppTextRole.timelineStepCurrent];

  /// 15 / 600 / 1.3: the FieldTile label.
  TextStyle get fieldTileLabel => this[AppTextRole.fieldTileLabel];

  /// 11 / 700: the large NavBar's bell badge count.
  TextStyle get bellCount => this[AppTextRole.bellCount];

  /// 30 / 800 / 1.3: the auth screens' title.
  TextStyle get authTitle => this[AppTextRole.authTitle];

  /// 26 / 800: a digit in a code box (A.7).
  TextStyle get otpDigit => this[AppTextRole.otpDigit];

  /// 21 / 800: the initials in the profile avatar (spec 009, PR.1).
  TextStyle get avatarInitials => this[AppTextRole.avatarInitials];

  /// Maps the named styles onto Material's slots (data-model §2).
  ///
  /// `displaySmall` has no design style and stays unset. `navTitle`, the
  /// tab styles and the component styles have no Material slot; widgets
  /// read them from [AppTextStyles] directly.
  TextTheme toTextTheme() => TextTheme(
    displayLarge: display,
    displayMedium: hero,
    headlineLarge: titleL,
    headlineMedium: title,
    headlineSmall: titleS,
    titleLarge: heading,
    titleMedium: bodyStrong,
    titleSmall: rowTitle,
    bodyLarge: input,
    bodyMedium: body,
    bodySmall: caption,
    labelLarge: button,
    labelMedium: label,
    labelSmall: badge,
  );

  /// Replaces the styles in [styles] and keeps the rest.
  ///
  /// It takes a map keyed by [AppTextRole] rather than one parameter per
  /// style: there are more than 40 styles, and the roles are already the
  /// complete list of names.
  @override
  AppTextStyles copyWith({Map<AppTextRole, TextStyle>? styles}) =>
      AppTextStyles((role) => styles?[role] ?? this[role]);

  @override
  AppTextStyles lerp(covariant AppTextStyles? other, double t) {
    if (other == null) return this;
    return AppTextStyles((role) => _lerpStyle(this[role], other[role], t));
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppTextStyles && listEquals(_styles, other._styles);

  @override
  int get hashCode => Object.hashAll(_styles);

  static TextStyle _lerpStyle(TextStyle a, TextStyle b, double t) {
    // Safe: TextStyle.lerp returns null only when both inputs are null, and
    // both are non-null here.
    return TextStyle.lerp(a, b, t)!;
  }
}

/// Reads the theme's [AppTextStyles].
extension AppTextStylesContext on BuildContext {
  /// The text styles for the current locale.
  AppTextStyles get appText {
    // Safe: AppTheme.light registers AppTextStyles on the only theme the
    // app builds, so any context under MaterialApp has it.
    return Theme.of(this).extension<AppTextStyles>()!;
  }
}
