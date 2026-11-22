# Research: Multi-Select Apply, Favourite Programmes & Compare (spec 006)

Phase 0 of `/speckit.plan`, 2026-11-10. Builds on specs 001–005 and CLAUDE.md v1.15. Numbers come
from the dev server (`API_BASE_URL` in `env/dev.json`).

## R1. Captures (2026-11-10)

**What was done**: two throwaway students (A and B, "Devcheck Tester") were created on the dev
server with `Auth/create` (Maro, 2026-11-10: "Register a throwaway"; "Yes, send on dev"). Their
credentials lived in a mode-600 scratchpad file and were shredded after the captures; the auth
requests and every token were removed from the raw files. 43 requests are logged, redacted, in
`api-samples-2026-11-10.json`; the raw copies stay outside the repo
(`~/Projects/apply_uni/api-captures/2026-11-10/raw/`), with both Swaggers.

**Left on the dev server**: the 2 accounts, 2 wishlist items on A, and 2 application records (one
per account). `Auth/remove-account` isn't listed for 006, so they weren't deleted.

**Apply sends**: 14 `POST Application/apply` against the "about 6–8" approved: 3 validation
replies, 2 unknown-university replies (`apply_phone_letters` is one), 1 no-token reply, 4 replies
of 500 (no record), 4 accepted (2 records, see below). The extra sends diagnosed the 500.

**Confirmation capture** (Maro approved one more throwaway and one send, 2026-11-10): student C,
registered with an E.164 phone as the app does, then the app's exact body (`phone: "+201012345678"`,
`programId: "29"`, `programName`, `universityIds: [1, 5]`, no `countryCode`) → **200**,
`uniId: "1,5"`; `mine` returns it with `phone` as sent. The sign-in reply's `user.phoneNumber` is
**the registered value unchanged**, `+` and code included (pattern `+999999999999`). 003's
bare-digit fixture came from an account registered another way. 51 requests in the log; C and its
application remain on dev.

### Wishlist endpoints (dev Swagger; also listed in the prod Swagger since 2026-11-10)

| Method | Path | Body | What it does (captured) |
|---|---|---|---|
| `GET` | `/api/Wishlist` | — | The student's saved programmes, newest first, each with a programme summary |
| `GET` | `/api/Wishlist/{id}` | — | One wishlist entry by its own id (int) |
| `GET` | `/api/Wishlist/program/{programId}` | — | The entry for a programme; `400` when it isn't saved |
| `POST` | `/api/Wishlist/{programId}` | none | Saves a programme; saving it again returns the same entry |
| `DELETE` | `/api/Wishlist/{programId}` | none | Removes a programme |

Every one needs a session: `401` with an empty body without a token. Swagger documents no
response bodies.

### What the server answered

Envelope `{success, message, data}` everywhere except model validation (problem+json), as in
specs 003–005.

| Capture | Status | Reply |
|---|---|---|
| list, none saved | 200 | `data: []` |
| list, three saved | 200 | `data: [{id, programId, createdDate, program: {id, name, imageUrl, duration, intake, feePerYear, feePerYearUsd, universityId, universityName, universityLogoUrl, degreeId, degreeName, departmentId, departmentName}}]`, newest first |
| add | 200 | `message: "Added to wishlist"`, `data: {id, programId, createdDate}` (`createdDate` with offset) |
| add again | 200 | same `id`, same `createdDate` (without offset): idempotent |
| add unknown programme | 400 | `"Program not found."`, `data: null` |
| is-saved, saved | 200 | the entry with its `program` |
| is-saved, not saved | 400 | `"Program is not in the wishlist."` |
| entry by id; another student's id; unknown id | 200; 400; 400 | `"Wishlist item not found."` for both 400s |
| list as student B | 200 | `[]`: lists are per student |
| remove | 200 | `"Removed from wishlist"`, `data: true` |
| remove again; another student's; unknown programme | 400 | `"Program is not in the wishlist."` for all three |
| no token (list, add) | 401 | empty body |
| `Dropdowns/Countries` | 200 | `data: []` (empty on dev) |
| mine, none yet | **400** | `"No application yet."`, `data: null` |
| mine, after a send | 200 | **one object**, not a list: `{id (GUID), fullName, phone, countryCode, programId, programName, uniId, uniName}` |
| mine as the other student | 400 | `"No application yet."` |
| apply, empty body | 400 | problem+json, `errors: {Phone, FullName, UniversityIds}` |
| apply, `universityIds: []`; blank name | 400 | problem+json `UniversityIds`; `FullName` |
| apply, unknown university id | 400 | enveloped: `"One or more selected universities were not found."` |
| apply with `countryCode` (any other fields, 1 or 2 universities) | **500** | empty body; no record made |
| apply, no `countryCode`, 1 university, with or without `programId`/`programName` | 200 | `"Application submitted successfully"`, `data: {id, uniId: "10", uniName, updated: false}` |
| apply again, same student, 2 universities, no programme fields | 200 | `"Application updated successfully"`, **same id**, `uniId: "5,6"`, `uniName: "جامعة Mahsa, جامعة MSU"`, `updated: true` |
| mine after that | 200 | `uniId: "5,6"`, and `programId: "29"` / `programName` **kept from the first send** |

