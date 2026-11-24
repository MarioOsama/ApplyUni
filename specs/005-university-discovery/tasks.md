---

description: "Task list for spec 005: university & programme discovery (with guest browsing)"
---

# Tasks: University & Programme Discovery (with Guest Browsing)

**Input**: Design documents from `specs/005-university-discovery/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/catalogue-api.md](contracts/catalogue-api.md),
[contracts/catalogue-routing.md](contracts/catalogue-routing.md),
[contracts/shared-components.md](contracts/shared-components.md), [quickstart.md](quickstart.md),
[api-samples-2026-11-07.json](api-samples-2026-11-07.json),
[backend-note.md](backend-note.md)

**Tests**: required (CLAUDE.md §10). Each task names its source file **and** its test file; the
test is part of the task.

**Organization**: grouped by user story, in the spec's order (US1–US10). The five P1 stories
share Explore and the catalogue routes, so they build on each other in order:

- US1 (browse) builds Explore and the Universities list;
- US2 (search) and US3 (fields and levels) extend them;
- US4 (university) and US5 (programme) add the detail screens, reachable from any list.

US6–US9 (P2) and US10 (P3) are thin layers on top. Each story ends with a checkpoint that can be
tested on its own.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase (different files, no
  dependency on an unfinished task).
- **[Story]**: the user story the task belongs to (US1–US10, as numbered in spec.md).
- Paths are relative to the repo root. `features/catalogue/` means `lib/features/catalogue/`.
- `R<n>` points to research.md, `DM §<n>` to data-model.md, `API §<n>` to
  contracts/catalogue-api.md, `RT §<n>` to contracts/catalogue-routing.md, and `SC-C §<n>` to
  contracts/shared-components.md.

## Rules every task must meet (definition of a finished task)

A task is checked off only when all of these hold. They are not repeated in each task.

1. `flutter analyze --fatal-infos --fatal-warnings` is clean (`very_good_analysis`, doc comments
   on public members). Comments explain *why* (CLAUDE.md §11).
2. `dart format --output=none --set-exit-if-changed lib test tool` passes.
3. `dart run tool/check_design_tokens.dart` reports `0 violations`: no hardcoded colours, sizes or
   strings, and no `.w/.h/.r/.sp` outside `core/theme/`.
4. `flutter test --exclude-tags golden` is green on the whole suite.
5. One public widget per file, about 300 lines at most. Domain files import no Flutter, `dio`,
   `json_*` or `data/`. Repositories never throw. The catalogue imports nothing from
   `features/auth/` (CLAUDE.md §4).
6. RTL-safe layout (`EdgeInsetsDirectional`, `start`/`end`, mirrored chevrons). User-facing text
   only from `context.l10n`. Bidi through 002's `core/utils/bidi.dart`: `isolate()` for
   university names, the left-to-right isolate for fees, durations, intakes, programme names and
   search text (R16). Counts with `NumberFormat.decimalPattern('en')` in both languages (Western
   digits, comma).
7. **Nothing typed by the student is logged.** Search text never goes in a log, a location or a
   bloc's `toString` (FR-040). Catalogue ids and page numbers may appear in debug logs (API §6).
8. Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) are
   regenerated and left in the working tree.
9. **No request to the real server** from tests or tools. Tests use
   `test/helpers/fake_http_client_adapter.dart` and the fixtures in
   `test/fixtures/api/catalogue/`. The only real requests are the device checks (T076); the
   Create account one needs Maro's OK first.
10. No package is added (plan, Technical Context). Nothing is committed unless Maro asks (see
    Notes).

## Page test standard (PTS)

Every page test in `test/features/catalogue/presentation/pages/` (and the guest pages in
`test/app/router/`) covers:

1. `en` (LTR) and `ar` (RTL), each at 360 × 640 with text scale 1.3: `tester.takeException()` is
   `null` with long names (use the longest university name in `universities_all_200.json`, the
   programme "Computing, Technology & Games Development Programmes" field, and intakes
   "February,July, September, November").
2. Every state the screen has, from its frame list: loading (placeholders, announced as loading),
   success, empty or no-results, error with "Try again" (a tap retries once), offline (the navy
   banner, no "Open Saved", no word about saved items: FR-036) and not found where it applies.
   Pull to refresh shows the indicator and keeps content (US1 #7).
3. Semantics: every control and image has a label; tap targets are ≥ `AppSizes.minTapTarget`; the
   reading order is sensible in both directions (FR-039).
4. Missing data (FR-003): with every optional field null, no empty label, "0", "null" or gap
   appears.

Component tests in `test/core/widgets/` use `test/helpers/component_harness.dart` and 002's
component test standard (002 tasks.md, "CTS").

Bloc tests use `bloc_test` with `mocktail` mocks of the use cases (CLAUDE.md §4: blocs depend on
use cases only).

---

## Phase 1: Setup (strings, fixtures)

**Purpose**: every 005 string, and the 21 captured fixtures checked in with a loader. Nothing in
the app uses them yet.

- [X] T001 Add every 005 string to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, with a `@key`
  description each (002's style, saying which `{placeholders}` keep Western digits), then run
  `flutter gen-l10n`.
  - **Copy comes from the designs**: `docs/design/universities/Universities Screens.dc.html`,
    `docs/design/programs/Programme Screens.dc.html`, `docs/design/guest/Guest Screens.dc.html`,
    `docs/design/notifications/Notifications Screens.dc.html` and their EN/AR PNGs. Read every
    "Log in" as "Sign in" (spec Clarifications 2026-11-07).
  - **Copy with no frame** gets EN and AR in the frames' tone, and goes in a new
    `specs/005-university-discovery/strings-for-review.md` (key, EN, AR, where it shows), as
    004's did. That covers:
    - the reworded offline/error copy (FR-036: no saved content);
    - the programme not-found strings ("We can't find this programme", FR-024);
    - the scholarship line "{n}% scholarship";
    - `durationYears` (ICU plural);
    - "All levels" and the level sheet title;
    - the account sheet's Apply message (names the programme and university);
    - U.2's no-level lines ("{n} universities offer this field", "+ {n} more programmes");
    - U.3's no-level form ("No {field} programmes yet", "Change field");
    - "Try again" for a failed next page on P.2;
    - every semantics label (bell, language pill, clear search, level sheet close, expand
      card, "Read more", placeholders "Loading").
  - Key groups (prefixes; final names recorded in `strings-for-review.md` if they differ):
    - `explore*`: "Find your programme", "Pick a field, then a level.", the search hint
      "Search universities by name", "Browse by field", `exploreProgrammeCount` (`{count}` int,
      ICU plural, formatted count passed as String), "Universities", `exploreSeeAll` (`{count}`);
    - `universities*`: the U.4 title, `universitiesCountIn` (`{count}`, `{country}`),
      `universitiesCount`, `searchResultCount` (`{count}`, `{query}`), "Other universities",
      `searchNoResultsTitle` (`{query}`), its body ("try the name in English or Arabic"), "Clear
      search", the U.11 empty copy;
    - `university*`: "Fees from", "Students", "Programmes", "Read more", "See every programme at
      this university", `feeFromPerYear` (`{fee}`), `feePerYear` (`{fee}`), the U.10 copy
      ("We can't find this university", body, "Browse universities", "Back to Explore");
    - `field*`: `fieldUniversitiesOffer` (`{count}`, `{level}`), the no-level form,
      `fieldMoreProgrammes` (`{count}`, `{level}`), the no-level form, the U.3 copy ("Show all
      {field} programmes", "Keep {level}, change field"), the no-level U.3;
    - `programmes*`: the P.2 count line and fees note, P.3 ("No {level} programmes here yet",
      "Show all programmes"), the section's "none at this level" line;
    - `programme*`: "Tuition per year", the currency note, "Duration", "Study mode", "Intakes",
      "About this programme", the counsellor note, "Apply for this programme", "Free · about 3
      minutes", the not-found copy;
    - `apply*`: P.6 ("Apply", "Applications open soon", body, "Your choice is kept", "Back to
      programme"), the account sheet ("Sign in to apply", message, "Sign in", "Create an
      account", "Stay as a guest");
    - `guest*`: G.4, G.5, G.7 ("You're browsing as a guest", "Sign in or create an account",
      "Language"), G.6;
    - `notifications*`: N.1;
    - `language*`: the G.8 sheet title; "English" and "العربية" stay as written in both
      languages;
    - `catalogueOffline*` / `catalogueError*`: the U.9, U.12/U.13, U.15/U.16 and P.8/P.9 copy,
      reworded per FR-036.
  - Reuse what exists: `guestPromptSignIn`, `guestPromptCreateAccount`, `errorNetwork`,
    `errorTimeout`, `errorServer`, `errorUnknown`, `errorUnauthorized`, and 002's offline banner
    text. Remove 003's `guestPrompt*Body` keys only in T062, when G.4–G.7 replace them.
  - `test/l10n/arb_parity_test.dart` (003) must pass: same keys and placeholders in EN and AR.
  - Done 2026-11-07: 107 keys added to both files, with the copy taken from the four `.dc.html`
    exports. `strings-for-review.md` lists the 30 keys with no frame copy or with copy changed from
    the frame, the reused keys, and the final names where they differ from the groups above.
    Changes from the list above:
    - the account sheet's Apply message is in G.3, so it is frame copy, not a review item;
    - G.3–G.7 use a new `accountPromptCreateAccount` ("Create an account", as the frames say)
      instead of 003's `guestPromptCreateAccount` ("Create account"); T062 removes the old key if
      nothing else uses it;
    - the semantics labels for the bell, the language pill, the level sheet's close and the
      placeholders reuse `notificationsLabel`, `switchLanguageLabel`, `actionClose` and
      `loadingLabel`. The expand link's own text is its label.
    Parity test, `flutter analyze` and the full suite pass.
- [X] T002 [P] Fixture loader `test/features/catalogue/catalogue_fixtures.dart`:
  - `catalogueFixtureNames`, the 21 names in `test/fixtures/api/catalogue/README.md`;
  - `catalogueFixture(name)` returning the parsed `{status, headers, body}`, built on
    `test/helpers/fixture.dart`;
  - `catalogueResponse(name)` returning a `FakeResponse` for `FakeHttpClientAdapter` (as
    `test/features/auth/auth_fixtures.dart` does).

  Test `test/features/catalogue/catalogue_fixtures_test.dart`: every name loads, every file in
  the folder (except `README.md`) is listed, and every listed file has a README row.
  - Done 2026-11-07. `catalogueFixtureNames` (21 names), `catalogueFixture`,
    `catalogueFixtureBody` and `catalogueResponse` (with an optional `delay`, for the in-flight
    tests) are in `catalogue_fixtures.dart`. The test also checks that the names are unique and
    that each file's status matches its name's suffix. 5 tests pass.

**Checkpoint**: strings generated; fixtures loadable.

---

## Phase 2: Foundational (core, domain, data, routes)

**Purpose**: everything every story needs. ⚠️ No story starts before this phase is done.

### Core (`lib/core/`)

- [X] T003 [P] `lib/core/network/api_endpoints.dart`: add `departments = '/api/departments'`,
  `degrees = '/api/degrees'`, `programs = '/api/programs'` and `static String program(int id) =>
  '/api/programs/$id'`, each with a doc comment saying it exists on the dev server only (CLAUDE.md
  §15). **None joins `publicEndpoints`** (API §1). Test in
  `test/core/network/api_endpoints_test.dart`: the four are not public, and `isPublic` is false
  for `/api/programs/42`.
  - Done 2026-11-07. The four constants, each with a dev-only doc comment; none joins
    `publicEndpoints`. 11 tests in the file pass (a catalogue group added).
- [X] T004 [P] `lib/core/config/app_links.dart`: add `catalogueStorage =
  Uri.parse('https://abeereducation.com/storage/')` with a doc comment (R15: where catalogue
  images live, both flavors). Test in `test/core/config/app_links_test.dart`: https, a trailing
  `/`, and `resolve('programs_images/x.jpg')` gives
  `https://abeereducation.com/storage/programs_images/x.jpg`.
  - Done 2026-11-07. 3 tests.
- [X] T005 [P] `lib/core/utils/bounded_pool.dart` (R6): `class BoundedPool { BoundedPool(int
  limit); Future<T> run<T>(Future<T> Function() job); }`, a queue plus a running count, with no
  package. Also `Future<List<T>> runAll<T>(Iterable<Future<T> Function()> jobs)`, which keeps the
  input order and fails with the first error (later jobs still finish, their results dropped). Test in
  `test/core/utils/bounded_pool_test.dart`, with `Completer`-driven fake jobs:
  - never more than `limit` running (record the peak);
  - FIFO start order;
  - `runAll` order and error;
  - a job that throws synchronously;
  - `limit` < 1 asserts.
  - Done 2026-11-07. `runAll` is `Future.wait(eagerError: true)` over `run`. 6 tests.
- [X] T006 [P] `lib/core/utils/event_transformers.dart` (R9, R11), with no package:
  - `sequential<E>()`: move `AuthBloc._sequential` here and make `auth_bloc.dart` use it;
  - `debounce<E>(Duration)`: only the last event in a quiet window is handled; a newer one
    cancels the older handler's result, like restartable;
  - `droppable<E>()`: an event that arrives while one is handled is dropped.

  Test in `test/core/utils/event_transformers_test.dart` with `fakeAsync`; 003's `AuthBloc` tests
  stay green.
  - Done 2026-11-07. Change: the tests run in real time with a 30 ms window, not `fakeAsync`.
    `fake_async` isn't a direct dependency (`flutter_test` doesn't export it), and 005 adds no
    package. `debounce` is a hand-written debounced stream plus a switch-map. `AuthBloc` uses the
    shared `sequential()`, and 003's `AuthBloc` tests stay green. 6 tests.
- [X] T007 [P] Move `features/auth/presentation/widgets/auth_language_switch.dart` to
  `lib/core/l10n/language_switch.dart`, renamed `LanguageSwitch` (same `label(context)` and
  `toggle(context)`), so the catalogue can use it without importing auth (RT §5). Update every
  import (Welcome, Sign in, Create account, the dev language switch) and move its test to
  `test/core/l10n/language_switch_test.dart`.
  - Done 2026-11-07. Changes: there was no `auth_language_switch` test to move, so
    `test/core/l10n/language_switch_test.dart` is new (2 tests). The dev language switch never used
    the widget, so only Welcome, Sign in and Create account changed.
- [X] T008 [P] `lib/core/theme/app_icons.dart`: add the Lucide codepoints from
  `lucide-static@0.469.0` for R5's field icons:
  - landmark, building-2, palette, briefcase, cog, cpu, stethoscope, scale, graduation-cap,
    flask-conical, plane, megaphone, brain, trophy, chart-line and book-open;
  - also chevron-down for U.7's selector, and check (if missing) for the picker sheet.

  Extend the existing icon test so each new constant has a glyph in the bundled font (the way 002
  checks its icons).
  - Done 2026-11-07. Added scale, flask-conical, plane, megaphone, brain, trophy, chart-line and
    book-open; the other eight field icons, chevron-down and check were already there. Changes: also
    circle-x (the search field's clear) and log-in (the account sheet's bubble), with codepoints
    read from the bundled font. The glyph check is a new test,
    `test/core/theme/app_icons_glyph_test.dart`, which reads the font's cmap (2 tests);
    `tokens_test.dart`'s icon list is updated.
- [X] T009 [P] `AppSearchField` (SC-C §1) in `lib/core/widgets/app_search_field.dart`. Then make
  `lib/core/widgets/src/country_search_field.dart` a thin use of it, so the country sheet looks
  the same, and export it from `widgets.dart`.
  - Add a gallery section in `lib/app/dev/gallery/sections/search_field_section.dart` (entry,
    empty, typed, RTL).
  - Test in `test/core/widgets/app_search_field_test.dart` (CTS):
    - entry mode is one button with the hint as its label and calls `onTap`;
    - live mode calls `onChanged` per keystroke;
    - × appears only with text, is 48 × 48 and clears with `onChanged('')`;
    - `autofocus` raises the keyboard.
  - 002's country sheet tests must stay green.
  - Done 2026-11-07. Changes (SC-C §1 updated): an `outlined` parameter, which the country sheet
    sets to false to keep its borderless look; `clearLabel` is optional, and the × shows only when
    it is given; the look follows U.5 (52 tall, r14, Ghost, Line hairline; 1.5 navy when focused).
    Gallery section added. 6 tests; 002's country sheet tests stay green.
- [X] T010 [P] `AppPickerSheet<T>` + `showAppPickerSheet` (SC-C §2) in
  `lib/core/widgets/app_picker_sheet.dart`, on A.12's sheet (`AppConfirmSheet`'s handle, radii and
  shadow tokens), with rows from `AppListRow` and a check on the selected one. Export it; add a
  gallery section `picker_sheet_section.dart` (language, levels).
  - Test `test/core/widgets/app_picker_sheet_test.dart`:
    - a tap pops with the value at once;
    - a swipe down or a tap outside pops `null`;
    - the selected row reads "selected";
    - 8 rows scroll at 360 × 640 × 1.3 without overflow;
    - AR mirrors.
  - Done 2026-11-07. Changes (SC-C §2 updated): `T extends Object`, so a `null` pop always means
    dismissed (the levels specimen uses an `'all'` value for All levels); an optional `message`
    under the title; a `closeLabel` for the barrier; no ring on unselected rows. 7 tests.
