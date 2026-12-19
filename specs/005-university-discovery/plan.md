# Implementation Plan: University & Programme Discovery (with Guest Browsing)

**Branch**: `005-university-discovery` | **Date**: 2026-11-07 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/005-university-discovery/spec.md`

## Summary

Students, signed in or browsing as a guest, use Explore (U.1) to:

- narrow the catalogue by **field and level** (U.2, U.3);
- look a university up **by name** (U.4–U.6);
- read a **university** (U.7, P.2, P.3) and a **programme** (P.1 / P.10);
- start **applying** for one programme.

Apply opens a placeholder (P.6) until spec 007. A guest who taps Apply sees "Sign in to apply"
(G.3) and comes back to that programme's Apply after signing in or creating an account. Saved,
Applications, Profile and the bell get their guest frames (G.4–G.8, N.1).

Approach:

- **One new feature**, `features/catalogue/`, owns the four catalogue endpoints (`Universities`,
  and the dev server's `departments`, `degrees`, `programs`). It has a public, in-memory session
  cache that shares in-flight loads (R2, R3).
- **Fields are grouped by name** (158 entries → 40 fields). U.2 reads every page of every
  department id in a field through a hand-written pool of 4 requests, then groups the programmes
  by university (R5, R6). Measured: median field ~1 s, worst ~3–3.5 s (Engineering, 27 pages).
- **Explore loads one overview** (universities, levels, fields, the total and the total per
  level) in ~1.5–2 s on dev. The chosen level travels in the route and comes back from U.2 as its
  pop result: no third global bloc (R4, R7).
- **Routes live under `/explore`**. U.1–U.3 keep the tab bar; every other screen covers it on the
  root navigator. P.6 nests under P.1, so `go` to the Apply path rebuilds Explore › P.1 › P.6
  (R12).
- **`requireAccount` shows the account sheet** (G.3) instead of pushing Sign in. This changes 003
  FR-043. `returnTo` is the Apply path. Access rules move from an exact set to `/explore/**`
  guest-allowed, except `/apply` (R13).
- **Three new shared components**: `AppSearchField` (promoted from 002's private country search
  field), `AppPickerSheet` (G.8 and the level sheet) and `AppAccountPromptSheet` (G.3) (R17).

**Captured on 2026-11-07** on the dev server without a session: 21 GET requests, 21 fixtures, plus
a crawl of all 171 programme pages (kept outside the repo) for R1 and R6. **No DTO is
PROVISIONAL.**

**Plan-time answers from Maro (2026-11-07)**, recorded in the spec's Clarifications:

- scholarship as a text line in the fee card;
- relative image paths resolved against the website's storage;
- U.7's level selector opens a G.8-style sheet;
- a bare-number duration shows as "{n} years", and one above 10 is left out;
- links work inside the app only, with no link scheme in 005.

**Baseline note**: 005 is stacked on `004-password-recovery` (PR #5, not merged), which holds the
dev-server configuration. It is rebased onto `dev` once 004 merges, and the PR targets `dev`.

### Corrections to the brief

The brief lists components and services from 001–004. Four don't match the code:

- **`AppSearchField` doesn't exist.** CLAUDE.md §8 lists "search field" among the components the
  first spec that needs it adds. 005 adds it: U.5 EN is a Claude Design frame, and 002's private
  `CountrySearchField` is promoted (R17).
- **There is no `SessionCleaner`.** Sign-out and expiry clear storage through 003's
  `AuthRepository` and 004's attempt counter. The catalogue cache is **public, not per-user**, so
  CLAUDE.md §7's "logout clears per-user caches" doesn't touch it, and 005 adds nothing to
  sign-out (R3).
- **The tab is Explore, not "universities"**: branch 0, `/explore`, `AppTab.explore`.
- **The router's return path** is 003's `from` query and guard rules, used unchanged. Only
  `requireAccount` and the access table change (contracts/catalogue-routing.md).

The rest matches: `ApiClient` with 003's error mapping and 001's envelope parser, `AppListCard`,
`AppShimmer`, `AppEmptyState`, `AppErrorState`, `AppOfflineState`, the shell, `AuthBloc` and
`PreferencesService` (only through `LocaleCubit`; 005 adds no preference).

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM `.fvmrc`)

**Primary Dependencies**: no package changes. It uses what 001–004 added: `flutter_bloc`,
`equatable`, `freezed`, `json_serializable`, `fpdart`, `dio`, `go_router`, `get_it`, `intl`,
gen-l10n, `flutter_screenutil`, `shimmer`, `connectivity_plus`. Not added: `cached_network_image`
(memory cache only, R15), `bloc_concurrency` and `rxdart` (hand-written debounce, drop-while-busy
and pool, R6, R9, R11).

**Storage**: none. The catalogue cache is in memory for the life of the process, public and not
per-user (R3). No new preference or secure key.

**Testing**: `flutter_test`, `bloc_test`, `mocktail`, fixture tests for all 21 files, a fake data
source that records concurrency, router tests with a real `GoRouter` (catalogue-routing §4), and
page tests in EN/AR at 360 × 640 × 1.3.

**Target Platform**: Android 7.0+, iOS 15+, phones, portrait.

**Project Type**: mobile app (Flutter, feature-first Clean Architecture).

**Performance Goals**:
- Explore's universities within 3 s and placeholders within 0.5 s (SC-001); measured overview
  ~1.5–2 s on dev.
- Search updates within 0.5 s of a pause (SC-002); on-phone filtering with a 250 ms debounce.
- Field results: median ~1 s, worst ~3–3.5 s (R6); the backend note asks for `perPage`.
- Back from details restores the screen with no reload placeholder (SC-008). Blocs live with
  their routes, and the cache serves repeats.

**Constraints**:
- At most 4 catalogue requests at once (the server queues beyond that, R6).
- Nothing personal is involved. Search text is never logged (FR-040).
- Dev server only: it is http, so test accounts only. Prod lacks the catalogue (release blocker).

**Scale/Scope**:
- 28 universities, 40 fields, 7 visible levels, 2,565 programmes (2026-11-07).
- Screens: U.1–U.16, P.1–P.3, P.5–P.10, G.3–G.8 and N.1.
- 8 routes, 3 shared components, 5 endpoints (1 existing), about 90 new ARB keys.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.* Checked against
`.specify/memory/constitution.md` 1.14.0 (CLAUDE.md v1.14, amended during this spec's specify on
2026-11-05 to renumber the roadmap and allow the dev-only catalogue endpoints).

**Scope & workflow**

| Item | Pre | Post | Note |
|---|---|---|---|
| Next spec in the roadmap | ✅ | ✅ | 005 follows 004 |
| `spec.md` approved; no packages, classes or paths | ✅ | ✅ | Specified and clarified with Maro on 2026-11-05 and 2026-11-07, with five plan-time answers added to Clarifications. Plan-time decisions taken by Claude are listed under "Resolved during plan" for Maro to confirm. No `[NEEDS CLARIFICATION]` |
| Unknowns not guessed | ✅ | ✅ | Every reply the app reads was captured (R1). Asked rather than assumed: the duration unit (Maro: years), the scholarship display, image paths. `scholarshipPercentage`'s type was never seen filled; it is read defensively and listed below |
| Endpoints | ✅ | ✅ | `Universities` and the dev server's `departments`, `degrees`, `programs` (roadmap row 005, v1.14). No back-office or agent endpoint. `programs?q=` and `departments/{id}/programs` aren't used |
| Requests that create or change data | ✅ | ✅ | None: 21 + 171 GETs without a token. The device check through Create account creates one dev-server account, with Maro's OK first (quickstart §3.6) |
| `userType: 2` / no agent features | ✅ | ✅ | Unchanged (003) |
| Store/platform configuration | ✅ | ✅ | None. No link scheme or app links (Maro, 2026-11-07) |

**Stack & dependencies**

| Item | Pre | Post | Note |
|---|---|---|---|
| No package changes | ✅ | ✅ | No image disk cache, `bloc_concurrency` or `rxdart`. The pool (`core/utils/bounded_pool.dart`), debounce and drop-while-busy transformers (`core/utils/event_transformers.dart`) are hand-written, each about 30 lines with tests |

**Architecture & state**

| Item | Pre | Post | Note |
|---|---|---|---|
| Folder structure | ✅ | ✅ | New `features/catalogue/{data,domain,presentation}` and `app/di/catalogue_dependencies.dart`, as §4 lays out. Shell guest pages stay in `app/router/`. The language switch moves from auth's widgets to `core/l10n/` so two features can share it (§4: shared needs go to `core/`) |
| Domain pure; DTOs not leaked; `Either` | ✅ | ✅ | data-model §1–4; `ProgrammeLookup` / `UniversityLookup` instead of a new `Failure` type |
| Exactly two global blocs | ✅ | ✅ | The chosen level travels in the route and U.2's pop result (R7); every catalogue bloc is scoped to its route |
| Bloc for paginated / searchable lists, Cubit for simple screens; freezed states | ✅ | ✅ | `UniversitiesBloc` (debounced search), `UniversityProgrammesBloc` (pages); Cubits elsewhere (data-model §5) |
| No cross-feature imports | ✅ | ✅ | The catalogue imports nothing from auth. `requireAccount` lives in `app/router/` (003). P.6's route carries ids, so spec 007 imports nothing from the catalogue |
| DI | ✅ | ✅ | `registerCatalogueDependencies(GetIt sl)`: lazy singletons for the data source, cache, repository and use cases; factories for blocs |
| Widgets don't call `getIt` | ✅ | ✅ | Only the route builders do |

**API contract & networking**

| Item | Pre | Post | Note |
|---|---|---|---|
| DTOs from captured fixtures with parsing tests | ✅ | ✅ | 21 fixtures, none PROVISIONAL; README in `test/fixtures/api/catalogue/` |
| Endpoints as constants | ✅ | ✅ | `departments`, `degrees`, `programs`, `program(id)` added. **Not public**: a signed-in student's 401 on them still expires the session; a guest sends no token, so a 401 is just an error (catalogue-api §1) |
| Envelope in one place | ✅ | ✅ | 001's parser, unchanged |
| No refresh; 401 → sign out once | ✅ | ✅ | Unchanged, with a pinned test for the new endpoints |
| Timeouts | ✅ | ✅ | Defaults; no exception requested |
| Integer enums only when confirmed | ✅ | ✅ | No enum: levels are data (names from the API); study order matches by name (R7) |
| No hardcoded URLs | ✅ | ✅ | The storage address for relative images is `AppLinks.catalogueStorage` in `core/config/` (R15) |

**Security & privacy**

| Item | Pre | Post | Note |
|---|---|---|---|
| Nothing personal stored | ✅ | ✅ | Nothing stored; the pending Apply lives in the route only and is forgotten on close |
| Logout clears per-user data | ✅ | ✅ | The catalogue cache is public, not per-user, and stays (R3) |
| No PII in logs or Sentry | ✅ | ✅ | Search runs on the phone and is never logged; bloc `toString` hides it (FR-040) |
| Permissions | ✅ | ✅ | None |

**UI & localization**

| Item | Pre | Post | Note |
|---|---|---|---|
| Designs linked; undesigned parts raised | ⚠️ | ⚠️ | Every screen has a frame. Many were drawn by Claude, and the level sheet and All fields (U.17, Phase 14) are token-drawn (approved); all wait on Maro's review (Complexity Tracking) |
| Loading / empty / error / offline | ✅ | ✅ | FR-032; offline frames lose "Open Saved" and say nothing of saved items (FR-036) |
| Tokens and components only | ✅ | ✅ | Three new shared components; token scan in CI |
| ARB, RTL, `intl` | ✅ | ✅ | Western digits with a comma in both languages, as 002–004 do (a recorded departure from the AR frames). LTR isolates for fees, durations, intakes and programme names; first-strong for university names (R16) |
| 48 × 48, semantics, text scale 1.3 | ✅ | ✅ | Page tests at 360 × 640 × 1.3 |
| Light theme only | ✅ | ✅ | Unchanged |

**Testing & delivery**

| Item | Pre | Post | Note |
|---|---|---|---|
| Tests per layer; coverage ≥ 80 % | ✅ | ✅ | quickstart §2 |
| Branch, commits, PR into `dev` | ✅ | ✅ | Stacked on 004 |
| Roadmap status | ✅ | ✅ | §15 row 005 → 🟡 at the PR. It can't reach a store until prod serves the catalogue (§15 blocker) |

**Result: PASS, pre and post design.** The items in Complexity Tracking are approved or are
reviews Maro has already asked for. The one ⚠️ is the frame review, which §8 v1.12 allows with
his approval before release. No unjustified violation.

## Project Structure

### Documentation (this feature)

```text
specs/005-university-discovery/
├── spec.md                          # + Clarifications "plan" and "Resolved during plan"
├── plan.md                          # this file
├── research.md                      # R1–R18
├── data-model.md                    # entities, repository, use cases, DTOs, states
├── quickstart.md                    # validation guide
├── api-samples-2026-11-07.json      # capture log (21 requests, no token)
├── backend-note.md                  # for Maro to send: prod catalogue, page size, field names, data fixes, university 37
├── contracts/
│   ├── catalogue-api.md             # endpoints, replies, reply → result, data source
│   ├── catalogue-routing.md         # routes, navigators, access rules, requireAccount, guest pages, router tests
│   └── shared-components.md         # AppSearchField, AppPickerSheet, AppAccountPromptSheet
├── checklists/requirements.md
└── tasks.md                         # /speckit-tasks (not created here)
```

### Source Code (repository root)

```text
lib/
├── app/
│   ├── di/catalogue_dependencies.dart          # new; called from injection.dart
│   ├── dev/dev_tools_page.dart                 # + "Open location" field (dev only)
│   └── router/
│       ├── app_routes.dart                     # + catalogue + notifications names/paths/location helpers
│       ├── catalogue_routes.dart               # new: the /explore sub-routes (branch + root)
│       ├── app_router.dart                     # wires catalogue routes and /notifications
│       ├── route_access.dart                   # rules: /explore/** guest except /apply; /notifications
│       ├── require_account.dart                # shows AppAccountPromptSheet; AccountPrompt
│       ├── account_prompt.dart                 # new: AccountPrompt value
│       ├── guest_tab_prompt.dart               # rebuilt to G.4, G.5 (T062)
│       ├── guest_profile_page.dart             # new: G.7 + language row → G.8 (T062)
│       ├── guest_account_card.dart             # new: G.7's sign-in card (T062)
│       ├── notifications_placeholder_page.dart # new: G.6 / N.1 until spec 010
│       └── tab_root_page.dart                  # Explore root → ExplorePage (keeps the dev entry)
├── core/
│   ├── config/app_links.dart                   # + catalogueStorage
│   ├── l10n/language_switch.dart               # moved from features/auth/presentation/widgets/auth_language_switch.dart
│   ├── theme/app_icons.dart                    # + field icons (Lucide codepoints)
│   ├── utils/bounded_pool.dart                 # new
│   ├── utils/event_transformers.dart           # new: debounce, droppable, sequential (auth's moved here)
│   ├── network/api_endpoints.dart              # + departments, degrees, programs, program(id)
│   └── widgets/app_search_field.dart, app_picker_sheet.dart, app_account_prompt_sheet.dart,
│               src/country_search_field.dart (uses AppSearchField), widgets.dart
├── features/catalogue/
│   ├── data/
│   │   ├── datasources/catalogue_remote_data_source.dart
│   │   ├── models/university_model.dart, department_model.dart, degree_model.dart,
│   │   │          programme_model.dart, programme_page_model.dart, id_name_model.dart (+ .g/.freezed)
│   │   ├── catalogue_image_url.dart
│   │   ├── catalogue_memory_cache.dart
│   │   └── repositories/catalogue_repository_impl.dart, field_results_loader.dart
│   ├── domain/
│   │   ├── entities/university.dart, university_ref.dart, level.dart, field.dart, programme.dart,
│   │   │            programme_duration.dart, scholarship.dart, programme_page.dart,
│   │   │            field_results.dart, explore_overview.dart, university_details.dart,
│   │   │            programme_lookup.dart, university_lookup.dart, apply_request.dart
│   │   ├── services/field_grouping.dart, level_ordering.dart, programme_duration_parser.dart,
│   │   │            university_search.dart
│   │   ├── repositories/catalogue_repository.dart
│   │   └── usecases/get_explore_overview_usecase.dart, get_universities_usecase.dart,
│   │                get_university_details_usecase.dart, get_field_results_usecase.dart,
│   │                get_university_programmes_usecase.dart, get_programme_usecase.dart
│   └── presentation/
│       ├── bloc/explore_cubit.dart, universities_bloc.dart, field_results_cubit.dart,
│       │        university_details_cubit.dart, university_programmes_bloc.dart,
│       │        programme_details_cubit.dart (P.1 and P.6) (+ states/events)
│       ├── pages/explore_page.dart, universities_page.dart, field_results_page.dart,
│       │         university_details_page.dart, university_programmes_page.dart,
│       │         programme_details_page.dart, apply_placeholder_page.dart
│       └── widgets/explore_header.dart, level_chip_row.dart, field_grid.dart, field_icons.dart,
│                   universities_carousel.dart, field_university_card.dart, programme_row.dart,
│                   university_header.dart, programmes_section.dart, fee_card.dart,
│                   programme_tiles.dart, about_section.dart, not_found_view.dart,
│                   catalogue_text.dart (counts, durations, isolates), …
└── l10n/app_en.arb, app_ar.arb                 # catalogue, guest and notifications strings

test/
├── fixtures/api/catalogue/                     # 21 files + README (written)
├── core/utils/, core/widgets/, core/network/
├── features/catalogue/{data,domain,presentation}/
└── app/router/                                 # catalogue-routing §4
```

**Structure decision**: a new feature folder, as §4 lays out. Explore's root page is the
catalogue's `ExplorePage`, built by the route. To keep files under ~300 lines (§11):

- the catalogue routes get their own `app/router/catalogue_routes.dart`;
- R6's paging and grouping go in `data/repositories/field_results_loader.dart`, called by the
  repository;
- the domain helpers (grouping, ordering, durations, search) are separate pure files.

## Implementation phases (input for `/speckit-tasks`)

1. **Captures**: done during this plan (R1). Left to do: commit the 21 fixtures, their README
   and `api-samples-2026-11-07.json`, with parsing tests. No request to the server.
2. **Core**:
   - `ApiEndpoints` constants, `AppLinks.catalogueStorage`, `bounded_pool.dart`,
     `event_transformers.dart` (auth's sequential one moved);
   - the language switch moved to `core/l10n/`, and new `AppIcons` codepoints;
   - `AppSearchField` (the country sheet migrated), `AppPickerSheet`, `AppAccountPromptSheet`,
     with gallery sections and tests;
   - an interceptor test for guests on the new endpoints.
3. **Domain**: entities, helpers (grouping, ordering, duration, search), the repository contract
   and use cases, with tests.
4. **Data**: DTOs, the data source, the image resolver, the cache, the field-results loader and
   the repository (mapping, not found, failures), with tests.
5. **Explore, universities and search (US1, US2, US10, P1)**: `ExploreCubit`, `UniversitiesBloc`,
   U.1, U.4–U.6, U.8, U.9 and U.11, the language pill, the routes.
6. **Fields and levels (US3, P1)**: `FieldResultsCubit`, U.2, U.3, U.12 and U.13, and the
   level's pop result.
7. **University and its programmes (US4, P1)**: `UniversityDetailsCubit`, the level sheet, U.7,
   U.10 and U.14–U.16; `UniversityProgrammesBloc`, P.2, P.3 and P.7–P.9.
8. **Programme and Apply (US5, US6, P1–P2)**: `ProgrammeDetailsCubit`, P.1 / P.10, P.5, the
   programme not-found state, P.6 (on its own `ProgrammeDetailsCubit`), and the Dev tools "Open location"
   field.
9. **Guest (US7–US9, P2)**: `requireAccount` and its sheet, the access rules, router tests
   (catalogue-routing §4); G.4, G.5 and G.7 with G.8; `/notifications` with G.6 and N.1.
10. **Checks**:
    - `strings-for-review.md` (undesigned and reworded copy);
    - quickstart §2 and §3;
    - Maro's frame and string review;
    - README/docs, including a note in 003's contracts pointing to the new `requireAccount`;
    - CLAUDE.md §15 row 005 → 🟡 at the PR.

### Amendment 2026-11-09: All fields (Phase 14)

Explore's "Browse by field" shows the first 6 fields; "See all {n}" opens All fields (U.17)
with every field (spec Clarifications 2026-11-09, FR-011, FR-012, FR-014, FR-041).

- **State**: U.17 reuses `ExploreCubit` (a new, route-scoped instance). Its overview comes from
  `CatalogueMemoryCache`, which Explore has already filled, so opening U.17 makes no request.
  `load` takes the level to start on (`?level=`), applied once the overview is in, by the same
  rule as `selectLevel` (an unknown or hidden level reads as none). Loading, offline, error,
  empty and pull to refresh come with it.
- **Route**: `exploreFields`, `/explore/fields?level=`, in the Explore branch (the tab bar
  stays, as on U.1–U.3), guest access (contracts/catalogue-routing.md §1).
- **Level chain**: Explore → U.17 passes Explore's level; U.17 → U.2 passes U.17's; U.2 pops
  with its level to U.17, and U.17 pops with its level to Explore (`PopScope` +
  `pop<int?>`, `pushOnceForResult`), as U.2 does today.
- **Widgets**: `FieldGrid` keeps the heading and tiles. On Explore it takes the first 6 fields
  and ends the heading with an `AppTextLink`; U.17 uses the tile grid alone, under its own count
  line. `AppTextLink` gains an optional semantic label, so the two "See all" links announce what
  they open ("See all 40 fields", "See all 28 universities"; FR-039).
- **No new package, endpoint or shared component.**

## Open questions for Maro

| Question | Default if not answered |
|---|---|
| Confirm or overturn the decisions under spec Clarifications → "Resolved during plan": Explore's search as an entry, the name-only university header, Western digits, 2 programmes per U.2 card, any programme-lookup rejection = not found | Built as written |
| Send `backend-note.md` to the backend team? It covers the prod catalogue, the page size, field names, data fixes and university 37 | Not a blocker for building; the prod catalogue is a blocker for release (CLAUDE.md §15) |
| U.2's first open of a big field takes ~3–3.5 s on dev (Engineering with no level, 27 requests) | Accepted, with placeholders; it improves if the backend adds `perPage` |

## Complexity Tracking

| Exception | Why needed | Approved |
|---|---|---|
| **Dev-only endpoints** (`departments`, `degrees`, `programs`) that prod doesn't serve | The designs filter by field and level and list programmes; nothing else supplies them | Maro, CLAUDE.md v1.14 (2026-11-05). Release blocker in §15 |
| **Frames drawn by Claude**, not Claude Design: U.4, U.6, U.10–U.16, every AR frame except U.1, P.2, P.3, P.5–P.10, P.1 AR, G.3–G.8, N.1 | Screens and states the Claude Design set doesn't draw | §8 v1.12: Maro reviews them on the emulator, EN and AR, before release (quickstart §4) |
| **Token-drawn level sheet** (U.7's selector), following G.8 | U.7 draws the selector but not what it opens | Maro, 2026-11-07 (plan): "G.8-style sheet"; reviewed with the frames |
| **Token-drawn All fields screen (U.17)** and Explore's "See all {n}" fields link (Phase 14, FR-041): U.2's back header with the level chips, a raspberry count line "{n} fields · {count} programmes", then every field in U.1's two-column tile grid. Explore shows the first 6 tiles and loses its programme count | Maro asked for a shorter Explore; no Claude Design frame draws the full list | Maro, 2026-11-09 (after Phase 13): "Tile grid + level", "Header link", "Only on all fields". Frame reviewed on the emulator and approved as drawn, 2026-11-09 (§8 v1.12; T075) |
| **Copy with no frame**: the programme not-found strings (U.10 layout), the reworded offline copy, the scholarship line, "{n} years", the level sheet's "All levels", the account sheet's message, U.2's no-level lines ("{n} universities offer this field", "+ {n} more programmes"), U.3 for a field with no programmes ("No {field} programmes yet", "Change field"), semantics labels | The spec requires them; the frames don't carry them | Listed in `strings-for-review.md` at implement for Maro's review (FR-024, FR-036) |
| **Token-drawn states with no frame** (T047, T050): U.7's Programmes section's own offline and error lines with "Try again", under a header that stays; P.2's next-page failure row (a centred line and an outline "Try again") | U.7 and P.2 load the section and the next page on their own, and no frame draws their failure | Maro, 2026-11-09 (implement): approved as drawn; reviewed with the frames (§8 v1.12) |
| **U.7 rules with no frame** (T048): the stat tiles present are packed from the start edge, each a third of the row; a university with no programmes at any level shows no Programmes section | The frames draw only the full case | Maro, 2026-11-09 (implement) |
| **P.1 / P.5 / P.6 with no frame or a different frame** (T052–T055): the scholarship line drawn as a Raspberry Deep line with a badge-percent icon in the fee card; a chevron on P.1's header for a listed university (opens U.7; none for an unlisted one); P.5's bar without its heart circle, as the real bar hides it; P.6's card as an `AppListRow` (40 logo, navy check) where the frame draws a 44 logo and a green check; P.6's loading as a one-row skeleton card under the "Apply" bar | P.10's scholarship badge can't be built from the data (R1); R10 makes the header open U.7; the heart is out of 005 (FR-018); a shared row instead of a one-off card; no P.6 loading frame | Maro, 2026-11-09 (implement): "Raspberry line + icon", "Add it, as drawn" (with the chevron), "Reuse AppListRow"; reviewed with the frames (§8 v1.12) |
| **Departures from the frames**: the scholarship text line instead of P.10's badge and struck-through fee; Western digits instead of the AR frames' Arabic-Indic digits; heart, share, "Ask a counsellor" and "Open Saved" hidden | Data shape (R1), app-wide digit rule (002–004), later specs (006, 011) | Maro, 2026-11-05 / 2026-11-07; READMEs updated |

No other violations.

## PROVISIONAL items and fields not confirmed

**No PROVISIONAL DTO or fixture.** Every DTO is built from a captured reply, so the release has no
provisional-DTO blocker.

| Field | Why not confirmed | Handling |
|---|---|---|
| `scholarshipPercentage` | null in all 2,565 programmes, so its type is unknown | Read as `Object?`; a number or a numeric string is used, anything else counts as missing; a test per case |
| `description` (programme and university) | never sent | Built and hidden; shown only when present |
| `studyMode` | sent once ("4000") | Printed as sent; flagged in `backend-note.md` |
