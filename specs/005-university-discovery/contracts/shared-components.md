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
  String? clearLabel,                   // semantics of the × button; null → no × (the country sheet)
  TextDirection? textDirection,         // search text stays as typed; first-strong isolate() in labels (Maro, 2026-11-08)
  bool outlined = true,                 // the frames' Line border, navy with focus; the country sheet passes false
});
```

- **Entry mode** (`onTap`, no `onChanged`): looks the same, isn't editable, and the whole field is
  one button with the hint as its label.
- **Live mode**: a leading search icon, the × button (`circle-x`) when there is text and a
  `clearLabel` is given (48 × 48 target), and clearing calls `onChanged('')`.
- **Look** (U.1, U.4–U.6): 52 tall, r14, Ghost fill; with `outlined`, a Line hairline at rest and a
  1.5 navy border with a navy search glyph while focused. The country sheet keeps its borderless
  box (`outlined: false`, no `clearLabel`). Changed at implement, T009 (2026-11-07). In live mode
  the text field's decoration has loose constraints, so the theme's field height doesn't stack
  inside the box: live mode is 52 tall with its text centred, like entry mode (found on the
  emulator, T035).
- No debounce inside: the bloc debounces (R11).

## 2. `AppPickerSheet<T>`

One-choice bottom sheet: G.8 (language) and U.7's level selector.

Source: G.8 is Claude-drawn. The level sheet follows it, a token-drawn frame Maro approved on
2026-11-07 (plan Complexity Tracking).

```dart
Future<T?> showAppPickerSheet<T extends Object>(
  BuildContext context, {
  required String title,
  required List<AppPickerItem<T>> items,   // label, value, optional sub-label
  required T? selected,
  required String closeLabel,              // announces the dimmed page (dismiss)
  String? message,                         // G.8's line under the title
});
```

- **`T` is never nullable** (changed at implement, T010, 2026-11-07): null is the dismissal, so a
  row returning null ("All levels") would look like nothing was picked. U.7 gives "All levels" a
  value of its own.
- G.8 draws no close button; `closeLabel` labels the dimmed page, as `AppConfirmSheet` does.
- Unselected rows show no marker (G.8 draws an empty ring): `AppListRow` has the selected check
  only, which T010 asks for.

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
  required String closeLabel,      // announces the dimmed page (dismiss)
});

enum AccountPromptChoice { signIn, createAccount }
```

- Sign in is the primary `AppButton`, Create an account the outline one, and Stay as a guest
  `AppButton.text` (navy, as G.3 draws it; `AppTextLink` is Raspberry. Changed at implement,
  T011, 2026-11-07). The bubble uses Lucide `log-in`. It returns the choice, or `null` for Stay, a swipe or a tap outside.
- `requireAccount` (app/router) does the navigation; the component only asks.
- Focus starts on the title. The sheet traps focus and is dismissible by screen reader
  ("Close").

## 4. Reused from 002–004 (twelve changes)

| Need | Component |
|---|---|
| U.1 header | `AppAppBar.root` with `AppLanguagePill` and the bell (`nav_bell_button`, no badge) |
| Level chips | `AppChip.md` (U.1), `AppChip.sm` (U.2 and P.2, see below); `AppChip.tag` for P.1's level and field tags |
| Field tiles | `AppFieldTile` |
| University carousel, featured card, rows | `AppUniversityCard.full` / `.compact`, `AppListRow`, `AppListCard` |
| U.7 tiles | `AppStatTile` |
| U.7 / P.1 hero | `AppAppBar.hero` (heart and share hidden: FR-018) |
| P.1 university header | `AppUniversityHeader` (new, see below) |
| P.1 counsellor note | `AppBanner.tint` (badge-check icon, bold lead-in) |
| P.6 | `AppAppBar.modal` ("Apply", centred as drawn), `AppEmptyState` (no actions), `AppListCard` + `AppListRow`, `AppButton.primary` |
| G.6, N.1 | `AppAppBar.modal` ("Notifications", centred as drawn), `AppEmptyState` |
| Other headers | `AppAppBar.back` |
| P.1 Apply bar | `AppActionBar` (heart hidden) |
| Images | `AppImage` (placeholder on null or error) |
| Loading | `AppShimmer`, `AppSkeletonCard` |
| Empty, error, offline | `AppEmptyState` (U.3, U.6, U.10, U.11, P.3, G.4–G.6, N.1), `AppErrorState` (U.9, U.12, U.15, P.8), `AppOfflineState` + `OfflineBanner` (U.9, U.13, U.16, P.9; no "Open Saved") |

**Change (implement, Maro 2026-11-07):** `AppErrorState` and `AppOfflineState` take an optional
`retryLabel`, because the catalogue's frames say "Try again" (`catalogueTryAgain`) where the shared
states say "Retry" (`actionRetry`). Null keeps "Retry", so 002–004 don't change. The catalogue's
error states show the screen's own body (`fieldLoadErrorBody`, …); `failureMessage` is used only
when a screen has none (Maro, 2026-11-07).

**Change (implement, T033, Maro 2026-11-07):** `AppAppBar.root` and `AppAppBar.back` take an
optional `bottom` widget, drawn under the bar's row inside the white header: U.1 and U.4 put the
search field there (16 under the root title; 12 under the back row, inset 4 more, as U.4's
`margin: 0 4px`). The other variants take none. Null keeps 002–004's bars unchanged. Gallery:
"root, bottom slot" and "back, bottom slot".