- [X] T011 [P] `AppAccountPromptSheet` + `showAppAccountPromptSheet` + `AccountPromptChoice`
  (SC-C §3) in `lib/core/widgets/app_account_prompt_sheet.dart`:
  - Sign in is the primary `AppButton`, Create an account the outline one, and Stay as a guest an
    `AppTextLink`;
  - export it and add a gallery section `account_prompt_section.dart`.

  Test `test/core/widgets/app_account_prompt_sheet_test.dart`: each choice returns its value;
  Stay, a swipe or a tap outside returns `null`; focus starts on the title; there is no overflow
  with a long programme and university name in EN and AR at 1.3.
  - Done 2026-11-07. Changes (SC-C §3 updated): Stay as a guest is `AppButton.text`, not
    `AppTextLink`, so it gets a 48 tap target in the button stack; a `closeLabel` for the barrier;
    G.3's log-in icon bubble. 5 tests.
- [X] T012 [P] Pin guests and the new endpoints in
  `test/core/network/interceptors/error_interceptor_test.dart`:
  - a 401 from `/api/departments`, `/api/programs` and `/api/programs/1` with **no** stored
    token never signals expiry;
  - with the stored token sent, a 401 does signal expiry (API §1).
  - Done 2026-11-07. Change: the test is `test/core/network/error_interceptor_test.dart` (there is
    no `interceptors/` folder). 23 tests in the file.

### Domain (`features/catalogue/domain/`, DM §1–3)

- [X] T013 Entities in `features/catalogue/domain/entities/`, pure Dart with `Equatable` and the
  fields and rules of DM §1:
  - `university.dart`, `university_ref.dart`, `level.dart` (+ `LevelRef`), `field.dart`;
  - `programme.dart`, `programme_duration.dart` (sealed `DurationYears(num years)` |
    `DurationText(String text)`), `scholarship.dart`, `programme_page.dart`;
  - `field_results.dart` (+ `UniversityProgrammes`), `explore_overview.dart`,
    `university_details.dart`;
  - `programme_lookup.dart` (sealed `ProgrammeFound(programme, university?)` |
    `ProgrammeNotFound`), `university_lookup.dart`, `apply_request.dart`.

  Quote these rules in the doc comments:
  - `Level.nameAr`: "null → `nameEn`";
  - `ProgrammePage.hasMore`: "`page < lastPage && items.isNotEmpty`";
  - `FieldResults.universityCount`: "`groups.length`";
  - `UniversityProgrammes`: U.2 shows `programmes.take(2)`.

  Test `test/features/catalogue/domain/entities/entities_test.dart`: equality, `hasMore` (last
  page, empty page past the last), the counts, the name fallback.
  - Done 2026-11-07. Changes: `Level` has no `studyRank` (the order lives in `LevelOrdering`). The
    use-case params are in `catalogue_params.dart`: `RefreshParams`, `UniversityDetailsParams`,
    `FieldResultsParams`, `UniversityProgrammesParams`, `ProgrammeParams`. 9 tests.
- [X] T014 [P] `features/catalogue/domain/services/field_grouping.dart` (R5).
  `FieldGrouping.group(List<({int id, String name})>)` returns `List<Field>`:
  - key = name trimmed, inner spaces collapsed, lower-case;
  - `id` = the smallest department id in the group;
  - `displayName` = the first non-all-caps spelling in catalogue order, else sentence case of the
    first;
  - order = each key's first appearance.

  Also `Field? byAnyDepartmentId(List<Field>, int id)`. Test
  `test/features/catalogue/domain/services/field_grouping_test.dart` on the real
  `departments_list_200.json`:
  - 40 fields;
  - "ACCOUNTING, BANKING, FINANCE" → "Accounting, banking, finance", "LAW" → "Law",
    "Buissness Administration" kept;
  - engineering has 6 ids;
  - stray spaces merge;
  - any member id resolves to its group.
  - Done 2026-11-07. 7 tests.
- [X] T015 [P] `features/catalogue/domain/services/level_ordering.dart` (R7):
  `LevelOrdering.visible(List<Level>, Map<int, int> totals)` gives the levels with a total above 0
  in study order. Certificate, Foundation, Diploma, Bachelor, Masters, Phd and Doctor match by
  English name, case-insensitive; others follow in catalogue order. Test with
  `degrees_list_200.json`: International Schools (total 0) is hidden; an unknown "Pre-U" comes
  last; case is ignored.
  - Done 2026-11-07. Also `LevelOrdering.ordered` (every level in study order, used by `getLevels`).
    4 tests.
- [X] T016 [P] `features/catalogue/domain/services/programme_duration_parser.dart` (DM §1,
  Maro 2026-11-07). `ProgrammeDurationParser.parse(String?)` returns `ProgrammeDuration?`:
  - a bare number in Western or Arabic-Indic digits, with an optional `.`, where 0 < value ≤ 10
    → `DurationYears`. Read digits with the pure digit table: 004's `digitValue` lives in
    `core/utils/digits.dart`, which has no Flutter import, so domain may use it;
  - above 10 or ≤ 0 → null;
  - blank → null;
  - other text → `DurationText(trimmed)`.

  Test: "3", "1.5", " 2.5 ", "١", "٤", "5200" → null, "0" → null, "3 years" → text, "Full time:
  1 year | Part time: 2 years" → text, null and "" → null.
  - Done 2026-11-07. Digits are read with `westernDigits` from `core/utils/digits.dart` (Western,
    Arabic-Indic and Persian). 15 tests.
- [X] T017 [P] `features/catalogue/domain/services/university_search.dart` (R11):
  `UniversitySearch.split(List<University>, String query)` → `({List<University> matches,
  List<University> others})`, catalogue order kept. The match is `foldArabic` (002) plus
  lower-case plus `contains` after trimming; an empty query puts everything in `matches` and
  nothing in `others`. Test: "apu" matches "جامعة APU"; "  APU " too; "جامعه" matches "جامعة";
  أ/إ/آ/ا and ى/ي fold; "oxford" gives no matches and every university in `others`.
  - Done 2026-11-07. 6 tests.
- [X] T018 Repository contract `features/catalogue/domain/repositories/catalogue_repository.dart`
  (DM §2, every method `Future<Either<Failure, T>>`). Use cases in
  `features/catalogue/domain/usecases/`, one public `call()` each:
  - `get_explore_overview_usecase.dart`, `get_universities_usecase.dart`;
  - `get_university_details_usecase.dart`: it runs R8's start-level fallback, the level's
    first page and then every level when that page has `total` 0, setting `startLevelId` to
    what was used;
  - `get_field_results_usecase.dart`, `get_university_programmes_usecase.dart`,
    `get_programme_usecase.dart`.

  Tests in `test/features/catalogue/domain/usecases/` with a mocked repository: each passes its
  arguments and returns what the repository returns. The details use case covers: level offered;
  level not offered → every level with `startLevelId` null; no level; university not found;
  a failure on either request.
  - Done 2026-11-07. Change: `GetUniversityDetailsUseCase` returns `UniversityDetails?`, null when
    the university isn't listed, so the cubit can show U.10 without another sealed type. 13 tests (6
    + 7).

### Data (`features/catalogue/data/`, DM §4, API §2–4)

- [X] T019 DTOs in `features/catalogue/data/models/`, `freezed` + `json_serializable`, each with
  `toEntity()`:
  - `id_name_model.dart`, `university_model.dart` (`annualFeeFromUsd`: `num?`,
    `studentsCount`/`programsCount`: `int?`), `department_model.dart`, `degree_model.dart`
    (`nameAr`: `String?`);
  - `programme_model.dart` (`feePerYearUsd`: `num?` parsed, not mapped; `scholarshipPercentage`:
    `Object?`, mapped to `num?` only when it is a number or a numeric string);
  - `programme_page_model.dart` (`{items, page, perPage, total, lastPage}`).

  `toEntity` rules (DM §1):
  - trim strings, and blank → null;
  - `feeFrom` formats 7000.0 as "7000" and 2750.5 as "2750.5";
  - duration goes through `ProgrammeDurationParser`;
  - images go through `CatalogueImageUrl` (T020).

  Test `test/features/catalogue/data/models/models_test.dart`:
  - **every** fixture in `catalogueFixtureNames` (except the 400) parses;
  - spot values: 28 universities; 158 departments; 8 degrees; page 1 has `total` 2565 and
    `lastPage` 171; the past-the-last page has no items;
  - programme 264's scholarship text, 1902's resolved image, 1273's study mode, 284 all null;
  - `scholarshipPercentage` of 30, "30", "30%" (→ null) and `{}` (→ null).
  - Done 2026-11-07. Changes: a shared `model_values.dart` (`trimmedOrNull`, `amountText`).
    `DepartmentModel.toEntity()` returns the `(id, name)` record `FieldGrouping` takes, because a
    department isn't a domain entity. A university's `description` stays null: the reply has no such
    field. 44 tests: the 20 parsing fixtures, the spot values, and `scholarshipPercentage` 30, "30",
    "12.5", "30%" (null) and `{}` (null).
- [X] T020 [P] `features/catalogue/data/catalogue_image_url.dart` (R15).
  `CatalogueImageUrl.resolve(String?)` returns `Uri?`:
  - null, empty or blank → null;
  - `http://` or `https://` → as sent;
  - otherwise `AppLinks.catalogueStorage.resolve(raw without leading '/')`.

  Test the four cases plus `/programs_images/x.jpg` and a URL with spaces.
  - Done 2026-11-07. A path is `Uri.encodeFull`-ed, so a space becomes `%20`. 5 tests.
- [X] T021 `features/catalogue/data/datasources/catalogue_remote_data_source.dart` (API §4) on
  `ApiClient.get` with `parse:`. It has `getUniversities`, `getDepartments`, `getDegrees`,
  `getProgrammes({universityId, degreeId, departmentId, page = 1})` (query keys `universityId`,
  `degree`, `department`, `page`; nulls omitted) and `getProgramme(id)`. It throws 003's typed
  exceptions unchanged. Test `test/features/catalogue/data/datasources/
  catalogue_remote_data_source_test.dart` on `FakeHttpClientAdapter`:
  - each request's method, path and query;
  - each fixture parses;
  - the 400 throws `ServerException(400, …)`;
  - no `Authorization` header when no token is stored.
  - Done 2026-11-07. The test runs on 003's `AuthApiHarness` (the real stack over the fake adapter,
    no stored token), imported from the auth tests. 26 tests.
- [X] T022 `features/catalogue/data/catalogue_memory_cache.dart` (R3):
  `Future<T> getOrLoad<T>(Object key, Future<T> Function() load, {bool refresh = false})`.
  - It stores the **future**, so concurrent callers share one load.
  - A failed future is removed, so the next call reloads.
  - `refresh` replaces the entry.
  - There is no clear-on-logout: the catalogue is public (doc comment says why).

  Test: two callers start one load; a failure isn't cached; `refresh` reloads; different keys
  are separate.
  - Done 2026-11-07. A failure removes the entry only while it is still the same future, so a
    refresh started meanwhile keeps its own. 7 tests.
- [X] T023 `features/catalogue/data/repositories/field_results_loader.dart` (R6):
  `FieldResultsLoader(dataSource, pool)` with `load(Field, int? levelId, List<University>
  listed)`:
  1. page 1 of every `departmentIds` (with `degree` when a level is set) through the shared
     `BoundedPool(4)`;
  2. pages 2…`lastPage` of each id through the same pool;
  3. group by university id.

  Groups follow `listed` order. Universities missing from it come after, by name, with
  `listed: null`. Programmes keep catalogue order. Any failure fails the whole load.

  Test `test/features/catalogue/data/repositories/field_results_loader_test.dart` with a fake
  data source that records concurrency and calls:
  - peak ≤ 4;
  - a 3-id field with 1, 2 and 8 pages makes exactly 11 calls;
  - the level is passed on;
  - groups are in list order with an unlisted university (id 37) last;
  - one failing page fails the whole load;
  - a field whose ids have no programmes gives zero groups.
  - Done 2026-11-07. Each id's pages 2… are chained after its page 1 outside the pool job (never
    awaited inside one), so a pool of 1 finishes, and an id's later pages start as soon as its own
    page 1 arrives. 7 tests, including the pool of 1 with a timeout.
- [X] T024 `features/catalogue/data/repositories/catalogue_repository_impl.dart` (DM §2, API §3),
  using the data source, the cache (T022), `FieldGrouping`, `LevelOrdering` and the loader.
  - `getExploreOverview` loads universities, departments, degrees and `programs?page=1`
    (total), then `programs?degree=&page=1` per level, all through the pool with universities
    first.
  - `getUniversity(id)` gives `UniversityNotFound` when the id isn't in the list.
  - `getFieldResults` returns `Right(null)` for an unknown field id.
  - `getProgramme` maps `ServerException` with status 400 to `ProgrammeNotFound`, and attaches
    the listed university or null.
  - Every other exception maps through 003's `exception_to_failure.dart`.

  Test `test/features/catalogue/data/repositories/catalogue_repository_impl_test.dart` with a
  mocked data source:
  - each success;
  - every row of API §3 (`NetworkException` → `NetworkFailure`, timeout, 401, 404, 5xx, parse,
    400 problem details → `ValidationFailure`, programme 400 → not found, university not
    listed → not found);
  - cache hits make no second call; `refresh: true` does;
  - overview chips hide degree 4.
  - Done 2026-11-07. Cached separately: universities, fields, levels, the total, each level's total,
    field results per (field, level), and programmes per id. The overview is put together from them,
    so `getLevels` and `getFields` share them. `getProgramme` also waits for the (cached)
    universities, and a failure there fails the lookup. A non-`AppException` maps to
    `UnknownFailure`. 34 tests.

### Routes, DI, shared presentation

- [X] T025 `lib/app/di/catalogue_dependencies.dart` with `registerCatalogueDependencies(GetIt sl)`:
  - lazy singletons for the data source, `BoundedPool(4)`, `CatalogueMemoryCache`, the repository
    and the six use cases;
  - factories for each bloc and cubit, added by the story that writes it.

  Call it from `lib/app/di/injection.dart`. Test in `test/app/di/catalogue_dependencies_test.dart`
  (as 003's DI test): everything resolves, and the cache is one instance.
  - Done 2026-11-07. `catalogueRequestLimit = 4`. 3 tests.
- [X] T026 Routes table and access (RT §1–2).
  - In `lib/app/router/app_routes.dart`, add the names and paths of RT §1 and the location
    helpers: `fieldLocation(fieldId, {levelId})`, `universitiesLocation({focus, levelId})`,
    `universityLocation(id, {levelId})`, `universityProgrammesLocation(id, {levelId})`,
    `programmeLocation(id, {levelId})`, `applyLocation(programmeId, universityId)`, plus
    `notificationsPath` and query keys `levelQuery`, `focusQuery`, `universityQuery`.
  - In `lib/app/router/route_access.dart`, rewrite `accessOf` to RT §2's five ordered rules.
  - Tests:
    - `test/app/router/app_routes_test.dart`: every helper's output, and a null level omitted;
    - `test/app/router/route_access_test.dart`: RT §4 cases 4 and 5; 003/004's existing cases
      stay green (auth paths public, `/profile/change-password` account-only, an unknown path
      account-only).
  - Done 2026-11-07. Also the path parameter names (`fieldIdParam`, `universityIdParam`,
    `programmeIdParam`). Change: the dev tab sub-screen `/explore/dev-sub` becomes guest-allowed
    under rule 4 (dev builds only), so its old account-only case moved to the guest-allowed list. 17
    + 17 tests.
- [X] T027 `lib/app/router/catalogue_routes.dart` (RT §1, R12): `CatalogueRoutes.exploreChildren()`
  returns the sub-routes plugged into the Explore branch's root `GoRoute.routes` in
  `lib/app/router/app_router.dart`, next to the dev tab sub-routes.
  - `field/:fieldId` uses the branch navigator.
  - `universities`, `university/:universityId` (child `programmes`) and
    `programme/:programmeId` (child `apply`) use `parentNavigatorKey: AppRouter.rootNavigatorKey`.
  - Each builder parses its ids (non-positive or non-integer → that page's not-found state, via
    an `int?` param) and reads `level`, `focus` and `university`.
  - Until a story writes its page, each builder returns a private `_PendingPage` (an empty
    `SizedBox`).
  - Add `/notifications` as a top-level root route the same way.

  Test `test/app/router/catalogue_routes_test.dart`, on a real `AppRouter.create` with a fake
  `AuthBloc`:
  - RT §4 cases 7, 8 and 9 (go builds the parents; back from U.7 lands on Explore; P.2 pushed
    from P.1 shows on top);
  - a guest may open every route except Apply (Apply goes to Sign in with `from`);
  - `/explore/university/abc` reaches the university builder with a null id, not
    `NotFoundPage`.
  - Done 2026-11-07. Changes: the placeholder is a public `CataloguePendingPage` marked
    `@visibleForTesting`, not a private `_PendingPage`. It holds the values its route parsed, so the
    tests can check them. `/notifications` comes from `CatalogueRoutes.rootRoutes()`. A link to P.2
    with `?level=` builds U.7 under it with the same query (go_router), so U.7 starts on that level
    too. 19 tests.
- [X] T028 [P] `features/catalogue/presentation/widgets/catalogue_text.dart` (R16): pure
  helpers on `AppLocalizations` and `Locale`.
  - `formatCount(int)` → "2,565" in both languages.
  - `durationText(l10n, ProgrammeDuration)`: `DurationYears` → `l10n.durationYears(n)` with a
    Western-digit number, `.0` dropped; `DurationText` → LTR-isolated as sent.
  - `feeText(l10n, fee)` / `feeFromText` → LTR-isolated inside the localized frame.
  - `levelName(Level, Locale)`.
  - `scholarshipText(l10n, Scholarship)` → the text, else "{n}% scholarship".

  Test `test/features/catalogue/presentation/widgets/catalogue_text_test.dart` in EN and AR.
  - Done 2026-11-07. A `CatalogueText` class. Scholarship text is first-strong isolated, since it
    can be in either script. 10 tests.
- [X] T029 [P] `features/catalogue/presentation/widgets/catalogue_status_view.dart`: maps a
  screen's status to the shared states, with no "Open Saved" (FR-036):
  - loading → the caller's skeleton built from `AppShimmer` / `AppSkeletonCard`;
  - offline → `AppOfflineState` with `catalogueOffline*` copy and "Try again";
  - failure → `AppErrorState` with the failure's localized message (003's
    `failure_message_mapper`) and "Try again".

  Also `features/catalogue/presentation/widgets/not_found_view.dart`: U.10's layout,
  parameterised for university or programme copy (FR-024), with "Browse universities" (`go`
  universities) and "Back to Explore" (`go` explore).

  Tests: each status renders its widget; "Try again" calls back once; not found's actions
  navigate (a mock `GoRouter`); EN/AR at 1.3.
  - Done 2026-11-07. Changes (Maro, 2026-11-07; SC-C §4 updated): the error body is the screen's own
    (`fieldLoadErrorBody`, …), and `failureMessage` is used only when a screen has none; the title
    is `catalogueErrorTitle` unless the screen has its own. "Try again" comes through a new optional
    `retryLabel` on `AppErrorState` and `AppOfflineState` (2 new tests there). The view has named
    constructors (`.loading`, `.offline`, `.failure`) instead of taking a status type, because the
    screen states arrive with the stories. A shared `CatalogueStateLayout` places the states: at the
    top, inside the margins, scrolling at 1.3. `NotFoundView` shows building-2 for a university and
    graduation-cap for a programme. 4 + 4 tests.

