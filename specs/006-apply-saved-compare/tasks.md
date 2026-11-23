---

description: "Task list for spec 006: multi-select apply, favourite programmes & compare"
---

# Tasks: Multi-Select Apply, Favourite Programmes & Compare

**Input**: Design documents from `specs/006-apply-saved-compare/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/apply-saved-api.md](contracts/apply-saved-api.md),
[contracts/routing-and-slots.md](contracts/routing-and-slots.md),
[contracts/shared-components.md](contracts/shared-components.md), [quickstart.md](quickstart.md),
[api-samples-2026-11-10.json](api-samples-2026-11-10.json), [backend-note.md](backend-note.md)

**Tests**: required (CLAUDE.md §10). Each task names its source file **and** its test file; the
test is part of the task.

**Organization**: by user story, in the spec's priority order: the P1 stories US1 (pick a
programme and universities), US2 (the bar and the selection sheet) and US4 (form, review, send)
make the apply MVP; then the P2 stories US3 (change programme), US5 (duplicate warning), US6
(guest → sign in), US7 (Saved) and US8 (compare). Each story ends with a checkpoint.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase (different files, no
  dependency on an unfinished task).
- **[Story]**: the user story (US1–US8, as numbered in spec.md).
- Paths are relative to the repo root. `features/apply/` means `lib/features/apply/`; tests mirror
  `lib/` under `test/`.
- `R<n>` → research.md, `DM §<n>` → data-model.md, `API §<n>` → contracts/apply-saved-api.md,
  `RT §<n>` → contracts/routing-and-slots.md, `SC-C` → contracts/shared-components.md.

## Rules every task must meet (definition of a finished task)

Checked off only when all hold; not repeated per task.

1. `fvm flutter analyze --fatal-infos --fatal-warnings` clean (`very_good_analysis`, doc comments
   on public members, comments explain *why*).
2. `fvm dart format --output=none --set-exit-if-changed lib test tool` passes.
3. `fvm dart run tool/check_design_tokens.dart` reports `0 violations` (no hardcoded colours,
   sizes, strings; no `.w/.h/.r/.sp` outside `core/theme/`).
4. `fvm flutter test --exclude-tags golden` green on the whole suite.
5. One public widget per file, ~300 lines max. Domain files import no Flutter, `dio`, `json_*` or
   `data/`. Repositories never throw. **No feature imports another feature's `data/` or
   `presentation/`**: apply, saved and compare may import `features/catalogue/domain/` only;
   `catalogue` imports none of them (R3). Only `app/` composes them.
6. RTL-safe layout; text only from `context.l10n`; bidi through `core/utils/bidi.dart` (`isolate()`
   for university names, the LTR isolate for fees, durations, intakes, programme names); counts
   with `NumberFormat.decimalPattern('en')` (Western digits).
7. **No personal data in logs, `toString`, locations or Sentry**: full name, phone, the draft, the
   send body, `mine` replies, the account's phone (FR-033, R14). States and entities holding them
   override `toString`.
8. Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) regenerated
   and left in the working tree.
9. **No request to a real server** from tests or tools: `test/helpers/fake_http_client_adapter.dart`
   and the fixtures only. Real requests happen only in the device checks (T084), with Maro's OK
   for the account first.
10. No package added (plan, Technical Context). Nothing committed unless Maro asks.

## Page test standard (PTS)

005's PTS (specs/005-university-discovery/tasks.md) applies to every page and sheet test here:
`en` + `ar` at 360 × 640 and text scale 1.3 with no exception (long names: "Bachelor of
Mechanical Engineering with Honours", the longest university name in
`universities_all_200.json`); every state the frames draw (and the token-drawn ones); semantics
labels and ≥ `AppSizes.minTapTarget` targets; missing optional data shows no empty label. Bloc
tests use `bloc_test` with `mocktail` mocks of use cases.

---

## Phase 1: Setup (strings, fixtures)

**Purpose**: every 006 string and every 2026-11-10 capture checked in. Nothing uses them yet.

- [X] T001 Add every 006 string to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb` with a `@key`
  description each (say which placeholders keep Western digits), then `fvm flutter gen-l10n`.
  - Copy from `docs/design/apply/Apply Screens.dc.html`, `docs/design/favourites/Favourites
    Screens.dc.html`, `docs/design/compare/Compare Screens.dc.html` and their EN/AR PNGs; "Log in"
    reads "Sign in".
  - Key groups: `apply*` (AP.1 hint "Next: pick up to 5 universities that offer it", AP.3/AP.4
    "Pick universities", `applyOfferCount` `{count}` ICU plural, "Your pick", `applyShowMore`
    `{count}`, `applyDoneSelected` `{count}` of 5, the limit note, AP.2 title `{programme}`, body
    with `{from}` `{count}` `{to}`, "Kept", "Removed", "Switch programme", `applyKeep`
    `{programme}`, AP.5 `applyBarCount` `{count}`, "Review", AP.6 "Your application", "Change",
    "Universities", "Add universities", `applyContinue` `{count}`, U.7's "In your application" and
    "Remove", AP.7 "Your application", step `{step}/2`, `applySendingTo` `{count}`, "Your
    details", "Full name", "Phone", the account note, AP.8 errors (name required, name too long,
    phone required, phone invalid), AP.9 "Review", "Programme", "Edit", `applyUniversitiesCount`
    `{count}`, the next-steps note, `applySendTo` `{count}`, AP.10 sending label, AP.11 title and
    body, "Try again", AP.12 offline copy, AP.13 `applySentTitle` `{count}`, body with
    `{programme}`, "Go to Applications", "Keep exploring");
    `saved*` (F.1 title, `savedCount` `{count}`, "Compare", the account note, F.2 `savedSelected`
    `{count}` of `{total}`, "Cancel", "Pick 2 or 3 programmes to compare.", `savedCompareN`
    `{count}`, F.3–F.6 copy, F.7 "Saved", F.8 "Couldn't save this programme. Try again.",
    "Retry", F.9 title and message); `compare*` (`compareTitle` `{count}`, "Only show
    differences", row labels Programme / Fee / year / Duration / Level / Study mode / Intakes /
    Scholarship, "Not listed", the fees note, C.4 `compareAdded` `{count}` of 3, "View", C.5
    message, C.6 title, body, "Explore programmes", "Open Saved").
  - **No-frame copy** (approved token-drawn, plan Complexity Tracking) gets EN + AR in the frames'
    tone and goes in a new `specs/006-apply-saved-compare/strings-for-review.md` (key, EN, AR,
    where it shows): the "Already applied" tag and Review notice (`{universities}`), the
    left-the-catalogue notice (`{name}`), "Removed from Saved" + "Undo", the AP.3 loading / error /
    offline lines, AP.2's removed-count notice (`{count}`), "No other university offers it", the
    "universities not found" Review message, and every semantics label (heart on/off, compare
    on/off, remove university, remove column, checkbox rows, the bar's Review).
  - Test: `test/l10n/arb_parity_test.dart` (existing) stays green; extend it if it lists keys.

- [X] T002 [P] Check in the Saved fixtures from `api-samples-2026-11-10.json` (005's file shape
  `{status, headers, body}`, body unchanged) under `test/fixtures/api/saved/`:
  `wishlist_list_empty_200.json` (wishlist_list_empty_200), `wishlist_list_three_200.json`,
  `wishlist_add_200.json`, `wishlist_add_again_200.json`, `wishlist_add_unknown_program_400.json`,
  `wishlist_remove_200.json`, `wishlist_remove_not_saved_400.json` (wishlist_remove_again),
  `wishlist_no_token_401.json` (wishlist_list_no_token_401), plus
  `wishlist_item_null_program_PROVISIONAL.json` (hand-made: one item with `program: null`) and
  `README.md` (source, table of file → request → case, the PROVISIONAL note). Test:
  `test/features/saved/saved_fixtures_test.dart` loads each with `test/helpers/fixture.dart`.

- [X] T003 [P] Check in the apply fixtures under `test/fixtures/api/apply/`:
  `apply_success_200.json` (apply_app_body_200: the app's exact body, `uniId "1,5"`),
  `apply_updated_200.json` (apply_two_unis_plain_B), `apply_empty_body_400.json`,
  `apply_no_universities_400.json`, `apply_blank_name_400.json`,
  `apply_unknown_university_400.json`, `apply_country_code_500.json`
  (apply_one_uni_country_code_B), `apply_no_token_401.json`, `mine_none_400.json`
  (mine_empty_200), `mine_one_200.json` (mine_after_app_body_200),
  `mine_one_two_universities_200.json` (mine_B_after_all), `mine_list_PROVISIONAL.json` (the
  last two `data` objects in an array) and `README.md` (with the PROVISIONAL list note and the
  release blocker). Test: `test/features/apply/apply_fixtures_test.dart`.

- [X] T004 [P] Add the search fixtures to `test/fixtures/api/catalogue/`:
  `programs_q_degree_200.json` (programs_q_exact_degree), `programs_q_two_pages_p1_200.json`
  (programs_q_mech_eng), `programs_q_two_pages_p2_200.json` (programs_q_mech_eng_p2),
  `programs_q_spaces_200.json` (programs_q_lower_spaces); add their rows to
  `test/fixtures/api/catalogue/README.md`. Test: extend
  `test/features/catalogue/catalogue_fixtures_test.dart`.

**Checkpoint**: strings generate; every fixture loads.

---

## Phase 2: Foundational (core, auth, catalogue, routes, DI)

**Purpose**: what every story needs. No user story starts before this phase ends.

### Core

- [X] T005 [P] Add `UserDataScope` (`Future<void> onSignedOut()`, `Future<void>
  onSessionExpired()`) and `UserDataCleaner` (`register`, `signedOut()`, `sessionExpired()`: runs
  every scope, logs failures by runtime type only, never throws) in
  `lib/core/storage/user_data_cleaner.dart` (DM §6, R5). Test:
  `test/core/storage/user_data_cleaner_test.dart` (order, one scope throwing doesn't stop the
  others, nothing logged but the type).

- [X] T006 Call the cleaner from auth: `AuthRepositoryImpl.signOut()` → `signedOut()` after the
  storage is cleared; `expireSession()` → `sessionExpired()`; register `UserDataCleaner` as a lazy
  singleton in `lib/app/di/injection.dart` (core) and inject it in
  `lib/app/di/auth_dependencies.dart`. Files:
  `lib/features/auth/data/repositories/auth_repository_impl.dart`. Test: extend
  `test/features/auth/data/repositories/auth_repository_impl_test.dart` (both calls happen, also
  when clearing storage fails).

- [X] T007 [P] `Student` gains `phoneNumber: String?` (DM §5) and `userId: String` with default
  `''` (DM §2.3's draft owner; `AuthState.authenticated` carries only the student; the default
  keeps the ~20 existing `Student(` callers in auth, `lib/app/dev/recovery/recovery_preview_stubs.dart`
  and the tests compiling unchanged). `phoneNumber` comes from the
  sign-in reply's `user.phoneNumber` (`LoginUserModel` already parses it), is saved with the other
  student details in `lib/features/auth/data/datasources/auth_local_data_source.dart`, and reads
  back as null from a session stored before this change. `userId` is the session's `userId`
  (`user.id` at sign-in; the stored user id in `readSession`), so no new storage. `toString` hides
  both. Files: `lib/features/auth/domain/entities/student.dart`,
  `lib/features/auth/data/models/login_user_model.dart` / `login_response_model.dart`, the local
  data source. Extend `test/features/auth/domain/entities/student_test.dart` and
  `test/features/auth/no_pii_in_logs_test.dart`. Tests:
  `test/features/auth/data/datasources/auth_local_data_source_test.dart` (round trip; old record
  → phone null, user id from the stored id), `test/features/auth/data/models/login_response_model_test.dart`.

- [X] T008 [P] Move `PhoneInput` from `lib/features/auth/presentation/bloc/phone_input.dart` to
  `lib/core/utils/phone_input.dart` (R12), unchanged; update auth's imports; move its test to
  `test/core/utils/phone_input_test.dart`.

- [X] T009 [P] Add `wishlist = '/api/Wishlist'` and `wishlistProgram(int programId)` to
  `lib/core/network/api_endpoints.dart` (both need a session). Test:
  `test/core/network/api_endpoints_test.dart` (not in `publicEndpoints`).

- [X] T010 [P] Extend `showAppSnackbar` / `appSnackBar` in `lib/core/widgets/app_snackbar.dart`
  with `AppSnackbarTone.neutral` (dark ink background, F.8 / C.4 / C.5) and optional
  `actionLabel` + `onAction` (text button, ≥ 48 tap height, F.8's raspberry-light colour); existing
  callers unchanged (SC-C). Gallery: `lib/app/dev/gallery/sections/banners_section.dart` (or a new
  `snackbars_section.dart`). Test: `test/core/widgets/app_snackbar_test.dart` (tones, action fires
  once, announced message, RTL).

- [X] T011 [P] Add `AppCheckboxRow` in `lib/core/widgets/app_checkbox_row.dart` (SC-C: checked,
  `onChanged` null = disabled look of AP.4, leading logo, title, subtitle, optional tag, whole row
  tappable, checkbox semantics), export it from `lib/core/widgets/widgets.dart`, gallery section in
  `lib/app/dev/gallery/sections/rows_cards_section.dart`. Test:
  `test/core/widgets/app_checkbox_row_test.dart` (CTS).

- [X] T012 [P] Add `AppSwitchRow` in `lib/core/widgets/app_switch_row.dart` (C.1's card row: label
  + trailing switch), export, gallery section. Test: `test/core/widgets/app_switch_row_test.dart`.

- [X] T013 [P] Add a `selected` state to `AppIconButton` (hero and outlined variants) in
  `lib/core/widgets/app_icon_button.dart`: heart → raspberry outline glyph on blush fill (F.7);
  compare → ink fill, white glyph (C.4); the semantic label is passed per state. Gallery in
  `lib/app/dev/gallery/sections/buttons_section.dart`. Test:
  `test/core/widgets/app_icon_button_test.dart`.

### Catalogue

- [X] T014 Add `searchProgrammes(String name, int levelId)` to
  `lib/features/catalogue/domain/repositories/catalogue_repository.dart` (every programme whose
  name contains `name`, case ignored, at that level; all pages) and
  `lib/features/catalogue/domain/usecases/search_programmes_usecase.dart` with
  `SearchProgrammesParams` in `catalogue_params.dart`. Test:
  `test/features/catalogue/domain/usecases/search_programmes_usecase_test.dart`.

- [X] T015 Implement it (R6, API §3): `q` and `degree` on `getPrograms` in
  `lib/features/catalogue/data/datasources/catalogue_remote_data_source.dart`; page 1, then the
  rest through 005's `BoundedPool` of 4 in
  `lib/features/catalogue/data/repositories/catalogue_repository_impl.dart`; `q` = the name
  trimmed; result cached per (`q` lower-cased, level; not spaces collapsed: the server reads
  them literally, R6) in
  `lib/features/catalogue/data/catalogue_memory_cache.dart` (shared future, a failure dropped).
  Tests: extend `catalogue_remote_data_source_test.dart` and `catalogue_repository_impl_test.dart`
  with `programs_q_degree_200.json` (one page), `programs_q_two_pages_p1/p2_200.json` (two pages),
  a failing second page (whole result fails), the cache hit; remove the `programs_q_` exclusion
  from "every 200 fixture has a case" (added in Phase 1) so all 24 `_200` fixtures need a case.

- [X] T016 Add `CatalogueSlots` (`InheritedWidget`, RT §2: `programmeHeroAction`,
  `programmeBarLeading`, `onApply`, `universityCard`, `bottomOverlay`, `onProgrammeOpened`, all
  nullable; `CatalogueSlots.maybeOf(context)`) in
  `lib/features/catalogue/presentation/catalogue_slots.dart`. Test:
  `test/features/catalogue/presentation/catalogue_slots_test.dart`.

- [X] T017 Place the slots: P.1 (`programme_details_view.dart` / `programme_details_content.dart`:
  hero action beside the back button, the bar's leading button beside Apply, Apply calls `onApply`,
  `onProgrammeOpened` once when the programme loads), U.7 (`university_details_view.dart`: the card
  under the stat tiles), and `bottomOverlay` at the bottom of U.4, U.7, P.2 and P.1 (above P.1's
  action bar). Without slots the screens render exactly as in 005. Tests: extend
  `test/features/catalogue/presentation/pages/programme_details_page_test.dart`,
  `university_details_page_test.dart`, `universities_page_test.dart`,
  `university_programmes_page_test.dart` (empty slots = 005 goldens/finders unchanged; fake slot
  widgets appear where RT §2 says).

- [X] T018 Remove P.6 (RT §1): delete `lib/features/catalogue/presentation/pages/apply_placeholder_page.dart`,
  `.../widgets/apply_placeholder_view.dart`, `lib/features/catalogue/domain/entities/apply_request.dart`,
  the Apply route in `lib/app/router/catalogue_routes.dart`, P.6 entries in
  `lib/app/dev/catalogue/*`, the apply-segment rule (rule 3) in `lib/app/router/route_access.dart`
  and `AppRoutes.applyPath`'s P.6 meaning; P.1's Apply only calls `onApply`. Update or delete
  their tests (`apply_placeholder_page_test.dart`, `route_access_test.dart`, the catalogue routing
  tests). Remove the strings only P.6 and P.1's old guest prompt used from both ARBs:
  `applyTitle`, `applySoonTitle`, `applySoonBody`, `applyChoiceKept`, `applyChoiceSelected`,
  `applyBackToProgramme`, `applyPromptMessage` (`applyPromptTitle` stays for G.3 from AP.6), and
  their gallery/preview uses.

### Routes and DI

- [X] T019 Add route constants to `lib/app/router/app_routes.dart`: `pickUniversitiesPath =
  '/explore/pick-universities'`, `comparePath = '/explore/compare'`, `applyFormPath = '/apply'`,
  `applyReviewPath = '/apply/review'`, `applySentPath = '/apply/sent'`, `saveQuery = 'save'`.
  Test: `test/app/router/route_access_test.dart` (`accessOf`: the two `/explore/…` guest, the
  three `/apply…` account; `isValidReturnPath('/apply')` true).

- [X] T020 Create `lib/app/di/apply_dependencies.dart`, `saved_dependencies.dart`,
  `compare_dependencies.dart` with `registerApplyDependencies(GetIt sl)` etc. (empty bodies filled
  by their stories) and call them from `lib/app/di/injection.dart` after the catalogue. Test:
  `test/app/di/injection_test.dart` (still resolves everything).

- [X] T021 Wrap the catalogue pages in their page builders in `lib/app/router/catalogue_routes.dart`
  with `CatalogueSlots` built by a new `lib/app/router/catalogue_slot_builders.dart` (all builders
  null for now; stories fill them; cubits are created here with `getIt`, slot widgets only read
  them from context: RT §2). Test: `test/app/router/catalogue_slot_builders_test.dart`.

**Checkpoint**: the app runs as 005 did, minus P.6 (Apply does nothing yet); all tests green.

---

## Phase 3: User Story 1 — Choose a programme and pick the universities (Priority: P1) 🎯 MVP

**Goal**: Apply on P.1 starts a selection and opens AP.3, listing every university offering the
same programme (same level, same name); up to 5 can be picked.

**Independent test**: spec US1 — "Diploma in Accounting" at APU → AP.3 lists the matching
universities with APU "Your pick"; 5 ticked → AP.4; Done.

- [X] T022 [P] [US1] `ProgrammeKey` in `lib/features/apply/domain/entities/programme_key.dart`
  (DM §1.1: "name trimmed, inner whitespace runs collapsed to one space, lower-cased"; equal when
  name and `levelId` are equal). Test:
  `test/features/apply/domain/entities/programme_key_test.dart` ("Diploma in accounting " ==
  "Diploma  in Accounting"; different level ≠).

- [X] T023 [P] [US1] Entities `Offering`, `Selection` (invariants: "`1 ≤ universities.length ≤ 5`",
  unique `universityId`, every offering's programme has the subject's key), `SwitchPreview`,
  `ApplicationDraft` (`ownerUserId` = "the signed-in student it was filled for", `fullName`,
  `dialCode` "`+20` by default", `phoneDigits`; `toString` hides values) in
  `lib/features/apply/domain/entities/` (DM §2.1–2.3). Tests: `test/features/apply/domain/entities/selection_test.dart`,
  `application_draft_test.dart`.

- [X] T024 [US1] `SelectionStore` in `lib/features/apply/data/selection_store.dart`: current
  selection + draft, broadcast stream, implements `UserDataScope` ("Sign-out: selection, form
  draft cleared"; expiry: kept). Test: `test/features/apply/data/selection_store_test.dart`.

- [X] T025 [US1] `SelectionRepository` contract
  (`lib/features/apply/domain/repositories/selection_repository.dart`: `watch()`, `current`,
  `start(Selection)`, `toggle(Offering)` → `limitReached` at 5, `remove(universityId)` (clears at
  0), `replace(Selection)`, `clear()`, `saveDraft`, `draft`) and
  `lib/features/apply/data/repositories/selection_repository_impl.dart` over the store. Test:
  `test/features/apply/data/repositories/selection_repository_impl_test.dart`.

- [X] T026 [US1] `FindOfferingsUseCase` in
  `lib/features/apply/domain/usecases/find_offerings_usecase.dart` (R6; uses
  `CatalogueRepository.searchProgrammes` and `getUniversities`): keep exact `ProgrammeKey`
  matches; one row per university = "the first record in catalogue order that has a fee, or the
  first record if none has" (FR-003a); order = start university first, then the universities
  list's order, then unlisted universities by name; unlisted → `isListed: false`, no logo or
  location. Test: `test/features/apply/domain/usecases/find_offerings_usecase_test.dart` (the
  Diploma in Accounting fixture: "Diploma in Accounting (ODL)" and "…- DDWP UTM Space" excluded,
  "Diploma In Accounting" included; duplicate records at one university; a missing university;
  two pages; a failure).

- [X] T027 [US1] Selection use cases in `lib/features/apply/domain/usecases/`:
  `start_selection_usecase.dart` (programme + its university: no selection → new; same key → add
  the university when fewer than 5, else `limitReached`; different key → `differentProgramme`,
  handled in US3), `toggle_university_usecase.dart`, `remove_university_usecase.dart`,
  `watch_selection_usecase.dart`, `clear_selection_usecase.dart`. Tests in
  `test/features/apply/domain/usecases/` (one file each).
  *Added at implement*: `refresh_selection_usecase.dart`. Apply on P.1 picks the record the
  student opened; once AP.3 has found the rows, each picked university takes its row's record
  (FR-003a: the first with a fee) and the list's logo and country. The toggle clears the
  selection when its last university is unticked (FR-009); AP.3 keeps its programme, so a new
  tick starts it again.

- [X] T028 [US1] `PickUniversitiesCubit` + freezed state in
  `lib/features/apply/presentation/bloc/pick_universities_cubit.dart` / `_state.dart`: offerings
  already found for the selection's `ProgrammeKey` in this session (`FindOfferingsUseCase` keeps
  its last result per key) show at once, offline too (R15: "reads already done keep working");
  otherwise it checks connectivity first (offline state), then loads offerings, mirrors the selection's ticks, `showAll`
  (first 5, then "Show {n} more"), `limitReached`, `toggle`, `done` (0 ticked → selection
  cleared). Test: `test/features/apply/presentation/bloc/pick_universities_cubit_test.dart`.

- [X] T029 [US1] AP.3 / AP.4 page `lib/features/apply/presentation/pages/pick_universities_page.dart`
  with widgets in `lib/features/apply/presentation/widgets/` (`offering_row.dart` on
  `AppCheckboxRow`: logo, name, "{location} · {fee} / year" or the university's programme name
  when it differs in case only, "Your pick" tag; `offerings_limit_note.dart`; `show_more_row.dart`;
  the Done bar "Done · {n} of 5 selected"; token-drawn loading (U.8's skeleton rows), error and
  offline (U.9's patterns) and "No other university offers it"). Test:
  `test/features/apply/presentation/pages/pick_universities_page_test.dart` (PTS; 13 offerings;
  limit; disabled rows).

- [X] T030 [US1] Route AP.3 at `AppRoutes.pickUniversitiesPath` (root navigator, guest) in
  `lib/app/router/catalogue_routes.dart` (or a new `lib/app/router/apply_routes.dart` included
  under `/explore`): no selection → redirect to Explore (RT §1). Test:
  `test/app/router/apply_routes_test.dart`.

- [X] T031 [US1] Apply handler: `startApplying(BuildContext, Programme)` in
  `lib/features/apply/presentation/widgets/apply_action.dart` (calls `StartSelectionUseCase`
  through a cubit read from context; started or added → push AP.3; `limitReached` → push AP.3,
  which shows AP.4's note), plugged into `onApply` in `lib/app/router/catalogue_slot_builders.dart`;
  `pushOnce` guard against double taps. Test:
  `test/features/apply/presentation/widgets/apply_action_test.dart`.

- [X] T032 [US1] Register apply's store, repository, use cases (lazy singletons), cubits
  (factories) and the store's `UserDataScope` in `lib/app/di/apply_dependencies.dart`. Test:
  `test/app/di/apply_dependencies_test.dart`.

**Checkpoint**: US1 independent test passes on the emulator; the selection exists in memory.

---

## Phase 4: User Story 2 — Keep the selection in view and review it (Priority: P1)

**Goal**: the bar (AP.5) everywhere a selection matters, U.7's card, and the selection sheet
(AP.6).

**Independent test**: spec US2 — 3 picked → bar "3 of 5" on Explore, U.7 card, AP.6 lists 3,
remove one → "2 of 5" everywhere.

- [X] T033 [US2] `SelectionCubit` (watches the selection; `remove`, `clear`) in
  `lib/features/apply/presentation/bloc/selection_cubit.dart` / `selection_state.dart`. Test:
  `test/features/apply/presentation/bloc/selection_cubit_test.dart`.

- [X] T034 [P] [US2] `SelectionBar` (AP.5: icon, programme name in two lines then ellipsis,
  "{n} of 5 universities", Review) in `lib/features/apply/presentation/widgets/selection_bar.dart`;
  hidden with no selection. Test: `test/features/apply/presentation/widgets/selection_bar_test.dart`
  (PTS, long name, RTL).

- [X] T035 [P] [US2] U.7's "In your application" card (AP.5: programme name, "In your
  application", Remove; only when that university is selected) in
  `lib/features/apply/presentation/widgets/in_application_card.dart`. Test:
  `test/features/apply/presentation/widgets/in_application_card_test.dart`.

- [X] T036 [US2] Selection sheet AP.6 in `lib/features/apply/presentation/widgets/selection_sheet.dart`
  (`showSelectionSheet`): programme card with Change (closes, goes to Explore: US3 #4), "{n} of 5",
  rows with remove (last one → clears and closes), "Add universities" (fewer than 5 → AP.3),
  "Continue · {n} universities" calling an `onContinue` callback (wired in US4 / US6). Test:
  `test/features/apply/presentation/widgets/selection_sheet_test.dart` (PTS; many universities
  scroll).

- [X] T037 [US2] Show the bar: above the tab bar in `lib/app/router/shell_page.dart` (tab screens),
  and through `bottomOverlay` / `universityCard` in `lib/app/router/catalogue_slot_builders.dart`
  (U.4, U.7, P.2, P.1); its Review opens AP.6. Tests: `test/app/router/shell_page_test.dart`,
  extend `test/app/router/catalogue_slot_builders_test.dart`.
  *Notes (implement)*:
  - **Bar on tabs**: the shell shows it while Explore's branch is current (its root and the field
    results), not on Saved, Applications or Profile: FR-006 names only Explore among the tab
    screens. `ShellPage(exploreBar:)`; a one-line change if Maro wants it on every tab.
  - **Continue** on AP.6 takes an `onContinue` callback; until US4 / US6 wire it, Continue only
    closes the sheet (no route to `/apply` yet).
  - **Whole bar is one button**: a tap anywhere opens AP.6; screen readers hear
    `applyBarLabel` with "Review" as the action hint. The frame's bar shadow is left out (002
    FR-007 allows no new shadow without Maro's approval); two derived colours were added for the
    bar, `AppColors.onNavyTile` (white 12%) and `AppColors.onNavyMuted` (white 80%).
  - **Shared changes**: `src/sheet_handle.dart` became the public `AppSheetHandle` (AP.6 draws
    the same grip; features can't import `src/`); `AppShellScaffold` gained `aboveTabBar`.
  - **Insets**: the bar pads the bottom inset itself (U.4, U.7, P.2 host it as the scaffold's
    bottom bar); P.1 and the shell strip it, since their own bar below pads it. With no
    selection the `bottomOverlay` slot is null, not an empty bar: a scaffold with any bottom bar
    drops its body's inset (`CatalogueSlotBuilders.wrap` rebuilds the slots when a selection
    starts or ends).
  - **U.7's card** brings its own 16 gap, so U.7 is unchanged while the university isn't
    selected. AP.6's meta line names the level and field from the catalogue's lists
    (`GetProgrammeLabelsUseCase`: the Arabic level name in Arabic), falling back to the
    programme's own names.
  - Tests that open Explore's shell register a `SelectionCubit` with no selection
    (`test/helpers/no_selection.dart`, called by `registerFakeExplore`).

**Checkpoint**: US2 independent test passes.

---

## Phase 5: User Story 4 — Fill in the form, review and send (Priority: P1)

**Goal**: AP.6 Continue → form (AP.7/AP.8) → Review (AP.9) → send (AP.10–AP.12) → Sent (AP.13).

**Independent test**: spec US4 — signed in, 3 picked → pre-filled form → Review → Send → Sent; the
bar is gone; offline → AP.12 with nothing lost.

- [X] T038 [P] [US4] `FullNameInput` (`FormzInput`: "required after trimming, at most 101
  characters, any script") in `lib/features/apply/presentation/bloc/full_name_input.dart`. Test:
  `test/features/apply/presentation/bloc/full_name_input_test.dart` (101 ok, 102 too long, spaces
  only = empty, Arabic ok).

- [X] T039 [P] [US4] Pre-fill: `ApplicantPrefill` (`ownerUserId` = `Student.userId`, `fullName` = "first last" trimmed,
  `dialCode`, `phoneDigits`) in `lib/features/apply/domain/entities/applicant_prefill.dart`, and
  `splitAccountPhone` in `lib/features/apply/presentation/bloc/phone_prefill.dart`: a value
  starting with "+" → longest matching dial code from `core/utils/country_catalog.dart` + the
  rest; otherwise digits with a leading 0 dropped and `+20`; null → empty number, `+20` (spec
  Assumptions; R1: an app-registered account returns `+…`). Test:
  `test/features/apply/presentation/bloc/phone_prefill_test.dart`.
  *Notes (implement)*:
  - **ISO, not dial code**: `ApplicantPrefill` and `ApplicationDraft` hold `countryIso` (default
    `EG`), not `dialCode`: `+1`, `+7`, `+44` are shared by several countries, and the picker and
    the parser need the country. The dial code is derived (`PhoneRules.dialCodeOf`).
  - **Split by the parser's metadata**, not the longest dial code in `country_catalog`:
    `PhoneRules.splitInternational` (`phone_numbers_parser`) tells `+1 613…` (CA) from `+1 202…`
    (US). No catalog read, so the form opens with the right code before the list loads.
  - **Country code**: no new answer from Maro, so the approved plan stands (R2, "Code inside
    phone", 2026-11-10): the code is part of `phone` (E.164) and `countryCode` is never sent.

- [X] T040 [P] [US4] DTOs `ApplyRequestModel` (DM §2.4: `fullName` trimmed, `phone` =
  `+{dial}{digits}`, `programId` = subject id as string, `programName`, `universityIds`; **no
  `countryCode` field**) and `SubmitApplicationResponseModel` (`id`, `uniId`, `uniName?`,
  `updated?`) in `lib/features/apply/data/models/`. Tests:
  `test/features/apply/data/models/apply_models_test.dart` (`apply_success_200.json`,
  `apply_updated_200.json`; the request JSON equals the captured app body's keys exactly).
  *Note from T027 (implement)*: a picked university switches to its FR-003a record only when
  AP.3 loads its rows. If AP.3 never loaded (offline, failed) the selection still holds the
  record the student opened, possibly a duplicate with no fee. The send body names only the
  subject (DM §2.4), so the request is right either way, but AP.6 and Review would show that
  record's fee: run `RefreshSelectionUseCase` with the offerings once they are found (or find
  them) before Review.

- [X] T041 [US4] `ApplyRemoteDataSource` (`submit`) in
  `lib/features/apply/data/datasources/apply_remote_data_source.dart` via `ApiClient`. Test:
  `test/features/apply/data/datasources/apply_remote_data_source_test.dart` (fake adapter, each
  apply fixture).

- [X] T042 [US4] `ApplyRepository` contract + `ApplyRepositoryImpl` in
  `lib/features/apply/domain/repositories/apply_repository.dart` and
  `lib/features/apply/data/repositories/apply_repository_impl.dart`, mapping per R7 / API §2.1: 200
  → `ApplyOutcome.sent`; problem+json `FullName` / `Phone` / `UniversityIds` →
  `ValidationFailure` with keys `fullName`, `phone`, `universityIds`; 400 "One or more selected
  universities were not found." → `ApplyOutcome.universitiesGone`; 5xx → `ServerFailure`;
  network / timeout / 401 as 003 maps them. Test:
  `test/features/apply/data/repositories/apply_repository_impl_test.dart` (one case per row).
  *Notes (implement)*:
  - **`ApplyOutcome.notSentOffline`** joins `sent` and `universitiesGone`, for T043's "offline,
    nothing sent": AP.12 must be told apart from a `NetworkFailure` *during* the send (AP.11,
    which may have arrived; FR-018). `ApplyRepository` keeps one member until T055 adds the
    past-applications read (`// ignore: one_member_abstracts`).
  - The 400 is matched on the trimmed message; any other 400 maps as 003 maps it. Validation
    keys are lower-camelled (`Phone` → `phone`).

- [X] T043 [US4] `SubmitApplicationUseCase` (connectivity first: offline → `NetworkFailure`
  without sending) in `lib/features/apply/domain/usecases/submit_application_usecase.dart`. Test:
  `test/features/apply/domain/usecases/submit_application_usecase_test.dart`.
  *Note (implement)*: offline returns `Right(ApplyOutcome.notSentOffline())` rather than
  `Left(NetworkFailure)` (see T042). A connectivity read that fails sends anyway.

- [X] T044 [US4] `ApplyFormCubit` + state in `lib/features/apply/presentation/bloc/`: starts from
  the stored draft when its `ownerUserId` equals the prefill's, else from the prefill (spec Edge
  Cases: a different account refills); **an empty `ownerUserId` on either side never matches** (an
  old session can read back an empty id), so the form refills; writes the draft on every change; `submit` validates
  (AP.8) and emits `goToReview`. Test: `test/features/apply/presentation/bloc/apply_form_cubit_test.dart`.
  *Notes (implement)*:
  - Two use cases, `GetApplicationDraftUseCase` and `SaveApplicationDraftUseCase`, keep the
    cubit off the repository (CLAUDE.md §4).
  - `submit()` returns whether Review may open (the page then pushes it) instead of emitting a
    one-shot `goToReview`: the page awaits Review's answer (the fields the server rejected,
    FR-016) and marks them with `serverRejected`.
  - The cubit is synchronous after `init()`, so its tests are plain `test`s, not `blocTest`s.

- [X] T045 [US4] AP.7 / AP.8 page `lib/features/apply/presentation/pages/apply_form_page.dart`
  (modal app bar with × and "1/2", programme card "Sending to {n} universities", Full name,
  `AppPhoneField` with `showAppCountryCodeSheet` over `country_catalog`, the account note, Review
  button) + widgets. × → pop, or Explore when nothing is under it. Test:
  `test/features/apply/presentation/pages/apply_form_page_test.dart` (PTS, validation, pre-fill).
  *Notes (implement)*:
  - **Step counter** stays the existing `stepCounter` "{step} / {total}" ("1 / 2"); the frames
    draw "1/2". Open for Maro: keep the spaces, or drop them app-wide.
  - **Shared changes** (contracts/shared-components.md): `AppAppBar.modal(trailing:)` for the
    counter; `pickCountryCode` moved to `core/widgets/` (auth's Create account uses it too).
  - Review opens once on a quick double tap (a guard while it is open).

- [X] T046 [US4] `ReviewCubit` + state in `lib/features/apply/presentation/bloc/review_cubit.dart`
  (`FormzSubmissionStatus`): `send` locks everything while in progress (AP.10); success → clear
  selection and draft, emit `sent(universities, programme)`; `NetworkFailure` before sending → AP.12;
  other failures → AP.11, keep everything; `ValidationFailure` → back to the form with the field
  error; `universitiesGone` → re-check each with `CatalogueRepository.getUniversity`, remove the
  missing ones, emit the notice (FR-034). Test:
  `test/features/apply/presentation/bloc/review_cubit_test.dart`.
  *Notes (implement)*:
  - **Status enum**, not `FormzSubmissionStatus`: `ready / sending / failed / offline / sent`,
    since AP.11 and AP.12 differ and `sent` carries the summary. A synchronous guard set before
    the first await makes a second tap send nothing.
  - **Gone universities** are re-checked with `FindMissingUniversitiesUseCase` (one
    `getUniversities(refresh: true)`), not `getUniversity` per id: the session's cache would
    still hold a university the server just dropped. Never-listed universities
    (`isListed: false`) are never reported missing. Nothing found missing, or the list
    unreadable → AP.11.
  - **Draft owner**: Review keeps the draft only when it is the signed-in student's (empty ids
    never match); otherwise it goes to the form (R5).
  - `init()` loads the labels and refreshes each university's record (T040's note), cached
    offerings first; neither blocks the send, and no refresh lands while sending.

- [X] T047 [US4] AP.9–AP.12 page `lib/features/apply/presentation/pages/review_page.dart` with
  section widgets (`review_programme_section.dart`, `review_universities_section.dart`,
  `review_details_section.dart`, `send_failed_banner.dart`): Edit → AP.6 / AP.3 / back to the form;
  "Send to {n} universities"; sending state; failed and offline banners with "Try again". Test:
  `test/features/apply/presentation/pages/review_page_test.dart` (PTS; double tap sends once).
  *Notes (implement)*:
  - **Sending look**: `AppButton`'s loading state is a spinner only, not AP.10's "Sending…"
    text; Try again has no refresh icon (`AppActionBar` takes no icon). Locked while sending:
    Send, every Edit (`AppTextLink.onTap` null), back, and the system back (`PopScope`).
  - **Programme Edit** opens AP.6 with no Continue action (it only closes the sheet, back on
    Review); the route provides a `SelectionCubit` for it.
  - **Rejected fields** go back with `pop(fields)`. When Review was opened straight (after
    signing in again) there is nothing to pop to: it `go`es to the form, which opens from the
    draft without the fields marked.
  - Phone row: `PhoneRules.display` (`+20 10 12345678`, the parser's grouping; the frame groups
    `10 1234 5678`). Details rows are a feature-private `AppListCardRow`.

- [X] T048 [P] [US4] AP.13 page `lib/features/apply/presentation/pages/application_sent_page.dart`
  ("Sent to {n} universities", the programme in bold, the university rows with green checks, "Go
  to Applications" → `go(AppRoutes.applicationsPath)`, "Keep exploring" / × → Explore). Test:
  `test/features/apply/presentation/pages/application_sent_page_test.dart`.
  *Notes (implement)*:
  - `SuccessBubble` moved from auth to `core/widgets/`; `AppRowTrailing.done` added for the
    green checks (contracts/shared-components.md).
  - The × is `AppIconButton.floating` (white), not the frame's Ghost circle; "Keep exploring" is
    `AppButton.text` under the primary button, with no hairline above as the frame draws.

- [X] T049 [US4] `lib/app/router/apply_routes.dart`: `/apply`, `/apply/review`, `/apply/sent` on
  the root navigator (account-only), no selection → Explore, Sent opened with `go` so back can't
  return to Review (FR-015); the form route builds `ApplicantPrefill` from
  `context.read<AuthBloc>().state` in the route builder; AP.6's `onContinue` for a signed-in
  student → push `/apply`. Test: `test/app/router/apply_routes_test.dart`.
  *Notes (implement)*:
  - Top-level siblings `/apply`, `/apply/review`, `/apply/sent` (not nested), so `go` to Sent
    leaves it alone in the history. Sent needs its `extra` (what was sent): opened without it
    (a link) it goes to Explore.
  - `continueToApply` (app layer) is AP.6's Continue in the shell's bar and the catalogue slot:
    a signed-in student pushes `/apply`; a guest's still only closes the sheet until T058.
  - Pick universities pushed from Review returns to Review with one shell (router test).
  - Review opened straight (the guard's return after an expiry, R5) shows the student's draft
    and its back opens the form; another student's draft opens the form fresh (router tests).

- [X] T050 [US4] Finish `lib/app/di/apply_dependencies.dart` (data source, repository, use cases,
  form and review cubits). Test: extend `test/app/di/apply_dependencies_test.dart`.
  *Note (implement)*: the form's and Review's cubits are `registerFactoryParam`s, taking the
  prefill and the user id the route reads from `AuthBloc`.

**Checkpoint**: the apply MVP (US1 + US2 + US4) works end to end on dev; the server answers 200.

---

## Phase 6: User Story 3 — Change the programme (Priority: P2)

**Goal**: AP.2 asks before switching; incompatible universities are removed with a notice.

**Independent test**: spec US3 — 3 picked for Accounting; Apply on Business Admin at APU → AP.2
(APU kept, 2 removed) → Switch → bar shows the new programme, notice "2 removed".

- [X] T051 [US3] `PreviewSwitchUseCase` and `SwitchProgrammeUseCase` in
  `lib/features/apply/domain/usecases/`: kept = selected universities offering the new key (via
  `FindOfferingsUseCase`), removed = the rest, `added` = the university the new programme was
  opened at "when there is room" (DM §2.2); switching replaces the selection and reports the
  removed count. Tests in `test/features/apply/domain/usecases/`.
  - Implement notes: kept universities take the search's offering of the *new* programme (the
    selection asserts every offering has the subject's key). "Room" = fewer than 5 kept; the added
    one goes last and becomes the start ("Your pick"), which it stays even with no room. A failed
    search falls back to what was found for the programme earlier this session, else fails and
    nothing changes. `Right(null)` when there is nothing to switch from (the selection went or
    changed during the search). The form draft stays. Tests:
    `switch_programme_usecases_test.dart` (17).

- [X] T052 [US3] AP.2 sheet `lib/features/apply/presentation/widgets/switch_programme_sheet.dart`
  (`AppConfirmSheet`'s layout: icon, "Switch to {programme}?", body, kept / removed rows,
  "Switch programme", "Keep {programme}"). Test:
  `test/features/apply/presentation/widgets/switch_programme_sheet_test.dart` (PTS).
  - Implement notes: built on `AppConfirmSheet` itself, which gains optional `emphasis` (the
    current programme in bold) and `details` (the rows), plus `AppIcons.repeat`
    (contracts/shared-components.md, "Change programme"). The university the switch *adds* is
    not listed: no frame or string draws it, and AP.3 shows it ticked right after. Removed names
    are muted (Slate) rather than the frame's 60% opacity (no token). The rows and tags are
    feature-private. The small-screen sweep's bold-text check caught that a rich body set its
    weight on the span, which overrides the phone's bold-text setting; the style now goes on the
    `Text`, here and in Sent's body (T048), which had the same fault.
  - Changed 2026-11-12 (Maro): Kept/Removed use the shared `AppStatusChip` (new `success` and
    `roseSmall` tones; `_Tag` deleted); removed rows fade whole at `AppStateTokens.removedOpacity`
    (0.6) as AP.2 draws, the name in its normal colour.

- [X] T053 [US3] `startApplying` handles `differentProgramme`: AP.2 → Switch → replace, push AP.3,
  neutral snackbar with the removed count; Keep / dismiss → nothing. AP.6's Change → close +
  Explore. Files: `lib/features/apply/presentation/widgets/apply_action.dart`,
  `selection_sheet.dart`. Test: extend `apply_action_test.dart`.
  - Implement notes: AP.6's Change was already built and tested in T036
    (`selection_sheet.dart`, "Change closes the sheet and goes to Explore"); unchanged.
    `ApplyStarterCubit` takes the two use cases and `WatchSelectionUseCase` (named parameters;
    DI updated), and the whole AP.2 flow runs inside its busy window, so a double tap opens one
    sheet. When the new programme's universities can't be found (no frame): a `failed` snackbar
    with `applyOfferingsOfflineBody` (offline) or `applyOfferingsErrorBody`, no sheet, nothing
    changed. The notice is shown before AP.3 is pushed; the root messenger keeps it over AP.3.

**Checkpoint**: US3 independent test passes.

---

## Phase 7: User Story 5 — Warn before applying twice (Priority: P2)

**Goal**: Review marks universities already applied to for this programme; the lost-reply check
avoids a second send. **The list shape is PROVISIONAL** (R8).

**Independent test**: spec US5 — send Accounting to APU, select APU + MAHSA again → Review marks
APU "Already applied".

- [X] T054 [P] [US5] DTOs `PastApplicationModel` (`id`, `fullName`, `phone`, `countryCode`,
  `programId`, `programName`, `uniId`, `uniName`; `toString` hides the personal ones) and the
  list reader (`data` as a list **or** one object) in `lib/features/apply/data/models/`; mapping
  to `PastApplication` (DM §2.6: `uniId` "split on `,`, trimmed, parsed; bad parts dropped";
  `programId` parsed or null). Test: `test/features/apply/data/models/past_application_model_test.dart`
  (`mine_one_200.json`, `mine_one_two_universities_200.json`, `mine_list_PROVISIONAL.json`
  flagged, `"5, x,6"`).
  - Implement notes: the list reader is a static `PastApplicationModel.listFromData` (no wrapper
    class): null → [], one object → one item, a list → its items, anything else a parse failure.
    `toString` prints only the id. The fixture README already flagged `mine_list_PROVISIONAL.json`.

- [X] T055 [US5] `getPastApplications` on `ApplyRemoteDataSource` / `ApplyRepository`: 400 "No
  application yet." → `[]`; other failures stay failures. Use case
  `lib/features/apply/domain/usecases/get_past_applications_usecase.dart`. Tests: extend the data
  source and repository tests (`mine_none_400.json`), add the use case test.
  - Implement notes: "No application yet." is matched on status 400 and the message, case-
    insensitively (as 004 does). The repository's exception mapping is shared with `submit`.

- [X] T056 [US5] `CheckDuplicatesUseCase` in
  `lib/features/apply/domain/usecases/check_duplicates_usecase.dart` → `DuplicateCheck`
  (`alreadyApplied`, `checked`, `seenRecordIds`): same normalised `programName` as the subject and
  a selected university id; when `programId` parses and the catalogue has it, its level must
  match; a failure or more than 5 s → `checked: false`. Test:
  `test/features/apply/domain/usecases/check_duplicates_usecase_test.dart`.
  - Implement notes: `alreadyApplied` holds **every** university of each matching record, not only
    those selected at check time; Review intersects it with the current selection, so a university
    added later from Edit is marked and a removed one unmarked with no second check. Catalogue level
    lookups run once per distinct `programmeId`, in parallel, inside the 5 s limit. Added
    `FindArrivedApplicationUseCase` (selection, baseline → bool) for T057's lost-reply check, so that
    rule stays in the domain. The 5 s tests use `testWidgets` fake time (`fake_async` would be a new
    direct dependency).

- [X] T057 [US5] Review integration in `review_cubit.dart`: run the check on open; mark rows
  "Already applied" and show the notice (token-drawn,
  `lib/features/apply/presentation/widgets/already_applied_notice.dart`); removing a marked one
  clears its mark; "send anyway" allowed. Lost reply (FR-018): after a timeout or dropped
  connection, Try again re-reads the list and opens Sent without sending only when a record **not
  in `seenRecordIds`** has the subject's name and covers every selected university; no baseline →
  send again. Tests: extend `review_cubit_test.dart` (an older matching record never counts), add
  `already_applied_notice_test.dart`, extend `review_page_test.dart`.
  - Implement notes: the notice is `AppBanner.info` (guidance, not an error; Send is never blocked),
    under the failed/offline banner. Names are isolated and joined with a new string
    `listSeparator` (", " / "، "), listed in strings-for-review.md for Maro. A check that returns
    after a send has started is discarded, so the baseline can't hold that send's own record. The
    lost-reply look runs only after a `NetworkFailure` / `TimeoutFailure` (not `NotSentOffline`) and
    only with a baseline; it finding the application opens Sent without sending.

**Checkpoint**: US5 independent test passes; the PROVISIONAL list is flagged in the fixture README.

---

## Phase 8: User Story 6 — A guest builds a selection, then signs in (Priority: P2)

**Goal**: guests reach AP.6; Continue asks them to sign in and lands on the form with the
selection.

**Independent test**: spec US6 — guest, 3 picked → Continue → G.3 → Sign in → AP.7 with the 3.

- [X] T058 [US6] AP.6's `onContinue` for a guest: `requireAccount(context, returnTo:
  AppRoutes.applyFormPath, prompt: …)` with G.3's "Sign in to apply" copy naming the programme, in
  `lib/app/router/catalogue_slot_builders.dart` / `lib/app/router/shell_page.dart` (wherever the
  sheet opens). Test: `test/app/router/guest_apply_flow_test.dart`: Sign in → `/apply` with the
  selection; Create account → Account created → Continue → `/apply`; "Stay as a guest" and back
  from Sign in keep the selection and the guest.
  - Implement notes: `continueToApply` (`lib/app/router/apply_routes.dart`) reads the programme from
    the sheet's `SelectionCubit` and calls `requireAccount` with `returnTo: /apply`; the router needed
    no change (`isValidReturnPath` already accepts `/apply`). The old "a guest's Continue only closes
    the sheet" route test was replaced by `guest_apply_flow_test.dart` (7 tests), which shares a new
    `test/helpers/apply_flow_harness.dart` (real router, AuthBloc, selection store and
    `UserDataCleaner`; data layer mocked) with T059's test.

- [X] T059 [US6] Expiry and account switch: a test in `test/app/router/apply_expiry_flow_test.dart`
  — session expires on Review → Sign in (`from` = Review, rule 8) → same student → Review with the
  selection; a different student (`returnAllowed: false`) → Explore, selection kept, the form
  refilled from the new account (draft owner rule). Sign-out clears the selection (T024's scope).
  - Implement notes: no production change needed; `apply_expiry_flow_test.dart` (4 tests) passes as
    the app already behaves.

**Checkpoint**: US6 independent test passes.

---

## Phase 9: User Story 7 — Save programmes and use the Saved list (Priority: P2)

**Goal**: hearts on P.1 and in Saved, stored on the account; F.1–F.9.

**Independent test**: spec US7 — save 3, Saved lists them; remove + Undo; guest heart → F.9 →
sign in → saved.

- [X] T060 [P] [US7] DTOs in `lib/features/saved/data/models/`: `WishlistItemModel` (`id`,
  `programId`, `createdDate` with or without offset, `program` nullable) with
  `WishlistProgramModel` (DM §3.1 fields), `WishlistEntryModel` (add reply); `toEntity` →
  `SavedProgramme` (`lib/features/saved/domain/entities/saved_programme.dart`); an item with
  `program: null` dropped. The logo uses 005's image rule: move `CatalogueImageUrl` from
  `lib/features/catalogue/data/catalogue_image_url.dart` to `lib/core/network/image_url.dart`
  (unchanged; catalogue's two models re-import it; its test moves to
  `test/core/network/image_url_test.dart`) so saved doesn't import catalogue `data/`. Test:
  `test/features/saved/data/models/wishlist_models_test.dart` (every saved fixture; the
  PROVISIONAL null one).
  - Implement notes: `git mv` kept history; the class is still `CatalogueImageUrl`.
    `SavedProgramme.entryId` is `int?` (null for an optimistic row until the add reply; DM §3.1
    says `int`). `SavedProgramme.fromProgramme` builds P.1's optimistic row, with no logo (the
    catalogue `Programme` has none). `createdDate` with no offset is read as UTC
    (`wishlist_date.dart`).

- [X] T061 [US7] `SavedRemoteDataSource` (`list`, `add(programmeId)`, `remove(programmeId)`) in
  `lib/features/saved/data/datasources/saved_remote_data_source.dart`. Test:
  `test/features/saved/data/datasources/saved_remote_data_source_test.dart`.
  - Implement notes: `add` returns null for 400 "Program not found." (`AppException` is sealed, so
    no new exception type); `remove` treats 400 "Program is not in the wishlist." as done. Messages
    trimmed, case-insensitive.

- [X] T062 [US7] `SavedStore` in `lib/features/saved/data/saved_store.dart` (`SavedState`: idle /
  loading / loaded(list, pending ids) / failed; one shared load future; optimistic add to the top
  and remove with restore-at-index; broadcast stream; `UserDataScope`: cleared on sign-out **and**
  expiry). Test: `test/features/saved/data/saved_store_test.dart`.
  - Implement notes: `load(fetch)` runs the repository's request (the store makes no calls itself).
    A generation counter, bumped by clear, drops any load or write that resolves after sign-out or
    expiry. A load landing during a write merges: the optimistic add stays on top and a pending
    removal stays removed. A refresh of a loaded list stays `SavedLoaded`.

- [X] T063 [US7] `SavedRepository` + impl (`lib/features/saved/domain/repositories/`,
  `lib/features/saved/data/repositories/`): `load({refresh})`, `watch()`, `save(id)` → `SaveOutcome`
  (400 "Program not found." → `programmeGone`), `remove(id)` → `RemoveOutcome` (200 or 400
  "Program is not in the wishlist." → `removed`); failures roll the store back. Test:
  `test/features/saved/data/repositories/saved_repository_impl_test.dart` (each fixture, rollback).
  - Implement notes: A confirmed add of a logo-less row (from P.1) starts a quiet `load(refresh:
    true)`, so F.1 gets the logo. Writes while the list isn't loaded still call the server and
    leave the store alone. Tested over the fixtures (`AuthApiHarness`) and over a mocked data
    source.

- [X] T064 [US7] Use cases in `lib/features/saved/domain/usecases/`: `load_saved_usecase.dart`,
  `watch_saved_usecase.dart`, `save_programme_usecase.dart`, `remove_saved_programme_usecase.dart`
  (connectivity first: offline → `NetworkFailure`, nothing changes: FR-023). Tests in
  `test/features/saved/domain/usecases/`.
  - Implement notes: Load has no connectivity pre-check: a loaded list answers from memory offline.
    Store registered with `registerSingleton` (the cleaner needs the instance), as
    `SelectionStore`. Mocks in `test/features/saved/saved_mocks.dart`, samples in
    `saved_samples.dart`.

- [X] T065 [US7] `HeartCubit` (one programme: saved / pending; toggle; effects `saved` → F.7,
  `failed` → F.8 with Retry, `offline`, `programmeGone` → notice) in
  `lib/features/saved/presentation/bloc/heart_cubit.dart`. Test:
  `test/features/saved/presentation/bloc/heart_cubit_test.dart`.
  - Implement notes: `HeartCubit` is keyed by programme id and takes the `Programme` at tap time.
    F.7 shows when the watched list first shows the optimistic row (before the reply; never
    offline). Offline → `offlineBanner` (neutral). A 401 shows nothing (Sign in takes over). A
    failed load leaves the heart enabled; the next tap retries it.

- [X] T066 [US7] `HeartButton` in `lib/features/saved/presentation/widgets/heart_button.dart`
  (`AppIconButton` outlined, `selected`; guest → `requireAccount` with F.9's prompt and `returnTo`
  = P.1's location + `save=1`), plugged into `programmeBarLeading` in
  `lib/app/router/catalogue_slot_builders.dart`. Test:
  `test/features/saved/presentation/widgets/heart_button_test.dart`.
  - Implement notes: Guest gate in the app layer, as Phase 8 did: `programmeHeart` in
    `catalogue_slot_builders.dart` reads `AuthBloc` and gives a guest `HeartButton.guest` →
    `requireAccount`. `HeartCubit` is provided lazily by P.1's route, so a guest never asks
    `Wishlist` (router-tested). F.9: `AccountPrompt` and the account sheet gain optional `icon`,
    `emphasis` and `stayLabel` ("Not now"); `AppConfirmSheet`'s bold body moved to the shared
    `src/emphasised_body.dart`; shared-components.md and the gallery updated. P.1's action bar (and
    the selection overlay) moved into the scaffold's `bottomNavigationBar`
    (`programme_details_bar.dart`), so F.7/F.8 float above Apply as drawn; goldens unchanged.

- [X] T067 [US7] Pending save: `onProgrammeOpened` reads `save=1` once; signed in → save, F.7,
  then `replace` the location without the flag (R9). Files: `lib/app/router/catalogue_slot_builders.dart`,
  `lib/app/router/catalogue_routes.dart`. Test: `test/app/router/guest_save_flow_test.dart` (Sign
  in and Create account paths; back doesn't save twice).
  - Implement notes: `savePendingProgramme` reads `save=1`, saves, then `replace`s without the
    flag; `replace` keeps the page key, so F.8 and Retry still work (tested with a 500). Router
    tests: Sign in and Create account paths (exactly GET, POST, GET), level kept, back doesn't save
    twice, "Not now" saves nothing, F.7's View → `/saved`.

- [X] T068 [US7] `SavedCubit` (list states, refresh, `remove` with Undo, failed removal restores)
  in `lib/features/saved/presentation/bloc/saved_cubit.dart`. Test:
  `test/features/saved/presentation/bloc/saved_cubit_test.dart`.
  - Implement notes: State is `SavedListState` (domain has `SavedState`). Only `NetworkFailure`
    maps to offline, as the catalogue cubits do. Undo waits for the in-flight removal before saving
    again at the old index. Effects compared by identity.

- [X] T069 [US7] Saved page F.1, F.3–F.6 in `lib/features/saved/presentation/pages/saved_page.dart`
  + widgets (`saved_row.dart`: logo, name, "{university} · {fee} / year", heart; the account note;
  Compare button shown with 2 or more; pull to refresh; "Removed from Saved" + Undo snackbar).
  Test: `test/features/saved/presentation/pages/saved_page_test.dart` (PTS, every state).
  - Implement notes: Rows are `AppListRow` with `AppRowLeading.logo` (40; the frame draws 44); the
    heart is feature-local (`saved_remove_heart.dart`). `AppIcons.cloud` (U+E08C) added. Compare
    shows at 2 or more, disabled until T076 passes `onCompare`. F.5/F.6 use `AppEmptyState` with
    the frames' icons. The live offline bar shows over any state, one bar at most.
  - Changed 2026-11-12 (Maro): the row heart is the shared `AppBareIconButton`
    (`lib/core/widgets/app_bare_icon_button.dart`).

- [X] T070 [US7] Saved tab: signed in → `SavedPage`, guest → G.4 (005), in
  `lib/app/router/tab_root_page.dart`; register saved in `lib/app/di/saved_dependencies.dart`
  (store's scope too). Tests: `test/app/router/tab_root_page_test.dart`,
  `test/app/di/saved_dependencies_test.dart`.
  - Implement notes: `TabRootPage` gives a signed-in student `SavedPage` with
    `sl<SavedCubit>()..start()`. `test/helpers/no_saved.dart` (`registerNoSaved`) added to the
    signed-in router harnesses. Router test: row → P.1 over the tab bar → back to Saved with no
    reload; sign-out on Saved makes no request.

**Checkpoint**: US7 independent test passes (two emulators or clear data for "another phone").

---

## Phase 10: User Story 8 — Compare programmes side by side (Priority: P2)

**Goal**: add from P.1 (C.4, C.5) and Saved (F.2); C.1–C.3, C.6; guests too.

**Independent test**: spec US8 — guest adds 3 → View → C.1 → only differences → remove → C.3 →
C.6.

- [X] T071 [P] [US8] `Comparison` entity (DM §4.1: "0–3, unique by `id`, in the order added";
  `add` → `full` at 3, `remove`, `replaceWith`) in `lib/features/compare/domain/entities/comparison.dart`,
  `ComparisonStore` in `lib/features/compare/data/comparison_store.dart`, repository contract + impl,
  use cases `add_to_comparison_usecase.dart`, `remove_from_comparison_usecase.dart`,
  `replace_comparison_usecase.dart`, `watch_comparison_usecase.dart`. Tests mirrored under
  `test/features/compare/`.
  - Implement notes: Entries are `ComparedProgramme(programme, logoUrl)`, not bare `Programme` (DM
    §4.1): `UniversityRef` has no logo, so P.1 adds with none and the replace and the page's
    refresh fill it. `add` → `AddToComparisonResult {added, full, alreadyIn}`. The repository is
    synchronous (nothing can fail). Extra `UpdateComparedProgrammeUseCase` for T073.
    `ReplaceComparisonUseCase(List<ComparisonPick>)` looks each pick up through catalogue's
    `GetProgrammeUseCase`; any failure leaves the comparison unchanged, not-found ones are skipped
    and named in `ReplaceOutcome.goneNames`. The store is not a `UserDataScope` (public data).

- [X] T072 [P] [US8] `ComparisonTable` builder (DM §4.2: rows programme, fee, duration, level,
  study mode, intakes, and scholarship "only when some programme has one"; each row hidden when
  `allMissing`, or when "only differences" is on and `allSame`; values formatted as P.1 does, by
  compare's own small formatter over the `Programme` entity and `core/utils/`, since compare can't
  import catalogue `presentation/`) and
  `shortUniversityName` in `lib/features/compare/presentation/widgets/`. Tests:
  `comparison_table_test.dart`, `short_university_name_test.dart` (all missing → hidden; all same
  → grey; "Not listed").
  - Implement notes: Programme names through `ltr()` (rule 6; P.1 uses `isolate()`). The fee row
    prints the bare fee (its label says per year). `ComparisonTable` takes optional `levels` so
    Arabic shows Arabic level names. A single column is never `allSame`; blank values count as
    missing. `comparison_parity_test.dart` checks compare's strings against P.1's real widgets in
    en and ar.

- [X] T073 [US8] `CompareCubit`: the stored `Programme`s render at once (offline too: spec Edge
  Cases); a refresh through catalogue's `GetProgrammeUseCase` updates them, a network or timeout
  failure keeps them, and only a confirmed not-found removes one with the notice (FR-034);
  `onlyDifferences` toggle; in `lib/features/compare/presentation/bloc/compare_cubit.dart`. Test:
  `test/features/compare/presentation/bloc/compare_cubit_test.dart`.
  - Implement notes: Refresh uses `GetProgrammeUseCase(refresh: true)`, keeps the old logo when the
    university is unlisted, and only a confirmed not-found removes (with `leftCatalogueNotice`).
    Levels from `GetExploreOverviewUseCase`. Removing a column shows no message (no frame draws
    one). States converted to freezed (also `heart_state` and `compare_button_state`); effects stay
    identity-compared.

- [X] T074 [US8] Compare page `lib/features/compare/presentation/pages/compare_page.dart` with
  `compare_table_view.dart` (label column pinned at the start, programme columns scrolling
  sideways when 3 don't fit, RTL mirrored, column header logo + short name + remove, a tap opens
  P.1) and C.6 (`compare_needs_more_view.dart`: "Open Saved" for signed-in students only). Route
  `AppRoutes.comparePath` (root, guest) in `lib/app/router/catalogue_routes.dart`. Tests:
  `test/features/compare/presentation/pages/compare_page_test.dart` (PTS; 360 × 640 scrolls),
  extend `apply_routes_test.dart` or `catalogue_routes_test.dart`.
  - Implement notes: One horizontal scroller; each row pins its label by offsetting it with the
    scroll and clipping the cells at its edge (mutation-tested at 360 in en and ar). Unscaled
    tokens `AppSizes.compareLabelWidth` (86) and `compareColumnMin` (88) are the minimums: each
    column is widened for its longest word (Maro, 2026-11-12: fit the longest word;
    `compare_column_widths.dart`), 3 columns still fit at 402, scroll at 360. Header logo 36 (`AppLogoTile.bar`; frame 40); the remove button has its own 48
    band; C.3's add button is solid, not dashed (`dotted_border` isn't in pubspec). C.6 draws the
    remaining card; "Open Saved" only with `onOpenSaved`, which the route passes for a signed-in
    student. Router test: `compare_routes_test.dart`.
  - Changed 2026-11-12 (Maro): headers match C.1 (`AppLogoTile.column`, 40; the X's 48 area
    overlaps the logo's top-end corner; reading order university, then remove); `dotted_border
    ^3.1.0` added for C.3's dashed add box (`AppStrokes.dashedOutline`); the fees note shows with 2
    too; `compareRemove` names the university (EN + AR, strings-for-review.md).

- [X] T075 [US8] `CompareButton` (hero, `selected` when in the comparison; C.4 snackbar with View;
  C.5 at 3) in `lib/features/compare/presentation/widgets/compare_button.dart`, plugged into
  `programmeHeroAction`; register compare in `lib/app/di/compare_dependencies.dart`. Tests:
  `compare_button_test.dart`, `test/app/di/compare_dependencies_test.dart`.
  - Implement notes: `AppIconButton.floating(selected:)` already draws C.4's navy fill. C.5 also
    shows View, as the frame draws. Removing from P.1 shows `compareRemoved` (done tone; no frame).
    Guests aren't gated; no `Wishlist` call (tested). `registerNoSelection` now also registers a
    compare cubit stand-in (`test/helpers/no_compare.dart`).

- [X] T076 [US8] F.2 pick-to-compare mode in `saved_page.dart` (header "{n} of {total} selected",
  Cancel, `AppCheckboxRow`s, a fourth can't be picked, "Compare {n} programmes" enabled at 2 →
  `ReplaceComparisonUseCase` through a cubit created in the Saved route builder → push compare).
  Test: extend `saved_page_test.dart`.
  - Implement notes: Pick mode lives in `SavedCubit` (`picking`, `picked` in order, `comparing`);
    F.1's Compare enters it. `SavedPage.onCompare` is now `Future<bool>
    Function(List<SavedProgramme>)`; the app layer (`saved_compare_handoff.dart`) runs the replace
    through `ComparePicksCubit`, provided lazily by the Saved tab, then pushes Compare (C.6 under
    2); a failure keeps pick mode. A fourth pick is a disabled checkbox row (announced disabled).
    System back leaves pick mode first. Core: `AppAppBar.large` gains an action link
    (`NavActionLink` extracted), `AppActionBar.primary` an icon (shared-components.md, gallery).
    The tab bar stays visible (the frame hides it).
  - Changed 2026-11-12 (Maro): pick mode hides the tab bar; the shell hosts `SavedCompareBar`
    through `AppShellScaffold.bottomBuilder` (`saved_pick_bottom.dart`), so messages float above
    it. `SavedCubit` and `ComparePicksCubit` are provided by the shell route (lazy; never for a
    guest); `SavedPage` no longer takes `onCompare`.

**Checkpoint**: US8 independent test passes, as a guest and signed in.

---

## Phase 11: Polish & cross-cutting

- [X] T077 FR-034 end to end: a programme or university missing on the next load is removed from
  the selection, the comparison and the Saved view with the notice. Test:
  `test/features/left_the_catalogue_flow_test.dart`.
  *Notes (implement)*: audit — the comparison (refresh and the Saved hand-off) and the
  universities (at the send, R7) already removed with the notice. Two gaps closed:
  - **Selected programme gone** (Edge Cases): `ReviewCubit.init` looks the programme up again
    (`GetProgrammeUseCase`, `refresh: true`); a confirmed `ProgrammeNotFound` shows
    `leftCatalogueNotice` (`ProgrammeLeftNotice`, now a sealed `ReviewNotice` beside
    `UniversitiesRemovedNotice`), then clears the selection and draft and leaves for Explore. Other
    failures keep everything; it never holds the send back.
  - **Saved** (Maro, 2026-11-12: "notice when the name is known"): a refresh where a held programme
    comes back with `program: null` drops it and names it from the previous list
    (`SavedFetch.leftCatalogueIds`, `SavedLoaded.leftCatalogue`, `SavedLeftCatalogueEffect`); a
    first load drops it silently, a programme missing from the reply goes silently. PROVISIONAL
    with `wishlist_item_null_program_PROVISIONAL.json`.
  - Decided by Maro, 2026-11-12: name one, count many. The notice names the university when one
    is removed (`leftCatalogueNotice`) and counts when several are (`applyUniversitiesGone`).

- [X] T078 [P] Privacy (FR-033, R14): the apply body and a `mine` reply through `Redactor` show no
  name or phone; `toString` of the draft, prefill, form and review states, `Student` hides them.
  Test: `test/features/apply/no_pii_in_logs_test.dart`.
  *Notes (implement)*: no `toString` leaked. Found and fixed a `Redactor.redactText` gap: a
  quoted multi-word value (`"fullName":"Test Learner"`) was masked only to its first space; a
  quoted value is now masked to its closing quote (escapes handled; unterminated masks the rest).
  Only the repositories log, and only the failure type or status code.

- [X] T079 [P] Dev previews of every state for Maro's review (AP.1–AP.13, F.1–F.9, C.1–C.6 and
  the token-drawn ones) in `lib/app/dev/apply/`, `lib/app/dev/saved/`, `lib/app/dev/compare/`, linked
  from `lib/app/dev/dev_tools_page.dart`, as 005's catalogue previews. Test:
  `test/app/dev/previews_smoke_test.dart`.
  *Notes (implement)*: `ApplyPreviewPage`, `SavedPreviewPage`, `ComparePreviewPage` at
  `/dev/apply`, `/dev/saved`, `/dev/compare` (rows in Dev tools); shared host in
  `lib/app/dev/saved_compare/`. Each entry runs the real cubits over stubs, with its own session
  and stores (nothing from get_it). Not previewable: U.1's bar above the tab bar, the compare
  table at 360 pt, logos. AP.9 "programme left the catalogue" added with T077.

- [X] T080 [P] Router flows from RT §1 in one suite: `test/app/router/spec006_routing_test.dart`
  (guest Continue → sign in / create account → `/apply`; F.9 → P.1 saved, flag gone; Sent → back →
  Explore; `accessOf` for each new path; cold `/apply` with no selection → Explore).
  *Notes (implement)*: all RT §1 flows behaved as described; no router change.

- [X] T081 [P] Docs: `docs/design/programs/README.md` (P.6 rows → removed, AP flow), the code maps
  in `docs/design/apply/README.md`, `favourites/README.md`, `compare/README.md`;
  `specs/005-university-discovery/contracts/catalogue-routing.md` note (P.6 removed, slots);
  the fixture READMEs.
  *Notes (implement)*: also `docs/design/guest/README.md` (G.3 no longer P.6). AP.1's caption:
  P.1's bar showed 005's "Free · about 3 minutes"; it now shows `applyNextHint` as the frame does,
  and `programmeApplyHint` is removed (005 docs noted).

- [X] T082 Finish `specs/006-apply-saved-compare/strings-for-review.md` with every no-frame string
  (key, EN, AR, where).
  *Notes (implement)*: 123 keys added by 006; 28 no-frame strings were listed already, the other
  95 appear on frames. The unused `applyErrorNoUniversities` and `applySending` (AP.10 shows a
  spinner) were deleted on 2026-11-12 (Maro); 121 keys added, 27 listed, 94 on frames.

- [X] T083 Coverage: `fvm flutter test --coverage` then `fvm dart run tool/check_coverage.dart`:
  domain + data ≥ 80%, blocs/cubits ≥ 80% for `features/apply`, `saved`, `compare`.
  *Notes (implement)*: 7218 tests + 8 goldens pass. Gate: domain + data 98.7 %, blocs 99.5 %.
  Per feature (domain + data / blocs): apply 98.1 / 99.7, saved 98.3 / 100, compare 97.9 / 98.0.
  After the T084 fixes: 7238 tests + 8 goldens pass.

- [X] T084 Device checks on the emulator (quickstart scenarios 1–8), EN and AR, text scale 1.3,
  360 × 640, **after asking Maro for the account** (his or a throwaway); masked UI dumps where the
  name, email or phone shows. Record results in `specs/006-apply-saved-compare/quickstart.md`.
  iOS simulator: not available on Linux (recorded as open, as 004/005).
  *Notes (2026-11-12, open)*: Maro chose a new throwaway, up to 4 real sends, and a data clear
  for scenario 6. Blocked: the dev server answered 503 from about 13:35 and still did at the end of the
  session, so scenarios 1–8 have not run (no account made, 0 sends used). Done without the server: P.1's
  caption, and every 006 dev preview in AR at 360 × 640 and text scale 1.3. Defects found and fixed:
  - compare columns split words → each column widens for its longest word (Maro, "fit the longest
    word"; the label column is 95 at scale 1.0, the frame's 86 couldn't hold "Programme");
  - "·" starting a line, and a lone "3" in C.4's snackbar → no-break spaces (`app_list_row.dart`,
    the apply/compare ARB values; `test/l10n/no_break_separator_test.dart`);
  - preview fee samples now use the server's formats (`7000$`, `6000 $`, `5800`).
  Results are in quickstart.md. Rerun scenarios 1–8 when the server is back.
  *Rerun (2026-11-12, server back at 15:25)*: scenarios 1–8 PASS in EN and AR (AR at 360 × 640,
  text scale 1.3) with one new throwaway; 3 of the 4 approved sends used. The confirm list passed
  (C.4's count, Arabic fees, Compare columns with real names; Review's "·" inferred from the same
  row on AP.6). "{fee} / year" now keeps together with no-break spaces. iOS: open (no simulator on
  Linux). Results in quickstart.md.

- [X] T085 Maro reviews the Claude-drawn and token-drawn frames and `strings-for-review.md` on the
  emulator; apply his changes.
  *Notes (2026-11-23)*: reviewed on the Android emulator (dev profile build of `956992f`), with
  Phase 13's Country field, its sheet, Review's Country row and the Arabic step counter (T115).
  Maro: "every thing is okay"; no changes.

- [X] T086 At the PR: CLAUDE.md §15 row 006 → 🟡 with what it waits on (T084 iOS, T085, the
  release blockers); PR into `dev` with spec link, what changed, EN + AR screenshots (no personal
  data), test notes, and the release blockers (since 2026-11-22 only: capture the new application
  contract on prod, and prod's `Wishlist` untested with an account; `countryCode` and the
  department rule no longer block); no Claude signature line in the PR body. ✅ only once the
  blockers clear and Maro approves.
  *Notes (2026-11-12, partly done)*: §15 row 006 → 🟡 with what it waits on (Maro: "edit §15,
  stop before the PR"). The PR waits for Maro.
  *Notes (2026-11-23)*: PR #7 into `dev` opened (Maro: "Update §15, commit, open PR"), with the
  spec links, EN + AR screenshots from Dev tools' previews on `pr-assets`, test notes and the two
  release blockers (prod capture of the new contract; prod `Wishlist` untested). §15 row 006 stays 🟡.

---

## Phase 12: The new application contract (2026-11-21)

**Purpose**: the backend changed `Application/*` and the app must follow ([research
R16](research.md)): one application per send, a body with a department and one programme record per
university, a real `Application/mine` list, and plain-envelope errors. Maro's decisions
(2026-11-21): update 006 now; `departmentId` is the subject programme's; AP.3 lists only
universities whose record is in that department (PROVISIONAL); `countryCode` stays unsent; scenarios
1, 4 and 5 are rerun on the device. Contracts: API §2.1, §2.2; data model §1.1, §2.4–§2.6. Run after
Phase 11.

- [X] T087 Fixtures: replace the apply fixtures with the 2026-11-21 captures per API §2.1 and §2.2,
  in the file shape of `test/fixtures/api/core/` (`{status, headers, body}`; body unchanged), from
  `~/Projects/apply_uni/api-captures/2026-11-21/`. Add `apply_success_200`, `apply_duplicate_200`,
  `apply_empty_items_400`, `apply_blank_name_400`, `apply_unknown_university_400`,
  `apply_unknown_programme_400`, `apply_mismatch_400`, `apply_mixed_department_400`,
  `apply_country_code_400`, `apply_old_body_400`, `mine_empty_200`, `mine_one_200`,
  `mine_three_200`; keep `apply_no_token_401` (2026-11-10). Retire `apply_updated_200`,
  `apply_country_code_500`, the problem+json 400s, `mine_none_400`, `mine_one_two_universities_200`
  and `mine_list_PROVISIONAL`. Rewrite `test/fixtures/api/apply/README.md` (source 2026-11-21, a
  table of fixtures, no PROVISIONAL list). Test: parsing tests in
  `test/features/apply/apply_fixtures_test.dart` (status, envelope and the fields the app reads for
  each fixture).
  *Implement (2026-11-21)*: 14 fixtures from the 2026-11-21 captures (dev, dev-errors); 7 retired; README rewritten.

- [X] T088 Data models and data source: `ApplyRequestModel` (the new body: `fullName`, `phone`,
  `departmentId`, `items`; no `countryCode` key at all), `SubmitApplicationResponseModel`
  (`applicationId: int`, `items[{programId, programName, universityId, universityName}]`; `sheetId`,
  `departmentId`, `createdDate` read, not mapped), the `mine` models (`data.applications`, each with
  `applicationId`, `items`), in `features/apply/data/models/`;
  `ApplyRemoteDataSource.getPastApplications` parses `data.applications` and the 400 "No application
  yet." branch is removed. `toString` of every model names no personal value (FR-033). Tests: model
  tests and `test/features/apply/data/apply_remote_data_source_test.dart` against the new fixtures
  (the request body has no `countryCode` key).
  *Implement (2026-11-21)*: `countryCode` key absent; `mine` parsed from `data.applications`; the 400 "No application yet." branch removed.

- [X] T089 Domain: `ApplyItem(programmeId, universityId)`, `ApplyParams` (`departmentId`, `items`),
  `ApplicationSent.applicationId: int`, `PastApplication` with `PastApplicationItem` list,
  `DuplicateCheck.seenRecordIds: Set<int>` (DM §2.4–§2.6), in `features/apply/domain/entities/`.
  Tests: the entity and use-case tests under `test/features/apply/domain/` updated.
  *Implement (2026-11-21)*: `ApplyItem`; int application ids throughout; `PastApplication` with items.

- [X] T090 Repository error mapping per API §2.1 in
  `features/apply/data/repositories/apply_repository_impl.dart`: 200 → `ApplicationSent`;
  "Invalid items: …university not found." / "…program not found." → `UniversitiesGone`; "Full name
  is required." → `ValidationFailure` keyed `fullName`; "Select at least one program and
  university." → `ValidationFailure` keyed `universities`; other 400s and 5xx → `ServerFailure`; the
  problem+json 400 mapping kept. Test: `test/features/apply/data/apply_repository_impl_test.dart`,
  one case per captured fixture.
  *Implement (2026-11-21)*: "Invalid items: … not found." → `UniversitiesGone`; "Full name is required." → `fullName`; "Select at least one …" → `universities` (Review shows the generic send error); the rest → `ServerFailure`.

- [X] T091 The programme key gains the department (DM §1.1): `ProgrammeKey` in
  `features/apply/domain/programme_key.dart`, `FindOfferingsUseCase`, `SelectionStore`, the refresh
  and AP.2's switch follow; Review builds `ApplyParams` from `selection.subject.departmentId` and
  each offering's own programme (`offering.programme.id`, `offering.universityId`). Tests in
  `test/features/apply/`: a mixed-department pair (BSc (Hons) Computer Science: programme 45 at
  university 1 in department 6 vs programme 1784 at university 19 in department 30) is not offered
  together; switching to the same name in another department asks first (AP.2); the send body
  carries the subject's department and one programme per university.
  *Implement (2026-11-21)*: `ProgrammeKey` gains `departmentId`; offerings, refresh, start and switch follow; duplicate and lost-reply checks still match by name (and level) only.

- [X] T092 Duplicate and lost-reply checks per item (R16, DM §2.6): "already applied" matches each
  item's normalised programme name (and its level when the catalogue answers) with a selected
  university; the lost-reply check opens Sent only for an application not in `seenRecordIds` whose
  items cover every selected university with the selection's programme name. Tests: the use-case
  and `ReviewCubit` tests updated, plus one through the real repository with `mine_three_200.json`
  that shows "Already applied" for the right universities (not just that parsing works).
  *Implement (2026-11-21)*: Per item; end-to-end test `duplicates_end_to_end_test.dart` from `mine_three_200.json`.

- [X] T093 Dev previews and the remaining fallout: `lib/app/dev/apply/` stubs, the DI, strings that
  mention the old rule, docs and READMEs (`docs/design/apply/README.md`). Full checks: analyze,
  format, tokens, `fvm flutter test --exclude-tags golden`, goldens, coverage (T083's gates).
  *Implement (2026-11-21)*: Analyze, format, tokens clean; 7276 tests and 8 goldens pass; coverage domain + data 98.2 %, blocs 99.5 % (apply blocs 100 %).

- [X] T094 Device recheck: quickstart scenarios 1, 4 and 5 in EN and AR at 360 × 640 with text
  scale 1.3, with a new throwaway account (Maro, 2026-11-21) and at most 3 real sends; masked
  dumps where the name or phone shows (as T084). Record the results in `quickstart.md`. iOS stays
  open (no simulator on Linux).
  *Implement (2026-11-21)*: scenarios 1 (EN), 4 and 5 (AR, 360 × 640, 1.3) and the department check PASS; 3 of 3 sends accepted with the new body; no 400, crash or overflow in logcat (quickstart.md, "Recheck after Phase 12").

- [X] T095 CLAUDE.md §15 and the constitution sync, and the backend note (status only, no rule
  change): §15's 006 blocker paragraph and a changelog line (stays v1.15);
  `.specify/memory/constitution.md` mirrors it (v1.15.2); `backend-note.md` gains "The new
  contract, 2026-11-21".
  *Notes*: done 2026-11-21 with the docs update.

---

## Phase 13: the student's country, and the department rule made final (2026-11-22)

**Purpose**: the dev server now accepts `countryCode` and lists its countries ([research
R17](research.md)), and Maro made "same department only" the final V1 rule. The apply form gets a
required **Country** field (AP.7 / AP.8, after the phone) that starts on the phone's country, lists
the server's countries with the app's names, and is always sent; Review (AP.9) shows it. Maro's
decisions (2026-11-22): "Keep it as the final rule" (department); "Token frame, reuse phone sheet"
(the field, CLAUDE.md §8 v1.12: no Claude Design frame, recorded in plan.md Complexity Tracking,
reviewed with T085). Contracts: API §2.1, §2.3; data model §1.1, §2.3, §2.4, §2.4a. Run after Phase
12. **Every task leaves the build and the tests green**: a task that changes a signature updates its
call sites and tests in the same task (CLAUDE.md §12). The page tests follow the PTS above.

**The country rule, one place**: the effective country is the draft's `homeCountryIso` when set, else
the phone's country. It is required. When the server's list is *usable* (loaded with at least one
country the app has a name for) the code must be in it; when the list failed, is offline or is empty,
the catalogue's code is accepted (the server is lenient) and the list never holds the send back.

- [X] T096 Fixtures: add `countries_200` (the full captured reply, all 239 entries) and
  `apply_country_code_200` (from `apply_cc_EG.json`; the request used the fake name "Devcheck
  Tester" and phone "+201012345678") in the file shape of `test/fixtures/api/core/`
  (`{status, headers, body}`; body unchanged), from
  `~/Projects/apply_uni/api-captures/2026-11-22/dev-country/raw/` (`countries.json`,
  `apply_cc_EG.json`). Keep `apply_country_code_400` (a real captured shape). Do not add a Countries
  401 fixture (the 401 was seen on prod on 2026-11-13, read-only; not kept). Update
  `test/fixtures/api/apply/README.md` (the 2026-11-22 source, two table rows, 14 → 16 files, what
  `apply_country_code_400` and `_200` show) and `test/features/apply/apply_fixtures.dart`
  (`applyFixtureNames`). Test: `test/features/apply/apply_fixtures_test.dart` (16 files, envelope,
  status and name agree; `countries_200` has 239 entries with a two-letter upper-case `id`, an
  alpha-3 `iso`, a `name` and a `phoneCode`; `AD` is first, `KSA` is not an `id`; the 400 message is
  "Unknown country code 'EG'."; the 200 is "Application submitted successfully").

- [X] T097 [P] Strings, EN + AR, in `lib/l10n/app_en.arb` and `app_ar.arb` (regenerate with
  `fvm flutter gen-l10n`; first, so the widgets can use them), proposed in `strings-for-review.md`
  ("Phase 13", to be confirmed when built): label `applyCountry` "Country" / "الدولة" (also Review's
  row, as `applyFullName` is); `applyCountrySheetTitle` "Choose your country" / "اختر دولتك";
  `applyCountrySearchHint` "Search countries" / "ابحث عن دولة"; `applyErrorCountry` "Choose your
  country" / "اختر دولتك"; `applyErrorCountryRejected` "Choose your country again" / "اختر دولتك مرة
  أخرى"; `applyCountriesLoadError` "Couldn't load the countries" / "تعذّر تحميل الدول". Not added (the
  phone sheet already has equivalents): "Selected", "All countries" and the no-results title and body
  (T105 reuses them). Update `strings-for-review.md`'s counts if the new keys change them. Tests:
  `test/l10n/arb_parity_test.dart` (EN/AR parity) and the no-break-separator test still pass.

- [X] T098 Domain (DM §2.3, §2.4, §2.4a), in `features/apply/domain/`: `ApplyCountry(code,
  serverName)` in `entities/apply_country.dart`; the contract `ApplyCountriesRepository`
  (`Future<Either<Failure, List<ApplyCountry>>> getCountries()`) in
  `repositories/apply_countries_repository.dart`; `GetApplyCountriesUseCase` in
  `usecases/get_apply_countries_usecase.dart` (not `LoadCountriesUseCase`, which loads the app's own
  names in `core/utils/`); `ApplyParams.countryCode` (`String`, required, alpha-2 upper case; its doc
  comment replaces "never sent"); `ApplicationDraft.homeCountryIso` (`String?`, default `null` =
  follows the phone's country; in `props`; `toString` stays `<redacted>`) with a getter for the
  effective country (`homeCountryIso ?? countryIso`). Call sites updated in this task:
  `ReviewCubit._paramsOf` passes the draft's effective country, and every test or sample that builds
  an `ApplyParams` (`test/features/apply/apply_samples.dart`, the use-case, repository, cubit and
  preview tests) gets a country; the existing `const ApplicationDraft(...)` calls compile unchanged.
  Tests under `test/features/apply/domain/` (entity equality, `toString` hides the country, the
  effective country, the use case's pass-through and failure) and `review_cubit_test.dart` (the
  submitted params carry the code: the picked one over the phone's).

- [X] T099 [P] Countries data source and model, in `features/apply/data/` (after T098, for
  `toEntity()`): `models/apply_country_model.dart` (`freezed` + `json_serializable`, written from
  `countries_200`: `id`, `name`, `iso`, `phoneCode`; the last two read, not mapped; an entry without a
  string `id` is dropped; `data: []` → empty list); `ApplyRemoteDataSource.getCountries` on
  `ApiEndpoints.dropdownCountries` (the constant already exists; check, don't add one) through the
  existing client and envelope handling in `core/network/`. Tests:
  `test/features/apply/data/models/apply_country_model_test.dart` and
  `test/features/apply/data/datasources/apply_remote_data_source_test.dart` against `countries_200`
  (239 entries, the first and last, `KSA` absent) and an empty `data`.

- [X] T100 [P] `ApplyRequestModel` sends `countryCode` again, always (API §2.1; after T098): the key
  is in the body for every send, copied from `ApplyParams.countryCode`. The class's doc comment ("no
  `countryCode` key at all") is rewritten (`toString` still names no value). Tests that asserted the
  key's absence are flipped: `test/features/apply/data/models/apply_models_test.dart` (the key is
  there, `"EG"`), `test/features/apply/data/datasources/apply_remote_data_source_test.dart` (line 54:
  the body has `countryCode`), and the `apply_country_code_200` replay.

- [X] T101 Countries repository and session cache (after T098, T099): `features/apply/data/
  repositories/apply_countries_repository_impl.dart` (`ApplyCountriesRepositoryImpl`) keeps the
  parsed list in memory for the session; a failed load is not kept (the next call retries);
  concurrent calls share one request; implements `UserDataScope` (`core/storage/
  user_data_cleaner.dart`): `onSignedOut` drops the list, `onSessionExpired` keeps it (the list
  isn't personal data; the same student returns). Registered in `app/di/apply_dependencies.dart`
  beside the other repositories, with `sl<UserDataCleaner>().register(…)` as the selection store
  does; the use case is a lazy singleton (the form cubit's factory takes it in T106). Errors are
  mapped like the other apply calls (`NetworkFailure`, `TimeoutFailure`, `UnauthorizedFailure`,
  `ServerFailure`, never a throw). Tests: `test/features/apply/data/repositories/
  apply_countries_repository_impl_test.dart` (success, each failure, cache hit, failure not kept
  and retried, sign-out drops it, expiry keeps it) and `test/app/di/apply_dependencies_test.dart`
  (the registrations; the cleaner holds the scope).

- [X] T102 [P] Apply error mapping for the country, in `features/apply/data/repositories/
  apply_repository_impl.dart` (after T096): 400 "Unknown country code '…'." (matched
  case-insensitively by its prefix, never shown) → `ValidationFailure` keyed `country`. The class's
  doc comment (line 24, which lists it under `ServerFailure`) is rewritten; contracts §2.1 and
  research R16 already say so. Test: `test/features/apply/data/repositories/
  apply_repository_impl_test.dart`: `apply_country_code_400` now gives `ValidationFailure{country}`
  (moved out of the `ServerFailure` list), and `apply_country_code_200` gives `ApplicationSent`.

- [X] T103 [P] Privacy for the country (FR-033, R17; after T098): `Redactor` masks the exact key
  `countrycode` (it has neither "name" nor "phone" in it, and the exact key `code` doesn't cover it),
  so the apply body and a `mine` reply with a non-null `countryCode` show no country in logs or
  Sentry (`SentryScrubber` delegates to `Redactor`, `lib/core/logging/sentry_scrubber.dart`: check
  it, no second key list). `toString` of `ApplicationDraft`, `ApplyParams`, `ApplyRequestModel` and
  (T106) the form state names no country. File: `lib/core/logging/redactor.dart`. Tests:
  `test/core/logging/redactor_test.dart` (the key, in a nested body), `sentry_scrubber_test.dart`
  (an event carrying `countryCode`) and `test/features/apply/no_pii_in_logs_test.dart` (the send
  body and `mine_one_200` with a country, then the `toString`s).

- [X] T104 [P] The country choices (pure, no widget; after T098), in
  `features/apply/presentation/bloc/country_choices.dart`: from the server's `ApplyCountry` list and
  the app's `CountryCatalog` (`core/utils/`; its `dart:ui` import keeps it out of domain), build the
  options the sheet shows: the server's `code` joined with the catalogue's `iso`; codes with no
  catalogue name are dropped (the 9: AN, AQ, BV, CS, GS, HM, PN, TF, UM); catalogue countries the
  server doesn't list are not offered (the 15 in R17, RS among them); a sub-`CountryCatalog` of the
  matched options gives the sort and the search in the shown language. Also the validation of the
  effective country (the rule above): empty → required; list usable → must be in the matched list;
  list failed, offline or empty → accepted when the catalogue knows the code. Test:
  `test/features/apply/presentation/bloc/country_choices_test.dart` against `countries_200` and the
  real `assets/data/countries.json` (239 listed → 230 offered; RS, ME, SS, XK, CW, SX not offered;
  AN not listed; EG, SA offered; EN and AR sort and search; the four validation cases, an empty list
  included).

- [X] T105 [P] The names-only country sheet, in `core/widgets/app_country_code_sheet.dart` (and
  `pick_country_code.dart` for the phone, unchanged in behaviour): `AppCountryItem.dialCode` becomes
  optional (null shows no code, no empty column); the sheet gains the states **loading** (shimmer
  rows from `core/widgets/`), **error with Try again** and **offline** (the app's offline state),
  chosen by a status the caller supplies and can change while the sheet is open (the list arrives
  after it opens). Search, the selected row first, "All countries" and the no-results state are the
  phone sheet's: **reuse** `countrySheetSelected`, `countrySheetAll`, `countrySheetNoResultsTitle`
  and `countrySheetNoResults` ("No countries match your search.") rather than a text with the query,
  which would need a sheet API change. RTL (`EdgeInsetsDirectional`), tokens only, 48 × 48 rows,
  text scale 1.3 without overflow, semantic labels. Gallery entries (loading, error, offline, names
  only) in `lib/app/dev/gallery/sections/sheets_section.dart`. Tests:
  `test/core/widgets/app_country_code_sheet_test.dart` (the new states, no dial code, search in EN
  and AR, the phone's use unchanged; the PTS) and the gallery test for the section; if a golden
  covers this sheet, regenerate it (none under `test/core/widgets/goldens/` does today).
  *Notes (2026-11-22)*: the sheet's status type is its own file, `core/widgets/app_country_sheet_status.dart` (`AppCountrySheetStatus`: ready, loading, error, offline), with a `country_row_skeleton.dart` in `core/widgets/src/`. A helper `showAppCountrySheetBuilt` opens the sheet from a builder, so a caller can rebuild it while open (the form's `pick_home_country.dart` wraps it in a `BlocBuilder`); `showAppCountrySheet` for the phone is unchanged in behaviour.

- [X] T106 The form's state and cubit (after T098, T101, T104), in
  `features/apply/presentation/bloc/`: `ApplyField.country` (after `phone`; `fieldsToFix`,
  `onlyPhoneMissing`, AP.8's count banner and `isFormValid` follow; every exhaustive use of
  `ApplyField` in `apply_form_page.dart` and `apply_form_fields.dart` is updated so the build
  passes); `ApplyFormState` gains the draft's `homeCountryIso`, the country choices with a status
  (`loading` / `loaded` / `failed` / `offline`), the effective country with its name from the
  catalogue at once (no wait for the server), and `countryError` (once shown: required, not in the
  usable list). `ApplyFormCubit`: takes `GetApplyCountriesUseCase` (the DI factory at
  `app/di/apply_dependencies.dart:140` and the preview kit's `formCubit()` at
  `lib/app/dev/apply/apply_preview_kit.dart:197`, with a minimal stub, are updated here; T111 adds the
  previews); `init()` loads the server list besides the catalogue, `reloadCountries()` is the
  sheet's Try again; the phone's `selectCountry` moves the Country field only while `homeCountryIso`
  is `null`; `homeCountrySelected(CountryOption)` sets it; `serverRejected` accepts
  `ApplyField.country`; an edit of the country clears its server error; `_keepDraft` stores
  `homeCountryIso`; `_initial` reads it from the same student's draft (a draft without it, and a
  fresh pre-fill, start on the phone's country). `toString` names no country. Tests:
  `test/features/apply/presentation/bloc/apply_form_cubit_test.dart` (follows the phone until picked
  and not after; starts empty for a phone country the server doesn't list, e.g. RS; list failed,
  offline and empty accept the phone's country; Review blocked only by an empty or not-listed
  country with a usable list; Try again after a failure; a rejected country is marked and cleared by
  an edit; the draft round trip with and without the country) and the state's getters.
  *Notes (2026-11-22)*: the sheet's options follow the same rule as the validation (`ApplyFormState.countryOptions`): a list that loaded but is empty, or holds no country the app can name, makes the sheet offer the whole catalogue, as do the failed, offline and loading states (plan.md Complexity Tracking; data-model §2.4a; spec FR-012a's edge case; Maro, 2026-11-22: "Keep both").

- [X] T107 The Country field and its sheet on the form (AP.7 / AP.8; Maro, 2026-11-22: "Token frame,
  reuse phone sheet"; after T097, T105, T106):
  `features/apply/presentation/widgets/apply_country_field.dart` (one public widget: a token-drawn
  field row after the phone, label, the name, a trailing chevron that mirrors in Arabic, the error
  text, 48 × 48 minimum, semantic label and value, tokens only) and `pick_home_country.dart` (opens
  T105's sheet over a `BlocBuilder` on the form cubit, so the list arriving after the sheet opens,
  and Try again, update it). Wired into `apply_form_fields.dart` (`ApplyFieldControls` gets the
  country's key and focus node so the first field to fix scrolls into view) and `apply_form_page.dart`.
  Messages: "Choose your country" (required, not in the list), "Choose your country again" (rejected
  by the server). Tests (PTS): `test/features/apply/presentation/pages/apply_form_page_test.dart`:
  after the phone; starts on the phone's country (EG, and a +381 account shows an empty field with
  the error once Review is tapped); follows the phone until picked; the sheet shows names only,
  search in EN and AR, loading, error and Try again, offline; an empty list still lets Review open;
  the pick shows and is kept after Review and back; the rejected state; EN and AR (RTL), text scale
  1.3 and 360 × 640 without overflow; the 48 × 48 target.
  *Notes (2026-11-22)*: the field row is a new shared component, `AppSelectField` (`lib/core/widgets/app_select_field.dart`, the §8 "dropdown and picker"): features may import only the widgets barrel and the row needs private `src/` pieces (plan.md Complexity Tracking; Maro: "Keep both"; test `test/core/widgets/app_select_field_test.dart`). `apply_form_page.dart` scrolls the first field to fix into view with `Scrollable.ensureVisible` (unawaited), using the country's key and focus node.

- [X] T108 [P] Review's details row (AP.9; after T097, T098), in
  `features/apply/presentation/widgets/review_details_section.dart` and `review_page.dart`: a
  "Country" row after the phone, showing the country's name in the shown language from the catalogue
  (the effective country; the code if the catalogue lacks it), wrapping in two lines, never the
  server's name. Test (PTS): `test/features/apply/presentation/pages/review_page_test.dart` (EN and
  AR, the row's name, the Edit that returns to the form, text scale 1.3).
  *Notes (2026-11-22)*: `ReviewCubit` takes `loadCountries` (`LoadCountriesUseCase`, the app's own names) and `ReviewState` holds `countryNames`; `init` starts the load without awaiting it (awaiting hung the preview tests), so the row can show the code for a moment before the names arrive (in the app the form has usually loaded them already). Plan.md Complexity Tracking; Maro: "Keep both".

- [X] T109 Review sends the country back to the form when the server rejects it (after T102, T106),
  in `features/apply/presentation/bloc/review_cubit.dart`: `_invalidFields` and the guard include a
  blank country; `_fieldOf` maps the keys `country` / `countrycode` to `ApplyField.country`, so
  `ValidationFailure{country}` (T102) sets `backToForm` to `{ApplyField.country}` and the form marks
  it "Choose your country again" (as "Full name is required." → `fullName`). Tests:
  `test/features/apply/presentation/bloc/review_cubit_test.dart` (a country rejection goes back to
  the form with the field; the selection and the draft are kept) and an end-to-end case through the
  real repository with `apply_country_code_400.json` in `test/features/` beside
  `test/features/apply/domain/usecases/duplicates_end_to_end_test.dart`'s style.
  *Notes (2026-11-22)*: no deviation from the text above.

- [X] T110 [P] The department rule is final (Maro, 2026-11-22): in `lib/`, the PROVISIONAL note in
  `features/apply/domain/entities/programme_key.dart`'s doc comment is replaced by "final for V1
  (Maro, 2026-11-22); a later spec may lift it"; no other `lib/` or `test/` text calls the
  department rule provisional (grep `PROVISIONAL` and "department" under `lib/features/apply`,
  `lib/app/dev/apply`, `test/features/apply`; the Saved `program: null` items stay PROVISIONAL, they
  are unrelated). Docs: `docs/design/apply/README.md` (line 38's "countryCode is never sent" note
  and the AP.3 department note), the 005 contracts note if it says so; the 006 docs were updated with
  this phase (recheck at T114).
  *Notes (2026-11-22)*: no deviation. `docs/design/apply/README.md` (the country note and the AP.3 department note) was updated; T114 rechecked the 006 docs.

- [X] T111 [P] Dev previews for Maro's review (as T079; after T106, T107, T108), in
  `lib/app/dev/apply/`: a countries stub (`apply_preview_repository.dart` or a sibling) with kinds
  in `apply_preview_kinds.dart` (ok, loading, failed, offline), samples in
  `apply_preview_samples.dart` (the server's list with RS missing; an account with a +381 phone), the
  kit (`apply_preview_kit.dart`: the stub from T106 becomes real, and the seeded draft for Review
  carries `homeCountryIso`), and entries in `apply_preview_entries_flow.dart`: "AP.7 Apply form,
  country (starts on the phone's)", "AP.7 token-drawn: country sheet" (loading, error, offline,
  names only), "AP.8 Apply form, phone's country not listed", "AP.8 Apply form, country rejected",
  "AP.9 Review, country row". Test: `test/app/dev/previews_smoke_test.dart`.
  *Notes (2026-11-22)*: no deviation from the text above.

- [X] T112 Full checks (T083's gates): `fvm flutter analyze --fatal-infos --fatal-warnings`;
  `fvm dart format --output=none --set-exit-if-changed lib test tool`;
  `fvm dart run tool/check_design_tokens.dart`; `fvm flutter test --exclude-tags golden
  -r failures-only`; `fvm flutter test --tags golden`; `fvm flutter test --coverage
  --exclude-tags golden`; `fvm dart run tool/check_coverage.dart`. Record the test and golden counts
  and the coverage (domain + data, blocs, apply) in this task. No new file without its test; no
  apply golden exists, so the golden run is the core widgets' only.
  *Notes (2026-11-22)*: no deviation known. All seven pass: analyze clean, format 0 changed,
  design tokens 0 violations, 7436 tests, 8 goldens, coverage domain + data 98.8 %, blocs 99.6 %
  (apply alone: 98.8 % overall, domain + data 98.5 %, blocs 99.5 %).

- [X] T113 Device recheck on the Android emulator (as T094): **Claude asks Maro for a throwaway
  account first** (his or a new one; at most 2 real sends; masked UI dumps where the name or phone
  shows; EN and AR, AR at 360 × 640 with text scale 1.3). Checks: quickstart scenario 9. Record the
  results in `specs/006-apply-saved-compare/quickstart.md` ("Recheck after Phase 13"). iOS stays open
  (no simulator on Linux).
  *Notes (2026-11-22)*: done on the emulator, PASS; results in quickstart.md ("Recheck after Phase 13"): 2 real sends (the third not needed); `mine.countryCode` "SA" after the first, "EG" after the second. Not run: the +381 (Serbia) case, the field following the phone while untouched, EN at 360 x 640, iOS. Open observation: the AR step indicator is drawn "2 / 1" (not from Phase 13).

- [X] T114 Final docs: tick Phase 13 here; `quickstart.md` (the results of T113); the code map of
  AP.7 / AP.8 / AP.9 in `docs/design/apply/README.md` (the new widgets, `country_choices.dart`); the
  fixtures README (T096); `backend-note.md` ("Recheck, 2026-11-22: countryCode works", written with
  this phase; add the answers when the backend replies); CLAUDE.md §15's 006 paragraph and its
  changelog line and `.specify/memory/constitution.md` stay in sync (status only, no rule change;
  Maro approves; CLAUDE.md is the source of truth); T086's blocker text matches this phase.
  *Notes (2026-11-22)*: docs only, no `lib/` or `test/` change. Done: the code map of AP.7 / AP.8 / AP.9 in `docs/design/apply/README.md` (Country field, `AppSelectField`, `AppCountryCodeSheet` with `AppCountrySheetStatus`, `country_choices.dart`, Review's row); plan.md Complexity Tracking (`AppSelectField`, `ReviewCubit` loading the names, the whole-catalogue fallback); data-model §2.4a and the spec's edge case say the same about the fallback; backend-note question 6 (13 countries with `iso` "0  ") and the emulator result; quickstart's release gate (prod capture, prod Wishlist, iOS T084, Maro's review T085) and "Still open after Phase 13"; `strings-for-review.md`'s Phase 13 section matched to the ARB files, with the reused keys. CLAUDE.md §15 and `.specify/memory/constitution.md` (v1.15.3) agree with these docs and T086. Ticking is left to the lead.

- [X] T115 Fix: the Arabic step counter is drawn "2 / 1"; it must read "1 / 2" in both languages
  (found by T113, quickstart "Recheck after Phase 13", observation 4). The spaced slash is neutral,
  so in an RTL paragraph the bidi algorithm lays "1 / 2" out as "2 / 1" (the accessibility tree
  still reads "1 / 2"). One helper builds the count left to right, and the three places that show it
  use it: the step header (A.2, A.3, A.5) and the apply form's and Review's modal bars (AP.7, AP.9).
  The row's own RTL layout does not change. The auth frames draw "1 / 3" left to right; the apply
  frames draw "1/2" (README, AP.7), so both follow the same order. Tests: Arabic and English
  widget tests of `AppStepHeader`, the form and Review that read the paragraph's glyph boxes (the
  first number is at the left), and that the semantics label has no control characters.
  *Notes (2026-11-22)*: `AppLocalizations.stepCounterLtr(step, total)` (`lib/core/extensions/step_counter_l10n.dart`) wraps `stepCounter` with `ltr()` (LRI to PDI, `core/utils/bidi.dart`). `AppStepHeader`, `ApplyFormPage` and `ReviewPage` call it; the ARB strings are unchanged (EN draws as before). `withoutIsolates()` (new in `bidi.dart`) is the semantics label of the modal bar's trailing text and of the back bar's, so screen readers read "1 / 2" and never the marks; the step header keeps its "1 of 2" words label. Tests: `test/helpers/step_counter_expect.dart` (glyph-box order, with a self-check that a plain Arabic "1 / 2" is drawn reversed), `app_step_header_test.dart` (EN and AR), `apply_form_page_test.dart` and `review_page_test.dart` (AR, label "1 / 2" and "2 / 2"); existing tests that find the count use `stepCounterLtr`. No golden covers the step header. Not rechecked on the emulator.

---

## Dependencies & execution order

### Phases

- **Phase 1 (Setup)**: no dependency.
- **Phase 2 (Foundational)**: after Phase 1. Blocks every story.
- **US1 (Phase 3)** → **US2 (Phase 4)** → **US4 (Phase 5)**: the apply MVP, in order (the bar
  needs a selection; Continue needs the sheet).
- **US3 (Phase 6)**: after US1 (uses `FindOfferings` and `startApplying`).
- **US5 (Phase 7)**: after US4 (extends `ReviewCubit`).
- **US6 (Phase 8)**: after US2 and US4 (Continue, `/apply`).
- **US7 (Phase 9)**: after Phase 2 only; independent of the apply stories.
- **US8 (Phase 10)**: after Phase 2; T076 (F.2) needs US7.
- **Polish (Phase 11)**: after the stories it covers.
- **Phase 12 (the new application contract)**: after Phase 11; T087 → T088 → T089/T090 → T091 →
  T092 → T093 → T094.
- **Phase 13 (the student's country, and the department rule made final)**: after Phase 12; T096
  and T097 first; T098 (domain) → T099 / T100 / T102 / T103 / T104 (data models, request body, error
  mapping, privacy, choices: different files) → T101 (repository, after T099) and T105 (the sheet,
  [P] from the start) → T106 (cubit; after T101, T104) → T107 (the field; after T105, T106) → T108 /
  T109 / T110 / T111 → T112 → T113 (needs Maro's account) → T114. T085 and T086 stay open after it.

### Within a story

Entities → stores / data sources → repositories → use cases → cubits → widgets / pages → routes
and slots → DI.

## Parallel examples

- Phase 2: T005, T007, T008, T009, T010, T011, T012, T013 together (different files).
- US1: T022 and T023 together, then T024–T027.
- US2: T034 and T035 together after T033.
- US4: T038, T039, T040 together; T048 beside T047.
- US7 and US8 can run beside the apply stories once Phase 2 is done (different features).

## Implementation strategy

### MVP: pick a programme, several universities, and send one application

Phases 1–5 (US1, US2, US4). Stop and validate quickstart scenario 1 on dev.

### Incremental delivery

1. MVP (US1 + US2 + US4).
2. US3 (switch), US6 (guest sign-in), US5 (duplicates, PROVISIONAL list).
3. US7 (Saved), then US8 (compare).
4. Polish, device checks, Maro's review, PR.

## Notes

- Release blockers (CLAUDE.md §15), as of 2026-11-22: capturing the new application contract on
  prod, and prod answering `Wishlist` (untested with an account). `countryCode` is sent from the
  form's Country field (the dev server accepts it, Phase 13) and the one-department-per-application
  rule is final for V1 (Maro, 2026-11-22): neither blocks. The one-application-per-send change and
  the `mine` list are live on dev (Phase 12).
- Commit only when Maro asks; Conventional Commits (`feat(apply): …`, `feat(saved): …`,
  `feat(compare): …`, `test(…)`, `docs(006): …`).