`apply_phone_letters` did not test phone validation: its unknown university was rejected first.

### What this means (facts, before decisions)

1. **One application per student.** A second send replaces the first application's universities
   (same id, `updated: true`), and fields left out keep their old values. `mine` returns that one
   record.
2. **`countryCode` breaks the send** (500) whatever its value. `Dropdowns/Countries` is empty on
   dev, so the field likely points at that list rather than a dialling code; the backend has to
   say.
3. **Several universities in one send work**: `uniId` and `uniName` come back comma-joined.
4. **The wishlist works as the spec needs**: per student, idempotent add, a programme summary in
   the list, `400`s with distinct messages.

The decisions that follow from these are in R2 onwards, after Maro's answers.

## R0. The brief's names and the code

The plan brief names some pieces by other names. What exists (checked 2026-11-10):

| Brief | In the code |
|---|---|
| `AppLoginRequiredPrompt` | `requireAccount` (`app/router/require_account.dart`) with `AppAccountPromptSheet` and `AccountPrompt` |
| ApplySelection hook, `ApplyPlaceholderPage` | `ApplyRequest` (ids only) and `ApplyPlaceholderPage` on `/explore/programme/:id/apply?university=` |
| `GetUniversityById` | `CatalogueRepository.getUniversity(id)` / `GetUniversityDetailsUseCase` |
| `PhoneNumber` / `Name` FormzInputs | `PhoneInput`, `NameInput` in `features/auth/presentation/bloc/` (rules in `core/utils/phone_rules.dart`) |
| `SessionCleaner` | **Doesn't exist.** Sign-out clears storage in `AuthRepository.signOut()` (005 research R3) |
| Route tags + redirect table with `from` | `route_access.dart` (`accessOf`, `isValidReturnPath`), `auth_guard.dart`, `AppRoutes.withFrom` |

## R2. Maro's plan-time answers (2026-11-10)

- **One record per send, listed** (backend change). 006 builds the past-applications read as a
  list, **PROVISIONAL**, and the release waits on the backend (CLAUDE.md §15 blocker). The send
  itself is built from the real captures.
- **`countryCode` is left out.** The phone goes as the full international number
  (`+201012345678`), the shape registration sends (003 `phoneE164`). `backend-note.md` asks what
  `countryCode` means and reports the 500. *Superseded 2026-11-22 by R17: the code is sent from a
  separate Country field.*

## R3. Features and how they reach the catalogue screens

**Decision**: three new features, each owning one area:

| Feature | Owns | Endpoints |
|---|---|---|
| `features/apply/` | the selection, the form draft, the form, Review, Sent, past applications | `Application/apply`, `Application/mine` |
| `features/saved/` | the student's saved programmes, the Saved tab, the heart | `Wishlist` (list, add, remove) |
| `features/compare/` | the comparison and its screen | none (catalogue data) |

- **Domain may use the catalogue's domain** (`Programme`, `University`, `CatalogueRepository`),
  as CLAUDE.md §4 allows ("exposed through a domain contract"). Nothing imports another
  feature's `data/` or `presentation/`.
