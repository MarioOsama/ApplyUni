# Contract: shared components added by spec 005

New components in `core/widgets/`, exported from `widgets.dart`, each with a gallery section in
`app/dev/gallery/` and widget tests (EN + AR, text scale 1.3, 360 × 640). Tokens only: no
hardcoded colours, sizes or strings, and no `.w/.h/.r/.sp` in widgets (CLAUDE.md §8). Callers pass
every string, so `core/` stays free of feature copy.

## 1. `AppSearchField`

The "Search universities by name" field: U.1 (entry), U.4–U.6 (live).

Source: U.5 EN is a Claude Design frame. CLAUDE.md §8 lists "search field" among the components
the first spec that needs it adds. It is promoted from 002's private `src/country_search_field.dart`,
which then becomes a thin use of it, so the country sheet doesn't change visually (its golden and
widget tests must stay green).

```dart
const AppSearchField({
  required String hint,
  ValueChanged<String>? onChanged,      // live mode
  VoidCallback? onTap,                  // entry mode: read-only, opens another screen
  TextEditingController? controller,
  FocusNode? focusNode,
  bool autofocus = false,
  String? clearLabel,                   // semantics of the × button; required in live mode
  TextDirection? textDirection,         // search text stays as typed; LTR isolate in labels only
});
```

- **Entry mode** (`onTap`, no `onChanged`): looks the same, isn't editable, and the whole field is
  one button with the hint as its label.
- **Live mode**: a leading search icon, the × button when there is text (48 × 48 target), and
  clearing calls `onChanged('')`.
- No debounce inside: the bloc debounces (R11).

## 2. `AppPickerSheet<T>`

One-choice bottom sheet: G.8 (language) and U.7's level selector.

Source: G.8 is Claude-drawn. The level sheet follows it, a token-drawn frame Maro approved on
2026-11-07 (plan Complexity Tracking).

```dart
Future<T?> showAppPickerSheet<T>(
  BuildContext context, {
  required String title,
  required List<AppPickerItem<T>> items,   // label, value, optional sub-label
  required T? selected,
  required String closeLabel,              // semantics of the close control
});
```

- It uses A.12's sheet (the handle, radii and shadow tokens of `AppConfirmSheet`). Rows are
  `AppListRow`s with a check on the selected one.
- Tapping a row pops with its value at once; there is no Save. A swipe down or a tap outside
  pops `null` (nothing changes).
- It scrolls when the rows don't fit at text scale 1.3. Selected rows read "selected" to screen
  readers.

## 3. `AppAccountPromptSheet`

The "needs an account" sheet: G.3 for Apply, and later spec 006's save.

Source: G.3 is Claude-drawn on A.12's sheet.

```dart
Future<AccountPromptChoice?> showAppAccountPromptSheet(
  BuildContext context, {
  required String title,           // "Sign in to apply"
  required String message,         // names the programme and university
  required String signInLabel,
  required String createAccountLabel,
  required String stayLabel,       // "Stay as a guest"
});

enum AccountPromptChoice { signIn, createAccount }
```

- Sign in is the primary `AppButton`, Create an account the outline one, and Stay as a guest a
  text link. It returns the choice, or `null` for Stay, a swipe or a tap outside.
- `requireAccount` (app/router) does the navigation; the component only asks.
- Focus starts on the title. The sheet traps focus and is dismissible by screen reader
  ("Close").

## 4. Reused unchanged (from 002–004)

| Need | Component |
|---|---|
| U.1 header | `AppAppBar.root` with `AppLanguagePill` and the bell (`nav_bell_button`, no badge) |
| Level chips | `AppChip.md` (U.1, U.2, P.2); `AppChip.tag` for P.1's level and field tags |
| Field tiles | `AppFieldTile` |
| University carousel, featured card, rows | `AppUniversityCard.full` / `.compact`, `AppListRow`, `AppListCard` |
| U.7 tiles | `AppStatTile` |
| U.7 / P.1 hero | `AppAppBar.hero` (heart and share hidden: FR-018) |
| Other headers | `AppAppBar.back` |
| P.1 Apply bar | `AppActionBar` (heart hidden) |
| Images | `AppImage` (placeholder on null or error) |
| Loading | `AppShimmer`, `AppSkeletonCard` |
| Empty, error, offline | `AppEmptyState` (U.3, U.6, U.10, U.11, P.3, G.4–G.6, N.1), `AppErrorState` (U.9, U.12, U.15, P.8), `AppOfflineState` + `OfflineBanner` (U.9, U.13, U.16, P.9; no "Open Saved") |

If a frame needs a variant these components don't have (for example `AppEmptyState` with a
third action), the variant is added to the component with a gallery entry, not copied into the
feature (§8).
