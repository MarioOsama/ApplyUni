# Implementation Plan: Design System & App Shell

**Branch**: `002-design-system-app-shell` | **Date**: 2026-10-24 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/002-design-system-app-shell/spec.md`

## Summary

Replace 001's placeholder theme with the Claude Design foundations:
- color, type, spacing, radius, size, icon, elevation and derived-state tokens
- bundled Cairo (static weights) and the Lucide icon font
- a locale-aware light theme

Then:
- Build the **designed** components in `lib/core/widgets/`, in every designed state plus derived
  pressed, disabled, loading and focus states.
- Replace the 001 home screen with a four-tab shell: Explore, Saved, Applications, Profile. It uses
  `StatefulShellRoute.indexedStack`, with Android back verified (pop → first tab → exit).
- Add a dev-only gallery and Dev tools page, injected from `main_dev.dart` so prod never compiles
  them.

Components the design doesn't include are deferred to the spec that needs them (FR-050). Only
`shimmer ^3.0.0` is added.

**Baseline note**: the brief says 001 is "already in main". It isn't: `origin/dev` and `main` are
still at the initial commit, and 001 is 🟡 on its own branch. 002 is stacked on
`001-project-foundation`. Its PR targets `dev` once 001 has merged.

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM `.fvmrc`)

**Primary Dependencies**:
- Existing: `flutter_bloc`, `equatable`, `go_router` ^17.2.3 (`StatefulShellRoute`),
  `flutter_screenutil` ^5.9.3, `freezed`, `intl`, gen-l10n, `get_it`.
- **New**: `shimmer ^3.0.0` (research R14). 4.0.0 needs Dart 3.12, so it can't be used.
- **Not added**:
  - `dotted_border`: deferred to 008 with the upload tile.
  - `flutter_svg`: the icons are a font (R3).
  - `google_fonts`: Cairo is bundled (R1).

**Assets**:
- `assets/fonts/cairo/Cairo-{Regular,Medium,SemiBold,Bold,ExtraBold,Black}.ttf`: static
  instances from the design's variable font (R1).
- `assets/fonts/lucide/lucide.ttf`: lucide-static 0.469.0, checksum-verified (R3).
- `assets/licenses/{cairo-OFL,lucide-ISC}.txt`.
- `assets/images/brand/applyuni_logo_fullcolour.png`, with `2.0x` and `3.0x` variants, 140 pt
  wide. Generated from `docs/design/brand/` with the 001 Pillow method; never re-exported.

**Storage**: none.

**Testing**:
- `flutter_test` widget tests: LTR/RTL, 360 × 640 × 1.3.
- `bloc_test` for `GalleryCubit`.
- Router tests for the shell, back and the prod config.
- Golden tests tagged `golden`, run on Linux only (R16).
- `tool/check_design_tokens.dart` with a test (R12).

**Target Platform**: Android 7.0+ and iOS 15+ (001), **phones only, portrait only** (R18):
- iOS becomes iPhone-only (`TARGETED_DEVICE_FAMILY = 1`), so iPads run the app in iPhone
  compatibility mode.
- The orientation is locked on both platforms.

**Project Type**: mobile app (Flutter, feature-first Clean Architecture).

**Performance Goals**:
- Shimmer and tab switches at 60 fps on mid-range Android.
- Tab switches rebuild no other branch (indexedStack).

**Constraints**:
- Offline-capable rendering: no runtime font or icon downloads.
- Fonts add about 1 MB or less after subsetting. Lucide is tree-shaken in release.
- No overflow from 360 × 640 to 440 × 956 at text scale 1.0–1.3, in portrait (FR-046).
- Text never below the design size (R4).
- 48 × 48 tap targets, unscaled.
- No literal visual values outside `core/theme/`.

**Scale/Scope**:
- About 20 tokens files and getters.
- 25 new components and 2 updated ones (data-model §7).
- 1 shell, 4 placeholder tabs.
- Dev Tools page and gallery.
- About 30 new ARB keys.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.* Checked against
`.specify/memory/constitution.md` 1.8.0 (CLAUDE.md v1.8).

**Scope & workflow**

| Item | Pre | Post | Note |
|---|---|---|---|
| Next spec in the roadmap | ✅ | ✅ | 002 follows 001 |
| `spec.md` approved; no packages, classes or paths | ✅ | ✅ | It links the design exports only, as §8 requires. All clarifications were answered by Maro on 2026-10-24 |
| No `[NEEDS CLARIFICATION]` resolved by guessing | ✅ | ✅ | The remaining design gaps are listed as open questions below, not filled in |
| Endpoints | ✅ N/A | ✅ N/A | No API use |
| Store/platform configuration changed only with Maro's approval | ✅ | ✅ | The iOS device family becomes iPhone-only, and the orientation is locked to portrait. Maro decided both in the clarify session (2026-10-24, R18). Signing, bundle IDs and Firebase are untouched |
| `userType: 2` / no agent features | ✅ N/A | ✅ N/A | — |

**Stack & dependencies**

| Item | Pre | Post | Note |
|---|---|---|---|
| Pinned stack | ✅ | ✅ | `shimmer` pinned to 3.0.0, the latest compatible with Dart 3.9.2 |
| Package changes approved, with purpose, need and maintenance | ✅ | ✅ | Only `shimmer`. Approved in Maro's plan brief (2026-10-24); details in R14. `dotted_border` (also approved) is not added: no 002 component uses it |
| Added by the first spec that uses it | ✅ | ✅ | `shimmer` is used by AppSkeletonCard |

**Architecture & state**

| Item | Pre | Post | Note |
|---|---|---|---|
| Folder structure (Principle IV) | ✅ | ✅ | `lib/app/dev/` added to CLAUDE.md §4 in v1.8 (Maro named the path in the brief). `core/widgets/src/` is internal to `widgets/`. `core/utils/bidi.dart` is under the existing `utils/` |
| Domain, DTOs, repositories | ✅ N/A | ✅ N/A | No data layer |
| Blocs depend on use cases | ✅ | ✅ | `GalleryCubit` has no dependencies (local UI state). The language switch uses the global `LocaleCubit` |
| Bloc vs Cubit; freezed states | ✅ | ✅ | `GalleryCubit` with a freezed `GalleryState` |
| DI | ✅ | ✅ | `GalleryCubit` is created in the dev route builder; no getIt registration is needed (it has no dependencies) |

**API contract & networking**: ✅ N/A (no endpoints, DTOs, enums or uploads).

**Security & privacy**

| Item | Pre | Post | Note |
|---|---|---|---|
| Secrets, PII, permissions | ✅ | ✅ | No storage, permissions or logging of data. Gallery sample names are fictional |

**UI & localization**

| Item | Pre | Post | Note |
|---|---|---|---|
| Design screens linked; undesigned ones raised | ✅ | ✅ | The spec's Design sources section. Undesigned components deferred (FR-050). Undesigned states derived per Maro (R13) |
| Data screens: loading / empty / error / offline | ✅ | ✅ | No data screens. The components that provide those states are built (skeleton, EmptyState, ErrorState, OfflineState, offline Banner) |
| Tokens and components only; screenutil 402 × 874; light only | ✅ | ✅ | Scaling only inside tokens (R4), enforced by the token scan (R12) |
| User-facing strings in ARB; RTL-safe; `intl` | ✅ | ✅ | Component and tab strings in EN and AR. Gallery labels are English-only because the gallery is dev-only and never compiled into prod, so not user-facing (R15) |
| 48 × 48, semantics, text scale 1.3 | ✅ | ✅ | Unscaled `minTapTarget` (R4). No-overflow tests at 360 × 640 × 1.3 |

**Testing & delivery**

| Item | Pre | Post | Note |
|---|---|---|---|
| Tests for each layer present | ✅ | ✅ | Widget tests per component and state, theme, router and shell, gallery cubit, token tool, goldens |
| Coverage targets | ✅ | ✅ | UI paths are excluded by the gate. `GalleryCubit` is fully tested |
| Branch, commits, PR into `dev` | ✅ | ✅ | Stacked on 001; PR into `dev` after 001 merges |

**Result: PASS, pre and post design. No violations; Complexity Tracking is empty.**

## Project Structure

### Documentation (this feature)

```text
specs/002-design-system-app-shell/
├── spec.md
├── plan.md              # this file
├── research.md          # R1–R18 decisions
├── data-model.md        # tokens (with sources), icon codepoints, component inventory, shell model
├── quickstart.md        # validation guide
├── contracts/
│   ├── design-system.md # component & theme API for specs 003–011
│   └── app-shell.md     # routes, shell behaviour, dev boundary, changes from 001
├── checklists/requirements.md
└── tasks.md             # /speckit-tasks (not created here)
```

### Source Code (repository root)

```text
assets/
├── fonts/cairo/          # 6 static Cairo TTFs + README (generation command, SHA-256)
├── fonts/lucide/         # lucide.ttf (0.469.0) + README (source, integrity)
├── licenses/             # cairo-OFL.txt, lucide-ISC.txt (LicenseRegistry)
└── images/brand/         # applyuni_logo_fullcolour.png (+2.0x, 3.0x)