- **Catalogue screens get slots, not imports.** `features/catalogue/presentation/` defines
  `CatalogueSlots`, an `InheritedWidget` with nullable builders: the P.1 hero action (compare),
  the P.1 action-bar leading button (heart), P.1's Apply handler, U.7's card under the stat tiles,
  and the bottom overlay on catalogue pages (the selection bar). The page builders in
  `app/router/catalogue_routes.dart` (app layer, route builders: where §4 allows `getIt`) wrap
  each catalogue page in the selection, heart and compare `BlocProvider`s and `CatalogueSlots`;
  the slot widgets only read those cubits from context. Without the wrapper (catalogue tests, the
  gallery) the slots are empty and 005's screens are unchanged.
- **The tab shell** (`app/router/shell_page.dart`, app layer) shows the selection bar above the
  tab bar directly.

**Alternatives**: one `features/applying/` holding all three. Rejected: three API areas, three
caches with different lifetimes (R5). Putting them in `catalogue`: rejected for the same reason
005 R2 gave.

## R4. Shared in-memory state (selection, comparison, Saved)

**Decision**: each is a lazy singleton **store** in its feature's `data/` with a broadcast
stream, read through repository methods (`watch…`) and use cases; route-scoped cubits subscribe.
Same pattern as 005's `CatalogueMemoryCache`. No new global bloc, so CLAUDE.md §4 ("exactly two
global blocs") holds without an amendment.

