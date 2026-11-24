# Implementation Plan: Multi-Select Apply, Favourite Programmes & Compare

**Branch**: `006-apply-saved-compare` | **Date**: 2026-11-10 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/006-apply-saved-compare/spec.md`

## Summary

Students pick **one programme** and send it to **up to 5 universities** that offer it (same level,
same name, same department), in one application, with a review step and a pre-filled form. They keep
a **Saved** list of programmes on their account, and **compare** up to 3 programmes side by side
(guests too).

Approach:

- **Three new features**: `apply` (selection, form, review, sent, past applications), `saved`
  (wishlist, Saved tab, heart), `compare` (comparison screen). Each has its own in-memory store
  with a stream, read by route-scoped cubits: no third global bloc (research R3, R4).
- **Catalogue screens get slots** (`CatalogueSlots`): the app layer plugs in the heart, the
  compare button, Apply's handler, U.7's card and the selection bar, so `catalogue` imports no
  other feature (R3). P.6 is removed.
- **Finding offerings**: `programs?q={name}&degree={level}`, every page through 005's pool, then
  the exact-name rule and one record per university (first with a fee) (R6).
- **Applying** sends `{fullName, phone (+international), countryCode, departmentId, items:
  [{programId, universityId}]}`, one programme record per university (R2, R16; the body changed on
  2026-11-21, Phase 12; `countryCode` is sent since 2026-11-22, Phase 13, R17). The form has a
  required **Country** field (after the phone, starting on the phone's country) that lists the
  server's `Dropdowns/Countries` named by the app's catalogue; its data lives in `features/apply`.
  Past applications are read, as a real list, for the duplicate warning and the lost-reply check
  (R16; no longer PROVISIONAL). The department is the subject's, and AP.3 lists only universities
  whose record is in it: **final for V1** (Maro, 2026-11-22).
  Review checks the programme on open; `ProgrammeNotFound` clears the selection with the notice
  (FR-034 edge case; added 2026-11-12). When the send's check removes universities, the notice
  names the university if exactly one went (`leftCatalogueNotice`, name taken from the selection's
  offering before it is removed) and counts them if several did (`applyUniversitiesGone`) (Maro,
  2026-11-12: name one, count many).
- **Saved** loads the wishlist once per session (its items carry a programme summary), with
  optimistic add / remove / undo and the named 400s mapped (R9). A refresh that brings a held
  programme back with `program: null` drops it and names it from the previous list in the
  left-the-catalogue notice (FR-034; PROVISIONAL, the shape was never captured; Maro, 2026-11-12).
- **Sign-out cleanup**: a new `UserDataCleaner` in `core/storage/` that auth calls; apply and
  saved register (R5).
- **Shared components**: `AppSnackbar` gains a neutral tone and an action; new `AppCheckboxRow`,
  `AppSwitchRow`; `AppIconButton` gains a selected state (R13).

**Captured on 2026-11-10** on the dev server: 51 requests (three throwaway students, the last for
one confirmation send with the app's exact body), logged in
`api-samples-2026-11-10.json` (research R1). The wishlist endpoints are listed in research R1.

**Plan-time answers from Maro (2026-11-10)**, recorded in the spec and CLAUDE.md §15:

- the server keeps one application per student today: **the backend changes to one record per
  send**; 006 builds the list PROVISIONAL and its release waits (new §15 blocker; **live on dev
  since 2026-11-21**, below);
- `countryCode` gives 500: **the code goes inside the phone number**;
- reuse of 005's `programs` (with `q`), `programs/{id}`, `Universities` approved and listed in row
  006;
- the parts with no frame are **drawn from the tokens** for his review.

**Update of 2026-11-21 (Maro)**: the backend's new application contract is live on dev (research
R16, tasks Phase 12): one application per send, `Application/mine` lists them, the body carries a
department and one programme record per university. Decisions: update 006 now (the list stops
being PROVISIONAL); `departmentId` is the selection subject's; AP.3 lists "same department only"
(PROVISIONAL); `countryCode` stays unsent (every value answers 400 "Unknown country code"); the
device check's scenarios 1, 4 and 5 are rerun.

**Update of 2026-11-22 (Maro)**: the dev server now accepts a country code and lists its countries
(research R17, tasks Phase 13). Decisions: the form gets a required, token-drawn Country field
("Token frame, reuse phone sheet"); `countryCode` is always sent; the department rule is kept as
the final V1 rule ("Keep it as the final rule"). Neither blocks release any more.

**Baseline**: stacked on `005-university-discovery` (PR #6, open); rebased onto `dev` once 005
merges; the PR targets `dev`.

### Corrections to the brief

- **`SessionCleaner` doesn't exist**; 006 adds `UserDataCleaner` (R5).
- `AppLoginRequiredPrompt` is `requireAccount` + `AppAccountPromptSheet`; the "ApplySelection hook"
  is `ApplyRequest` + P.6's route (both removed); `GetUniversityById` is
  `CatalogueRepository.getUniversity`; the FormzInputs are `PhoneInput` / `NameInput` in auth's
  presentation (`PhoneInput` moves to `core/utils/`) (research R0, R12).
- **The wishlist endpoints are on the dev Swagger and, since 2026-11-10, the prod Swagger** (R1).

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM)

**Primary Dependencies**: the approved set in `pubspec.yaml` (`flutter_bloc`, `get_it`, `dio`,
`go_router`, `freezed`, `json_serializable`, `fpdart`, `formz`, `flutter_secure_storage`,
`flutter_screenutil`, `shimmer`, `intl`). **One package added: `dotted_border ^3.1.0`** for
C.3's dashed "Add a programme" box (Complexity Tracking).

**Storage**: in memory (selection, draft, comparison, Saved cache); the student's phone added to
the existing secure-storage session record. Nothing new on disk.

**Testing**: `flutter_test`, `bloc_test`, `mocktail`; fixtures in `test/fixtures/api/{saved,apply,
catalogue}/`.

**Target Platform**: Android and iOS phones (402 × 874 design; 360 × 640 checked).

**Project Type**: mobile app (Flutter), feature-first Clean Architecture.

**Performance Goals**: heart and compare taps update in < 0.2 s (SC-005); AP.3's offerings in
~1 s for a one-page programme on a warm server (2 pages at most in the catalogue today); a send
under 2 s on dev (captured ≤ 1.3 s).

**Constraints**: CLAUDE.md v1.15; no PII in logs (`Redactor` already masks `name`/`phone` keys);
EN/AR RTL; text scale 1.3.

**Scale/Scope**: 13 apply frames, 9 Saved frames, 6 compare frames; 3 new features; 4 shared
component changes; ~60 new strings.

## Constitution Check

*Gate: checked before Phase 0 and again after Phase 1 (this plan).*

**Scope & workflow**

- [x] Next spec in the roadmap (006, CLAUDE.md v1.15).
- [x] `spec.md` has no packages, classes or paths (endpoint names only in research/contracts).
- [x] Nothing guessed: every reply captured; a null wishlist `program` is **PROVISIONAL** (below).
      The department rule and `countryCode` are resolved (2026-11-22).
- [x] Endpoints: all in row 006 (v1.15, incl. the catalogue reuse approved 2026-11-10).
      `Dropdowns/Countries` is used since 2026-11-22 (Phase 13): it is listed in CLAUDE.md §15
      row 006 (not a back-office or agent endpoint).
- [x] Registration untouched (only `Student` reads one more field from the sign-in reply).

**Stack & dependencies**

- [x] Pinned stack; no package removed or swapped. One added, approved: `dotted_border ^3.1.0`
      (Complexity Tracking).

**Architecture & state**

- [x] Feature-first folders (`features/apply|saved|compare/`); `core/` gains files in existing
      folders only (`core/storage/`, `core/utils/`, `core/widgets/`, `core/network/`: 005's
      image-address helper moves there because saved needs it too, §4 "shared needs go to
      `core/`").
- [x] Domain pure Dart; DTOs in `data/`; repositories return `Future<Either<Failure, T>>`.
- [x] Cubits/Blocs use use cases only. Cross-feature: domain → catalogue domain only (§4 "domain
      contract"); presentation joins through `CatalogueSlots`, composed in `app/router/`.
- [x] Bloc vs Cubit: `PickUniversitiesCubit`, `SelectionCubit` (bar/sheet), `ApplyFormCubit`,
      `ReviewCubit` (send, `FormzSubmissionStatus`), `SavedCubit` (list), `HeartCubit`,
      `CompareCubit`: Cubits (no debounced or paged event streams). States `freezed`; form inputs
      `FormzInput` (`FullNameInput`, `PhoneInput`).
- [x] DI: `app/di/apply_dependencies.dart`, `saved_dependencies.dart`,
      `compare_dependencies.dart`; stores, data sources, repositories, use cases lazy singletons;
      cubits factories. Still exactly two global blocs.

**API contract & networking**

- [x] Captures done first (R1); fixtures + parsing tests are the first data-layer tasks.
- [x] PROVISIONAL items listed below as release blockers.
- [x] No integer enums mapped.
- [x] New endpoint constants in `api_endpoints.dart`; envelope in `core/network/`; `Env` base URL.
- [x] 401 → 003's expiry; default timeouts (sends ≤ 1.3 s captured).
- [x] No uploads.

**Security & privacy**

- [x] The phone joins the secure-storage session; no PII logged (R14); drafts in memory only and
      cleared on sign-out (R5).
- [x] No documents, no permissions, no secrets.

**UI & localization**

- [x] Frames linked in spec Design Sources; frameless parts approved token-drawn (Complexity
      Tracking).
- [x] AP.3, Saved and Compare cover loading / empty / error / offline; Review covers sending,
      failed, offline.
- [x] Tokens and `core/widgets/` only; new shared components per R13.
- [x] ARB EN + AR; directional layouts; the compare table mirrors; Western digits (005).
- [x] 48 × 48 targets, semantic labels on heart / compare / remove / checkbox, text scale 1.3.

**Testing & delivery**

- [x] Tests per quickstart "Automated checks"; ≥ 80% targets reachable (stores and cubits are
      plain Dart).
- [x] Branch `006-apply-saved-compare`, Conventional Commits, one PR into `dev`.

Re-check after Phase 1: **pass**, with the exceptions in Complexity Tracking.

## Project Structure

### Documentation (this feature)

```text
specs/006-apply-saved-compare/
├── spec.md
├── plan.md                      # this file
├── research.md                  # R0–R17, captures
├── data-model.md
├── quickstart.md
├── backend-note.md              # for the backend team
├── api-samples-2026-11-10.json  # redacted capture log (51 requests)
├── contracts/
│   ├── apply-saved-api.md
│   ├── routing-and-slots.md
│   └── shared-components.md
├── checklists/requirements.md
└── tasks.md                     # /speckit-tasks
```

### Source Code (repository root)

```text
lib/
  app/
    di/{apply,saved,compare}_dependencies.dart        # new; injection.dart calls them
    router/
      apply_routes.dart                               # /apply, /apply/review, /apply/sent
      catalogue_slot_builders.dart                    # slot widgets reading the cubits from context
      catalogue_routes.dart                           # page builders wrap pages in the cubits + CatalogueSlots;
                                                      # + pick-universities, compare; P.6 removed; save=1
      route_access.dart                               # rule 3 removed
      shell_page.dart                                 # selection bar above the tab bar
      tab_root_page.dart                              # Saved tab → SavedPage for signed-in
  core/
    network/api_endpoints.dart                        # wishlist, wishlistProgram(id)
    network/image_url.dart                            # moved from catalogue/data/catalogue_image_url.dart (saved needs it)
    storage/user_data_cleaner.dart                    # UserDataScope, UserDataCleaner
    utils/phone_input.dart                            # moved from auth
    widgets/app_snackbar.dart, app_icon_button.dart   # extended
    widgets/app_checkbox_row.dart, app_switch_row.dart
  features/
    auth/…                                            # Student.phoneNumber + userId; signOut/expire → cleaner
    catalogue/
      domain/repositories/catalogue_repository.dart   # + searchProgrammes(name, levelId)
      data/…                                          # q search, cache per (name, level)
      presentation/catalogue_slots.dart               # new; P.1, U.7, list pages read it
      (apply_placeholder_page/view, apply_request removed)
    apply/
      data/{datasources,models,repositories,selection_store.dart}
      domain/{entities,repositories,usecases}         # FindOfferings, Select…, Switch…, Apply,
                                                      # GetPastApplications, CheckDuplicates,
                                                      # GetApplyCountries (Phase 13: the server's
                                                      # country list; data in features/apply)
      presentation/{bloc,pages,widgets}               # AP.1–AP.13
    saved/
      data/{datasources,models,repositories,saved_store.dart}
      domain/{entities,repositories,usecases}         # LoadSaved, Save, Remove, WatchSaved
      presentation/{bloc,pages,widgets}               # F.1–F.9, heart
    compare/
      data/{comparison_store.dart,repositories}
      domain/{entities,repositories,usecases}         # Add, Remove, Replace, WatchComparison
      presentation/{bloc,pages,widgets}               # C.1–C.6, compare button
  l10n/app_en.arb, app_ar.arb
  app/dev/                                            # gallery sections; preview hosts for the new states
