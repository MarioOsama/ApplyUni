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

