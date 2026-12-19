# Contract: shared components (spec 006, CLAUDE.md §8)

Each is added to `core/widgets/` and `widgets.dart`, shown in the dev gallery (EN / AR, text
scale 1.3), and widget-tested. Frames are Claude-drawn: Maro's approval is recorded in the plan's
Complexity Tracking.

## `AppSnackbar` (extended)

```dart
enum AppSnackbarTone { success, neutral, done, failed }
// success: 004's green. On Ink: neutral = white info icon (C.5),
// done = check (F.7, C.4), failed = alert (F.8). Changed at implement
// (T010): the frames draw three icon colours on the same Ink note.
void showAppSnackbar(BuildContext context, {
  required String message,
  AppSnackbarTone tone = AppSnackbarTone.success,
  IconData? icon,
  String? actionLabel,                             // "View", "Retry", "Undo"
  VoidCallback? onAction,
});
```

Existing callers are unchanged (defaults). The action is a text button with ≥ 48 tap height and
the raspberry-light colour of F.8 / C.4. Screen readers announce the message (as today).
The frames' lighter tints on Ink (#7FD3A6, #FF9DB6, #FFB3C6) are not tokens; they are drawn with
Success Tint (the check) and Raspberry Light (the alert and the action, 7.0:1 on Ink), for Maro's
frame review (T085).

## `AppCheckboxRow`

A list row with a leading square checkbox, a logo tile, a title, an optional subtitle, an
optional trailing tag ("Your pick"), and a disabled look (AP.4). Used inside `AppListCard`.

```dart
AppCheckboxRow({required bool checked, required ValueChanged<bool>? onChanged,
  required String title, String? subtitle, Widget? leading, String? tag,
  required String semanticLabel});
```

`onChanged: null` = disabled. Whole row tappable; semantics: checkbox with label.

## `AppSwitchRow`

Card row with a label and a trailing switch (C.1). `AppSwitchRow({required String label,
required bool value, required ValueChanged<bool> onChanged})`.

## `AppIconButton` selected state

`AppIconButton.hero(..., selected: true)` and `AppIconButton.outlined(..., selected: true)`:
heart → raspberry outline glyph on blush fill (F.7); compare → ink fill with white glyph (C.4).
`semanticLabel` changes with the state ("Save programme" / "Remove from Saved").

## `AppAppBar.hero` and `AppActionBar` slots (added at implement, T017)

The catalogue slots (routing-and-slots §2) put other features' buttons on P.1, so the two bars
take a widget where they only took a fixed save callback:

