# Data Model: Multi-Select Apply, Favourite Programmes & Compare (spec 006)

Entities are pure Dart (`Equatable`) in each feature's `domain/entities/`; DTOs are `freezed` +
`json_serializable` in `data/models/`, each written from a fixture in `test/fixtures/api/`.
Anything holding personal data overrides `toString` to hide it (FR-033).

## 1. Shared rules

### 1.1 Programme key (FR-002)

`ProgrammeKey(normalisedName, levelId, departmentId)`: `normalisedName` = name trimmed, inner
whitespace runs collapsed to one space, lower-cased (`toLowerCase()`, no locale). Two programmes are
"the same" when their keys are equal. The department is part of the key because the server accepts
one department per application (Maro, 2026-11-21; **final for V1**, Maro, 2026-11-22; a later spec
may lift it if the backend checks each item against its own programme's department; research R16,
R17). Lives in `features/apply/domain/entities/` (`programme_key.dart`); compare and saved don't need
it.

## 2. Apply (`features/apply/`)

### 2.1 `Offering`

One university offering the subject (AP.3 row).

| Field | Type | Notes |
|---|---|---|
| `universityId` | `int` | |
| `universityName` | `String` | from the universities list, else the programme's `university.name` |
| `logoUrl` | `Uri?` | null for universities missing from the list (005 R10) |
| `location` | `String?` | country, from the list |
| `programme` | `Programme` (catalogue) | the record FR-003a picked: first with a fee, else first |
| `isListed` | `bool` | false for universities missing from the list |

### 2.2 `Selection`

| Field | Type | Rules |
|---|---|---|
| `subject` | `Programme` | the record the student started from (its name, level, field) |
| `key` | `ProgrammeKey` | of `subject` |
| `startUniversityId` | `int` | "Your pick" |
| `universities` | `List<Offering>` | 1–5, unique by `universityId`, in the order picked |

States: none → `Selection` (Apply on P.1) → changed (pick, remove, switch) → none (send success,
sign-out, last removed). Invariants: `1 ≤ universities.length ≤ 5`; every offering's programme
has `subject`'s key.

`SwitchPreview` (AP.2): `newSubject`, `kept: List<Offering>`, `removed: List<Offering>`,
`added: Offering?` (the university the new programme was opened at, when there's room).

### 2.3 `ApplicationDraft`

| Field | Type | Rules |
|---|---|---|
| `ownerUserId` | `String` | the signed-in student it was filled for (R5) |
| `fullName` | `String` | as typed |
| `countryIso` | `String` | the **phone's** country: `EG` by default; the dial code is derived from it (implement, T039: `+1`, `+7`, `+44` are shared) |
| `phoneDigits` | `String` | as typed |
| `homeCountryIso` | `String?` | the student's country (the form's Country field), alpha-2 in capitals. `null` = follows the phone's country (`countryIso`); a value = picked by the student. Defaults to `null`, so a draft made without it (or an existing `ApplicationDraft(...)` call) keeps the old behaviour; changing the phone's country moves the field only while it is `null`. The *effective* country is `homeCountryIso ?? countryIso` |

Kept in `SelectionStore` beside the selection; dropped with it, and replaced by a fresh pre-fill
when `ownerUserId` ≠ the signed-in student. The draft lives in memory only (nothing on disk), so
there is no stored form to migrate. `toString` hides every field, `homeCountryIso` included
(FR-033).

### 2.4 `ApplyParams` → `ApplyRequestModel` (send)

| Entity field | Wire | Rule |
|---|---|---|
| `fullName` | `fullName` | trimmed |
| `phoneE164` | `phone` | `+{dial}{digits}`, digits per 003's `phone_rules` (leading 0 dropped) |
| `departmentId` | `departmentId` | `selection.subject.departmentId` |
| `items` | `items` | one `ApplyItem(programmeId, universityId)` per picked university, from `offering.programme.id` and `offering.universityId`, in selection order |
| `countryCode` | `countryCode` | alpha-2, upper case, **always sent**: the draft's effective country (`homeCountryIso ?? countryIso`); `ApplyParams.countryCode` is a `String`, required (R17) |

### 2.4a `ApplyCountry` (the server's list)

`ApplyCountry { code: String, serverName: String }` in `features/apply/domain/entities/`: `code` =
the entry's `id` (alpha-2, upper case), `serverName` = its `name` (English, capitals; used only as
a fallback, the sheet shows the app's names). `ApplyCountryModel` (`freezed` + `json_serializable`,
`features/apply/data/models/`, written from `countries_200.json`): `id`, `name`, `iso`, `phoneCode`
(the last two read, not mapped); entries without a string `id` are dropped. Not personal data.

The repository (`ApplyCountriesRepository`, a new contract in `features/apply/domain/repositories/`)
returns `Future<Either<Failure, List<ApplyCountry>>>`, keeps the parsed list in memory for the
session, does not keep a failed load (the next call retries), and registers as a `UserDataScope`
that drops the list on sign-out (kept on session expiry). The form cubit joins the codes with the
app's `CountryCatalog` (`core/utils/`; its `dart:ui` import keeps it out of domain): codes without a
catalogue name are dropped, the rest are sorted and searched in the shown language by a
sub-catalogue of the matched options.