| Store | Holds | Lives | Cleared by |
|---|---|---|---|
| `SelectionStore` (apply) | the selection and the form draft (with the owner's user id) | process | send success; sign-out; removing the last university |
| `ComparisonStore` (compare) | 0–3 programmes, in order added | process | nothing (public data) |
| `SavedStore` (saved) | the account's saved list (entries + programme summaries), loaded once | process | sign-out and session expiry |

## R5. Clearing per-student data (no `SessionCleaner` exists)

**Decision**: `core/storage/user_data_cleaner.dart` adds `UserDataCleaner`, a registry of
`UserDataScope`s (`Future<void> onSignedOut()`, `Future<void> onSessionExpired()`). Auth's
`AuthRepositoryImpl.signOut()` and `expireSession()` call it after clearing storage; apply and saved
register their stores in their `register…Dependencies`. It sits in `core/storage/` (existing
folder: it clears per-student state), so §4's structure doesn't change.

- **Sign-out**: selection, form draft and Saved cleared.
- **Session expiry**: Saved cleared; the selection kept (spec US6 #5); the form draft is dropped
  later if a different account signs in (the draft carries its owner's user id and the form
  compares it with the signed-in student). 003's guard rule 8 already sends an expired session to
  Sign in with `from` = the current location (checked in `auth_guard.dart`), so signing in again
  returns to Review or the form.

## R6. Finding the universities that offer a programme (FR-002, FR-003, FR-003a)

**Captured** (2026-11-10, public `GET programs`):
- `q` matches a substring with case ignored ("Diploma in Accounting" finds "Diploma In
  Accounting", "Diploma in Accounting (ODL)", "…- DDWP UTM Space"), 15 per page.
- Extra spaces break it (`"  diploma  in accounting "` → 0). No Arabic names.
- The first request after a quiet period took 14.5 s on dev; the next ones 0.4–0.5 s.

**Decision**: `CatalogueRepository.searchProgrammes(name, levelId)` (new): reads page 1 of
`programs?q={name}&degree={levelId}` with the programme's own name as the catalogue spells it,
then the remaining pages through 005's pool of 4. Apply's `FindOfferingsUseCase` then:

1. keeps programmes whose normalised name (trim, collapse spaces, lower-case) equals the
   subject's;
2. groups them by university; per university keeps the first record **with a fee**, else the
   first (FR-003a);
3. orders: the starting university first, then the universities list's order, then unlisted ones
   by name (005 R6).

The result is cached per (`q` as sent, case ignored, level) in the catalogue cache: not per
normalised name, because the server reads inner spaces literally, so two spellings that differ
only in spaces can find different programmes (changed at implement, T015). Largest case:
Mechanical Engineering, 17 hits, 2 pages.

## R7. Applying (FR-010 – FR-016)

*Superseded in part by R16 (2026-11-21): the body (a department and one programme record per
university), the 200 reply (`applicationId` and per-university items) and the error messages (the
plain envelope, no problem+json) changed. The mapping table below is the 2026-11-10 contract.*

**Send** (`POST Application/apply`, captured): `{fullName, phone, programId, programName,
universityIds}`.
- `fullName` trimmed; `phone` = `+{code}{digits}` (R2); no `countryCode`.
- `programId` = the subject record's id as a string; `programName` = its name as the catalogue
  spells it. **Always both**: the dev server keeps old fields when they're left out.
- `universityIds` in selection order.

**Replies** (all captured):

| Reply | Maps to |
|---|---|
| 200 `data: {id, uniId, uniName, updated}` | `ApplyOutcome.sent` |
| 400 problem+json `errors.FullName` / `Phone` / `UniversityIds` | `ValidationFailure` → the field's localized error (003's field-error helper); `UniversityIds` → AP.11 |
| 400 `"One or more selected universities were not found."` | `ApplyOutcome.universitiesGone`: re-check each against the catalogue, remove the missing ones with the notice (FR-034), stay on Review |
| 500, other 5xx | `ServerFailure` → AP.11 |
| timeout / connection lost after sending | AP.11 with the lost-reply check (FR-018, R8) |
| no connection before sending | AP.12 (003's connectivity check first); nothing sent |
| 401 | 003's session expiry → Sign in → back to Review (R5) |

`updated` is ignored (it means "replaced" on today's server; R2).

**Timeouts**: the defaults (30 s receive). No longer timeout needed: every send answered in
under 1.3 s.

## R8. Past applications and the duplicate warning (FR-017, FR-018) — PROVISIONAL list

*Superseded in part by R16 (2026-11-21): the list shape is no longer PROVISIONAL (captured on dev:
`data.applications`, newest first, one entry per send, each with its own items), and there is no
400 "No application yet." any more (an empty `applications: []` answers with 200). The duplicate
and lost-reply rules are redone per item in R16.*

**Captured**: `GET Application/mine` → 400 `"No application yet."` when there is none; 200 with
one object `{id, fullName, phone, countryCode, programId, programName, uniId, uniName}` otherwise.

**Decision**:
- `PastApplicationModel` is written from the real object (fixture `mine_one_200.json`, not
  provisional). The **list** envelope is PROVISIONAL: the data source accepts `data` as a list
  **or** a single object (wrapped in a list), so it works today and after the backend change. A
  provisional fixture `mine_list_PROVISIONAL.json` (two of the captured objects in an array) pins
  the list parse. Release blocker until a real list is captured.
- `"No application yet."` 400 → an empty list (matched by status 400 + that message, as 004
  matched messages; any other 400 stays a failure).
- `uniId` is comma-joined ids (`"5,6"`): split, trim, parse ints; unparseable parts dropped.
  `uniName` is ignored (names can contain commas); names come from the catalogue.
- **Duplicate** = same normalised `programName` as the subject **and** a university id in the
  selection. Level isn't in the record; when `programId` parses and the catalogue has it, its
  level must match too.
- The check runs when Review opens, in parallel with nothing else; a failure or more than 5 s
  shows Review without warnings (FR-017).
- **Lost reply** (FR-018): when Review loads the list for the duplicate check, it keeps the ids
  of the records it saw (the baseline). Try again after a timeout or a dropped connection reads
  the list again and opens Sent without sending only when a record **not in the baseline** has
  the subject's name and covers every selected university. An older application (the student
  chose "send anyway") never counts. If Review's load failed, there is no baseline and the app
  sends again. On today's server the one record keeps its id when replaced, so the check finds
  nothing new and resends, which replaces it with the same content: harmless.

## R9. Saved (FR-019 – FR-024)

**Captured** (all real; fixtures in `test/fixtures/api/saved/`).

- **Load**: `GET Wishlist` once per signed-in session into `SavedStore` (P.1's heart or the Saved
  tab, whichever comes first; concurrent asks share the future, as 005 R3). Pull to refresh on
  F.1 reloads. The list's `program` summary has everything F.1 shows (name, university name and
  logo, fee, level, field), so **F.1 needs no catalogue calls**. Its own DTO
  (`SavedProgrammeModel`); `universityLogoUrl` through 005's `CatalogueImageUrl` rules.
- **Hearts** read `SavedStore`'s set of programme ids. The is-saved endpoint isn't used (it
  answers 400 for "not saved").
- **Add**: optimistic. 200 → keep. 400 `"Program not found."` → roll back and show the
  left-the-catalogue notice. Other failures → roll back + F.8. Adding is idempotent, so Retry is
  safe.
- **Remove**: optimistic (row goes, "Removed from Saved" + Undo). 200, or 400 `"Program is not in
  the wishlist."` (already gone) → done. Other failures → the row returns + F.8. Undo = add.
- **Offline**: checked before the call (FR-023); nothing changes.
- **Order**: as the server sends it (newest first). An optimistic add goes to the top.
- **A saved programme whose summary is null** (deleted from the catalogue): no capture of that
  case; the DTO allows `program: null`, and the row is dropped with the notice (PROVISIONAL
  field, listed below).
- **Guest heart**: `requireAccount` with F.9's prompt and `returnTo` = P.1's location +
  `save=1`. P.1 reads `save=1` once, and for a signed-in student saves and shows F.7, then
  replaces its location without the flag (so back/refresh doesn't save again).

## R10. Compare (FR-025 – FR-030)

- **Source**: programmes from the catalogue cache (`getProgramme`); F.2 passes saved programme
  ids, which load from the cache or the network. Offline with them cached: works (FR-030 /
  spec US8 #9). One missing (not found) → removed with the notice.
- **Rows**: programme, fee, duration, level, study mode, intakes, scholarship (only when any has
  one). Values formatted with 005's `catalogue_text` helpers. "Same for all" compares the
  displayed strings after trimming and case-folding; a row with every value missing is hidden.
- **Column header**: logo and short name. The catalogue has no short name: the university name
  without a leading "جامعة " / "University of" and trailing " University", ellipsised to one
  line. Presentation-only helper with tests.
- **Layout**: a table with the label column pinned at the start and the programme columns in a
  horizontal scroller when 3 columns don't fit (`< 3 × min column width + label`); RTL mirrors.

## R11. Routes (FR-001, FR-010, FR-015, FR-020)

| Screen | Path | Navigator | Access |
|---|---|---|---|
| AP.3 Pick universities | `/explore/pick-universities` | root | guest |
| C.1–C.3, C.6 Compare | `/explore/compare` | root | guest |
| AP.7 / AP.8 Form | `/apply` | root | account |
| AP.9–AP.12 Review | `/apply/review` | root | account |
| AP.13 Sent | `/apply/sent` | root | account |
| F.1–F.6 Saved | `/saved` (tab root, exists) | branch | guest → G.4 (005) |
| P.1 with pending save | `/explore/programme/:id?save=1` | root | guest |

- Sheets (AP.2, AP.6, F.9 / G.3) aren't routes.
- **P.6 and its route are removed**, with `ApplyRequest`, `ApplyPlaceholderPage`/`View`, the
  apply-segment rule in `accessOf` (rule 3) and their tests; `/apply/**` falls under rule 5
  (account-only by default).
- Guest Continue: `requireAccount(returnTo: '/apply')`. The guard's `go('/apply')` builds the form
  alone; its close (×) goes to Explore when nothing is under it.
- Sent replaces the form and Review: `go('/apply/sent')` (FR-015: back can't return).
- "Go to Applications": `go(AppRoutes.applicationsPath)` (the tab placeholder until 007).

## R12. The form (FR-011, FR-012)

- `PhoneInput` moves from `features/auth/presentation/bloc/` to `core/utils/phone_input.dart`,
  beside `phone_rules.dart` (CLAUDE.md §4: shared needs go to `core/`; `core/` gets no new
  folder). Auth imports it from there; its tests move with it. A new `FullNameInput` (required
  after trimming, ≤ 101 characters, any script) lives in `features/apply/presentation/bloc/`;
  003's `NameInput` stays in auth (its 50-character rule is registration's).
- **Pre-fill**: `Student` gains `phoneNumber` (from the sign-in reply's `user.phoneNumber`,
  stored with the other details in secure storage, never logged). A session stored before this
  change has none, so the phone starts empty. Split per the spec's Assumptions with
  `country_catalog` (longest matching dial code).
- **Picker**: 003's `AppCountryCodeSheet` over `country_catalog` (`Dropdowns/Countries` is empty
  on dev, so it isn't used).
- **Form cubit**: `ApplyFormCubit` (Cubit + `FormzSubmissionStatus` is for the send; the form
  itself only validates), state with name, code, phone; writes the draft to `SelectionStore` on
  every change.

## R13. Shared components (CLAUDE.md §8)

| Component | Why | Frame |
|---|---|---|
| `AppSnackbar` tones + action | F.7 (success), F.8 / C.5 (dark, info/error icon), C.4 / F.8 / Undo actions ("View", "Retry", "Undo") | F.7, F.8, C.4, C.5 (Claude-drawn); exists with success only |
| `AppCheckboxRow` | AP.3, AP.4, F.2 (logo, title, subtitle, tag, disabled) | AP.3 / F.2 (Claude-drawn) |
| `AppSwitchRow` | C.1 "Only show differences"; §8 lists "radio and switch rows" | C.1 (Claude-drawn) |
| `AppIconButton` selected style | heart (raspberry outline + blush fill) and compare (filled) | F.7, C.4 |

Feature-private: the selection bar (AP.5), U.7's application card, the selection sheet (AP.6),
AP.2's switch sheet (on `AppConfirmSheet`'s layout with a list), the compare table, the review
sections, the Sent list. Frames with no export (the "Already applied" notice, the
left-the-catalogue notice, "Removed from Saved") need Maro's approval (Complexity Tracking).

## R14. Privacy (FR-033)

- The form draft, the send body and `mine` replies are never logged as text: states, drafts and
  models override `toString` (as 004 did for emails).
- The logging interceptor's `Redactor` already masks every key containing `name` or `phone`
  (substring match: `fullName`, `phone`, `programName`, `uniName`) and digit runs; Sentry's
  scrubber uses the same `Redactor`. No change; a test pins the apply body and a `mine` reply
  through it.
- The student's phone in `Student` stays in secure storage only (CLAUDE.md §7).

## R15. Offline (spec Edge Cases)

003's `GetConnectivityStatusUseCase` before every write (send, save, remove) and before AP.3's
first load. Reads already done keep working (selection, comparison from the cache).

## R16. The new application contract (2026-11-21)

The backend changed `Application/*` (dev and prod Swagger, 2026-11-21). Captured on the dev
server with a new throwaway student (Maro, 2026-11-21); raw files stay outside the repo in
`~/Projects/apply_uni/api-captures/2026-11-21/{dev,dev-by-id,dev-errors}/raw/`.

**`POST Application/apply`**
- Body: `{fullName, phone, countryCode?, departmentId: int, items: [{programId: int,
  universityId: int}]}`. Each university is sent with **its own** programme record id
  (programme ids are per university).
- The old body (`programId` string, `programName`, `universityIds`) is rejected: 400 "Select at
  least one program and university.".
- 200, "Application submitted successfully": `data: {applicationId: int, sheetId: guid,
  departmentId, createdDate (with a +02:00 offset), items: [{programId, programName,
  universityId, universityName}]}`.
- **Every send creates a new application.** An exact duplicate made a third one; the server
  doesn't check for repeats.
- Errors are the plain envelope `{success: false, message, data: null}` with content-type
  `application/json` (no problem-details seen):
  - empty items → "Select at least one program and university."
  - blank name → "Full name is required."
  - unknown university → "Invalid items: (programId 29, universityId 99999): university not
    found."
  - unknown programme → "Invalid items: (programId 9999999, universityId 1): program not
    found."
  - programme of another university → "Invalid items: (programId 272, universityId 1): program
    does not belong to this university."
  - mixed departments → "Invalid items: (programId 1784, universityId 19): program does not
    belong to department 6." (the server checks every item against the one `departmentId`).
  - any `countryCode` ("EG", "KSA", "SA", "SAU", "+20", "XX") → 400 "Unknown country code
    '<v>'." `Dropdowns/Countries` still answers `[]`.

**`GET Application/mine`** → 200 `data: {fullName, phone, countryCode, applications: [
{applicationId, sheetId, department: {id, name}, createdDate (no offset), items: [{programId,
programName, universityId, universityName, universityLogoUrl}]} ]}`, newest first. With none:
200 `applications: []` (no more 400 "No application yet."). `fullName` and `phone` are per
student (the latest send). There is no status field anywhere. 401 without a token.

**`GET Application/{id}`** (new): the same shape as one `mine` application. Not used by 006;
spec 007 will use it.

**The department finding** (2026-11-07 catalogue crawl): of 493 programmes (same name and level)
offered by more than one university, 458 have at least one university filing it under a different
department id; 35 of 39 department names exist under several ids. So "same name and level" no
longer yields a set of universities the server accepts in one application.

**Maro's decisions (2026-11-21)**
1. Update 006 to the new contract now; the PROVISIONAL `mine` list goes away (it is real).
2. `departmentId` is the department of the programme the student started from (the selection's
   subject).
3. Because the server rejects mixed departments, AP.3 lists only universities whose programme
   record is in the subject's department ("same department only"). "The same programme"
   (FR-002's key) is now same name + same level + same department. Other universities can be
   applied to in a separate application started from their own programme. **PROVISIONAL**: the
   backend team is asked to check each item against its own programme's department, or drop
   `departmentId`; the rule is lifted if they do. *Made final for V1 on 2026-11-22 (Maro: "Keep it
   as the final rule"; R17).*
4. `countryCode` stays unsent (the key is left out of the body) until the backend gives a valid
   code list; a country field on the form waits for it. *Superseded 2026-11-22 by R17.*
5. After the code change, rerun the device check's scenarios 1, 4 and 5 (EN + AR) with a new
   throwaway, about 3 sends (tasks T094).

**Mapping decisions**
- Send: `departmentId` = `selection.subject.departmentId`; `items` = one
  `ApplyItem(programmeId, universityId)` per picked university, from the offering's own
  programme record, in selection order. `fullName` trimmed, `phone` as before, no `countryCode` (*sent since 2026-11-22, R17*).
- Replies: 200 → `ApplicationSent(applicationId, universityIds from items)`; 400 "Invalid items:
  (…): university not found." or "…: program not found." → `UniversitiesGone` (Review refreshes
  and names what went, FR-034); "Full name is required." → `ValidationFailure` keyed `fullName`;
  "Select at least one program and university." → `ValidationFailure` keyed `universities`;
  other 400s ("does not belong to …", "Unknown country code …") and 5xx → `ServerFailure`
  (*"Unknown country code" → `ValidationFailure{country}` since 2026-11-22, R17*);
  the old problem+json 400 mapping is kept (not seen since the change). Messages are matched by
  status 400 plus a message prefix or suffix, never shown to the student.
- Past applications: `PastApplication{id: int, items[{programmeId, programmeName, universityId}]}`
  from `applications`; `fullName`, `phone`, `countryCode`, `sheetId`, `department`,
  `createdDate`, `universityName` and `universityLogoUrl` are not mapped (personal, or not
  needed). `sheetId` looks like a per-student identifier (the same on every application of one
  student): never logged.
- Duplicate check, per item: an item is "already applied" when its university is selected and
  its normalised programme name equals the subject's (and its programme's level matches when the
  catalogue answers for that programme id). The baseline is the set of application ids seen
  (`Set<int>`).
- Lost-reply check (FR-018): an application not in the baseline whose items cover every selected
  university with the selection's programme name opens Sent without sending again. Now that
  every send makes its own record, an older application still never counts.
- Offerings: R6's grouping gains the department (the programme's `departmentId`) in the key;
  universities whose record sits in another department are dropped before FR-003a's pick.

**Not captured**: prod (the new contract is unchecked there, and CLAUDE.md §15 keeps it as a
blocker), and a send with a valid `countryCode` (none existed to try; R17 captured it on 2026-11-22).

## R17. Countries and `countryCode` (2026-11-22)

R16's rule "the department is the subject's, same department only" is **now final for V1** (Maro,
2026-11-22: "Keep it as the final rule"): no longer PROVISIONAL, no longer a release blocker. A later
spec may lift it if the backend checks each item against its own programme's department or drops
`departmentId`. R16's `countryCode` part is superseded here.

Captured on the dev server with one throwaway student (Maro approved 8 test sends); raw files stay
outside the repo in `~/Projects/apply_uni/api-captures/2026-11-22/dev-country/raw/` (`countries.json`,
`apply_cc_*.json`, `mine_before.json`, `mine_after.json`, `_log.json`).

**`GET Dropdowns/Countries`** (needs a session; Swagger documents no body)
- 200, `data`: **239** entries `{id, name, iso, phoneCode}`. `id` is the **ISO alpha-2** code ("EG"),
  `iso` the alpha-3 ("EGY"), `name` English in capitals ("EGYPT"), `phoneCode` without "+" ("20").
  It was `[]` on 2026-11-13 and 2026-11-21.
- 401 without a session: seen on prod, read-only, 2026-11-13 (`2026-11-13/prod/raw/countries.json`);
  not captured again, and prod's list with an account is not captured yet.

**`POST Application/apply` with `countryCode`**
- `AND`, `ARE`, `EG`, `EGY`, `KSA`, `SA`, `SAU` and `eg` all answered 200 "Application submitted
  successfully" (on 2026-11-21 every value answered 400 "Unknown country code '<v>'."; that fixture,
  `apply_country_code_400.json`, is a real captured shape and stays).