lib/
├── main_dev.dart                     # passes DevRoutes from app/dev/ to bootstrap
├── main_prod.dart                    # unchanged (no dev)
├── app/
│   ├── app.dart                      # AppTheme.light(locale)
│   ├── bootstrap.dart                # + {DevRoutes? dev}; registers font licences; locks portrait
│   ├── font_licenses.dart            # registerFontLicenses() (Cairo OFL, Lucide ISC)
│   ├── orientation.dart              # lockPortrait() (R18)
│   ├── router/
│   │   ├── app_router.dart           # StatefulShellRoute.indexedStack, '/'→'/explore', dev routes, rootNavigatorKey
│   │   ├── app_routes.dart           # + explore/saved/applications/profile, dev route names
│   │   ├── app_tab.dart              # AppTab enum (icon, l10n label, path)
│   │   ├── dev_routes.dart           # DevRoutes value type (no dev imports)
│   │   ├── shell_page.dart           # PopScope back rule + AppShellScaffold binding
│   │   ├── tab_placeholder_page.dart # AppScaffold + AppAppBar.large + AppEmptyState (+ dev entry / test-error tool)
│   │   └── route_guard.dart          # unchanged
│   └── dev/                          # DEV ONLY: imported by main_dev.dart only
│       ├── dev_routes_factory.dart   # builds DevRoutes
│       ├── dev_tools_page.dart       # app-wide language switch, links
│       ├── dev_language_switch.dart  # moved from features/home
│       ├── dev_tab_sub_page.dart     # per-tab sample list screen: list/loading/empty/error/offline (FR-039, SC-009)
│       ├── dev_flow_page.dart        # root-navigator flow screen: modal NavBar + ActionBar (US3 #6)
│       └── gallery/
│           ├── gallery_page.dart, gallery_cubit.dart, gallery_state.dart (+ .freezed.dart)
│           ├── gallery_frame.dart    # locale/theme/textScale override wrapper
│           ├── gallery_section.dart  # GallerySection, GallerySpecimen ("derived" / "Δ" tags)
│           └── sections/             # foundations_*, buttons, fields, chips_badges, banners,
│                                     # rows_cards, tiles, tracker, notifications, states,
│                                     # nav_bars, bars, deviations (one file per section)
├── core/
│   ├── theme/
│   │   ├── app_colors.dart           # raw tokens (renamed to design names)
│   │   ├── app_colors_extension.dart # semantic ThemeExtension + context.appColors
│   │   ├── app_typography.dart       # en/ar style sets from one scale, sp-with-floor helper
│   │   ├── app_text_styles.dart      # ThemeExtension + context.appText
│   │   ├── app_spacing.dart, app_radii.dart, app_sizes.dart, app_icon_sizes.dart,
│   │   ├── app_strokes.dart, app_shadows.dart, app_gradients.dart, app_motion.dart,
│   │   ├── app_state_tokens.dart, app_icons.dart
│   │   └── app_theme.dart            # AppTheme.light(Locale)
│   ├── utils/bidi.dart               # isolate(), ltr()
│   └── widgets/
│       ├── widgets.dart              # barrel (public components only)
│       ├── src/                      # internal: app_image.dart, interactive_surface.dart
│       │                             # (pressed/disabled/focus tokens), forced_interaction_state.dart
│       │                             # (gallery/tests only), field_frame.dart, nav_bar_frame.dart,
│       │                             # app_bar_{root,large,back,modal,hero}.dart
│       ├── app_list_row_parts.dart   # AppRowLeading / AppRowTrailing (sealed)
│       ├── app_button.dart, app_icon_button.dart, app_text_field.dart, app_phone_field.dart,
│       ├── app_chip.dart, app_status_chip.dart, app_banner.dart, app_list_row.dart,
│       ├── app_card.dart, app_list_card.dart, app_university_card.dart, app_field_tile.dart,
│       ├── app_stat_tile.dart, app_progress_segments.dart, app_tracker_timeline.dart,
│       ├── app_notification_row.dart, app_shimmer.dart, app_skeleton_card.dart,
│       ├── app_empty_state.dart, app_error_state.dart, app_offline_state.dart,
│       ├── app_app_bar.dart (+ src/ per-variant bodies), app_tab_bar.dart, app_action_bar.dart,
│       ├── app_scaffold.dart (updated), app_shell_scaffold.dart, offline_banner.dart (updated),
│       └── test_error_button.dart    # moved from features/home
├── features/
│   ├── home/                         # DELETED (replaced by the shell)
│   └── not_found/                    # restyled with AppEmptyState
└── l10n/app_en.arb, app_ar.arb       # + tab, component and placeholder strings