**Checkpoint**: domain and data complete and tested; routes exist with pending pages; no screen
yet.

---

## Phase 3: User Story 1 — Browse the universities (Priority: P1) 🎯 MVP

**Goal**: Explore shows the real universities (carousel, "See all"), and the Universities list
(U.4) shows them all, with loading, error, offline, empty and pull to refresh.

**Independent Test**: on a dev build, open Explore: placeholders, then universities; "See all"
opens U.4 with its count; airplane mode + pull shows U.9; "Try again" brings them back
(spec US1).

- [X] T030 [US1] `features/catalogue/presentation/bloc/explore_cubit.dart` + `explore_state.dart`
  (DM §5). The state is `status`, `overview` and `levelId` (always null until T041).
  - `load()` reads connectivity through 003's `GetConnectivityStatusUseCase`. Offline →
    `offline`; otherwise `GetExploreOverviewUseCase`; a `NetworkFailure` → `offline`; any other
    failure → `failure`.
  - `refresh()` keeps `success` content while reloading with `refresh: true`. On failure it keeps
    the content and sets `refreshFailure`: the page shows `OfflineBanner` when offline, else an
    `AppBanner` error line above the content (spec Edge Cases: what is on screen stays).
  - A second `load()` while loading is ignored.
  - Register the factory in T025's file.

  Test `test/features/catalogue/presentation/bloc/explore_cubit_test.dart`: online success,
  offline, network failure → offline, server failure → failure, refresh success, refresh failure
  keeps content, double load.
  - Done 2026-11-07. `ExploreState` adds `failure` and `refreshFailure`; the statuses are a shared
    `CatalogueStatus` enum (`catalogue_status.dart`) that T034 uses too. One `_busy` flag guards
    both methods, so a `refresh()` during `load()` is ignored as well. `refresh()` returns its
    future for `RefreshIndicator`; when there is no content yet it reloads in place (no skeleton).
    Offline reads as `Failure.network()` with no request sent. The factory's DI test now needs 003's
    `registerConnectivityDependencies`. 16 tests.
- [X] T031 [P] [US1] `features/catalogue/presentation/widgets/explore_header.dart`: the APPLYUNI
  logo, `AppLanguagePill` and the bell (`nav_bell_button`, **no badge**: FR-031). It takes
  `onLanguage` and `onBell` callbacks, wired in T067 and T064. Test: labels, 48 × 48 targets,
  mirrored in AR.
  - Done 2026-11-07. Changes (Maro, 2026-11-07): `ExploreHeader` is a thin wrapper over 002's
    `AppAppBar.root`, which already draws the logo, the pill and the bell (no dot here); it also
    holds U.1's title, sub-line and the search field, through a new optional `bottom` slot on
    `AppAppBar.root` and `.back` (SC-C §4; 5 tests, 2 gallery entries). The pill's text is a new key,
    `exploreLanguageToggle` ("EN · ع" in both files; ARB parity's same-on-purpose list and the
    strings-for-review list updated). 5 tests.
- [X] T032 [P] [US1] `features/catalogue/presentation/widgets/universities_carousel.dart`: the
  "Universities" heading, "See all {count}", and a horizontal list of the first universities in
  catalogue order. The first is `AppUniversityCard.full` (photo, logo, name, location, the three
  stats, each left out when null); the rest are `.compact` with "from {fee} / year" or no fee
  line. Names go through `isolate()`. Test: missing photo/logo → placeholder; null stats left
  out; tap callbacks carry the id; AR scrolls from the start edge.
  - Done 2026-11-07. Changes (Maro, 2026-11-07): every card is `AppUniversityCard.compact`, as the
    frame draws them, so the "null stats" case moved to the featured card on U.4 (T035). It shows
    the first 10 (`maxCards`); "See all" counts them all and is `AppTextLink` (15/700, where the
    frame has 14/600). Maro kept both, end of Phase 3. `AppUniversityCard` gained its missing-data variants: no fee line, no
    country line, 0–3 stats (SC-C §4; 5 tests, 3 gallery entries). Images go through a small
    `CatalogueImages.of(Uri?)`. 7 tests.