**Change (implement, T032/T035, 2026-11-07):** `AppUniversityCard` leaves out what the catalogue
doesn't send (FR-003). `.full` takes a nullable `country` (the line under the name; U.4 passes
the location, else the country) and 0–3 `stats`: the columns stay three wide from the start edge,
so a missing stat leaves its end cell empty, and with none the stat row goes. `.compact` takes a
nullable `fee`: no fee line when null. Gallery: "full, no country, one stat", "full, no stats",
and a compact card with no fee.

**Change (implement, T045, Maro 2026-11-08):** U.2's level chips are `AppChip.sm` (36 tall, the U.2
export), not `.md`; U.1 keeps `.md`. P.2's chips are `.sm` too, as its export draws them (36
tall; T050, 2026-11-08). Their hit area is still 48. `AppAppBar.back` takes
`bottomFullWidth` (default false). When it is true, the bottom widget spans the header edge to edge
and is not inset with the back row, so U.2's chip row scrolls under the screen edges. The header
padding is 0 at the sides, the back row is inset 16, and the gap is 12, as in the U.2 export. The
other variants and the default don't change. Gallery: "back, full-width bottom (chips)".

**Change (implement, T048/T050, Maro 2026-11-08):** `AppAppBar.back` takes an optional `subtitle`
(the caption line under the title, slate) and an optional `logo`, drawn between back and the
title with a 10 gap (6 without a logo). P.2 uses both: "Programmes" over "{name} · {n}
programmes", with the university's logo. A new public `AppLogoTile` wraps the private logo tile
in two sizes from new tokens: `.header` (`AppSizes.logoHeader` 56, `AppRadii.logoHeader` 14, U.7's
header) and `.bar` (`AppSizes.logoBar` 36, `AppRadii.logoBar` 9, the back bar). The other
variants take neither; null keeps 002–004's bars unchanged. Gallery: "back, logo and subtitle
(P.2)" and "AppLogoTile.header and .bar". U.14's placeholders add four skeleton sizes to
`AppSizes` (`skeletonBarHeading` 20, `skeletonBarSection` 18, `skeletonBarLine` 12,
`skeletonPillWidth` 88).

**Change (T048, Maro 2026-11-09):** a new `AppDropdownButton`, U.7's level
selector: a pill at least `chipSm` (36) tall with a Line Strong hairline, the label in bold navy
(ellipsized) and a chevron-down, on a 48 hit area, announced as a button with an optional
`semanticLabel`. U.7 draws this pill and no shared component had it. Gallery: "Dropdown (U.7
level selector)". Approved for `core/widgets` by Maro (2026-11-09).

**Change (T048, Maro 2026-11-09):** `AppStatTile`'s label wraps at spaces onto a second line
(then an ellipsis), instead of one ellipsized line: at text scale 1.3, U.7's third-wide tile cut
"Programmes" to "Programm…" on the emulator. A single word wider than the tile is drawn just
small enough to fit whole (never split part-way, which Flutter would do), through a new internal
`WordFit` (`core/widgets/src/word_fit.dart`). It works under `IntrinsicHeight`, so tiles in a row
stay the same height. Values and the note are unchanged.

**Change (T052, Maro 2026-11-09):** `AppStatTile.fee` takes an optional `highlight`, P.1's
scholarship line: a Raspberry Deep line in `tag` (13/700) with the new `AppIcons.badgePercent`
(Lucide `badge-percent`, U+E47E) before it, between the figure and the note. The figure never
changes for a scholarship. `.outline` and `.detail` take none; null keeps the fee tile as before.
Gallery: "AppStatTile.fee, highlight (P.1 scholarship)". P.10's badge and struck-through reduced
fee are not built (Maro, 2026-11-07).

**Change (T054, Maro 2026-11-09):** `AppLogoTile.compact`, a third size from new tokens
(`AppSizes.logoProgramme` 48, `AppRadii.logoProgramme` 12), and a new `AppUniversityHeader`: P.1's
header, the 48 logo tile, the name in `bodyStrong` (16/700) and the place in 14 slate. With
`onTap` (a listed university) a slate chevron sits at the end edge and the whole header opens U.7
with the derived pressed and focus states, not announced as a button; without it (an unlisted
university) there is no chevron and nothing to tap. It is in core because features can't build a
tappable area themselves (no `InkWell`, and `InteractiveSurface` is internal); approved by Maro
(2026-11-09). P.5's placeholders add `skeletonBarName` 26 and `skeletonBarFigure` 30 to
`AppSizes`. Gallery: "AppLogoTile.header, .compact and .bar" and "AppUniversityHeader (listed,
unlisted)".

**Change (T054, Maro 2026-11-09):** a new `AppHeroStatusBand` around U.7's and P.1's scroll
view. Once the hero has scrolled far enough that the white content reaches the status bar, a
white band the height of the top inset fades in (`AppMotion.stateChange`) and the status icons
turn dark; back up, it fades out and the hero's light icons return. Found on the emulator: the
content ran under the light icons (the "Diploma" tag under the clock). No frame draws the
scrolled state; approved by Maro (2026-11-09).

**Change (implement, T062, Maro 2026-11-09):** `AppRowTrailing.value(String)`: a setting's current
value in slate (14 / 400, `bodyNote`), then the chevron, 14 apart, as G.7's Language row draws
"English ›". The value is shown as passed and is read with the row. Gallery: "Rows & cards" lists
it with the other trailings. The other trailings don't change.

**Catalogue widget (T053):** U.7's `UniversityDescription` became `ReadMoreText` with a
`previewLines` of 3 (U.7) or 4 (P.1's "About this programme"). It stays in the catalogue feature.

If a frame needs a variant these components don't have (for example `AppEmptyState` with a
third action), the variant is added to the component with a gallery entry, not copied into the
feature (§8).