- `AppAppBar.hero(..., Widget? heroAction)`: a floating button at the end of the hero's button
  row, before share and save, 8 apart (C.4's compare).
- `AppActionBar.*(..., Widget? leading)`: a widget in the save button's place, 10 before the main
  button (F.7's heart). Pass it or `onSave`, not both (asserted).

Without them both bars are as before.

## `AppSheetHandle`, `AppShellScaffold.aboveTabBar`, on-navy colours (added at implement, T036, T037)

- `AppSheetHandle`: `src/sheet_handle.dart` made public (it was `SheetHandle`), so the features'
  own sheets (AP.6, later AP.2) draw the same grip as A.12 / A.13. The four core sheets use it.
- `AppShellScaffold(..., Widget? aboveTabBar)`: a widget between the tab page and the tab bar
  (AP.5's selection bar on Explore). The tab bar keeps the bottom inset, so the widget sees none.
  Without it the shell is as before.
- `AppColors.onNavyTile` (white at 12%) and `AppColors.onNavyMuted` (white at 80%, about 10:1 on
  Navy): AP.5's icon tile and second line, derived like `scrim`, for Maro's frame review (T085).
  AP.5's shadow (`0 8 24`, ink at 22%) is not added: 002 FR-007 allows no new shadow without
  Maro's approval.


## Form, Review and Sent (added at implement, T044 – T048)

- `AppAppBar.modal(..., String? trailing)`: plain text at the end of the bar, in `navAction`
  textSecondary, for AP.7 / AP.9's step counter ("1 / 2", "2 / 2"). Pass it or `actionLabel`,
  not both (asserted). Without it the bar is as before.
- `AppTextLink.onTap` is nullable: null shows the link dimmed and disabled, for Review's Edit
  links while sending (AP.10). Every existing caller passes one, so nothing else changes.
- `pickCountryCode` moved from `features/auth/presentation/widgets/` to `core/widgets/` and is
  exported by the barrel: the application form (AP.7) opens A.13's country sheet the same way
  Create account does. No behaviour change.
- `AppRowTrailing.done`: a success-green circled check (`AppIcons.circleCheck`, row icon size)
  for AP.13's universities. Not a choice, so the row is not announced as selected (unlike
  `check`). In the gallery's row cards.
- `SuccessBubble` moved from `features/auth/presentation/widgets/` to `core/widgets/` and is
  exported by the barrel: AP.13 opens with the same 72 Raspberry check circle as A.4. No
  behaviour change; A.4 and A.9 now take it from the barrel.
- `PhoneRules.display(iso, input)` (`core/utils/`): a valid number written for reading,
  `+20 10 12345678` (the code, then the national number grouped by the parser's metadata), for
  Review's phone row. Null for a number that is not valid.

**Note, 2026-11-26 (spec 007):** `AppBanner.warning({required body, title})` is new (spec 007,
for Review's documents notice: a card for an action still to take, not a fault). Review's notice
sits where AP.11's failed banner would, with an outline "Go to My documents" under it; both are
described in spec 007's `contracts/shared-components.md`.

## Change programme (added at implement, T052)

- `AppConfirmSheet` / `showAppConfirmSheet` take two optional parts for AP.2: `emphasis`, a part
  of the body set in bold Ink at the body's size (its first occurrence; text the body lacks bolds
  nothing), and `details`, a widget between the body and the buttons (AP.2's Kept / Removed
  list). Without them the sheet is as before. In the gallery's sheets section.
- `AppIcons.repeat`: Lucide `repeat` (U+E149), AP.2's bubble icon, from the same bundled font.
- AP.2's rows are feature-private (`switch_programme_sheet.dart`): the frame's rows have no side
  padding, unlike `AppListRow`. Their Kept / Removed tags and the removed rows' 60% opacity now come
  from the shared parts below (Maro, 2026-11-12).

## Heart sheet (added at implement, T066)

F.9 ("Sign in to save") is G.3's sheet with three parts changed, so `AppAccountPromptSheet` /
`showAppAccountPromptSheet` and the app layer's `AccountPrompt` take three optional values:

- `icon`: the glyph in the bubble (`AppIcons.heart`); default `AppIcons.logIn`.
- `emphasis`: a part of the message set in bold Ink (the programme's name); default none. Its first
  occurrence is bolded, text the message lacks bolds nothing. The base style is on the `Text.rich`,
  not on a span, so the phone's bold-text setting still applies.
- `stayLabel` (on `AccountPrompt`; the sheet already took one): the last button's text, "Not now"
  (`savedPromptNotNow`); default `accountPromptStay`.

`requireAccount` passes them through. The bold-part widget moved out of `AppConfirmSheet` into
`core/widgets/src/emphasised_body.dart` and both sheets use it (no change to AP.2's look). Without
the three values the sheet is as before. In the gallery's account-prompt section (F.9 preview).

## Pick to compare (added at implement, T076)

F.2 is the Saved tab turned into pick mode, and three core parts gained an option for it:

- `AppAppBar.large(..., String? actionLabel, VoidCallback? onAction)`: a text action at the end of
  the large bar, in place of the bell, for F.2's "Cancel" (Raspberry Deep, `navAction`, at least
  48 × 48; null `onAction` disables it). Pass it or `onBell`, not both (asserted). Without it the
  bar is as before. `actionLabel` / `onAction` are the fields `AppAppBar.modal` already had.
- `NavActionLink` (`src/nav_action_link.dart`): the modal bar's private `_ActionLink`, made public
  so the large bar draws the same link. No change to the modal bar's look.
- `AppActionBar.primary(..., IconData? icon)`: an icon before the main button's label, for F.2's
  "Compare {n} programmes" with `AppIcons.columns3` (it is `AppButton`'s own `icon`). The navy and
  contact bars do not take it. Without it the bar is as before.

In the gallery's nav bars (large, action link) and bars (primary with icon) sections.

### F.2's Compare bar replaces the tab bar (Maro, 2026-11-12)

`AppShellScaffold(..., Widget Function(BuildContext, Widget defaultBottom)? bottomBuilder)`: decides
what fills the scaffold's bottom slot. It gets the default (the tab bar, with `aboveTabBar` over it)
and returns it or something else, so F.2's "Compare {n} programmes" bar can take the tab bar's place
while Saved is picking. The slot stays the scaffold's own `bottomNavigationBar`: a floating snackbar
lays out above whatever it holds, and the body's bottom inset stays removed. What replaces the tab
bar must pad the home-indicator inset itself (`AppActionBar` does). It may change what it returns
with its own state; the scaffold and its body are not rebuilt for that. Without it the shell is as
before. In the gallery's bars section (Compare bar in place of tabs) and `app_shell_scaffold_test`.

## Comparison column logo (added at implement, Maro 2026-11-12, C.1)

`AppLogoTile.column`: a 40 logo tile, for the head of a comparison's column (C.1). It reuses the list
row's tokens, `AppSizes.logoRow` (40) and `AppRadii.logo` (10), which are the size and corner the C.1
export draws, so no new token. It replaces `AppLogoTile.bar` (36) in that head. In the gallery's tiles
section and `app_logo_tile_test.dart`.
Also `AppStrokes.dashedOutline` (4.5 and 2 at the design size, with `AppStrokes.outline`): the dash
pattern of C.3's "Add a programme" box, drawn with `dotted_border` (feature-private widget).

## Badge success tone and removed fade (added at implement, Maro 2026-11-12, AP.2)

- `AppStatusTone.success`: the small badge (24 min height, 6 radius, 12 / 700, 8 padding) in
  `colors.statusSuccess`, AP.2's "Kept" tag: `AppColors.successOnTint` (#0A7E46) on
  `AppColors.successTint` (#E7F3EC). Text darkened to #0A7E46 for 4.5:1 (4.51; Success #0B874B is
  4.02 on the tint) (Maro, 2026-11-12). `AppColorsExtension` carries it as `statusSuccess`.
- `AppStatusTone.roseSmall`: the same small badge in Raspberry Deep on Blush (`colors.statusRose`),
  AP.2's "Removed" tag. `rose` has the same colours at the larger badge size (26, 7 radius, 12.5),
  which AP.2 doesn't draw, so it is a new tone, not a reuse.
- `AppStateTokens.removedOpacity` (0.6): a row about to be removed is drawn whole at 60%, as AP.2
  draws a removed university (logo, name, tag and the row's divider). `Opacity` only paints, so the
  row is still read as one item ("name, Removed"). In the gallery's chips and badges section and its
  state tokens.
- The feature-private `_Tag` in `switch_programme_sheet.dart` is gone: both tags are `AppStatusChip`s.
  Removed names are no longer muted; they stay Ink, and the whole removed row fades instead.
- Contrast: in `test/audit/contrast_test.dart`'s 4.5 pass list, as `Success On Tint on Success Tint` and
  `status success`. The tint itself is unchanged.

## `AppBareIconButton` (added at implement, Maro 2026-11-12, F.1)

`AppBareIconButton(icon, color, label, onPressed)`: a bare glyph (no circle) in `color` at
`AppIconSizes.rowLarge`, taking taps across 48 × 48, announced as one button named `label`. A press
paints the flat light overlay (`AppStateTokens.pressedOverlayOnLight`) over a circle, in its own
transparent `Material` so it shows above a card's white; a null `onPressed` dims the glyph to
`disabledOpacity` and announces it disabled. It is the Saved row's Raspberry heart (F.1), moved out
of `features/saved/` (`SavedRemoveHeart`) with no change to its look or behaviour. `AppIconButton`
keeps the navy glyph on a circle. In the gallery's buttons section and `app_bare_icon_button_test.dart`.

## Comparison column widths (Maro, 2026-11-12: fit the longest word; device check, C.1)

`AppSizes.compareLabelWidth` (86) and `compareColumnMin` (88) are the minimums, still unscaled tokens, not
the widths. Each column is widened just enough for its longest single word (every label, in the label
column) to fit on one line at the current text scale and style, plus the cell's own padding (12 each
side for a label, 8 for a value): no word is split across lines, at 360 pt or at text scale 1.3. The
words are measured with `TextPainter` in the style the cell draws (`CompareValueCell.styleOf`), the
`MediaQuery` text scaler and the text direction, in `compare_column_widths.dart`
(`CompareColumnWidths.widestWord` and `.fit`). With room to spare the columns share the card's
width equally, as before; otherwise the table is as wide as the words need and scrolls sideways, the
labels pinned. The label column therefore reads about 95 at 1.0 ("Programme" needs 71 plus 24), and
three columns still fit the 360 pt card at the 402 frame. Tests: `compare_column_widths_test.dart`.

## `AppListRow` subtitle separator (Maro, 2026-11-12, device checks)

`AppListRow`'s subtitle line joins its name and second value with ` · `; the space before the dot is
now a no-break space (`\u00A0·`), so a wrapped line never starts with the dot (seen in Arabic at text
scale 1.3, AP.9's programme card). Nothing else about the row changes. This is a core widget, so it
also reaches spec 005's lists, which use `AppListRow` (Maro, 2026-11-12, from the T084 device checks).
Covered by `test/core/widgets/app_list_row_test.dart`.
