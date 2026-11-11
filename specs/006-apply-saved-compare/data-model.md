# Data Model: Multi-Select Apply, Favourite Programmes & Compare (spec 006)

Entities are pure Dart (`Equatable`) in each feature's `domain/entities/`; DTOs are `freezed` +
`json_serializable` in `data/models/`, each written from a fixture in `test/fixtures/api/`.
Anything holding personal data overrides `toString` to hide it (FR-033).

## 1. Shared rules

### 1.1 Programme key (FR-002)

`ProgrammeKey(normalisedName, levelId)`: `normalisedName` = name trimmed, inner whitespace runs
collapsed to one space, lower-cased (`toLowerCase()`, no locale). Two programmes are "the same"
when their keys are equal. Lives in `features/apply/domain/` (`programme_key.dart`); compare and
saved don't need it.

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
| `countryIso` | `String` | `EG` by default; the dial code is derived from it (implement, T039: `+1`, `+7`, `+44` are shared) |
| `phoneDigits` | `String` | as typed |

Kept in `SelectionStore` beside the selection; dropped with it, and replaced by a fresh pre-fill
when `ownerUserId` ≠ the signed-in student.

### 2.4 `ApplyParams` → `ApplyRequestModel` (send)

| Entity field | Wire | Rule |
|---|---|---|
| `fullName` | `fullName` | trimmed |
| `phoneE164` | `phone` | `+{dial}{digits}`, digits per 003's `phone_rules` (leading 0 dropped) |
| `programmeId` | `programId` | `subject.id.toString()`; always sent |
| `programmeName` | `programName` | `subject.name`; always sent |
| `universityIds` | `universityIds` | selection order |
| — | `countryCode` | **never sent** (R2) |

### 2.5 `ApplyOutcome`

`sent(applicationId, universityIds)` · `universitiesGone` · `notSentOffline` (implement, T042:
offline before sending, nothing sent, AP.12; a `NetworkFailure` is a send that failed on the way,
AP.11) · (failures stay `Failure`s:
`ValidationFailure(fieldErrors)` with keys `fullName`, `phone`, `universityIds`; `ServerFailure`;
`NetworkFailure`; `TimeoutFailure`; `UnauthorizedFailure`).

`SubmitApplicationResponseModel` (captured): `id: String`, `uniId: String`, `uniName: String?`,
`updated: bool?`. Only `id` and `uniId` are used.

### 2.6 `PastApplication` (PROVISIONAL list)

| Field | Type | From (captured object) |
|---|---|---|
| `id` | `String` | `id` (GUID) |
| `programmeId` | `int?` | `programId` (string) parsed; null if missing or not a number |
| `programmeName` | `String?` | `programName`, trimmed |
| `universityIds` | `List<int>` | `uniId` split on `,`, trimmed, parsed; bad parts dropped |

`fullName`, `phone`, `countryCode`, `uniName` are read by the DTO but not mapped (not needed;
personal). `PastApplicationsModel`: `data` as a list **or** one object; 400 `"No application
yet."` → `[]`. The list shape is PROVISIONAL (research R8).

`DuplicateCheck`: `alreadyApplied: Set<int>` (university ids), `checked: bool` (false when the
list couldn't load), `seenRecordIds: Set<String>` (the baseline for the lost-reply check: a
record in it never counts as "the send arrived"; research R8).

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
