import 'package:flutter/widgets.dart';

/// What an `AppListRow` shows before its title (C:ListRow, FR-021).
///
/// A sealed set, so the row handles every option and a new one can't be
/// added without drawing it.
sealed class AppRowLeading {
  const AppRowLeading();

  /// A university logo: 40, r10, white behind it and a Line hairline
  /// around it. Null, loading or broken shows a placeholder of the same
  /// size. Announced as [semanticLabel] when one is given (spec 005,
  /// FR-039); decorative otherwise, as the title names the university.
  const factory AppRowLeading.logo(
    ImageProvider? image, {
    String? semanticLabel,
  }) = AppRowLogoLeading;

  /// A bare navy glyph, usually an `AppIcons` constant, Raspberry Deep in
  /// an accent row. Decorative.
  const factory AppRowLeading.icon(IconData icon) = AppRowIconLeading;

  /// A Raspberry Deep glyph on a 44 Blush circle, such as the student's
  /// avatar on the Profile tab (spec 003, A.11). Decorative.
  const factory AppRowLeading.bubble(IconData icon) = AppRowBubbleLeading;

  /// A Raspberry Deep glyph on a 44 Blush rounded square, as the upload
  /// sheets draw their choices (spec 007, D.2 and D.3). Decorative.
  const factory AppRowLeading.tile(IconData icon) = AppRowTileLeading;

  /// A checkbox, on (navy, white check) or off (Control border). Screen
  /// readers announce the checked state with the row.
  // The contract (contracts/design-system.md) spells it `checkbox(bool)`.
  // ignore: avoid_positional_boolean_parameters
  const factory AppRowLeading.checkbox(bool checked) = AppRowCheckboxLeading;

  /// Nothing before the title.
  static const AppRowLeading none = AppRowNoLeading();
}

/// [AppRowLeading.logo].
final class AppRowLogoLeading extends AppRowLeading {
  /// See [AppRowLeading.logo].
  const AppRowLogoLeading(this.image, {this.semanticLabel});

  /// The logo, or null for the placeholder.
  final ImageProvider? image;

  /// What a screen reader announces for the logo, or null to leave it out.
  final String? semanticLabel;
}

/// [AppRowLeading.icon].
final class AppRowIconLeading extends AppRowLeading {
  /// See [AppRowLeading.icon].
  const AppRowIconLeading(this.icon);

  /// The glyph.
  final IconData icon;
}

/// [AppRowLeading.bubble].
final class AppRowBubbleLeading extends AppRowLeading {
  /// See [AppRowLeading.bubble].
  const AppRowBubbleLeading(this.icon);

  /// The glyph.
  final IconData icon;
}

/// [AppRowLeading.tile].
final class AppRowTileLeading extends AppRowLeading {
  /// See [AppRowLeading.tile].
  const AppRowTileLeading(this.icon);

  /// The glyph.
  final IconData icon;
}

/// [AppRowLeading.checkbox].
final class AppRowCheckboxLeading extends AppRowLeading {
  /// See [AppRowLeading.checkbox].
  // ignore: avoid_positional_boolean_parameters
  const AppRowCheckboxLeading(this.checked);

  /// Whether the box is ticked.
  final bool checked;
}

/// [AppRowLeading.none].
final class AppRowNoLeading extends AppRowLeading {
  /// See [AppRowLeading.none].
  const AppRowNoLeading();
}

/// What an `AppListRow` shows after its title (C:ListRow, FR-021).
///
/// A sealed set, so the row handles every option and a new one can't be
/// added without drawing it.
sealed class AppRowTrailing {
  const AppRowTrailing();

  /// A price, printed exactly as passed and always left to right
  /// (research R8).
  const factory AppRowTrailing.price(String price) = AppRowPriceTrailing;

  /// A small Raspberry-on-Blush badge, such as "Your pick". One line; a
  /// label too long for the row ends in an ellipsis.
  const factory AppRowTrailing.badge(String label) = AppRowBadgeTrailing;

  /// A success-green note, such as "Added".
  const factory AppRowTrailing.added(String label) = AppRowAddedTrailing;