- [X] T033 [US1] `features/catalogue/presentation/pages/explore_page.dart` (U.1 without chips and
  fields yet; T042 adds them):
  - `AppAppBar.root` area with `ExploreHeader`, "Find your programme" and its sub-line;
  - the search entry (`AppSearchField`, entry mode; wired in T037);
  - the carousel;
  - U.8 skeleton while loading, `CatalogueStatusView` for offline/error, `OfflineBanner` over
    loaded content, `RefreshIndicator`;
  - the dev entry at the end of the scroll when `devEntry` is non-null (RT §5).

  In `lib/app/router/app_router.dart`, the Explore branch builder becomes
  `CatalogueRoutes.explorePage(devEntry:)`, which provides `ExploreCubit` (the getIt call site).
  `TabRootPage` keeps the other tabs, and its Explore branch and doc comment are updated. A
  university tap pushes `universityLocation(id)`; "See all" pushes `universitiesLocation()`.

  Test `test/features/catalogue/presentation/pages/explore_page_test.dart` (PTS: loading,
  success, offline, error, refresh, dev entry only when given). Update
  `test/app/router/tab_placeholder_page_test.dart` / `shell_navigation_test.dart` for Explore's
  new root.
  - Done 2026-11-07. The header and search scroll with the content, as the frame's page does. The
    search entry and the header's pill and bell are no-ops until T037, T067 and T064. A new
    `PushOnce` mixin stops a double tap from stacking a screen twice (catalogue-routing §1,
    "Duplicate taps"). The pull error line shows `failureMessage(refreshFailure)`; the banner line
    is a shared `CatalogueBanners`, which U.4 uses too. `CatalogueStatusView` offline takes the
    screen's own `title`, and an `embedded` flag for a page that already scrolls;
    `CatalogueStateLayout` now always scrolls, so a short state still takes the pull (4 tests).
    `TabRootPage` asserts it never builds Explore. Tests that land on Explore use a new
    `test/helpers/fake_explore.dart` (a loaded mock cubit, no server); 13 router, shell, audit and
    harness files register it, 7 now expect `ExplorePage` at `/explore`, and
    `guest_tab_prompt_test` checks `TabRootPage`'s assert instead of an Explore placeholder
    (`tab_placeholder_page_test` still tests the placeholder for every tab, so it didn't change).
    The tap-target audit also steps horizontal scrollers, so the carousel's later cards are
    measured. 23 tests.
- [X] T034 [US1] `features/catalogue/presentation/bloc/universities_bloc.dart` + events + state
  (DM §5), with `Started` and `Refreshed` for now (search events come in T036). State: `status`,
  `all`, `query` (''), `matches` (= `all`), `others` ([]); `empty` when the list is empty. Test
  `test/features/catalogue/presentation/bloc/universities_bloc_test.dart`: success, empty,
  offline, failure, refresh.
  - Done 2026-11-07. `Started` is `droppable()` (a second one while loading is dropped) and
    `Refreshed` is `sequential()`, with one `_busy` flag between them. `Refreshed` carries an
    optional `Completer` that completes when the reload ends, for `RefreshIndicator`. A refresh
    that comes back empty shows U.11. The state's `toString` hides the query (FR-040). 16 tests.
- [X] T035 [US1] `features/catalogue/presentation/pages/universities_page.dart` (U.4, U.8, U.9,
  U.11):
  - `AppAppBar.back` with "Universities" and the count at the end;
  - the search field (live mode, wired in T037);
  - the count line: `universitiesCountIn` when every university shares one country, else
    `universitiesCount`;
  - the featured card, then rows (`AppListCard` of `AppListRow`: logo, name, "{location} · from
    {fee} / year", chevron);
  - empty → U.11 with pull to refresh still working.

  Replace the `universities` pending page in `catalogue_routes.dart` (it provides
  `UniversitiesBloc`). A row tap pushes `universityLocation(id, levelId:)` with the received
  level. Test `test/features/catalogue/presentation/pages/universities_page_test.dart` (PTS).
  - Done 2026-11-07. The header stays put and the list scrolls under it, as U.4 draws. The header
    count shows once loaded (0 on U.11). The featured card's line is the location, or the country
    when there is none (24 of 28 send "Malaysia" as the location); a row's line is
    "{location} · from {fee} / year", either part left out when null. Counts use
    `CatalogueText.formatCount` ("13,000"). Error and offline follow U.9:
    `universitiesLoadErrorTitle` with `exploreLoadErrorBody` (Maro kept it, end of Phase 3). U.11's Refresh runs the same reload
    as a pull, with its indicator. `?focus=1` sets `autofocus`; the search field is a no-op until
    T037. Back goes to Explore when there is nothing to pop. The route is on the root navigator,
    outside the shell, so it provides its own `ConnectivityCubit`, as the auth routes do. The
    list body is `UniversitiesListView`. `catalogue_routes_test` checks the page and its
    `Started`. 23 tests (Explore's page test has 23 too, each with an airplane-mode case: the
    banner over U.9, as the frame draws it).
  - Emulator check, 2026-11-07 (dev flavor, guest, dev server): Explore loads the real
    universities with their photos and logos; "See all 28" opens U.4 with "28 universities in
    Malaysia" and the featured card showing only the stats IMU has; a pull in airplane mode keeps
    the list under the banner; a cold start offline shows U.9 under the banner; "Try again" back
    online loads them; U.4 mirrors in Arabic. It found one bug in 005's `AppSearchField`: in live
    mode the theme's 52 field height stacked inside the box, so the field was 54 tall with its text
    at the top. The decoration now has loose constraints (SC-C §1; 1 test, which fails without the
    fix).
  - For T036/T037: `success` with no `matches` falls through to U.11 today. Once the query exists,
    that case must show U.6 (no results), not "No universities yet".

**Checkpoint**: US1 independently testable (quickstart §3.1, first half).

---

## Phase 4: User Story 2 — Search universities by name (Priority: P1)

**Goal**: live search on U.4 with matches, then "Other universities"; no match → U.6; Explore's
field opens U.4 focused.

**Independent Test**: "apu" → one result and the rest; "oxford" → U.6 → "Clear search" → all; an
Arabic name in the EN app matches (spec US2).

- [X] T036 [US2] Extend `UniversitiesBloc` (R11):
  - `QueryChanged(text)` with `debounce(250 ms)` (T006): filters with `UniversitySearch.split`
    on `all` and leaves `status` alone;
  - `Cleared` resets the query;
  - `Refreshed` re-applies the current query to the new list;
  - the state's `toString` omits `query` (FR-040).

  Extend the bloc test: debounce (three fast events → one result, the last); latest wins;
  matches and others; no match; clear; refresh keeps the query; `toString` lacks the text.
  - Done 2026-11-08. `QueryChanged` and `Cleared` are in `universities_event.dart`, with
    `searchDebounce` = 250 ms on the bloc. Changes from the task text:
    - `Cleared` applies at once, with no debounce.
    - A text still waiting in the debounce when `Cleared` (or a newer text) arrives is dropped.
      `onEvent` notes the latest search event, and `_onQueryChanged` applies its text only if
      it is that event. Without this, "Clear search" tapped within 250 ms of typing would be
      undone. The test fails without the guard.
    - The event's `toString` hides the text too (`queryChanged(hidden|empty)`). The state's
      already did (T035).
    - A text typed while the list loads is applied when the list arrives (`_withList` splits
      with `state.query`).
    28 bloc tests; the new ones also cover an Arabic folded query (`[apu, arabic]`: the APU
    sample's name is "جامعة APU").
- [X] T037 [US2] Wire search in `universities_page.dart`:
  - live `AppSearchField`, with `autofocus` when `focus=1`;
  - "{n} result(s) for '{text}'" (text LTR-isolated);
  - matches first, then the "Other universities" heading and the rest (U.5);
  - no match → U.6 (`AppEmptyState` with the typed text and "Clear search");
  - × and "Clear search" dispatch `Cleared` and empty the field.

  In `explore_page.dart`, the entry pushes `universitiesLocation(focus: true, levelId:)`.
  Opening a university and coming back keeps the text, results and scroll (the bloc lives with
  the route; the list keeps a `PageStorageKey`).

  Extend the page test: U.5, U.6, clear both ways, focus on open, state kept after push/pop.
  Add `test/features/catalogue/search_flow_test.dart` driving Explore → U.4 → type → open → back
  on the fake HTTP adapter.
  - Done 2026-11-08. Maro's decisions (2026-11-08):
    - U.6's second button, "Browse by field", goes back to Explore (`context.go(explorePath)`),
      where the field tiles are. It reuses `exploreBrowseByField`, so there are no new strings.
    - U.5 is laid out like U.4: the first match as the featured card, the other matches as
      rows, then "Other universities" with the rest as rows.
    - The typed text in "{n} results for “{text}”" and in U.6's title is wrapped in `isolate()`
      (first-strong), not an LTR isolate, so an Arabic query reads right-to-left.
  - Other changes from the task text:
    - An emptied field (backspace or the ×) dispatches `Cleared`; the × calls `onChanged('')`.
    - The page seeds its controller from the bloc's query.
    - `UniversitiesListView` takes `others` and `searchLine`.
  - Tests: 37 in the Universities page test (adds long-text U.5/U.6 at 360×640 @1.3 in en and
    ar), 24 in Explore's. `search_flow_test` (3 tests) runs the real catalogue DI over the
    fixtures and also checks Universities is requested once (the session cache Explore filled).
  - Emulator check, 2026-11-08 (dev flavor, guest, dev server, Arabic):
    - Explore's entry opens U.4 focused with the keyboard up.
    - "apu" shows one result, the featured APU card and "جامعات أخرى".
    - Opening it and coming back keeps "apu" and the results.
    - "oxford" shows U.6 with «oxford» kept in its own direction.
    - "Clear search" brings back all 28 with the field empty; "Browse by field" lands on
      Explore.

**Checkpoint**: US1 + US2 testable (quickstart §3.3).

---

## Phase 5: User Story 3 — Browse by field and level (Priority: P1)

**Goal**: level chips and field tiles on Explore; U.2 field results with counts, 2 programmes per
card, "+ {n} more" expanding in place; U.3 no results; the level carries back to Explore.

**Independent Test**: Diploma → "Accounting, banking, finance" → universities with Diploma
programmes; a level with none → U.3; "Show all…" → every level; back → Explore keeps the level
(spec US3).

- [X] T038 [P] [US3] `features/catalogue/presentation/widgets/field_icons.dart` (R5):
  `IconData fieldIcon(String key)` with the keyword table, first match wins, `bookOpen`
  otherwise. Test one key per row, plus "Buissness administration" → briefcase and an unknown
  key → book-open.
  - Done 2026-11-08. A keyword matches only at the start of a word, never inside one (`bio`
    matches "Biomedical" but not "symbiotic"). The rows are ordered so the
    specific fields win: `non-` first (book-open), then finance before business (so "banking,
    finance" isn't a briefcase), architecture, computing and tourism before business and
    engineering, medicine before science. 19 tests, including the full map of all 40 captured
    field keys (the `departments` fixture, grouped as the app groups it).
- [X] T039 [P] [US3] `features/catalogue/presentation/widgets/level_chip_row.dart`: a horizontal
  `AppChip.md` row of the visible levels with localized names. Tapping the chosen chip clears
  it (`onChanged(null)`); one chip at most is chosen. Test: selection, clearing, AR order from the
  start edge, semantics "selected".
  - Done 2026-11-08. `LevelChipRow` takes `inHeader`: true draws `AppChip.sm`, the U.2 export's
    36-tall chips (their hit area is still 48), and false keeps `.md` for U.1. Chips are keyed
    `level-{id}`, with names from `CatalogueText.levelName`. 5 tests.
- [X] T040 [P] [US3] `features/catalogue/presentation/widgets/field_grid.dart`: "Browse by field"
  with `exploreProgrammeCount` at the end and a two-column grid of `AppFieldTile` (icon from
  `fieldIcon`, `displayName` unchanged in both languages). Test: 40 tiles with long names at 1.3
  in EN and AR without overflow; a tap carries the field id.
  - Done 2026-11-08. The count is `programmeCount` with the number formatted by `NumberFormat('en')`.
    Field names are wrapped in `isolate()`, so an English name reads correctly in Arabic. Rows use
    `IntrinsicHeight`, so the two tiles in a row match heights at 1.3. 4 tests (40 tiles at three
    sizes in en and ar).
- [X] T041 [US3] `ExploreCubit.selectLevel(int?)` and `applyReturnedLevel(int?)` (from U.2's pop
  result); the count is `programmesPerLevel[levelId]` or `totalProgrammes` (FR-012). An unknown
  or hidden id → null. Extend the cubit test.
  - Done 2026-11-08. `selectLevel` emits only when the visible level changes. `applyReturnedLevel`
    is `selectLevel`. A pull to refresh that no longer lists the chosen level drops it to null.
    22 cubit tests (6 new).
- [X] T042 [US3] Add the chips and field grid to `explore_page.dart` (U.1 complete). A field tap
  pushes `fieldLocation(field.id, levelId:)` and awaits `int?`, then calls `applyReturnedLevel`.
  Extend the page test: chips in study order with Arabic names in AR; the count follows the
  level; the pop result applies.
  - Done 2026-11-08. Maro's decision (2026-11-08): Explore shows all 40 field tiles, then the
    universities carousel (as the spec), not a short grid with "See all".
  - Other changes from the task text:
    - The field tap uses the new `pushOnceForResult`.
    - **Phase 4 bug fixed:** `PushOnce` stayed locked when a `go` dropped the pushed screen,
      because go_router completes a push only on a pop. After U.6's "Browse by field", Explore's
      search entry no longer opened anything. The lock is now also released when the route
      returns to where the push started after leaving it. The location is read from
      `router.state.uri`, because the delegate's stays on the base route during pushes.
      `search_flow_test` has a test that fails without the fix. The same fix makes a tab re-tap
      from U.2 safe: no result comes back, so Explore keeps its level.
    - The dev entry is now below the fold on Explore, so `dev_routes_factory_test` and
      `responsive_layout_test` scroll to it.
  - Tests: 31 in Explore's page test (7 new: section order, Arabic chips, a chip tap, the count
    follows the level, a pop with 5 and with none, a `go` with no result and then reopening, a
    double tap).
- [X] T043 [US3] `features/catalogue/presentation/bloc/field_results_cubit.dart` + state (DM §5):
  - `load(fieldId, levelId)` → `GetFieldResultsUseCase`; `Right(null)` → `status: unknownField`;
    zero groups → `empty`;
  - `selectLevel`;
  - `expand(universityId)` adds to `expanded`, which survives `selectLevel` only for the same
    level;
  - `retry`, `refresh`, and offline handling as in T030.

  Test: success, empty with and without a level, unknown field, level change, expand,
  offline, failure, refresh.
  - Done 2026-11-08. Changes from the task text:
    - The state also holds `levels`. The cubit reads them and the field's name from the overview
      (`GetExploreOverviewUseCase`, the session cache) before the results, so the header shows at
      once.
    - An unknown field uses `notFound`, not `unknownField`.
    - `load` sets `levelId` from the route before anything loads.
    - A generation counter drops replies for an older load or level, so the last level chosen
      wins.
    - `selectLevel` to the shown level is a no-op, which keeps `expanded`.
    - `refresh` keeps the results and open cards when it fails (`refreshFailure`).
    - Registered as a factory in `catalogue_dependencies.dart`.
  - Data-model §5 amended. 25 tests, including the race (checked by mutation) and leaving while
    loading.
- [X] T044 [P] [US3] `features/catalogue/presentation/widgets/programme_row.dart` (name;
  "{duration} · {intakes}", either left out when missing; fee at the end, LTR) and
  `features/catalogue/presentation/widgets/field_university_card.dart`:
  - header: logo, name, location and a chevron; with `listed == null`, name only, no chevron,
    not tappable (FR-003);
  - the first 2 programme rows;
  - "+ {n} more {level} programmes", or the no-level form, which calls `onExpand`;
  - when expanded, every row and no "+ more".

  Tests: the unlisted header; a card with 1, 2 and 7 programmes; expanded; long names at 1.3 in
  EN and AR.
  - Done 2026-11-08. Changes from the task text:
    - `ProgrammeRow` is a static builder (`ProgrammeRow.of`) returning an `AppListRow`, not a
      widget, because `AppListCard` takes only `AppListRow`s.
    - The whole detail line is one LTR isolate, with the intakes in their own isolate inside it.
      The fee uses `AppRowTrailing.price`.
    - An unlisted university keeps the placeholder logo, so its header lines up with the others
      (Maro, 2026-11-08).
  - 12 tests in `field_university_card_test.dart`. They also cover a duration or intakes alone,
    and a programme with nothing optional.
- [X] T045 [US3] `features/catalogue/presentation/pages/field_results_page.dart` (U.2, U.3, U.8
  skeleton, U.12, U.13):
  - `AppAppBar.back` with the field name and the level chip row;
  - the count line ("{n} universities offer a {level} in this field", or the no-level form);
  - the cards.
  - U.3 with a level: "Show all {field} programmes" calls `selectLevel(null)`, and "Keep {level},
    change field" pops with the level.
  - U.3 without a level: "No {field} programmes yet" and "Change field" (pop).
  - `unknownField` replaces the route with Explore (`go`).
  - A `PopScope` makes back, the app bar and every exit `pop<int?>(levelId)` (RT §1).
  - "Ask a counsellor" is not shown.
  - A university header pushes `universityLocation(id, levelId:)`; a programme pushes
    `programmeLocation(id, levelId:)`.

  Replace the `field` pending page (it provides `FieldResultsCubit`). Test
  `test/features/catalogue/presentation/pages/field_results_page_test.dart` (PTS, plus: U.3 both
  forms; expanded cards kept after push/pop; the pop result on system back, the app bar and
  "Keep…"). Router test: RT §4 case 10 in `catalogue_routes_test.dart`.
  - Done 2026-11-08. Maro's decision (2026-11-08): `PopScope(canPop: false)` as planned, which
    turns off the iOS edge swipe on U.2 (accepted).
  - Changes from the task text:
    - `AppAppBar.back` gains `bottomFullWidth`, so the chips span the header edge to edge with
      the U.2 export's padding. U.2's chips are `AppChip.sm`. Both approved by Maro
      (2026-11-08). There is a gallery specimen, and shared-components §4 is amended.
    - The list is `FieldResultsList`, with a `PageStorageKey`.
    - The audit scanner (`test/audit/tap_target_scan.dart`) now matches a horizontal scroller by
      whether its clip lies inside the viewport vertically. Before, a scroller partly above the
      top of the screen wasn't matched.
  - Tests:
    - 24 page tests: PTS 1–4, both U.3 forms, expanded cards and scroll kept after a push and
      pop, the pop result on system back, the app bar, "Keep…" and back while loading.
    - 24 router tests: case 10 (system back, the app bar and "Keep" → `applyReturnedLevel(5)`; a
      tab re-tap returns nothing and the field opens again), plus `/explore/field/abc` →
      `load(0, null)`.
  - Gates: 4,579 tests and 8 goldens pass; analyze, format and tokens are clean; coverage is
    97.2% (domain + data) and 100% (blocs).
  - Emulator check, 2026-11-08 (dev flavor, guest, dev server, Arabic):
    - Accounting with no level: 24 universities.
    - Diploma then Bachelor tapped while loading: Bachelor's 23 are shown.
    - The app bar's back gives Explore Bachelor (1,125); system back gives Diploma.
    - Biomedical at Certificate shows U.3. "Keep" gives Explore Certificate; "Show all" gives
      14 universities across every level.
    - "+ 10 more" expands INTI's card, and it stays expanded after opening a programme (still
      the black placeholder until T054, Phase 7) and coming back.
    - A tab re-tap from U.2 leaves Explore on its level, and a field opens again.
    - U.6's "Browse by field", then the search entry, opens U.4.
  - English pass, 2026-11-08 (fresh guest; the Explore language pill is US10, Phase 12, so the
    app data was cleared to start in the device's English):
    - Diploma shows 386 programmes; Accounting shows "18 universities offer a Diploma in this
      field" with "+ 2 more Diploma programmes".
    - A card expanded and the list scrolled are both unchanged after opening a university and
      coming back.
    - Explore to a programme takes 3 taps (SC-003: 4 or fewer).
    - Engineering with no level wasn't timed reliably:
      - The first cold load landed between 4.8 and 6.8 s (UI dumps take 2 s each).
      - A screenshot poll on a second cold session settled at 1.65 s, but it may have caught a
        still placeholder.
      - The emulator then exited. R6's 3–3.5 s is left for quickstart §3.2's device check.

**Checkpoint**: US1–US3 testable (quickstart §3.2).

---

## Phase 6: User Story 4 — Read a university's details (Priority: P1)

**Goal**: U.7 with header, tiles, description, a Programmes section with a level sheet and the
first 3, "See every programme"; P.2 paged list with level chips; P.3; all states.

**Independent Test**: open APU → details with nothing empty; change the section's level; open a
programme; P.2 with a level of none → P.3 (spec US4).

- [X] T046 [US4] `features/catalogue/presentation/bloc/university_details_cubit.dart` + state
  (DM §5).
  - `load(universityId?, levelId?)`: a null id → `notFound`.
  - It emits the header as soon as the cached university is known (FR-017: `status: success`
    with `section.status: loading`), then the section from `GetUniversityDetailsUseCase`.
    `UniversityNotFound` → `notFound`.
  - `selectLevel(int?)` reloads only the section; total 0 → `section.status: empty`.
  - `retry` and `refresh`.

  Test: header first, then section; fallback start level; not found (null id, unknown id);
  level with none; offline and failure for the header and for the section separately.
  - Done 2026-11-08.
  - Changes from the task text:
    - The cubit also takes `GetUniversityProgrammesUseCase`, `GetExploreOverviewUseCase` and
      `GetConnectivityStatusUseCase`:
      - the first section load goes through `GetUniversityDetailsUseCase`, which carries
        FR-016's fallback to every level;
      - a level picked afterwards is the student's, so `selectLevel` reads its page directly,
        with no fallback (none at it → `section.status: empty`);
      - the visible levels for the level sheet load beside the rest and never hold the screen
        up.
    - Until the section has loaded once, `retry` tries the level passed along again, with its
      fallback.
    - Generation counters drop stale replies, for example a level picked while another is
      loading.
    - Offline with the university known: the header stays and only the section is offline.
      With nothing known, the whole screen is offline (U.16).
  - Tests: 27 cubit tests (header first, then the section; the fallback level; not found for a
    null id, an unknown id, and an id the details call no longer finds; a level with none;
    offline and failure for the header and for the section separately; retry; refresh keeps
    content on failure; stale replies dropped).
- [X] T047 [P] [US4] `features/catalogue/presentation/widgets/university_header.dart` (logo,
  isolated name, location; shared with P.2's header in a compact size) and
  `features/catalogue/presentation/widgets/programmes_section.dart`:
  - "Programmes" with the level selector button (level name or "All levels", chevron-down),
    which opens `showAppPickerSheet` with "All levels" plus the visible levels;
  - the first 3 as `AppListRow`s ("{duration} · {fee} / year");
  - "See every programme at this university";
  - the empty line ("none at this level") with "Show all levels";
  - section placeholders.

  Tests: the sheet opens with the current level selected and applies the tap; 0, 1 and 3 rows;
  empty; loading.
  - Done 2026-11-08. Maro's decisions (2026-11-08): the empty line reuses P.3's strings
    (`programmesNoneAtLevelTitle`, `programmesShowAll`), and "See every programme" is drawn as
    P.10's row, in a shared widget (`EveryProgrammeLink`).
  - Changes from the task text:
    - The level selector is a new shared `AppDropdownButton` (the outlined pill with a
      chevron), with a gallery specimen. Maro approved it for core (2026-11-09).
    - The pill sits at the end edge of the "Programmes" row, as drawn. The emulator check found
      it centred in the free space; it is now `Align(centerEnd)`, with a test in en and ar.
    - The section has its own offline and error lines with "Try again", under a header that
      stays. No frame draws them; Maro approved them as drawn (2026-11-09, plan Complexity
      Tracking).
    - Rows are `ProgrammeRow`s, shared with P.2. Placeholders reuse `ProgrammeRowsSkeleton`.
    - P.2's compact header doesn't reuse `UniversityHeader`. It is built from
      `AppAppBar.back`'s new `subtitle` and `logo`, with the new `AppLogoTile` (`.header` 56,
      `.bar` 36), as Maro chose (2026-11-08). shared-components is amended.
  - Tests: 17 section tests (the sheet opens on the current level and applies the tap; 0, 1 and
    3 rows; empty; loading; the offline and error lines; the pill on the end edge in en and
    ar); 4 header and link tests; 5 `AppLogoTile` tests; 4 `AppDropdownButton` tests.
- [X] T048 [US4] `features/catalogue/presentation/pages/university_details_page.dart` (U.7, U.10
  via `NotFoundView`, U.14, U.15, U.16):
  - `AppAppBar.hero` with the photo (placeholder when missing), heart and share hidden
    (FR-018);
  - the header;
  - `AppStatTile`s for Fees from / Students / Programmes, each left out when null, the rest
    closing up;
  - the description with "Read more" when present (hidden today);
  - the section.

  Programme taps push `programmeLocation(id, levelId: section level)`. "See every programme"
  pushes `universityProgrammesLocation(id, levelId: section level)`. Replace the `university`
  pending page. Test (PTS, plus: the header shows before the section; a description of 600
  characters expands at 1.3; every stat missing).
  - Done 2026-11-08.
  - Changes from the task text:
    - The view is split into `UniversityDetailsView`, `UniversityStatTiles`,
      `UniversityDescription` and `UniversityDetailsSkeleton` (the ~300-line rule).
    - The stat tiles that are present are packed from the start edge, each a third of the row,
      rather than widening to share it. Approved by Maro (2026-11-09).
    - `AppStatTile`'s label (shared) now wraps at spaces to two lines, then an ellipsis. A
      single word wider than the tile is drawn just small enough to fit whole, through a new
      internal `WordFit` that works under `IntrinsicHeight`. Maro chose this (2026-11-09) after
      the emulator showed "Programm…" at 1.3, and a probe showed plain wrapping splits the word
      ("Programm / es").
    - A university with no programmes at any level hides the Programmes section (approved by
      Maro, 2026-11-09).
    - U.14's placeholders take four new tokens: `skeletonBarHeading`, `skeletonBarSection`,
      `skeletonBarLine` and `skeletonPillWidth`.
    - With the university unknown, offline, failure and not found use `AppAppBar.modal`
      ("University") over the state.
    - Back pops, or goes to Explore when there's nothing to pop (a deep link).
  - Tests: 27 page tests: PTS 1–4, the header before the section, a 600-character description
    expanding at 1.3, every stat missing, the taps carrying the section's level, pull to
    refresh, the section offline under a header that stays, a double tap pushing once, and
    back.
    `app_stat_tile_test.dart` gains 3 tests (a label past two lines ends in an ellipsis; at 360
    × 640 @1.3, "Programmes" in a third is drawn smaller, whole, on one line, and "الرسوم تبدأ من"
    wraps at the space at full size). The new `word_fit_test.dart` has 3 (untouched when it
    fits; scaled, whole; dry layout and intrinsic height match). Router tests: RT §4 cases 7–9 and the bad-id cases
    in `catalogue_routes_test.dart` (24 pass). `search_flow_test.dart` now expects U.7.
- [X] T049 [US4] `features/catalogue/presentation/bloc/university_programmes_bloc.dart` + events
  + state (R9, DM §5):
  - `Started(universityId, levelId)`, `LevelChanged`, `NextPageRequested` with `droppable()`,
    `Refreshed`;
  - pages through `GetUniversityProgrammesUseCase`; the end at `page == lastPage` or an empty
    page;
  - a failed next page keeps the items and sets `nextPageStatus: failure`;
  - the first page: empty → `empty`, offline and failure as T030;
  - the header from `GetUniversitiesUseCase`'s cached list, or not found.

  Test: 3 pages to the end; an empty page ends it; next page dropped while busy; a next-page
  failure, then retry; level change resets; refresh; not found.
  - Done 2026-11-08.
  - Changes from the task text:
    - Two more events:
      - `Retried`, for P.8 and P.9's "Try again";
      - `LevelsLoaded`, internal, so the visible levels land after their handler has ended
        (a bloc can't emit from an unawaited future).
    - `NextPageRequested(retry: true)` is the next-page "Try again". Scrolling never asks again
      after a failure.
    - The fallback to every level runs only on `Started`, like U.7.
    - Generation counters drop a page that lands after the level has changed.
    - The state's `reset`, `withFirstPage` and `withFailure` builders keep the bloc under 300
      lines.
  - Tests: 22 bloc tests (3 pages to the end; an empty page ends it; a next page dropped while
    busy; a next-page failure, then retry; a level change resets; a stale page dropped; refresh,
    including a failure that keeps content; not found for a null id and an unknown id; the
    fallback). A mutation check confirmed the generation guard is tested.
- [X] T050 [US4] `features/catalogue/presentation/pages/university_programmes_page.dart` (P.2,
  P.3, P.7, P.8, P.9):
  - `AppAppBar.back` with the compact university header (logo, name, programme count) and level
    chips;
  - the count line and fees note;
  - `AppListCard` rows;
  - the next page is requested when within one viewport of the end, with a bottom loader or a
    "Try again" row;
  - P.3 "No {level} programmes here yet" with "Show all programmes" (no "Ask a counsellor").

  A row pushes `programmeLocation(id, levelId: current level)`. Replace the
  `universityProgrammes` pending page. Test (PTS, plus: scrolling loads page 2 once; the
  next-page error row; P.3).
  - Done 2026-11-08. Maro's decision (2026-11-08): the header shows the university's own
    `programmeCount`, which doesn't follow the chips. R9 is amended.
  - Changes from the task text:
    - P.2's chips are `AppChip.sm` (the `LevelChipRow` in the header), like U.2.
    - The list is `UniversityProgrammesList`, with `UniversityProgrammesSkeleton` for P.7.
    - The next-page trigger also listens to `ScrollMetricsNotification`. The programmes are
      one card, so until the end is laid out the list only estimates its length, and a scroll
      listener alone missed it.
    - The next-page "Try again" row (line and outline button) has no frame; Maro approved it as
      drawn (2026-11-09).
  - Tests: 23 page tests: PTS 1–4; scrolling loads page 2 exactly once (with the real bloc); the
    loader; the next-page error row and its retry; P.3 and "Show all programmes"; the count line
    with and without a level; no catalogue count (the name alone); a list too short to scroll
    asking itself; the last page asking for nothing; a chip changing and clearing the level; pull
    to refresh; not found.
  - Gates (2026-11-09, after the pill fix and the `AppStatTile` label change): 4,714 tests and 8
    goldens pass; analyze (strict),
    format and tokens are clean; coverage is 97.5% (domain + data) and 99.4% (blocs). The run
    before the pill fix had one failure, in `search_flow_test.dart` ("back keeps the search"),
    which still expected the pending page. It now expects U.7 and passes.
  - Emulator check, 2026-11-08 (dev flavor, guest, dev server), English:
    - U.7 APU: the hero, header and tiles (7000 / 423 / 97), the Diploma section with 3 rows,
      then "See every programme".
    - At font scale 1.3 nothing overflows, but the shared `AppStatTile` label is cut to
      "Programm…".
    - The level sheet shows All levels plus 7 levels.
    - Doctor shows the empty line; "Show all programmes" goes back to All levels.
    - P.2's header reads "جامعة APU · 97 programmes" with the chips, and it pages to the end
      (the last PhD rows, then the fees note). The name shows in Arabic in English too, because
      the server sends one name per university, as it is (`University.name`).
    - Bachelor shows "49 Bachelor programmes", with the header still at 97.
    - Doctor shows P.3, which matches the frame.
  - Arabic pass, 2026-11-09:
    - U.7 and its sheet mirror correctly.
    - After the fix, the level pill sits at the end edge.
    - The P.2 chips run from the right.
    - Doctor shows P.3, which matches `ar/P3` (minus the counsellor button, which is out of
      005).
    - "Show all" and paging to the end work, and the fees note shows.

**Checkpoint**: US4 testable through its routes (quickstart §3.4).

---

## Phase 7: User Story 5 — Read a programme's details and start applying (Priority: P1)

**Goal**: P.1/P.10 with every available part, P.5 loading, the fixed Apply bar; a signed-in
Apply opens P.6 with the programme and university.

**Independent Test**: open "Diploma in Accounting" at APU: details; Apply while signed in → P.6
naming both; "Back to programme" (spec US5).

- [X] T051 [US5] `features/catalogue/presentation/bloc/programme_details_cubit.dart` + state
  (DM §5):
  - `load(programmeId?)`: a null id → `notFound`; otherwise `GetProgrammeUseCase`;
    `ProgrammeNotFound` → `notFound`;
  - `expandDescription()`, `retry`, `refresh`, offline and failure as T030.

  Test: found with a listed university; found with an unlisted one (`university` null); not
  found; offline; failure.
  - Done 2026-11-09.
  - Changes from the task text:
    - No `expandDescription()`: "Read more" stays in the widget (`ReadMoreText`), as on U.7.
      Data-model §5 is updated.
    - The state also carries the overview's `levels` and `fields`, loaded beside the programme
      (never holding the screen up), to name the level tag in Arabic and the field tag; a failed
      overview changes nothing, and the tags fall back.
    - `refresh()` keeps what is on screen and sets `refreshFailure` when it fails; a programme
      gone from the catalogue on refresh shows not found. A generation counter drops older
      replies.
  - Tests: 19 cubit tests: a null id; found with a listed and an unlisted university; not found;
    offline with and without a cached programme; a server failure; a lost connection
    mid-request; the overview arriving and failing; a slower older reply dropped; closing while
    loading; retry; refresh in place, failing, gone, from nothing, and clearing the error line.
- [X] T052 [P] [US5] `features/catalogue/presentation/widgets/fee_card.dart` (FR-020):
  - "Tuition per year", the fee as sent (LTR) as the big figure;
  - the scholarship line from `scholarshipText` under it when present;
  - the currency note;
  - with no fee, the card is left out.

  Test: fee only; fee + text (programme 264's); fee + percentage only; no fee.
  - Done 2026-11-09. Maro's decision (2026-11-09): the scholarship line is a Raspberry Deep line
    with a badge-percent icon ("Raspberry line + icon").
  - Changes from the task text:
    - The card is `AppStatTile.fee` with a new optional `highlight` (core), and a new
      `AppIcons.badgePercent` (Lucide U+E47E). Shared-components §4 records it; the gallery
      has "AppStatTile.fee, highlight (P.1 scholarship)".
  - Tests: 6 fee card tests (fee only; programme 264's text under the figure, above the note;
    a percentage only; Arabic; no fee; a long text at 1.3 in both languages) and 2 stat tile
    tests (the highlight; none on outline and detail).
- [X] T053 [P] [US5] `features/catalogue/presentation/widgets/programme_tiles.dart` (Duration,
  Study mode, Intakes; with Study mode shown, Intakes takes the full row: P.10; each left out when
  missing) and `features/catalogue/presentation/widgets/about_section.dart` ("About this
  programme", four lines then "Read more", which expands in place). Tests: every combination
  of the three tiles; Arabic durations; a long description expanding at 1.3.
  - Done 2026-11-09.
  - Changes from the task text:
    - U.7's `UniversityDescription` became `ReadMoreText` (`previewLines` 3 for U.7, 4 for
      P.1), and `AboutSection` uses it. T048's note keeps the old name.
    - With Study mode shown, or with nothing beside it, Intakes takes its own full row; without
      Study mode it sits beside Duration (P.1). A lone half tile keeps its half from the start
      edge. Tiles in a row share the tallest one's height.
  - Tests: 17 tile tests (every combination of the three, in both languages for the lone
    halves; equal heights; Arabic years 1, 2, 3, 11 and 1.5; a text duration; long values at 1.3
    in every layout) and 6 About tests (the header; no "Read more" when short; 600 characters at
    360 × 640 @1.3 cut to four lines, then shown in full, in en and ar; trimming; every layout).
- [X] T054 [US5] `features/catalogue/presentation/pages/programme_details_page.dart` (P.1/P.10,
  P.5 skeleton, not found via `NotFoundView` with programme copy, error and offline):
  - `AppAppBar.hero` with the programme image, else the university photo, else the placeholder;
    share hidden;
  - the university header (unlisted → name only, no chevron, not tappable);
  - the level tag (`AppChip.tag`, localized) and the field tag (the field's `displayName`,
    found with `FieldGrouping.byAnyDepartmentId` on the cached overview, else
    `departmentName` sentence-cased);
  - the name, fee card, tiles and about section;
  - the counsellor note;
  - "See every programme at this university" → `universityProgrammesLocation(universityId,
    levelId:)`;
  - `AppActionBar` with "Apply for this programme" and "Free · about 3 minutes", heart hidden,
    fixed, the content padded so the bar never covers it (FR-021).
    _(Note 2026-11-12, spec 006 AP.1: the caption is now "Next: pick up to 5 universities that
    offer it"; `programmeApplyHint` was removed.)_

  For now, Apply pushes `applyLocation(id, universityId)` when signed in and calls the
  **current** `requireAccount(context, returnTo: applyLocation(...))` otherwise (T059 changes
  it). The listed university header pushes `universityLocation`. Replace the `programme`
  pending page. Test (PTS, plus: P.10 with every part; P.1 with none of the four; the image
  fallback chain; the unlisted header; the bar at the end of the scroll covers nothing; a double
  tap on Apply pushes once).
  - Done 2026-11-09. Maro's decision (2026-11-09): P.1's header is added as drawn, with a
    chevron for a listed university; the tap is a new core `AppUniversityHeader` ("Core header
    widget"), since features can't build a tappable area.
  - Changes from the task text:
    - Core: `AppLogoTile.compact` (`AppSizes.logoProgramme` 48, `AppRadii.logoProgramme` 12),
      `AppUniversityHeader`, and P.5's `skeletonBarName` 26 and `skeletonBarFigure` 30. Gallery
      specimens for both. There is no catalogue `UniversityHeader.compact`: the page passes the
      data straight to `AppUniversityHeader`.
    - Domain: `FieldGrouping.displayName(name)` for the field tag's fallback.
    - The page is split into `ProgrammeDetailsView` (hero, scroll, bar, P.5) and
      `ProgrammeDetailsContent` (the parts); `ProgrammeDetailsSkeleton` is P.5. P.5's bar has
      no heart circle, as the real bar hides it.
    - The counsellor note is `AppBanner.tint` with the badge-check icon.
    - The route passes its `level` to the page, which passes it on to U.7 and P.2.
    - A guest's double tap on Apply asks once (a flag until the next frame); a signed-in one
      pushes once (`PushOnce`).
    - The hero shows no image label: U.7's hero doesn't either (decorative).
    - Router tests: case 9 and the guest list expect `ProgrammeDetailsPage`; an id that isn't a
      number loads `null`. `CataloguePendingPage` keeps only `route` (notifications).
  - Tests: 27 page tests: PTS 1–4 (long names at 360 × 640 @1.3 in en and ar, scrolled to the
    end too); P.5 with no heart; P.10 with every part, in order; P.1 with none of the four; the
    level tag in Arabic and its fallback; the hero chain; the unlisted header; the bar at the end
    covering nothing; not found (also on refresh); offline, cached offline, error, a failed pull,
    a pull, a pull on the error state; the header opening U.7 and the link opening P.2 at the
    level; Apply signed in, its double tap, and a guest's double tap asking once (a tap a frame later
    lands on Sign in); back. Also 4
    `AppUniversityHeader` tests, the compact logo size, and a `displayName` test.
  - Emulator check, 2026-11-09 (dev flavor, guest, dev server):
    - Arabic, IMU's Bachelor of Science (Hons) in Biomedical Science, against the ar/P1 frame:
      the logo at the start edge with the name and place beside it, the level tag before the
      field tag, the title at the start edge, the fee card, then Duration ("3 سنوات") at the
      start beside Intakes. The hero is the university photo (no programme image). Differences
      are all recorded: the place in English as the catalogue sends it ("Malaysia", the frame
      "ماليزيا"), the header's chevron (approved), Western digits, no heart or share. The
      counsellor note and the link follow; at the end the bar covers nothing. The header opens U.7. Apply as a guest opens
      Sign in; back returns to P.1 as a guest.
    - English at font scale 1.3, MMU's Diploma in Digital Business (programme 264): the
      scholarship line "10% discount, $2,350 after discount per year." with its icon, the tags
      wrapping to two lines, nothing overflowing.
    - Defect found and fixed: once the hero scrolled off, the content ran under the status bar
      and its light icons sat over it (the "Diploma" tag under the clock). U.7 shares the hero
      pattern. Maro's decision (2026-11-09): "White band + dark icons", built once in core as
      `AppHeroStatusBand` around U.7's and P.1's scroll views (2 tests; P.1's end-of-scroll test
      checks it too). Checked on the emulator at font scale 1.3 (programme 264): scrolled to the
      end, a white band with dark icons; back at the top, the hero's light icons return.
- [X] T055 [US5] `features/catalogue/presentation/bloc/apply_placeholder_cubit.dart` + state and
  `features/catalogue/presentation/pages/apply_placeholder_page.dart` (P.6):
  - `AppAppBar.back` "Apply", the icon bubble, "Applications open soon" and its body;
  - "Your choice is kept" with a card: logo, programme name (LTR), "{university} · {level}" and a
    check;
  - "Back to programme": pop, or `go(programmeLocation(id))` when P.6 is the first page.

  The route's `university` id is checked against the loaded programme, and the programme's own
  wins (RT §1). Not found and states as P.1. Replace the `apply` pending page. Tests: cubit and
  page (PTS); the route with a mismatched `university`.
  - Done 2026-11-09. Maro's decision (2026-11-09): the card reuses `AppListRow` (40 logo, navy
    check), a recorded departure from the frame's 44 logo and green check.
  - Changes from the task text:
    - No `ApplyPlaceholderCubit`: P.6 needs exactly P.1's state, so its route gets its own
      `ProgrammeDetailsCubit`. Plan and data-model §5 are updated. Approved by Maro
      (2026-11-09, "Keep the reuse").
    - The bar is `AppAppBar.modal` ("Apply" centred, as the frame draws it), not `.back`.
    - The body is `ApplyPlaceholderView`: `AppEmptyState` (no actions), "Your choice is kept",
      an `AppListCard` row with `subtitleName` (the university) and `subtitle` (the level, in
      Arabic once the overview arrives), then "Back to programme".
    - The card names the programme's own university; the location's `university` is never read
      by the page (kept for spec 007).
    - Opened by its location alone, go_router builds P.1 under P.6, so back pops to it; the `go`
      fallback stays for a stack with nothing under it.
    - Loading has no frame: a one-row skeleton card under the bar (plan, Complexity Tracking).
  - Tests: 17 page tests: PTS 1–4; loading; success in order; the level in Arabic and its
    fallback; an unlisted university; not found, offline and error with retry; "Back to
    programme" and the bar's back, pushed and opened by location. 2 router tests: signed in, P.6
    over P.1 (both load the programme); a mismatched `university` shows the programme's own.
  - Emulator (2026-11-09, Medium_Phone_API_37.0, font scale 1.3, a test account Maro asked
    for, created on the dev server through Create account and used only for device checks):
    - English: MMU's Diploma in Digital Business → Apply opens P.6: "Applications open soon",
      "Your choice is kept", the card "Diploma in Digital Business" / "جامعة MMU · Diploma"
      with the MMU logo and the check. "Back to programme" returns to P.1, and P.1's back to
      the programme list.
    - Arabic (per-app locale, signed in again): the same card mirrored, "جامعة MMU · دبلومه",
      "العودة إلى البرنامج"; the bar's back returns to P.1.
    - Seen, for Phase 9: after Create account, the welcome page's "Start exploring" goes to
      Explore, not back to the Apply the guest tapped. Coming back to P.6 is US7 scenario 4;
      Phase 9's flow test (Create account → Account created → Continue) must cover it, and
      the welcome page may need to honour `from`. So far only the push to Sign in with `from`
      is tested (`catalogue_routes_test.dart`, "opening Apply goes to Sign in with from"); the
      return to P.6 after signing in is Phase 9's to test.
  - Gates (2026-11-09, end of Phase 7, after `AppHeroStatusBand`): 4,816 tests and 8 goldens
    pass; analyze (strict), format and tokens are clean; coverage is 97.7% (domain + data) and
    99.4% (blocs).

**Checkpoint**: the P1 stories are done: Explore → field/search → university → programme → Apply
(signed in). This is the MVP.

---

## Phase 8: User Story 6 — Open a university or programme by its identifier (Priority: P2)

**Goal**: U.7 and P.1 open from a location alone with a cold cache; unknown ids show not found;
offline never shows not found. In-app only (no link scheme: Maro, 2026-11-07).

**Independent Test**: cold start → Dev tools "Open location" `/explore/university/7` → U.14
then U.7; `999999` → U.10; offline → offline state (spec US6, quickstart §3.7).

- [X] T056 [US6] Dev-only "Open location" field in `lib/app/dev/dev_tools_page.dart`: a text field
  and "Go", which calls `GoRouter.go(text)` (dev flavor only; prod never compiles it). Test in
  `test/app/dev/dev_tools_page_test.dart`: Go with `/explore/university/7` navigates.
  - Done 2026-11-09.
  - Changes from the task text:
    - The field and "Go" are their own widget, `lib/app/dev/dev_open_location.dart`
      (`DevOpenLocation`, stateful for its controller), under a new "Open location" section of
      Dev tools between "Test screens" and "Session". `AppTextField` (URL keyboard, "go"
      action) and `AppButton.outline`; English texts, as the rest of Dev tools (R15).
    - The text is trimmed, and one that doesn't start with `/` shows "A location starts with /"
      and goes nowhere.
    - The widget is left to right in both languages: in Arabic the hint read
      "explore/university/7/" (found on the emulator).
  - Tests: 4 more in `dev_tools_page_test.dart`: Go with ` /explore/university/7 ` replaces the
    stack with U.7 and loads university 7; an empty text and one without `/` show the error and
    stay; the field is LTR in Arabic.
- [X] T057 [US6] Flow test `test/features/catalogue/open_by_id_flow_test.dart` on the real router
  and the fake HTTP adapter, with an empty cache:
  - `go('/explore/university/7')` shows U.14, then U.7, and back shows Explore;
  - `/explore/university/999999` shows U.10, and both actions work;
  - `/explore/programme/999999` (fixture 400) shows the programme not-found copy;
  - `/explore/programme/23` shows P.5, then P.1;
  - with the adapter raising a connection error, offline appears, never not found (FR-024);
  - a guest sees the same as a signed-in student (US6 #4).
  - Done 2026-11-09.
  - Changes from the task text:
    - Each test is a cold start straight at the location (the platform's default route, as a
      launch at that route would), not a `go` from a running app: Explore would have filled the
      universities cache first. go_router still builds Explore under the page, so back pops to
      it.
    - The fixtures reply after 400 ms so the loading state is seen first; `/api/programs`
      answers with `programs_by_university_200`, since the adapter matches paths only.
    - The test binding answers image requests with 400, and Explore's photos, offstage under
      the page, then reach `FlutterError` (`Image` stops listening when `TickerMode` is off). The
      tests ignore `NetworkImageLoadException` only, and restore the handler before they end.
      In prod the same failure would reach Sentry as noise; Maro's decision (2026-11-09): a
      Polish task, T079.
  - Tests (English): 11: U.7 as a guest and signed in (U.14, then U.7, back to Explore);
    `999999` U.10 with "Browse universities", "Back to Explore" and the bar's back; university
    offline; P.1 as a guest and signed in (P.5, then P.1); programme `999999` (400) with the
    programme copy, "Back to Explore" and the bar's back; programme offline. None shows not
    found offline.
  - Emulator (2026-11-09, Medium_Phone_API_37.0, Arabic, font scale 1.3, as a guest):
    - Dev tools (from Sign in) → Open location: `/explore/university/7` opens U.7 and back goes
      to Explore; `/explore/university/999999` shows U.10, "تصفح الجامعات" opens the list;
      `/explore/programme/999999` shows "لم نجد هذا البرنامج", "العودة إلى الاستكشاف" opens
      Explore.
    - A true cold start at the location (the app stopped, then launched with Flutter's `route`
      intent extra): U.7 shows its photo, header and programmes; back goes to Explore.
    - Airplane mode, cold start: university 7, programme 23 and university 999999 all show the
      offline state with "حاول مجدداً", never not found. Back online, "Try again" on 999999
      shows U.10.
    - Seen, not a change: a signed-out user's "Open location" goes to Sign in (the guard's rule
      for Explore routes); a guest's opens the page. Quickstart §3 step 7 now says so, and gives
      the cold-start command, since Explore fills the cache before Dev tools can be reached.
  - Gates (2026-11-09, end of Phase 8): 4,831 tests and 8 goldens pass; analyze (strict),
    format and tokens are clean; coverage is 97.7% (domain + data) and 99.4% (blocs).

**Checkpoint**: US6 testable.

---

## Phase 9: User Story 7 — A guest is asked to sign in when they apply (Priority: P2)

**Goal**: guest Apply shows G.3; signing in or creating an account lands on P.6 for the same
programme with P.1 behind it; back from Sign in returns to P.1 as a guest.

**Independent Test**: guest → P.1 → Apply → G.3 names both → "Stay" closes → Apply → Sign in →
P.6 for the same programme (spec US7, SC-005).

- [X] T058 [US7] `lib/app/router/account_prompt.dart` (`AccountPrompt(title, message)`, DM §1) and
  the new `lib/app/router/require_account.dart` (RT §3):
  - signed in → `true`;
  - guest → `showAppAccountPromptSheet` on the root navigator, then: `signIn` → push
    `withFrom(signInPath, returnTo)`; `createAccount` → push `withFrom(signUpPath, returnTo)`;
    `null` → nothing;
  - returns `false`.

  Update its doc comment to RT §3's text (005 FR-026 replaces 003 FR-043). Rewrite
  `test/app/router/require_account_test.dart`: signed in returns true with no sheet; guest shows
  the sheet with the prompt's copy; each choice's push and `from`; dismissal pushes nothing.
  - Done 2026-11-09.
  - Changes from the task text:
    - `AccountPrompt` is an `Equatable` value (title, message), in memory only.
    - `requireAccount` returns false once the sheet closes, not before. The sheet's labels are
      `guestPromptSignIn`, `accountPromptCreateAccount`, `accountPromptStay` and `actionClose`,
      as the gallery's specimen uses. The sheet already opens on the root navigator
      (`showAppAccountPromptSheet`).
  - Tests: 6 in `require_account_test.dart`: signed in returns true with no sheet; a guest sees
    the prompt's title, message and three actions, with no answer while it is open; "Sign in"
    and "Create an account" push their screen with the return location, and back returns;
    "Stay as a guest" and a tap on the dimmed page push nothing.
- [X] T059 [US7] In `programme_details_page.dart`, the guest Apply calls `requireAccount(context,
  returnTo: AppRoutes.applyLocation(id, universityId), prompt: AccountPrompt(title:
  l10n.applyPromptTitle, message: l10n.applyPromptMessage(isolate(programme), isolate(university))))`.
  Extend its page test: a guest tap shows G.3 over P.1 with both names; Stay leaves P.1
  unchanged.
  - Done 2026-11-09. The university is the listed one's name, else the name the programme
    carries.
  - Tests: the old guest test (straight to Sign in) is replaced by 5: G.3 over P.1 with both
    names, opened once on a double tap; an unlisted university's own name; "Stay as a guest"
    leaves P.1 where it was scrolled, with nothing opened or reloaded; "Sign in" and "Create an
    account" open their screen with P.6 to come back to.
- [X] T060 [US7] Router tests in `test/app/router/guest_apply_return_test.dart` (RT §4 cases 1, 2,
  3, 6), on a real router with a fake `AuthBloc` and stub catalogue use cases:
  1. Sign in, then the state becomes signed in: the location is the Apply path, P.6 is on top,
     and P.1 for the same id is under it.
  2. Create account → Account created (`from` kept by guard rule 2) → Continue: the same.
  3. Sign in → back: P.1, guest, no P.6.
  6. A cold start with a guest session: Explore, no pending Apply.
  - Done 2026-11-09.
  - Defect found and fixed: case 2 failed. Account created kept `from=/explore/programme/42`
    (P.1), so "Start exploring" opened P.1, not P.6 (the Phase 7 device observation). Guard
    rule 2 read the router's own location, P.1 below the pushed Create account, not that
    screen's `from`. Now rule 2 takes the return from the screen on top (`shown`), as rule 8
    does: one line in `lib/app/router/auth_guard.dart`. Maro's decision (2026-11-09): "Keep the
    guard fix". 003's contract keeps "a new account is left to rule 2"; notes in 003's
    `contracts/auth-routing.md` and 005's `contracts/catalogue-routing.md` §4.
  - Changes from the task text:
    - The real auth pages (Sign in, Create account, Account created) over the stub sign-in and
      sign-up use cases; the session changes by `AuthEvent.signedIn` / `accountCreated` on a
      real `AuthBloc`. P.1 and P.6 each get a loaded `ProgrammeDetailsCubit` mock.
    - Case 2 also runs through Sign in's "Create an account" link, which keeps `from`.
    - Case 3 runs for both G.3 choices.
    - Back from P.6 shows P.1 at `/explore/programme/42?university=7`: go_router builds the
      parent with the Apply location's query (as in T055).
  - Tests: 6 in `guest_apply_return_test.dart`, and 1 in `auth_guard_test.dart` (rule 2 with a
    Create account on top). Without the guard fix both case 2 tests fail.
  - Emulator (2026-11-09, Medium_Phone_API_37.0, font scale 1.3, as a guest, programme 264):
    - English: Apply shows G.3 over P.1, "Sign in to apply" naming Diploma in Digital Business
      and جامعة MMU; "Stay as a guest" and a tap outside close it; Sign in → back returns to
      P.1 as a guest; Sign in with the dev test account → P.6 for the programme, P.1 under it.
    - Arabic: G.3 mirrored, "سجّل الدخول للتقديم", both names isolated.
    - Arabic, Create account (a second dev test account, registered with Maro's approval and
      used only for this check) → Account created → "ابدأ الاستكشاف" → P.6, "جامعة MMU ·
      دبلومه"; back → P.1. The Phase 7 observation is fixed.
- [X] T061 [P] [US7] Docs for the contract change:
  - a note in `specs/003-auth-session/contracts/auth-routing.md` under `requireAccount`:
    "Changed by spec 005 FR-026: a guest sees the account sheet first; see
    specs/005-university-discovery/contracts/catalogue-routing.md §3";
  - the same one-line note next to FR-043 in `specs/003-auth-session/spec.md`.
  - Done 2026-11-09. Also in 003's auth-routing.md: the session API sketch points to the note,
    and the rule 2 change from T060 is recorded there and under "Leaving an auth screen".
  - Gates (2026-11-09, end of Phase 9): 4,846 tests and 8 goldens pass; analyze (strict),
    format and tokens are clean; coverage is 97.7% (domain + data) and 99.4% (blocs).

**Checkpoint**: US7 testable (quickstart §3.6).

---

## Phase 10: User Story 8 — Guest tabs and notifications (Priority: P2)

**Goal**: G.4, G.5 and G.7 on the guest tabs, G.8 language sheet from G.7, the bell opens G.6 (guest)
or N.1 (signed in).

**Independent Test**: as a guest, open Saved, Applications, Profile and the bell: each frame;
change language from Profile; sign in from Applications → Applications signed in (spec US8).

- [X] T062 [US8] Rebuild `lib/app/router/guest_tab_prompt.dart` to G.4 (Saved) and G.5
  (Applications):
  - the frame's illustration bubble, title, body, Sign in (primary) and Create an account
    (outline);
  - pushes with `from` = the tab path, as before;
  - the tab bar stays and the tab stays active.

  Profile becomes G.7 in a new `lib/app/router/guest_profile_page.dart`:
  - "You're browsing as a guest";
  - the "Sign in or create an account" card with both buttons;
  - the Language row showing the current language, which opens `showAppPickerSheet` with English
    and العربية and calls `LocaleCubit.setLanguage` on a pick (G.8; no Save).

  `tab_root_page.dart` chooses `GuestProfilePage` for a guest's Profile. Remove the unused
  `guestPrompt*Body` keys. Update `test/app/router/guest_tab_prompt_test.dart` and add
  `test/app/router/guest_profile_page_test.dart` (PTS for each; the language switches at once and
  the student stays a guest; from-paths).
  - Done 2026-11-09. Changes from the task text:
    - G.4 and G.5 put the tab's line under the title on the bar ("Your shortlist", "Your
      applications"), as drawn. `TabMessagePage` takes that `subtitle` and an `atTop` flag: the
      guest frames place the message at the top of the body, a section gap under the bar, as the
      catalogue's full-screen states do (the frames' 64 / 28 insets become the section gap and the
      screen margin, as U.10's did). The "coming soon" placeholder stays centred.
    - `GuestTabPrompt` asserts Saved or Applications; Profile is `GuestProfilePage`.
    - G.7's card is `GuestAccountCard` (`app/router/guest_account_card.dart`): A.11's identity
      row (`AppListRow` with the avatar bubble) over the two buttons, inside an `AppCard`. On the
      emulator the row's own white square covered the card's rounded top corners; the card's
      content is now clipped to its inner corners.
    - The Language row needed a new trailing: `AppRowTrailing.value(String)`, the current value in
      slate, then the chevron (contracts/shared-components.md §4, gallery "Rows & cards";
      Maro approved, 2026-11-09).
      English is shown left to right in Arabic (`ltr`), in the row and the sheet.
    - Picking the language already in use, or dismissing the sheet, changes nothing.
    - `guestPromptCreateAccount` ("Create account") went with the `guestPrompt*Body` keys:
      nothing used it once G.4–G.7 say "Create an account" (strings-for-review.md said so).
      `guestPromptTitle` stays, as G.7's line under "Profile".
    - The test harness's `pumpRouterApp` now also provides a `LocaleCubit` in the test's
      language, as `App` does, so 003's audits and tests can open a guest's Profile. 003's guest
      flow test expects G.7 on Profile.
    - 003's auth-routing.md records the rebuild.
  - Tests: `guest_tab_prompt_test.dart` (14: each frame in EN and AR, PTS 1, 3 and 4 at
    360 × 640 × 1.3 offline, from-paths and back, a guest's Profile is G.7, signed-in tabs);
    `guest_profile_page_test.dart` (8: the frame in EN and AR, PTS with the sheet, G.8's items,
    العربية switches the app at once and saves it while the student stays a guest on Profile, and
    back to English, no change on the current language or a dismissal, from-paths);
    `app_row_value_trailing_test.dart` (2).
  - Emulator (2026-11-09, Medium_Phone_API_37.0, as a guest): G.4, G.5 and G.7 in EN and AR
    match the frames, each tab highlighted. G.8 opens from the Language row with the current
    language checked; العربية switches the whole app at once to RTL, still a guest on Profile.
    At font scale 1.3 G.7 (AR and EN), G.8 (AR) and G.4 (EN) fit with nothing cut.
- [X] T063 [US8] `lib/app/router/notifications_placeholder_page.dart`:
  - G.6 for a guest (`AppEmptyState` with Sign in / Create an account, `from=/notifications`);
  - N.1 for a signed-in student (no list, no dot);
  - `AppAppBar.back`, on the root navigator.

  Replace the `/notifications` pending page from T027. Test
  `test/app/router/notifications_placeholder_page_test.dart` (PTS for both; Sign in returns to
  `/notifications` signed in, showing N.1).
  - Done 2026-11-09. Changes from the task text:
    - The bar is `AppAppBar.modal`, not `.back`: G.6 and N.1 centre "Notifications" on the bar,
      as P.1 and P.6 do (Maro approved, 2026-11-09). Its back pops, or opens Explore when the page is the first one.
    - N.1's "Back to Explore" uses `go`, so it works after a cold start too.
    - No offline banner: the page loads nothing, and the root route has no `ConnectivityCubit`.
    - `CataloguePendingPage` is removed: `/notifications` was its last route.
  - Tests: `notifications_placeholder_page_test.dart` (14: G.6 and N.1 in EN and AR, PTS 1, 3
    and 4 at 360 × 640 × 1.3 for both, Sign in / Create an account pushed with
    `from=/notifications` and back, "Back to Explore", the bar's back over Explore and as the first
    page, and on the app's router a guest signs in from G.6 and comes back to `/notifications`
    showing N.1). `catalogue_routes_test.dart` expects the page on `/notifications`.
  - Emulator (2026-11-09, Arabic, the Phase 7 dev test account, typed by a script that prints
    nothing): G.6 from the bell; Sign in from it with the test account → N.1 at once.
    "Back to Explore" opens Explore. G.6 in English at font scale 1.3; Sign in → back returns to
    G.6 as a guest, and the bar's back to Explore. The account was signed out after. Signing in
    from Applications was checked by the flow test (T065), not on the emulator.
- [X] T064 [US8] Wire the bell: `ExploreHeader.onBell` pushes `AppRoutes.notificationsPath`
  (`explore_page.dart`). Extend the Explore page test: the bell pushes Notifications for guests
  and signed-in students; no badge.
  - Done 2026-11-09, as written (`pushOnce`, so a double tap opens one page).
  - Tests: `explore_page_test.dart` (2 new: the bell pushes `/notifications` over Explore for a
    guest and for a signed-in student, no unread label, `hasUnread` false, back returns).
  - Emulator: the bell opens G.6 as a guest and N.1 signed in; its label has no "unread".
- [X] T065 [US8] Flow test `test/app/router/guest_tabs_flow_test.dart`: a guest opens each tab
  (G.4, G.5, G.7 with the tab highlighted) and the bell (G.6); signs in from Applications and
  lands on Applications signed in; never sees A.10 or a sign-out (US8 #5, #7).
  - Done 2026-11-09, on the app's real router with the real Sign in page over stub use cases.
    The bell's page is pushed, so the test reads the top screen's location there.
  - Gates (2026-11-09, end of Phase 10): 4,869 tests and 8 goldens pass; analyze (strict),
    format and tokens are clean; coverage is 97.7% (domain + data) and 99.4% (blocs).

**Checkpoint**: US8 testable (quickstart §3.8).

---

## Phase 11: User Story 9 — Continue as a guest and leave guest mode (Priority: P2)

**Goal**: 003's guest mode keeps working with the real Explore.

**Independent Test**: fresh install → Sign in → "Continue as guest" → real universities; kill and
reopen → still a guest; sign in, sign out → Sign in (spec US9).

- [X] T066 [US9] Extend `test/features/auth/guest_flow_test.dart` (003) so its Explore is the real
  `ExplorePage` on the fake HTTP adapter with the catalogue fixtures:
  - "Continue as guest" shows universities from `universities_all_200.json`;
  - a restart with the guest session opens Explore with the catalogue;
  - signing in ends guest mode;
  - signing out lands on Sign in, not guest browsing.

  No production change is expected. If one is needed, record it here.
  - Done 2026-11-09, with no production change. Changes from the task text:
    - The setup swaps the auth harness's fake Explore for `registerCatalogueDependencies` over
      the fake adapter, which answers `Universities`, `departments`, `degrees` and `programs`
      with their captured replies.
    - US9 #1 also names Create account, so a new test covers Sign in → Create account →
      "Continue as guest".
    - The first test no longer expects no requests at all. It expects only catalogue requests,
      none with a token.
    - 003's rejected-request test now uses Explore's own `Universities` request. It is
      answered 401 (prod today): no `Authorization` header, no session expiry, still a guest
      on Explore, Explore's error state with "Try again", and neither `errorUnauthorized` nor
      A.10 shown (spec edge case). Every catalogue screen gives its error state its own body,
      so a failed first load never shows the session-expired text.
    - Found, not changed (a production change): `CatalogueBanners` shows a failed refresh over
      loaded content with `failureMessage`, so a guest's 401 on a pull to refresh would read
      `errorUnauthorized` ("Your session has expired…") in the error banner. Maro chose a
      Phase 13 task for it (2026-11-09): T080.
  - Tests: `guest_flow_test.dart` (6, was 5): Continue as guest from Sign in and from Create
    account shows "See all 28" from `universities_all_200.json`; a relaunch as a guest opens
    Explore with the catalogue; signing in from Profile ends guest mode; signing out lands on
    Sign in, not Explore, and the next launch is signed out; the 401 edge case above.
  - Emulator (2026-11-09, English, no account): after `pm clear`, Welcome → "I already have
    an account" → "Continue as guest" opens Explore with the dev server's catalogue
    (2,565 programmes, "See all 28"). After a force-stop and reopen, the app is still a guest on
    Explore, and Profile is G.7. Then, at Maro's choice, a new throwaway dev-server account
    (credentials generated for the check, typed by a script that prints nothing, deleted after;
    masked dumps only): Profile's "Create an account" → Account created → Profile is the
    sign-out page and Explore still shows the catalogue (guest mode ended). Sign out → Sign in,
    not guest browsing, and Sign in again after a force-stop and reopen.
  - Gates (2026-11-09, end of Phase 11): 4,870 tests and 8 goldens pass; analyze (strict),
    format and tokens are clean; coverage is 97.7% (domain + data) and 99.4% (blocs).

**Checkpoint**: US9 verified.

---

## Phase 12: User Story 10 — Switch language from Explore (Priority: P3)

**Goal**: the U.1 pill switches EN ↔ AR for anyone and keeps the level.

**Independent Test**: tap the pill: Arabic, right to left, same level (spec US10).

- [X] T067 [US10] Wire `ExploreHeader.onLanguage` to `LanguageSwitch.toggle(context)` and its
  label to `LanguageSwitch.label(context)` (T007) in `explore_page.dart`. Extend the page test:
  - the tap switches to AR and back;
  - `ExploreCubit`'s level and overview survive with no reload (the cubit isn't recreated);
  - the choice persists through `LocaleCubit` (003 test helper);
  - it works for a guest.
  - Done 2026-11-09. Changes from the task text:
    - Only the tap is wired (`onLanguage: () => LanguageSwitch.toggle(context)`). The label stays
      `exploreLanguageToggle`, "EN · ع" in both languages: spec US10 and the U.1 frame draw it so,
      and screen readers hear "Switch language". `LanguageSwitch.label` ("العربية" / "English")
      is the Welcome and Sign in pill's label.
    - The tests are a new file, `test/features/catalogue/presentation/pages/explore_language_test.dart`,
      not `explore_page_test.dart`, whose harness fixes the locale with a mock cubit. The new file
      boots `App` on the app's router with a real `LocaleCubit` (its use cases stubbed, as in
      003's Welcome test) and Explore's real cubit, created by `CatalogueRoutes.explorePage`, so
      "the cubit isn't recreated" is checked on the app's own wiring.
  - Tests: `explore_language_test.dart` (2: a guest and a signed-in student). Pick Bachelor, tap
    the pill: Arabic, right to left, "EN · ع" kept, the same cubit (not closed) with Bachelor and
    the same overview, `SetLanguageUseCase(ar)` called; tap again: English, `(en)` called; the
    overview loaded once in all. Both fail with the tap unwired.
  - Emulator (2026-11-09, guest): pick Diploma (386 programmes), tap the pill: Arabic, right to
    left at once, Diploma still selected, 386 programmes, nothing reloaded. A level picked in
    Arabic stays after switching back to English. A force-stop and reopen opens in Arabic.
  - Gates (2026-11-09, end of Phase 12): 4,872 tests and 8 goldens pass; analyze (strict),
    format and tokens are clean; coverage is 97.7% (domain + data) and 99.4% (blocs).

**Checkpoint**: all stories done.

---

## Phase 13: Polish & cross-cutting concerns

- [X] T068 [P] Audit: add every 005 screen to a new `test/audit/catalogue_audit_screens.dart`,
  opened through the real routes on fixture-backed fakes. The screens:
  - U.1–U.16;
  - P.1, P.2, P.3, P.5–P.10;
  - G.3–G.8, N.1;
  - the level sheet and the programme not-found state.

  Register them where `auth_audit_screens.dart` is registered, and update the hard-coded counts
  in `auth_screens_audit_test.dart` and `tap_target_guideline_test.dart`. Add the new colour
  pairs to `contrast_test.dart` (the fee card, the "+ more" link, the scholarship line, chips,
  the offline banner over content) and the bidi cases to `rtl_bidi_text_test.dart` (fees,
  durations, intakes, mixed-script names). Fix what the audit finds; record any accepted
  exception here with Maro's OK.
  - Done 2026-11-09. Changes from the task text:
    - The catalogue screens have their own audit test, `test/audit/catalogue_screens_audit_test.dart`
      (a copy of `auth_screens_audit_test.dart`, which keeps its own count). It runs a no-overflow
      matrix: 360 × 640 and 440 × 956, EN and AR, at 1.0, at 1.0 with the keyboard up and at 1.3
      with the keyboard up. It also runs the tap targets at 360 × 640 × 1.3. They are also registered in
      `tap_target_guideline_test.dart` and `small_screen_sweep_test.dart`, in a `catalogue` group
      with its own setUp, so the gallery and tab screens keep the fake Explore they were written
      against.
    - `catalogue_audit_screens.dart` has 34 screens: U.1–U.16 (U.9 both error and offline), the
      level sheet, P.1, P.2, P.3, P.5–P.10, the programme not-found state, the programme at an
      unlisted university, G.3, G.6, G.7, G.8 and N.1. They open on the real router over the real
      catalogue stack. An adapter answers with the captured fixtures, or hangs, fails, or empties a
      list. G.4 and G.5 are 003's guest tab screens, already in the auth audit.
    - Fixed: the picker sheet's height is capped (`app_picker_sheet.dart`) so a tall sheet (the
      level sheet in Arabic at 1.3) still leaves a full 48 px of the dimmed page above it, which
      "Close" announces. Before the cap, 35 px were left.
    - The shared scan (`tap_target_scan.dart`, 002) had false failures on 005's screens, now
      fixed:
      - it steps a quarter of a viewport, so carousel cards and tall rows are seen whole;
      - it reads the end again at every stop, for lazy and paged lists;
      - each horizontal scroller is stepped once, where it is whole on screen;
      - semantics are refreshed after each jump, because rows inside one tall card kept a stale
        clip;
      - a sheet's own list is the one scrolled;
      - an edge with nothing beyond it (the end a list is scrolled to) no longer counts as cutting
        a row that sits flush with it. Maro left this to Claude (2026-11-09). It is kept: a row
        flush with the end of a fully scrolled list is whole on screen, and the new self-test
        shows a row at an edge that can still scroll is still left unmeasured.
    - No accepted exception.
  - Tests:
    - `catalogue_screens_audit_test.dart`: 477.
    - `tap_target_guideline_test.dart` plus `auth_screens_audit_test.dart`: 524, including a new
      self-test that a flush row is measured only when nothing lies beyond the edge.
    - `small_screen_sweep_test.dart`: 842.
    - `contrast_test.dart`: 33. It adds the catalogue group: the fee card (label, fee,
      scholarship line, note on Blush), "+ more", the chips on White and Ghost, the tags, and the
      offline banner, which is opaque, so content under it never shows through.
    - `rtl_bidi_text_test.dart`: 11. It adds the fee card, P.1's tiles, a duration in years in
      Arabic, and U.2's and P.2's rows with a mixed-script name.
    - `app_picker_sheet_test.dart`: a new test for the 48 px above a tall sheet. It fails with
      the cap removed.
- [X] T069 [P] `test/features/catalogue/no_pii_in_logs_test.dart`: drive Explore → U.4 → type
  "apu" and an Arabic name → open → back with request logging on. No recorded line contains the
  typed text (FR-040). Mutation check: logging the bloc state's raw query must make it fail;
  revert.
  - Done 2026-11-09. Changes from the task text: "apu" is typed as "aPu", and the Arabic name as
    "جامعه مالايا" (taa marbuta typed as haa). The request log prints reply bodies, which name
    the universities, so a plain "apu" would match the bodies and not the typing. The search
    matches both spellings. The test runs on the real router and catalogue stack, with the app's
    `AppLogger` writing every level. It also checks that the `--> GET` lines were logged, so the
    check isn't vacuous.
  - Tests: `no_pii_in_logs_test.dart` (1). Mutation check: logging the bloc's raw query in
    `UniversitiesBloc._withQuery` made it fail ("a log line holds "aPu""); reverted.
- [X] T079 Image load failures out of Sentry (found in T057; Maro, 2026-11-09, "Add a Polish
  task"): in `installErrorHooks` (`lib/app/bootstrap.dart`), a `NetworkImageLoadException` that
  reaches `FlutterError.onError` (a catalogue photo failing while its page is under another, where
  `Image` stops listening) is logged as a warning without its URL and not reported. Every other
  error is reported as before. Test in the bootstrap error-hook tests: an image failure reports
  nothing; any other Flutter error still reports once. Then drop the open-by-id flow test's
  local filter if the test binding no longer needs it.
  - Done 2026-11-09. `installErrorHooks` logs a `NetworkImageLoadException` as a warning with
    only its HTTP status, never the URL, and returns before reporting it. The open-by-id flow
    test keeps its local filter: it wraps the test binding's own handler, not `installErrorHooks`.
    Without the filter, 5 of its tests fail.
  - Tests: `error_hooks_test.dart` (+2): an image failure logs a warning without the URL and
    reports nothing; any other Flutter error after it still reports once.
- [X] T080 A guest never sees the session-expired text in a refresh banner (found in T066; Maro,
  2026-11-09, "Add a Phase 13 task"): `CatalogueBanners` maps a failed refresh over loaded
  content with `failureMessage`, so an `UnauthorizedFailure` reads `errorUnauthorized` ("Your
  session has expired…"). Show the generic error text for it instead (spec Edge Cases: a guest's
  401 shows the error, "Try again" or the banner, never the session-expired message). A signed-in
  student's 401 still expires the session as before (003). Test in the banner's widget test: a
  401 refresh failure shows the generic text, not `errorUnauthorized`; the other failures keep
  their messages.
  - Done 2026-11-09. `CatalogueBanners` maps an `UnauthorizedFailure` to `errorUnknown`; every
    other failure keeps `failureMessage`. A signed-in student's 401 still expires the session
    through 003's interceptor, which this doesn't touch.
  - Tests: `catalogue_banners_test.dart` (8, new):
    - a 401 shows the generic text, not `errorUnauthorized`;
    - network, timeout, 500, 404 and unknown keep their messages;
    - offline shows only the offline banner;
    - online with nothing failed shows nothing.
- [X] T070 Run `dart run tool/check_coverage.dart`: domain + data ≥ 80 % and blocs ≥ 80 %
  (`features/catalogue/{domain,data}` and `lib/core/utils/` in domain + data; catalogue blocs and
  cubits in blocs). Add tests where short.
  - Done 2026-11-09. Three entity files were each under 80% (their Equatable `props` were never
    compared), so `entities_test.dart` now compares scholarships, pages and found programmes by
    value. After that:
    - catalogue only: `features/catalogue/{domain,data}` plus `core/utils/` 98.8–98.9%,
      catalogue blocs 98.8%;
    - app-wide: domain + data 98.0–99.0%, blocs 99.4%. The app-wide domain + data figure moved
      between the last two runs with no domain or data change. The difference is in 003's auth
      outcome entities (their Equatable lines), so it looks like run-to-run variance; both runs
      pass.
- [X] T071 Finish `specs/005-university-discovery/strings-for-review.md` (from T001) against the
  final ARB files, and list the Claude-drawn frames and the token-drawn level sheet with the file
  that builds each (for T075).
  - Done 2026-11-09. Every key in `strings-for-review.md` matches the final ARB files, in EN and
    AR. The 55 other keys 005 added are frame copy. Each one's longest literal run was found in
    the design exports, except six. For those six, the frame text was found by searching the
    exports directly: "Log in to keep a shortlist", "… or log in to send your application",
    "مجاناً · ٣ دقائق" and the like. They differ only by the file's own rules (Western digits,
    "Sign in").
  - Found here: `universityLogoLabel`, `universityPhotoLabel` and `programmeImageLabel` were in
    the ARB files but unused, because the catalogue drew its images as decorative. FR-039 says
    every image has a label. Maro (2026-11-09): "Wire the labels in".
    - The shared components take an optional label, null by default, so 002's screens stay
      decorative (002 FR-044): `AppLogoTile`, `AppUniversityHeader.logoLabel`,
      `AppRowLeading.logo(semanticLabel:)`, `AppUniversityCard.photoLabel` / `logoLabel`, and
      `AppAppBar.hero(photoLabel:)`.
    - The catalogue passes them through `CatalogueImages.logoLabel` / `photoLabel` /
      `programmeImageLabel`, only when there is an image URL, so a placeholder is never
      announced as a logo. It covers every logo and photo on U.1, U.2, U.4, U.7, P.1, P.2 and
      P.6. P.1's hero says "Image of {programme}" for the programme's own image, else "Photo of
      {university}".
    - Inside a card, which reads as one item, the labels join the card's text.
    - Tests:
      - `test/core/widgets/image_labels_test.dart` (7): each component announces a given label
        as an image, and stays decorative without one. Dropping the label in `LogoTile` fails 6
        of them.
      - `catalogue_images_test.dart` (4): the labels in EN and AR, with names isolated and none
        without a URL; U.7's header and U.1's carousel with and without images. A new section,
    "Frames for review", lists every Claude-drawn frame, the token-drawn level sheet and the
    unframed states, with the files that build each, for T075.
- [X] T072 Docs:
  - `README.md`: the catalogue section (dev server only, the in-memory cache, field grouping, the
    pool of 4);
  - `docs/design/universities/README.md`, `docs/design/programs/README.md`,
    `docs/design/guest/README.md` and `docs/design/notifications/README.md`: which file
    implements each frame;
  - `test/fixtures/api/catalogue/README.md`: check against the final fixture tests.
  - Done 2026-11-09.
    - `README.md`: a "University and programme discovery" section covering the dev server only,
      the in-memory cache, fields, field results, the pool of 4, how values print, logs, and Dev
      tools → Catalogue screens. The folder note now lists `catalogue`.
    - The four design READMEs each end with "Implemented by (spec 005)", listing frames and files.
    - `test/fixtures/api/catalogue/README.md`: all 21 files are listed, and each is used by tests.
      The quoted counts (28 universities, 158 departments with 40 names, 8 levels, `total` 2565)
      match the files. It now says the 20 replies parse in `models_test.dart`, and the 400 maps
      to not found in the data source and repository tests.
- [X] T073 Run quickstart §1 and §2 in full and fix what fails.
  - Done 2026-11-09. §1: Flutter 3.35.5; `pub get`, `build_runner` and `gen-l10n` changed no
    file. §2: analyze, tests, coverage and tokens pass. Every row of the coverage table has its
    tests. Nothing failed.
  - Gates (2026-11-09, end of Phase 13, rerun after the image labels and T076's signed-in
    checks):
    - 5,801 tests and 8 goldens pass;
    - analyze (strict), format and tokens are clean;
    - coverage: domain + data 98.0%, blocs 99.4%;
    - catalogue only: domain + data 98.8%, blocs 98.8%.
- [X] T074 [P] Dev-only "Catalogue screens" entry in Dev tools
  (`lib/app/dev/catalogue_preview_page.dart`, as 004's "Recovery screens"). It opens each state
  of each 005 screen on fakes (loading, empty, error, offline, not found, P.10 with every part,
  the unlisted university, G.3, the level sheet), so T075 can review them without the server.
  Test that every entry opens.
  - Done 2026-11-09 by a sub-agent, then reviewed.
    - Files: `lib/app/dev/catalogue_preview_page.dart` and `lib/app/dev/catalogue/` (9 files).
    - Route `/dev/catalogue`, reached from the "Catalogue screens" row in Dev tools.
    - 36 entries. Each opens the real page with its real cubit or bloc over an in-memory
      catalogue. Nothing comes from `sl`, no request is sent, and the app's session never changes.
  - Changes from the task text:
    - Each screen runs under a router of its own: back closes the entry, and a link out shows a
      "Not in the preview" page naming where it would go.
    - The samples have no images.
    - P.3 picks Master after P.2 loads.
    - U.5 and U.6 open with their search already run.
    - The level sheet and G.3 open by themselves.
    - Page states with no frame were added: U.4 loading, error and offline; U.2 loading; P.1
      offline.
    - Not here: G.4–G.8 and N.1 (reached through the guest flow); G.1 and P.4 (dropped, or
      spec 006); G.2 (spec 003).
    - `catalogue_preview_entry.dart` is 334 lines, over §11's ~300. Maro left this to Claude
      (2026-11-09). It is kept as one file: a data-only enum of 36 documented entries, which the
      page and test rely on as one list, and which an enum can't split across files.
  - Tests: `test/app/dev/catalogue_preview_page_test.dart` (79):
    - Dev tools links to the page; the catalogue isn't in `sl`; every entry is covered.
    - In EN and AR, each entry opens in its state with no exception, and Android back returns to
      the list with the session still signed out.
    - U.7's back closes the entry, and a link out shows the dead end.
    - `dev_routes_factory_test` now includes `/dev/catalogue`.
- [ ] T075 **Maro's review** (only he checks this task), on the emulator (`Medium_Phone_API_37.0`,
  `--flavor dev`), EN and AR. He reviews:
  - every Claude-drawn frame and the token-drawn level sheet (plan Complexity Tracking);
  - the strings in `strings-for-review.md`;
  - the plan-time decisions under spec Clarifications → "Resolved during plan".

  Record his changes here and apply them. Close the emulator afterwards.
  - 2026-11-09: **U.17 approved as drawn** (Maro, "approve U.17", after reviewing it on the
    emulator: release build of the dev flavor, live dev server). No changes. The other drawn
    frames, the level sheet, the strings and the plan-time decisions are still to review, so
    the task stays open for Maro to tick.
- [ ] T076 Device checks (quickstart §3) on the emulator, EN and AR, then iOS on a macOS machine
  when available.
  - Screens showing the email: masked UI dump, not screenshots.
  - The Create account check needs Maro's OK first (it creates a dev-server account).
  - Record timings for SC-001 and Engineering's field results.
  - Close the emulator afterwards.
  - Android done 2026-11-09 (guest checks 1–12, signed-in checks 13). It stays open for iOS.
    Profile build for the checks and timings; debug build for the log check.
    1. **Guest browse.**
       - "Continue as guest" → Explore placeholders at 0.23 s.
       - Cold launch: splash to about 0.8 s, placeholders on the first app frame (0.98 s),
         fields and "2,565 programmes" at 1.66 s (SC-001: within 3 s).
       - Arabic shows "2,565 برنامجاً", with Western digits.
       - From a fresh install, a university's details take 3 taps: Sign in, Continue as guest,
         a carousel card.
    2. **Fields and levels.**
       - Diploma → Accounting: "18 universities offer a Diploma", 2 rows per card, "+ 2 more".
         Expanded, then a programme opened and closed: still expanded.
       - Explore → programme takes 3 taps.
       - Biomedical at Certificate: U.3. "Show all" gives 14 universities.
       - U.2 hands its level back to Explore (routing §4 case 10).
       - Engineering, no level: 24 universities in about 2.3 s (R6 expected 3–3.5 s).
    3. **Search.**
       - The search entry opens U.4 with the keyboard up.
       - "apu": 1 result, then "Other universities". "oxford": U.6 with "Clear search".
       - Open, then back: text and results kept.
       - Not checked here: "جامعة" typed on the device, because `adb input` can't type Arabic.
         Arabic search is covered by `UniversitySearch` tests and T069's widget test.
    4. **University.**
       - APU's header, then its programmes.
       - The level sheet: Certificate has 2 programmes; Doctor gives "No Doctor programmes here
         yet" and "Show all programmes".
       - Diploma → "See every programme" → P.2 on Diploma (9).
       - Bachelor (49): scrolled to the end, every page loaded with no button (48 distinct rows,
         because some titles repeat in the catalogue).
       - Doctor: P.3.
    5. **Programme.**
       - 264: the scholarship line in the fee card, the full fee (2600) as the figure.
       - 1902: its image loads.
       - 3132 (university 37, unlisted): name-only header, no chevron.
       - The Apply bar stays fixed while scrolling.
    6. **Apply, guest parts.** G.3 names the programme and university. "Stay as a guest" closes
       it. Apply → Sign in → back gives P.1 as a guest.
    7. **Opening by identifier,** cold through the route extra.
       - `/explore/university/7`: U.7 was already loaded at the first dump (1.2 s), so U.14 was
         too brief to see. Back goes to Explore.
       - 999999 gives U.10 and the programme not-found state.
       - Airplane mode: all three show the offline state.
    8. **Guest tabs.** Saved, Applications and Profile show G.4, G.5 and G.7, with the tab
       selected. G.7 → Language → G.8 → العربية switches at once, right to left. The bell gives
       G.6.
    9. **Language.** The pill keeps Diploma (386 programmes in both languages).
    10. **Offline.** The banner over U.1's content. U.2 shows the offline state. U.7 keeps its
        cached header, with the section's own offline line. P.2 and P.1 show their offline
        states. None shows "Open Saved".
        - **Found and fixed:** U.2 opened offline showed no field name and no chips, unlike U.13.
          `FieldResultsCubit.load` returned offline before reading the cached overview. It now
          reads the overview first, and the results fetch reports offline without a request.
          `field_results_cubit_test`: the offline test now expects the header, and a new test
          covers offline with no cached overview. Checked again on the emulator: the title and
          chips show over the offline state.
    11. **Layout.** 360 × 640 (`wm size 1080x1920`, density 480) at font scale 1.3, EN and AR:
        U.1, U.2, U.7 and P.1. Long names wrap, nothing is cut, and Arabic mirrors. Fees,
        durations and intakes stay left to right ("5800$ · 2 Years").
    12. **Logs.** On the debug build, searching "ApU" and "zqxv", opening and coming back: the app
        logged `--> GET` lines with the catalogue ids redacted, and never the typed text. The
        only logcat lines with it came from `adbd`, logging the `adb input` commands themselves.
    13. **Signed in** (2026-11-09, profile build, a throwaway dev-server account Maro approved).
        The credentials were generated into a private scratch file, typed by a script that never
        printed them, and shredded afterwards. Screens with the email were read through the
        masked dump.
        - Guest P.1 (INTI, Bachelor of Accountancy) → Apply → G.3 → Create an account → the form
          → "You're in" → Start exploring → P.6 for the same programme and university. Back
          gives P.1.
        - Signed in, Apply → P.6 names the programme and university. "Back to programme" gives
          P.1.
        - The bell reads "Notifications" (no unread label) and opens N.1.
        - Signed out, then as a guest: Apply → Sign in → sign in → P.6 for the same programme.
          Back gives P.1.
        - Signed out, then from the guest Applications tab (G.5): Sign in → sign in → the
          signed-in Applications tab.
        - Image labels (FR-039, wired after Maro's 2026-11-09 decision): U.1's featured card
          reads "Photo of IMU UNIVERSITY" and "IMU UNIVERSITY logo", the rows "… logo"; U.7 and
          P.1 read "Photo of INTI International University" over "… logo"; U.13's cards and
          P.6's row read "… logo".
        - The account stays on the dev server: deleting it needs an endpoint outside this spec.
    - Still to do: iOS.
    - The emulator crashed once, between the EN and AR layout captures; it was relaunched and
      the AR captures redone. It is now closed, with its display, font scale, airplane mode and
      the app's locale and data restored.
- [X] T077 `CLAUDE.md` §15: row 005 → 🟡 at the PR, with what it waits on: T075, T076, iOS, and
  the prod catalogue blocker. Sync `.specify/memory/constitution.md` and add a changelog line
  ("status only, no rule change"), with Maro's approval.
  - Done 2026-11-10 (Maro approved it when asking for the PR). Row 005 → 🟡; the status
    paragraph says 005 waits on T075, T076's iOS run and the prod catalogue blocker; changelog
    line "status only, no rule change (stays v1.14)". The constitution needs no change: it
    tracks status only in `CLAUDE.md` §15, and its roadmap and 005 blocker already match.
- [X] T078 Open the PR into `dev` **only when Maro asks**. 005 is stacked on
  `004-password-recovery` (PR #5): rebase onto `dev` once 004 merges. Include in the description:
  - the spec link;
  - what changed;
  - EN and AR screenshots (no email visible);
  - test notes;
  - the release blocker (prod catalogue);
  - `backend-note.md`.

  No "Generated with Claude Code" line (Maro's rule).
  - Done 2026-11-10: PR #6 (https://github.com/MarioOsama/ApplyUni/pull/6), at Maro's request.
    Rebased onto `dev` (004 merged as #5; the tree didn't change). Gates rerun first, all green.
    Screenshots: U.1, U.17, U.2, P.1 and U.7, EN and AR, as a guest on the release build, on the
    `pr-assets` branch. T075 and T076's iOS run stay open.

---

## Phase 14: All fields (amendment 2026-11-09)

**Purpose**: Explore's "Browse by field" shows the first 6 fields, and "See all {n}" opens All
fields (U.17) with every field (spec Clarifications 2026-11-09; FR-011, FR-012, FR-014, FR-041;
plan "Amendment 2026-11-09"; catalogue-routing §1). Added after Phase 13 at Maro's request; T075,
T077 and T078 cover it, so they come after this phase.

- [X] T081 Strings in `app_en.arb` and `app_ar.arb`, each with a `@key` description, then
  `flutter gen-l10n`: `fieldsCount` (a full Arabic plural), `allFieldsSummary` ("{fields} ·
  {programmes}"), `exploreSeeAllFieldsLabel` and `exploreSeeAllUniversitiesLabel` (the two links'
  announced names), and U.17's empty catalogue lines. Update the descriptions of
  `programmeCount` and `exploreSeeAll`, which name Explore. Add the new strings to
  `strings-for-review.md`.
  - Done 2026-11-09. Five new keys in both ARBs; the AR plural for fields is full (مجال واحد /
    مجالان / مجالات / مجالاً / مجال). U.17's empty body and button reuse U.11's strings. The
    `programmeCount` and `exploreSeeAll` descriptions now name U.17. `allFieldsSummary` is
    placeholders only, so `arb_parity_test` allows it to read the same in both languages.
- [X] T082 `ExploreCubit.load` takes the level to start on, applied once the overview is in by
  `selectLevel`'s rule. Tests: a known level is chosen, a hidden or unknown one reads as none,
  Explore's own load is unchanged.
  - Done 2026-11-09. `load({int? levelId})` keeps the level until the first overview arrives
    (so "Try again" after a failed first load still starts on it), then applies it once. Four
    bloc tests; two mutations (never applying it, never clearing it) each fail a test.
- [X] T083 Route `exploreFields` (`/explore/fields?level=`, branch 0, guest) in `app_routes.dart`
  (`fieldsLocation`), `catalogue_routes.dart` (a fresh `ExploreCubit`, loading with `?level=`)
  and the access rules. Router tests: a guest opens it, the tab bar shows, the level is read.
  - Done 2026-11-09. `route_access` needed no change: every `/explore/` path is guest-allowed;
    `route_access_test` now lists `/explore/fields`. Router tests: in the branch with the tab
    bar, `load(levelId: 6)`, and a guest may open it. The shared fake Explore stubs the named
    `load` too.
- [X] T084 Widgets: the tile grid split out of `FieldGrid` as `FieldTileGrid`. `FieldGrid` on
  Explore takes the first 6 fields and ends its heading with "See all {n}" when there are more
  (no programme count). `AppTextLink` takes an optional semantic label, used by both of
  Explore's links (FR-039). Tests for each.
  - Done 2026-11-09. `FieldTileGrid` (new) holds the tiles; `FieldGrid` is Explore's heading,
    "See all {n}" (more than 6 fields only) and the first 6. `AppTextLink.semanticLabel` replaces
    what screen readers hear, and the visible text is excluded so it isn't read twice. The old
    `field_grid_test` moved to `field_tile_grid_test`; a new `field_grid_test` covers 6 tiles,
    the link and its label, 6 / 3 / 7 fields, and no count.
- [X] T085 `AllFieldsPage` (U.17): `AppAppBar.back` titled "Browse by field" with the level chips
  in its header, the offline banner, then loading, offline, error with retry, an empty catalogue,
  or the count line over every tile; pull to refresh. A field opens U.2 with U.17's level and
  applies the level U.2 returns; back and the app bar's back pop with U.17's level. Explore opens
  it from "See all" and applies the returned level. Page tests to PTS, Explore's tests updated
  (6 tiles, the link, no count).
  - Done 2026-11-09. `all_fields_page.dart` (182 lines). Offline and error use Explore's U.9
    copy; loading uses Explore's placeholders (U.17 almost never shows them: the overview is
    cached). 19 page tests (PTS 1–3, every state, the level hand-back, a double tap). Explore's
    tests: 6 tiles, "See all 40" opens U.17 at the level and applies what it returns, the two
    links' labels, no count. A mutation popping U.17 with no level fails 3 tests.
- [X] T086 The flow on the real router: Explore → level → "See all" → U.17 on that level → a
  field → U.2 → change level → back to U.17 on U.2's level → change level → back to Explore on
  U.17's level.
  - Done 2026-11-09. `test/features/catalogue/all_fields_flow_test.dart`, over the captured
    replies, with Biotechnology (the 8th field) opened from U.17.
- [X] T087 U.17 in the audits (`catalogue_audit_screens.dart`: tap targets, small screen,
  contrast, RTL) and in the dev "Catalogue screens" preview (T074); the docs: `README.md`,
  `docs/design/universities/README.md`, `strings-for-review.md` "Frames for review",
  quickstart's device checks.
  - Done 2026-11-09. Three audit screens (U.17, its error, its offline): 37 catalogue screens.
    Contrast and RTL: the count line is the same raspberry label on ghost that Explore's count
    was, and the AR line was checked on the device. Dev preview: five U.17 entries, and six more
    sample fields so Explore's preview shows "See all 8". `catalogue_preview_entry.dart` is now
    374 lines: kept whole, as T074's decision, as one dev-only list. Docs: `README.md`,
    `docs/design/universities/README.md`, `strings-for-review.md` (strings and "Frames for
    review"), quickstart §3.
- [X] T088 Gates (analyze, format, tokens, tests, goldens, coverage). Device check on the
  emulator, EN and AR: Explore's 6 tiles and the link, U.17 and the level chain. Rebuild the dev
  release APK for Maro's phone.
  - Done 2026-11-09.
    - Gates: analyze (strict), format and tokens clean; 5,919 tests and 8 goldens pass;
      coverage domain + data 98.1%, blocs 99.4%.
    - Device (release build of the dev flavor, Android emulator):
      - Explore shows 6 tiles and "See all 40" (announced "See all 40 fields"; the universities'
        link "See all 28 universities"), and the Universities heading now shows on the first
        screen.
      - Diploma → See all: U.17 at once, Diploma chosen, "40 fields · 386 programmes", tab bar
        under it.
      - Biotechnology → U.2 on Diploma (U.3) → Bachelor → back: U.17 on Bachelor (1,125). Clear
        → back: Explore with no level (2,565 on reopening). Foundation → system back: Explore
        keeps Foundation (133).
      - AR: right to left, the chevron mirrored, "عرض الكل 40", "40 مجالاً · 133 برنامجاً" with
        Western digits; the level kept across the language switch.
      - Emulator closed, app data and locale restored.
    - SC-003: a field past the first 6 now takes 4 taps from Explore to a programme (level,
      "See all", field, programme), at the limit; the first 6 still take 3.
    - APK: `build/app/outputs/flutter-apk/app-dev-release.apk` (63.7 MB, all ABIs, debug keys).

---

## Dependencies & execution order

### Phases

- **Setup (1)**: T001 and T002 in parallel.
- **Foundational (2)**: needs Setup.
  - Core T003–T012 in parallel.
  - Domain: T013 → T014–T017 in parallel → T018.
  - Data: T019 (needs T013, T016, T020) → T021 → T022 → T023 → T024. T020 alongside T013.
  - T025 after T024. T026 anytime. T027 after T026. T028 and T029 after T013 and T001.
- **US1 (3)**: needs Foundational. T030, T031 and T032 in parallel → T033; T034 → T035.
- **US2 (4)**: needs US1 (T035). T036 → T037.
- **US3 (5)**: needs US1 (T033). T038, T039, T040 and T044 in parallel; T041 → T042; T043 → T045.
- **US4 (6)**: needs Foundational; entry points come from US1/US3, but its routes test it alone.
  T046 and T047 in parallel → T048; T049 → T050.
- **US5 (7)**: needs Foundational; "See every programme" opens US4's P.2 (T050). T051, T052 and
  T053 in parallel → T054 → T055.
- **US6 (8)**: needs US4 and US5. T056 and T057.
- **US7 (9)**: needs US5 (T054, T055) and T011. T058 → T059 → T060; T061 anytime.
- **US8 (10)**: needs Foundational (T010, T027) and T031/T033 for the bell. T062, T063 → T064 →
  T065.
- **US9 (11)**: needs US1. T066.
- **US10 (12)**: needs US3 (the level) and T007. T067.
- **Polish (13)**: needs all stories. T068, T069 and T074 in parallel, then T079 → T080 → T070 → T071 →
  T072 → T073 → T076.
- **All fields (14, amendment 2026-11-09)**: needs US3 and Phase 13's audits. T081 → T082 → T083
  → T084 → T085 → T086 → T087 → T088, then T075 → T077 → T078 (Maro's review, the roadmap and
  the PR cover Phase 14).

### Story dependencies, in short

- **US1 → US2, US3**: Explore and U.4 are theirs to extend.
- **US4, US5**: stand on their routes after Foundational; together with US1–US3 they are the
  MVP.
- **US6, US7**: need the detail screens. **US8**: nearly independent (only the bell needs US1).
  **US9, US10**: checks on top of US1/US3.

---

## Parallel examples

```text
# Phase 1:
T001 strings  |  T002 fixture loader

# Phase 2, core:
T003 endpoints | T004 storage link | T005 pool | T006 transformers | T007 language switch
T008 icons | T009 AppSearchField | T010 AppPickerSheet | T011 AppAccountPromptSheet | T012 interceptor test

# Phase 2, domain:
T014 field grouping | T015 level ordering | T016 duration parser | T017 search   (after T013)

# US1:
T030 ExploreCubit | T031 header | T032 carousel

# US3:
T038 field icons | T039 chip row | T040 field grid | T044 programme row + card

# US4 / US5 (after Foundational, alongside US2–US3):
T046 details cubit | T047 header + section | T051 programme cubit | T052 fee card | T053 tiles

# Polish:
T068 audit | T069 log check | T074 dev "Catalogue screens"
```

---

## Implementation strategy

### MVP: a student browses to a programme and starts applying

1. Phases 1 and 2.
2. US1 → US2 → US3, with US4 and US5 alongside once Foundational is done.
3. **Stop and validate**: quickstart §3.1–§3.5 and §3.6's signed-in part, first on a
   signed-in session, and again as a guest (browsing works for guests from US1: FR-025).

### Incremental delivery

1. MVP (above).
2. US6 (open by id), then US7 (guest Apply, SC-005).
3. US8 (guest tabs, notifications), US9 (regression), US10 (pill).
4. Polish, Maro's review (T075), device checks (T076), roadmap and PR.

---

## Notes

- **Commits** happen only when Maro asks (his standing rule). Suggested points, in Conventional
  Commits, each building and passing tests:
  - first, the uncommitted planning work: `docs(constitution): v1.14 roadmap renumbering` for
    CLAUDE.md and the constitution; `docs(design): universities, programmes, guest and
    notifications frames`; `docs(005): spec, plan and tasks`; `test(catalogue): captured
    catalogue fixtures` (with T002);
  - `feat(core):` after T003–T012;
  - `feat(catalogue):` after phase 2 and after each story checkpoint;
  - `feat(router):` for US7–US8;
  - `test(catalogue):` for T068–T069, `docs(catalogue):` for T071–T072 and CLAUDE.md.
- **No server requests** during implementation. Every reply the app reads is captured. The device
  checks (T076) read the dev server; the Create account check needs Maro's OK.
- **If reality diverges from the plan** (a captured shape doesn't fit, the router nests
  differently than RT §1 expects), update plan.md, data-model.md or the contracts first, then
  the code (CLAUDE.md §2.7).
- **No package changes.** Adding any package needs Maro's approval first.
- **Coverage**: `lib/core/theme/` and `lib/core/widgets/` are excluded from the gate, as in 004.
