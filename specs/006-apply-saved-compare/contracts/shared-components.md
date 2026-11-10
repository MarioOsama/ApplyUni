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