  /// The setting's current value in slate, then the chevron: the row opens
  /// a choice, such as G.7's Language row ("English ›").
  const factory AppRowTrailing.value(String value) = AppRowValueTrailing;

  /// The setting's current value in slate, then the external-link glyph: the
  /// row opens the phone's own settings (Notifications "On"; spec 009,
  /// PR.1). With [alert] the value is Raspberry Deep and bold, for "Off".
  const factory AppRowTrailing.externalValue(
    String value, {
    bool alert,
  }) = AppRowExternalValueTrailing;

  /// A plain value in slate with nothing after it: information, not a link
  /// (the app's Version; spec 009, PR.1).
  const factory AppRowTrailing.note(String value) = AppRowNoteTrailing;

  /// A slate external-link glyph: the row leaves the app (WhatsApp, the mail
  /// app, a web page; spec 009, PR.1).
  static const AppRowTrailing external = AppRowExternalTrailing();

  /// The same slate external-link glyph for a row that opens a web page in
  /// the app's in-app browser (Privacy policy, Terms of use): only the
  /// screen-reader hint differs ("Opens in a browser").
  static const AppRowTrailing inAppBrowser = AppRowInAppBrowserTrailing();

  /// A slate chevron pointing to the end edge: the row opens a page.
  static const AppRowTrailing chevron = AppRowChevronTrailing();

  /// A navy circle with a white check: the row is the chosen one. Screen
  /// readers announce the row as selected.
  static const AppRowTrailing check = AppRowCheckTrailing();

  /// A Raspberry heart: the item is saved. Announced as "Save".
  static const AppRowTrailing heart = AppRowHeartTrailing();

  /// A success-green circled check: the item went through, such as a
  /// university an application was sent to (spec 006, AP.13). Not a
  /// choice, so the row is not announced as selected.
  static const AppRowTrailing done = AppRowDoneTrailing();

  /// Nothing after the title.
  static const AppRowTrailing none = AppRowNoTrailing();
}

/// [AppRowTrailing.chevron].
final class AppRowChevronTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.chevron].
  const AppRowChevronTrailing();
}

/// [AppRowTrailing.value].
final class AppRowValueTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.value].
  const AppRowValueTrailing(this.value);

  /// The current value, shown as passed.
  final String value;
}

/// [AppRowTrailing.check].
final class AppRowCheckTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.check].
  const AppRowCheckTrailing();
}

/// [AppRowTrailing.done].
final class AppRowDoneTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.done].
  const AppRowDoneTrailing();
}

/// [AppRowTrailing.price].
final class AppRowPriceTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.price].
  const AppRowPriceTrailing(this.price);

  /// The price as the API sends it.
  final String price;
}

/// [AppRowTrailing.heart].
final class AppRowHeartTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.heart].
  const AppRowHeartTrailing();
}

/// [AppRowTrailing.badge].
final class AppRowBadgeTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.badge].
  const AppRowBadgeTrailing(this.label);

  /// The badge text.
  final String label;
}

/// [AppRowTrailing.added].
final class AppRowAddedTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.added].
  const AppRowAddedTrailing(this.label);

  /// The note's text.
  final String label;
}

/// [AppRowTrailing.none].
final class AppRowNoTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.none].
  const AppRowNoTrailing();
}

/// [AppRowTrailing.external].
final class AppRowExternalTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.external].
  const AppRowExternalTrailing();
}

/// [AppRowTrailing.inAppBrowser].
final class AppRowInAppBrowserTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.inAppBrowser].
  const AppRowInAppBrowserTrailing();
}

/// [AppRowTrailing.externalValue].
final class AppRowExternalValueTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.externalValue].
  const AppRowExternalValueTrailing(this.value, {this.alert = false});

  /// The current value, shown as passed.
  final String value;

  /// Whether the value is drawn as a warning.
  final bool alert;
}

/// [AppRowTrailing.note].
final class AppRowNoteTrailing extends AppRowTrailing {
  /// See [AppRowTrailing.note].
  const AppRowNoteTrailing(this.value);

  /// The value, shown as passed.
  final String value;
}
