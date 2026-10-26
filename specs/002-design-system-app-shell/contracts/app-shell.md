# Contract: App shell and dev entry points (002)

This extends [001's app-shell contract](../../001-project-foundation/contracts/app-shell.md).
Everything there still holds unless it is listed under Changed.

## Routes

| Name (`AppRoutes`) | Path | Navigator | Notes |
|---|---|---|---|
| `home` | `/` | root | `initialLocation`. A route-level redirect sends it to `/explore`. The guard chain still evaluates `/` first, which is the launch decision for 003's `AuthGuard` |
| `explore` | `/explore` | branch 0 | Placeholder: `AppAppBar.large` + `AppEmptyState`. Replaced by 005 |
| `saved` | `/saved` | branch 1 | Placeholder. Replaced by 005 (favourites, CLAUDE.md v1.7) |
| `applications` | `/applications` | branch 2 | Placeholder. Replaced by 007 |
| `profile` | `/profile` | branch 3 | Placeholder. Replaced by 010. Shows `TestErrorButton` in prod debug builds |
| `devTools` | `/dev` | root | **Dev only** (from `DevRoutes`). App-wide language switch, links to the gallery and the tab test sub-screens |
| `devGallery` | `/dev/gallery` | root | **Dev only**. Component gallery |
| `devTabSub-<tab>` (`AppRoutes.devTabSubOf`) | `/<tab>/dev-sub` | that tab's branch | **Dev only**. One name per tab, because go_router rejects duplicate route names. Back NavBar sample list screen with a list / loading / empty / error / offline switch, for testing history and back and for showing SC-009 |
| `devFlow` | `/dev/flow` | root | **Dev only**. Modal NavBar + ActionBar flow screen that covers the tab bar (US3 #6) |

Feature specs add list sub-screens as nested routes of their branch (the tab bar stays visible).
Flow and detail screens use `parentNavigatorKey: AppRouter.rootNavigatorKey`, which covers the tab
bar (FR-034).

## Shell behaviour (verified, research R10)

| Action | Result |
|---|---|
| Tap another tab | `goBranch(i)`; that branch's stack is restored as left |
| Tap the active tab | `goBranch(i, initialLocation: true)`: the branch returns to its root |
| Android back, branch has pushed routes | Pops within the branch |
| Android back, at the root of tab 1–3 | Goes to tab 0 (Explore) |
| Android back, at the root of tab 0 | Not handled: the system closes the app |
| Android back on a root-navigator flow opened from tab N | Closes the flow; tab N stays selected (not rerouted to tab 0) |
| Language change | Shell, selected tab and stacks kept; direction and text update |

## Changed from 001

| Item | 001 | 002 |
|---|---|---|
| `bootstrap` | `bootstrap(Env Function() loadEnv)` | `bootstrap(Env Function() loadEnv, {DevRoutes? dev})`. Only `main_dev.dart` passes `dev`. It also registers the Cairo (OFL) and Lucide (ISC) licences with `LicenseRegistry` |
| `AppRouter.create` | `flavor`, `errorReporter`, `guards`, `refreshListenable` | Same, plus `DevRoutes? dev` (asserts `dev == null \|\| flavor == Flavor.dev`) and `static final rootNavigatorKey` |
| Launch screen | `HomePage` | Explore tab (via `/` → `/explore`) |
| `HomePage`, `DevLanguageSwitch` | `features/home/` | `HomePage` deleted. Language switch moved to `lib/app/dev/` |
| `TestErrorButton` | on `HomePage` (prod debug) | `core/widgets/`, on the Profile placeholder (prod debug) |
| `AppTheme.light()` | no arguments | `AppTheme.light(Locale)` |
| Guard hook (`RouteGuard`, `guards`, `refreshListenable`) | — | **Unchanged** |

## Platform (R18)

- Phones only: iOS is iPhone-only (`TARGETED_DEVICE_FAMILY = 1`), and Android tablets get the
  phone layout with no extra guarantee.
- Portrait only: `lockPortrait()` runs in `bootstrap`, `Info.plist` lists only portrait, and the
  Android activity sets `screenOrientation="portrait"`.
- No-overflow range: 360 × 640 to 440 × 956, at text scale 1.0–1.3.

## Dev-only boundary (FR-049)

- `lib/app/dev/**` is imported only by `lib/main_dev.dart` and by files inside `lib/app/dev/`.
  `tool/check_design_tokens.dart` fails CI otherwise.
- With `dev: null`, which is the prod config, `/dev` and `/dev/gallery` resolve to the 001
  not-found page, and no dev-tools entry is shown.
