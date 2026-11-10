# Contract: shared components (spec 006, CLAUDE.md §8)

Each is added to `core/widgets/` and `widgets.dart`, shown in the dev gallery (EN / AR, text
scale 1.3), and widget-tested. Frames are Claude-drawn: Maro's approval is recorded in the plan's
Complexity Tracking.

## `AppSnackbar` (extended)

```dart
enum AppSnackbarTone { success, neutral }          // neutral: dark ink, F.8 / C.4 / C.5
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