- `KSA` is **not** in the list, yet it was accepted, so we can't tell what the server still rejects.
  The apply reply carries no `countryCode`.
- `Application/mine`: `data.countryCode` is **one value per student**, not per application: null
  before the first send, "EG" after the last send ("eg"), so the server stores it in capitals and each
  send overwrites it.

**Matching the server's list with the app's names** (checked 2026-11-22). The app already names
countries from `assets/data/countries.json` (CLDR, EN and AR) through `CountryCatalog`. The join is
the server's `id` with the catalogue's `iso` (both alpha-2).
- **9** server codes have no name in the catalogue: AN (Netherlands Antilles, dissolved), AQ, BV, CS
  (Serbia and Montenegro, dissolved), GS, HM, PN, TF, UM. They are **dropped** from the sheet
  (obsolete or uninhabited).
- **15** catalogue codes are not in the server's list: AC, AX, BL, BQ, CW, GG, IM, JE, ME, MF, RS,
  SS, SX, TA, XK. They are **not offered**; backend-note asks to add at least RS, ME, SS, XK, CW, SX.
- The sheet's list is the server codes that have a catalogue name, named and sorted in the shown
  language (the catalogue's own sort and search, over the matched options only).

**Decision (Maro, 2026-11-22)**
1. The form gets a **required Country field** (after the phone), separate from the phone's country.
   It **starts on the phone's country** and the student can change it. The app always sends
   `countryCode` = the chosen country's alpha-2 code in capitals (the `id` from the list).
2. The field is **token-drawn** ("Token frame, reuse phone sheet", CLAUDE.md §8 v1.12): a field row
   that opens the phone's country sheet pattern with names only. Maro reviews it with T085.
3. Validation on Review: required; with a usable list (loaded, with at least one country the app
   names), the code must be in the matched list (a phone from a country the server doesn't list, such
   as RS, leaves the field empty with "Choose your country"); with the list failed, offline or empty,
   the phone's or picked catalogue code is accepted and the list never holds the send back (the server
   is lenient).
