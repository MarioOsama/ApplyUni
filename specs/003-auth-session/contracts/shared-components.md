# Contract: shared components added by 003

**Research**: R13 · Extends [002 design-system.md](../../002-design-system-app-shell/contracts/design-system.md)

All in `lib/core/widgets/`, exported from `widgets.dart`, built from `core/theme` tokens only,
with LTR/RTL and 360 × 640 × 1.3 widget tests and a gallery section (dev flavor).

## `FieldFrame` (internal, updated)

New optional parameters: `bool obscureText = false`, `Widget? suffix` (end side, inside the
field border). Existing callers are unchanged.

Added in T010 because `AppPasswordField` needs them and the frame owns the `TextField`:
`ValueChanged<String>? onSubmitted`, `bool autocorrect = true`, `bool enableSuggestions = true`.
With a suffix the box's end padding shrinks to `fieldSuffixEndInset` (in `field_box_style.dart`),
so the 48 eye target reaches into the padding while its 20 glyph stays 16 from the border; the
suffix also replaces the valid check. `AppIcons` gains `eye` (U+E0BE) and `eyeOff` (U+E0BF)
from the same `lucide.css` 0.469.0.

## `AppPasswordField` (A.3, A.5)

```dart
AppPasswordField({
  required String label, TextEditingController? controller, String? hint,
  String? helperText, String? errorText, bool enabled = true,
  TextInputAction? textInputAction, ValueChanged<String>? onChanged,
  ValueChanged<String>? onSubmitted, FocusNode? focusNode,
  Iterable<String>? autofillHints,   // password / newPassword
})
```

Owns its visibility (starts hidden). The eye is an `AppIconButton`-sized 48 × 48 target with
`showPassword` / `hidePassword` semantics. No trimming; `enableSuggestions`/`autocorrect` off.

## `AppLanguagePill` (A.1, A.10)

```dart
AppLanguagePill({required String label, required VoidCallback onTap})
```

Globe icon + label, `lineStrong` border, radius full, 48 min height. Semantics:
`switchLanguageLabel` + the target language. The pages pass `LocaleCubit`'s toggle.

## `AppStepHeader` (A.2, A.3)

```dart
AppStepHeader({VoidCallback? onBack, int? step, int? total})
```

Back control (mirrored in RTL) and, when `step`/`total` are given, the "n / m" counter (Western
digits) and the progress line. Used by How it works and Create account; Sign in uses it with no
step when it can pop.

As built (T034): the back control is a 44 Ghost circle, and the progress line is the header's own
navy fill on a Line track, `AppSizes.stepProgress` (4) high. It doesn't use
`AppProgressSegments`, which is the multi-colour application tracker.

## `AppTextLink` (A.5, added by T037)

```dart
AppTextLink({required String label, required VoidCallback onTap})
```

An inline text action in `rowTitle`, raspberry deep, with a 48 hit area and focus ring from the
shared interactive surface. Used for "Forgot password?".

## `AppScaffold` (updated by T037)

Takes a `background` colour, Ghost by default. The auth screens pass White (A.5).

## `AppConfirmSheet` (A.12)

```dart
Future<bool?> showAppConfirmSheet(BuildContext context, {
  required IconData icon, required String title, required String body,
  required String confirmLabel, required String cancelLabel,
});
```

Modal bottom sheet, radius 24 top, grabber, blush icon bubble, primary confirm, outline cancel.
Returns `true` (confirm), `false` (cancel), `null` (dismissed). Focus moves to the title;
the barrier is labelled for screen readers.

As built (T056): the title is a header and the first thing read, because the bubble and the
grabber above it are excluded from semantics. The barrier is labelled `actionClose`. The sheet
is scroll-controlled, so it scrolls at large text scales instead of being cut, and it keeps at
least 20 below the buttons (the frame's 34 is the home indicator). It opens on the root
navigator, so from a tab page it covers the tab bar too, as A.12 draws it. Two token changes came with
it:
- `AppColors.scrim`, Ink at 45 %, is the theme's `modalBarrierColor`. A.12 and A.13 both draw
  that scrim, and the country sheet used Flutter's default until now;
- `AppIcons.logOut` mirrors in RTL (`matchTextDirection`), as A.11 and A.12 draw it in Arabic.
  It is the third directional icon, after the two chevrons.
The gallery's Sheets section shows a still of it and a button that opens the real one.

## `AppCountryCodeSheet` (A.13)

```dart
Future<T?> showAppCountryCodeSheet<T>(BuildContext context, {
  required String title, required String searchHint, required String selectedLabel,
  required String allLabel, required String noResultsTitle, required String noResultsBody,
  required List<AppCountryItem<T>> items, required T selected,
  required List<AppCountryItem<T>> Function(String query) search,
});

class AppCountryItem<T> { T value; String name; String dialCode; }  // "+20" shown LTR
```

Tall sheet (about 90 % of the screen), close X, ghost search field, "Selected" row with a check,
then "All countries" in the order given. Search results replace the list; "no results" uses
`AppEmptyState`. The component knows nothing about phone rules; the page passes
`CountryCatalog`'s list and search.

Changed by T041: "no results" takes a title and a body (`noResultsTitle`, `noResultsBody`)
instead of one `noResultsLabel`, because `AppEmptyState` has both. The rows are built lazily
(about 245 countries), and the selected row is announced as selected. The gallery shows a
fixed-height preview of the sheet (not scrollable and hidden from the screen reader: a
scrolling list inside the gallery's own scroll view broke its scroll test) and a button that
opens the real sheet. The preview was added at Maro's request (2026-10-27).

## `AppChecklist` (A.14, added in phase 4's follow-up)

```dart
class AppChecklistItem { String label; bool met; }
const AppChecklist({required List<AppChecklistItem> items});
```

Points side by side that wrap. A met point is a Success `circleCheck` with Success caption
text; an open one is a Slate `circle` with Slate text (`AppIconSizes.inlineSmall`, spacing
`s4` inside a point, `s12` between points, `s4` between lines). Each point is one semantics
node read as "label, done" or "label, not yet" (`checklistItemMet` / `checklistItemNotMet`) and
is a live region, so it is announced when it changes. Create account shows it under the
password field while the password is focused, filled in or in error, one point per
`PasswordRule`. No Claude Design frame: drawn from the tokens at Maro's request, and his design
review is the gate (plan, Complexity Tracking).

## `AppTextField` (updated by T044)

Takes `onSubmitted`, passed to the input. Create account uses it so "next" on the email skips
the country code box and lands on the number.

## Not new components

- Session-expired and "account created" banners: `AppBanner.tint` (A.10).
- Guest prompt: `AppEmptyState` composed in `app/router/guest_tab_prompt.dart`.
- Profile identity card (A.11): `AppListCard` + `AppListRow`, composed in the page. It is an
  `AppListCard` with one row, not an `AppCard`, so the Sign out row's pressed overlay and focus
  ring follow the card's corners. `AppListRow` gained two options for it (T059), with gallery
  specimens and tests in `app_list_row_accent_test.dart`:
  - `AppRowLeading.bubble(icon)`: a Raspberry Deep glyph on a 44 Blush circle;
  - `accent: true`: the title and an icon leading in Raspberry Deep, for an action row.
- Countdown on the Sign in button: `AppButton.primary` disabled, label from l10n, wrapped in a
  `Semantics(liveRegion: true)`.