test/  (mirrors lib/)
  fixtures/api/saved/*.json, apply/*.json, catalogue/programs_q_*.json (+ READMEs)
```

**Structure Decision**: feature-first, three new features; `catalogue` gains a slot contract and a
search method; `core/` gains files only in existing folders.

## Implementation phases (input for `/speckit-tasks`)

1. **Fixtures**: commit the fixtures named in contracts/apply-saved-api.md from the 2026-11-10
   captures (and `mine_list_PROVISIONAL.json`, flagged), with READMEs and parsing tests,
   including the confirmation capture (`apply_app_body_200`, research R1). No new request.
2. **Core**: `UserDataCleaner` (+ auth calls it), `PhoneInput` moved, endpoint constants,
   `AppSnackbar` tone/action, `AppCheckboxRow`, `AppSwitchRow`, `AppIconButton` selected, gallery
   sections and tests; `Student.phoneNumber`.
3. **Catalogue**: `searchProgrammes` (data source, pool, cache), `CatalogueSlots` and their
   placement in P.1, U.7, U.4, P.2, Explore; P.6 and rule 3 removed (routes and tests updated).
4. **Compare (US8, P2)**: store, use cases, `CompareCubit`, C.1–C.6, the P.1 compare button
   (C.4, C.5), the route. Guests included.
5. **Saved (US7, P2)**: data layer, `SavedStore`, use cases, `SavedCubit` / `HeartCubit`, F.1–F.8,
   F.2 → compare, the heart slot, guest F.9 with `save=1`, sign-out / expiry scopes.
6. **Selection (US1–US3, P1)**: `ProgrammeKey`, `FindOfferings`, `SelectionStore`, AP.1 handler,
   AP.3 / AP.4 (with token-drawn loading, error, offline), AP.2 switch, AP.5 bar (shell + slot),
   U.7's card, AP.6 sheet.
7. **Form, review, send (US4, US6, P1)**: `FullNameInput`, pre-fill, `ApplyFormCubit`, AP.7 /
   AP.8, `ReviewCubit`, AP.9–AP.12, AP.13, `/apply/**` routes, guest Continue → G.3 → `/apply`,
   the draft owner rule.
8. **Past applications (US5, P2)**: data layer (PROVISIONAL list), duplicate check, the
   token-drawn "Already applied" notice, the lost-reply check.
9. **Checks**: router tests (contracts/routing-and-slots.md §1), the left-the-catalogue notice
   everywhere (FR-034), `strings-for-review.md`, quickstart scenarios on the emulator (EN/AR,
   1.3, 360 × 640), Maro's frame review, docs (design READMEs' P.6 → AP, 005 contracts note),
   CLAUDE.md §15 row 006 → 🟡 at the PR. **✅ only once the release blockers clear and Maro
   approves** (Maro, 2026-11-10).
10. **The new application contract (2026-11-21)**: fixtures, data layer, domain, error mapping,
    the department in the programme key, per-item duplicate checks, previews and the device
    recheck (tasks Phase 12, research R16).
11. **The student's country and the final department rule (2026-11-22)**: fixtures, the Countries
    data source / model / repository (session cache, `UserDataScope`), the entity and use case,
    `countryCode` in the send, the form's Country field and its names-only sheet, the Review row, the
    400 "Unknown country code" mapping, strings, previews, the department rule's cleanup, checks and
    the device recheck (tasks Phase 13, research R17).

## Open questions for Maro

| Question | Default if not answered |
|---|---|
| Prod's Swagger lists `Wishlist` and `programs` since 2026-11-10: check them on prod and clear 005's blocker? | Answered 2026-11-13: checked read-only; prod serves them and `Wishlist` exists (401). 003's and 005's §15 blockers cleared (Maro). |

Decided at tasks (2026-11-10): the form draft's owner is `Student.userId`, a new field copied
from the session's user id (no new storage), because `AuthState.authenticated` carries only the
student; an empty id never matches (data-model §2.3, §5).

Answered 2026-11-10: Maro forwards `backend-note.md` to the backend team; CLAUDE.md v1.15 and the
§15 changes approved as written; §15 row 006 → 🟡 at the PR and ✅ only once the release blockers
clear and he approves. Left on dev (no deletion endpoint in 006): three throwaway accounts, 2
wishlist items, 3 applications.

## Complexity Tracking

| Exception | Why needed | Approved |
|---|---|---|
| ~~PROVISIONAL list of past applications~~ (`Application/mine` as a list): **resolved 2026-11-21** | The backend now keeps one application per send and lists them newest first; captured on dev (research R16) | Maro, 2026-11-10 (plan): "Backend changes to many"; Maro, 2026-11-21: update 006 to the new contract |
| **Offerings limited to the subject's department; `departmentId` = the subject's**: **final for V1** | The server checks every item against one department (400 "program does not belong to department N"), while 458 of 493 shared programmes sit in different departments at different universities. A later spec may lift it if the backend checks each item against its own programme's department (or drops `departmentId`) | Maro, 2026-11-21: "Same department only"; Maro, 2026-11-22: "Keep it as the final rule" (no longer PROVISIONAL) |
| ~~`countryCode` not sent~~ (the code went in `phone`): **resolved 2026-11-22**, the code is sent from the Country field below | It failed on 2026-11-13 (500) and 2026-11-21 (400 "Unknown country code"); on 2026-11-22 the server accepts it and lists its countries (research R17) | Maro, 2026-11-10 (plan): "Code inside phone"; superseded by Maro, 2026-11-22 |
| **Token-drawn Country field on the apply form (AP.7 / AP.8)**, shown after the phone, and its sheet: the phone's country sheet (search and rows) reused with names only (no dialling codes), loading, error and offline states; plus a "Country" row on Review (AP.9) | Every application now carries the student's country; the server's list of countries is the only valid set. No Claude Design frame draws it | §8 v1.12 (a frame drawn from the design tokens, approved by Maro): Maro, 2026-11-22: "Token frame, reuse phone sheet"; Maro reviews it with T085, strings in `strings-for-review.md` |
| **New shared component `AppSelectField`** (`lib/core/widgets/app_select_field.dart`; the §8 "dropdown and picker"), used by the Country field | Features may import only the `core/widgets/widgets.dart` barrel, and the field row needs private `src/` pieces, so it can't be built inside the apply feature. Built under the token frame Maro approved for the Country field | Maro, 2026-11-22: "Keep both" (build-time decision) |
| **`ReviewCubit` takes `loadCountries`; `ReviewState.countryNames`**, loaded without awaiting in `init` | Review's Country row names the country in the shown language. Awaiting the load in `init` hung the preview tests, so it runs beside `init`: the row can show the code for a moment before the names arrive (in the app the form has usually loaded them already) | Maro, 2026-11-22: "Keep both" (build-time decision) |
| **Whole-catalogue fallback in the country sheet**: when the server's list loaded but is empty, or holds no country the app can name, the sheet offers the whole catalogue (the same rule as validation: failed, offline, empty or unnamed lists never hold a send back; data-model §2.4a, spec FR-012a's edge case) | The sheet would otherwise be empty while Review accepts the phone's country; offering the catalogue keeps the field usable and matches the validation rule | Maro, 2026-11-22: "Keep both" (build-time decision) |
| **Catalogue endpoints reused** (`programs` with `q`, `programs/{id}`, `Universities`) | Finding offerings, compare, the selection | Maro, 2026-11-10 (plan); listed in §15 row 006 |
| **Frames drawn by Claude**, not Claude Design: every AP, F and C frame except C.1 EN | Built for this spec on 2026-11-10 | §8 v1.12: Maro reviews them on the emulator, EN and AR, before release |
| **Token-drawn parts with no frame**: the "Already applied" notice on Review, the left-the-catalogue notice, "Removed from Saved · Undo", AP.3's loading / error / offline states, the snackbar's neutral tone and action, `AppCheckboxRow`, `AppSwitchRow` | The spec needs them; no frame draws them | Maro, 2026-11-10 (plan): "Yes, token-drawn"; reviewed on the emulator, strings in `strings-for-review.md` |
| **Departures from the frames**: AP.3 / AP.4's City U "Diploma in Accountancy" row isn't listed (exact-name rule); P.1's share and U.7's heart stay hidden; the favourites README's "hidden when the endpoint is off" isn't built | Spec Clarifications 2026-11-10 | Maro, 2026-11-10 (specify, clarify) |
| **Compare departures from C.1 / C.3**: the fees note also shows with two programmes (C.3 leaves it out); the column head's 48 × 48 remove area runs from the corner in and covers part of the logo (the glyph is the frame's 16, 6 in) | Maro's design decisions | Maro, 2026-11-12 |
| **Package `dotted_border ^3.1.0` added in 006** for C.3's dashed add box (CLAUDE.md §3 already lists it for spec 007's upload drop zones) | C.3 draws "Add a programme" with a dashed outline; `DecoratedBox`/`Border` cannot dash. Published 2025-06-29, Dart `^3.7.2` (fits 3.9.2), no verified publisher, 160 pub points, ~880k downloads / 30 days | dotted_border ^3.1.0 added in 006 for C.3's dashed add box — Maro, 2026-11-12 |
| **C.1–C.3 label column 95 pt in English (frame 86)**: the column fits its longest word, "Programme"; Arabic stays 86; three columns still fit at 402 | The frame's 86 pt cuts "Programme" | Maro, 2026-11-12: accepted |
| **F.2 hides the tab bar; its Compare bar is hosted by the shell** (not by `SavedPage`). `SavedCubit` and `ComparePicksCubit` are provided by the shell route's `MultiBlocProvider` (`app_router.dart`), not by the Saved tab. `AppShellScaffold` gains `bottomBuilder` (`SavedPickBottom` in `app/router/` swaps the bar) | F.2 draws no tab bar; a snackbar ("Couldn't compare", the offline note) must float above the Compare button, and only the shell's scaffold, which holds the bottom slot, lays it out there. The shell must read pick mode, so the cubit moved up. Still route-scoped, not a third global bloc (§4): it is made lazily, only for a signed-in student on Saved (a guest never makes it, so no `Wishlist` request), and closes with the shell | Maro, 2026-11-12: "F.2 hides the tab bar; its Compare bar is hosted by the shell" |

No other violations.

## PROVISIONAL items and fields not confirmed

| Item | Why | Handling |
|---|---|---|
| `Application/mine` returning a **list** | Resolved by the 2026-11-21 capture: `data.applications`, newest first, `[]` when none (research R16) | Parsed from the real fixtures (`mine_empty_200`, `mine_one_200`, `mine_three_200`); still to be captured on prod (release blocker) |
| ~~**Department rule**~~: AP.3 lists only universities whose programme record is in the subject's department; `departmentId` is the subject's | **Resolved 2026-11-22**: the final V1 rule (Maro: "Keep it as the final rule"). The server refuses a send whose items span departments; the catalogue files the same programme under different departments at different universities | Data-model §1.1. The backend-note question stays, as a nice-to-have, not blocking; a later spec may lift the rule if the backend checks each item against its own programme's department |
| Wishlist item with `program: null` | Never captured (no deleted programme) | Item dropped with the notice; a test with a hand-made item, marked PROVISIONAL |
| ~~`countryCode`~~ | **Resolved 2026-11-22** (research R17): dev accepts the alpha-2 `id` of `Dropdowns/Countries` (239 entries) and several other forms | Sent from the Country field. Open questions to the backend (not blocking): which code form to send, what the server still rejects (`KSA` is accepted though not listed), that the code is stored once per student, and the missing countries (backend-note, 2026-11-22) |
| Server-side `phone` validation | Not exercised (no bad-phone send reached it) | The app validates on the device (003's rules); a `Phone` error maps to the field |
| Application `status`, dates | Not in today's reply | Not used in 006 (spec 007) |