4. The list loads when the form opens (it is signed-in only), once per session; a failed load is not
   kept, the next call retries.
5. 400 "Unknown country code …" maps to `ValidationFailure{country}` and returns the student to the
   form with the field marked (like "Full name is required." → `fullName`).

**Mapping decisions**
- Layering: the Countries data source, model and repository live in `features/apply/data/`, the
  entity and use case in `features/apply/domain/` (only the apply form uses them). `CountryCatalog`
  imports `dart:ui` and Flutter services, so **domain can't use it**: the join, the sort and the
  search happen in the form cubit, which builds a sub-catalogue from the matched options.
- Cache: the repository keeps the parsed list in memory, and registers as a `UserDataScope` so
  sign-out drops it (the list isn't personal data; it needs a session, so it is refetched after the
  next sign-in). On session expiry it is kept (the same student comes back; a failed load never held
  anything back).
- Privacy: the country is personal data (FR-033). Neither `ApplicationDraft`, `ApplyParams`,
  `ApplyRequestModel` nor the form state prints it, and `Redactor` will mask the `countryCode` key
  (T103; it has no "name" or "phone" in it, and the exact-match key `code` doesn't cover it).
- `ApplicationDraft.homeCountryIso` (nullable): `null` = follows the phone's country. The draft lives
  only in memory (`SelectionStore`), so there is no stored form to migrate; the default `null` keeps
  every existing construction valid.

**Not captured**: prod's list with an account; a rejected country on a loaded list (KSA is accepted
though not listed); the server's behaviour for countries missing from its list (RS, ME, SS, XK, CW,
SX).