test/
├── flutter_test_config.dart          # loads Cairo + Lucide before every test (R16)
├── core/theme/                       # theme en/ar family + line heights, token getters, gradient direction
├── core/utils/bidi_test.dart
├── core/widgets/                     # one test per component: states × LTR/RTL × 360×640 and 440×956 at 1.3
│   └── goldens/                      # Linux-only baselines (buttons, fields, cards, tab bar)
├── app/router/                       # shell branch state, back sequence, re-tap, '/' redirect, prod config without dev routes
├── app/orientation_test.dart, app/font_licenses_test.dart
├── app/dev/                          # dev_language_switch (moved), dev_tab_sub_page (SC-009)
│   └── gallery/                      # GalleryCubit (bloc_test), gallery smoke (all sections build, toggles)
├── audit/                            # US5: contrast, tap-target guidelines, semantics, RTL/bidi, small/large-screen sweep
├── helpers/pump_app.dart             # theme by locale; `settle` flag
├── helpers/app_fonts.dart            # FontLoader for Cairo and Lucide
├── helpers/component_harness.dart    # en/ar × layouts, no-overflow, tap-target, label checks
├── tool/check_design_tokens_test.dart
└── dart_test.yaml (repo root)        # tags: golden

tool/check_design_tokens.dart          # SC-002 scan + dev-import boundary + plumage rule (R12); added to CI

