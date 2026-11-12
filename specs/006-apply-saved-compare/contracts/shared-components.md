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

## Change programme (added at implement, T052)

- `AppConfirmSheet` / `showAppConfirmSheet` take two optional parts for AP.2: `emphasis`, a part
  of the body set in bold Ink at the body's size (its first occurrence; text the body lacks bolds
  nothing), and `details`, a widget between the body and the buttons (AP.2's Kept / Removed
  list). Without them the sheet is as before. In the gallery's sheets section.
- `AppIcons.repeat`: Lucide `repeat` (U+E149), AP.2's bubble icon, from the same bundled font.
- AP.2's rows and its Kept / Removed tags are feature-private (`switch_programme_sheet.dart`):
  the frame's rows have no side padding, unlike `AppListRow`, and "Kept" (Success on Success
  Tint) has no core badge tone. Removed names are muted (Slate) instead of the frame's 60%
  opacity, which has no token.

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