Validation of the Country field (the form, `ApplyField.country`): empty (no effective country) is an
error, `Choose your country`; **list usable** (loaded with at least one matched country): the
effective code must be in the matched list, else the same error; **list failed, offline or empty**
(dev answered `[]` until 2026-11-21): the effective code is accepted if the catalogue knows it, so
the list never holds a send back. The sheet follows the same rule: a list that loaded but is empty,
or holds no country the app can name, makes it offer the whole catalogue (as do the failed and
offline states, under their error or offline messages), so the options and the validation never
disagree.
The server's 400 "Unknown country code" returns the form with `ApplyField.country` marked
(`Choose your country again`); an edit of the country clears it.

### 2.5 `ApplyOutcome`

`sent(applicationId: int, universityIds)` · `universitiesGone` · `notSentOffline` (implement, T042:
offline before sending, nothing sent, AP.12; a `NetworkFailure` is a send that failed on the way,
AP.11) · (failures stay `Failure`s: `ValidationFailure(fieldErrors)` with keys `fullName`,
`universities`, `country` (and the problem+json keys, kept); `ServerFailure`; `NetworkFailure`;
`TimeoutFailure`; `UnauthorizedFailure`; the mapping is contracts §2.1).

`SubmitApplicationResponseModel` (captured 2026-11-21): `applicationId: int`, `items[{programId,
programName, universityId, universityName}]`. Only `applicationId` and the items' `universityId`
are used; `sheetId`, `departmentId` and `createdDate` are read but not mapped.

### 2.6 `PastApplication`

`PastApplication { id: int, items: List<PastApplicationItem> }`

| Field | Type | From (`applications[]`) |
|---|---|---|
| `id` | `int` | `applicationId` |
| `items` | `List<PastApplicationItem>` | `items`; an item whose ids are missing is dropped |

`PastApplicationItem { programmeId: int, programmeName: String?, universityId: int }`: `programId`,
`programName` (trimmed), `universityId`.

`fullName`, `phone`, `countryCode` (the student's last country, since 2026-11-22), `sheetId`,
`department`, `createdDate`, `universityName` and `universityLogoUrl` are not mapped (personal, or not needed; `sheetId` looks like a per-student
identifier and is never logged). `PastApplicationsModel`: `data.applications` (`[]` when none).

`DuplicateCheck`: `alreadyApplied: Set<int>` (university ids), `checked: bool` (false when the
list couldn't load), `seenRecordIds: Set<int>` (the baseline for the lost-reply check: a record in
it never counts as "the send arrived"; research R8, R16).

The duplicate check matches per item: the item's normalised programme name equals the subject's
(and the item programme's level matches when the catalogue answers) and its university is
selected. The lost-reply check: a record not seen before whose items cover every selected
university with the selection's programme name.

## 3. Saved (`features/saved/`)

### 3.1 `SavedProgramme`

| Field | Type | From (`GET Wishlist` item) |
|---|---|---|
| `entryId` | `int` | `id` |
| `programmeId` | `int` | `programId` |
| `savedAt` | `DateTime` | `createdDate` (with or without offset) |
| `name` | `String` | `program.name` |
| `universityId` | `int` | `program.universityId` |
| `universityName` | `String` | `program.universityName` |
| `universityLogoUrl` | `Uri?` | `program.universityLogoUrl` via 005's image rules |
| `fee` | `String?` | `program.feePerYear` as sent |
| `levelId` / `levelName` | `int?` / `String?` | `program.degreeId` / `degreeName` |
| `departmentId` / `departmentName` | `int?` / `String?` | `program.departmentId` / `departmentName` |

An item whose `program` is null is dropped (PROVISIONAL: never captured).

`SavedState` (store): `idle` · `loading` · `loaded(List<SavedProgramme>, Set<int> pending)` ·
`failed(Failure)`; `pending` = programme ids with a write in flight (hearts disabled).

`WishlistEntryModel` (add reply): `id`, `programId`, `createdDate`.

### 3.2 Write outcomes

`SaveOutcome`: `saved` · `programmeGone` (400 "Program not found.") ·
`RemoveOutcome`: `removed` (200, or 400 "Program is not in the wishlist.").

## 4. Compare (`features/compare/`)

### 4.1 `Comparison`

`List<Programme>` (catalogue entities), 0–3, unique by `id`, in the order added. Operations:
`add` (fails with `full` at 3), `remove`, `replaceWith(ids)` (F.2).

### 4.2 `ComparisonTable` (presentation)

Rows: `programme`, `fee`, `duration`, `level`, `studyMode`, `intakes`, `scholarship`. Each row:
`List<String?> values` (formatted as P.1 formats them), `allMissing`, `allSame` (trimmed,
case-folded equality over non-null values when every value is present). Hidden when
`allMissing`, or when "only differences" is on and `allSame`. `scholarship` exists only when some
programme has one.

## 5. Auth change (spec 003)

`Student` gains `phoneNumber: String?` from `login.user.phoneNumber`, saved with the other student
details in secure storage. Old stored sessions read it as null.

`Student` also gains `userId: String`, the session's `userId` (`user.id` at sign-in, the stored
user id when a session is read back), because `AuthState.authenticated` carries only the student
and the draft's owner rule (§2.3) needs it. No new storage. `toString` hides both fields.

## 6. Core

`UserDataScope` (`core/storage/user_data_cleaner.dart`): `onSignedOut()`, `onSessionExpired()`.
`UserDataCleaner`: `register(UserDataScope)`, `signedOut()`, `sessionExpired()`; runs every
scope, logs failures by type only, never throws.