ios/Runner/Info.plist                  # portrait only; iPad orientation key removed (R18)
ios/Runner.xcodeproj/project.pbxproj   # TARGETED_DEVICE_FAMILY = 1 (iPhone-only, R18)
android/app/src/main/AndroidManifest.xml  # main activity screenOrientation="portrait" (R18)
```

**Structure decision**:
- Shared UI goes in `core/theme` and `core/widgets`.
- Shell glue and the tab placeholders go in `app/router`.
- Dev-only code goes in `app/dev` (CLAUDE.md v1.8).
- No new feature folders: 005, 007 and 010 replace the placeholders with their own feature pages.

## Implementation phases (input for `/speckit-tasks`)

1. **Assets and fonts**:
   - Generate the Cairo static instances and record their checksums.
   - Add the Lucide font, licences and logo variants.
   - Declare them in `pubspec.yaml`, add `shimmer`, and run `pub get`.
   - Register the licences.
2. **Tokens and theme** (US1):
   - Write the token files listed in data-model §1–6.
   - Build `AppTheme.light(Locale)` with both extensions.
   - Rename the 001 color names and fix their uses.
   - Tests for the theme and tokens: family, Arabic boost, floors, gradient direction.
3. **Token scan tool and CI step** (R12). Put this early so every later file is checked.
4. **Components** (US2, US5), one per task. Each comes with its LTR/RTL/state tests and the
   360 × 640 × 1.3 test. Order:
   1. internal `src/` pieces
   2. Button and IconButton
   3. Chip and StatusChip
   4. TextField and PhoneField
   5. Banner (then update OfflineBanner)
   6. ListRow, Card, ListCard
   7. UniversityCard, FieldTile, StatTile
   8. ProgressSegments and TrackerTimeline
   9. NotificationRow
   10. Shimmer and SkeletonCard
   11. EmptyState, ErrorState, OfflineState
   12. AppBar variants
   13. TabBar, ActionBar, Scaffold, ShellScaffold
5. **Shell** (US3):
   - Write `AppTab`, the router changes, `ShellPage` and the placeholders.
   - Delete `features/home`. Move `TestErrorButton`.
   - Restyle the not-found page.
   - Add the ARB strings.
   - Router tests.
6. **Dev boundary and gallery** (US4): `DevRoutes`, `bootstrap`/`main_dev` wiring, Dev tools page,
   tab sub-pages (the sample list screen with five states, SC-009), `GalleryCubit`, the gallery
   sections (including deviations and derived states), and a gallery smoke test.
7. **Phones and portrait** (US5, R18): lock portrait on Android and iOS, make iOS iPhone-only, and
   run the audit tests at 360 × 640 and 440 × 956.
8. **Goldens** (Linux), quickstart run, and the device check: Arabic bold on Android and iOS
   (FR-043).
9. **Docs**:
   - README: fonts, icons, gallery, goldens.
   - CLAUDE.md §8: component list, upload tile moved to 008.
   - CLAUDE.md §15: 002 → 🟡 at PR, ✅ only when the Definition of Done is met, including
     Maro's gallery sign-off and the device checks.
   - Sync the constitution.

## Design gaps found in `docs/design/`

**Decided by Maro during planning (2026-10-24)**

| Gap | Decision |
|---|---|
| Non-text contrast (WCAG 1.4.11): Line Strong field and chip borders are 1.3:1 on White; the Control checkbox border is 1.67:1 | Keep the design. Recorded as an accepted deviation (Δ) in the gallery and the spec (FR-040) |
| Non-text contrast: the root nav bar's language toggle has a Line border on White (1.19:1) (shell audit, 2026-10-26) | Keep the design; accepted Δ, recorded in the gallery like the field and chip borders |
| Digits in Arabic: the specimen shows both Arabic-Indic ("٥٨٠٠") and Western ("5800 / سنة") | Western digits for text the app formats itself ("{step} of {total}", the bell count). Fees print as sent |
| CLAUDE.md v1.8 (`app/dev/`, and the shell living in `app/router/`) | Approved as written |
| Exact Arabic line-height boost (design: +0.1 to +0.15) | +0.15 on every style that has a design line height (R2) |
| Orientation: every frame is portrait; nothing shows landscape | Portrait only on phones, locked on Android and iOS (clarify session, R18) |
| Device family: the iOS project targeted iPhone and iPad | Phones only. iOS becomes iPhone-only, and the largest guaranteed screen is 440 × 956 (clarify session, R18) |
| Empty state with nothing to act on (the tab placeholders) | 0, 1 or 2 actions; a secondary only with a primary (clarify session, FR-026) |
| How SC-009 is shown in 002 | The dev tab sub-screen is a sample list screen with five states (clarify session, FR-039) |

**Settled by the spec**. Only the values are reviewed in the gallery:
- Derived states (FR-051, R13).
- Derived snack bar, dialog, sheet, radio and switch theme values (R5).
- The image placeholder (spec edge case: a neutral Line/Ghost box, R9).
- Slate Dark for secondary text on Ghost and Blush (FR-042, R6).

**Still open**: none.

## Complexity Tracking

No violations. The folder-structure change was made in CLAUDE.md v1.8 before this plan, on Maro's
instruction, so it is not an exception.
