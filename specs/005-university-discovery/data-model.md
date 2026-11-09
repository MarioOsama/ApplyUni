# Data model: University & Programme Discovery (spec 005)

Phase 1 of `/speckit.plan`, 2026-11-07. Wire shapes come from the fixtures in
`test/fixtures/api/catalogue/` (contracts/catalogue-api.md). Entities are pure Dart with
`Equatable` (CLAUDE.md §4). DTOs are `freezed` + `json_serializable`, with `toEntity()`.

## 1. Domain entities (`features/catalogue/domain/entities/`)

### University

| Field | Type | From | Rule |
|---|---|---|---|
| `id` | `int` | `id` | identity |
| `name` | `String` | `name` | as sent, mixed script; trimmed |
| `slug` | `String?` | `slug` | kept, not shown (a later share link may use it) |
| `category` | `String?` | `category` | kept, not shown (out of scope) |
| `country` | `String?` | `country` | U.4 count line |
| `location` | `String?` | `location` | shown as sent; null or blank → left out |
| `programmeCount` | `int?` | `programsCount` | null → tile left out; 0 is shown as "0" only on the P.2 header |
| `studentCount` | `int?` | `studentsCount` | null → tile left out |
| `feeFrom` | `String?` | `annualFeeFromUsd` (number) | formatted once, without a trailing `.0` (7000.0 → "7000"); null → left out |
| `logoUrl` | `Uri?` | `logoUrl` | through `CatalogueImageUrl.resolve` (R15) |
| `photoUrl` | `Uri?` | `imageUrl` | same |
| `description` | `String?` | none today | the slot exists; it stays null until the API sends one |

### UniversityRef

The `{id, name}` pair a programme carries. A `UniversityRef` whose id isn't in the universities
list (university 37 today) is shown name-only (spec FR-003).

### Level

| Field | Type | From | Rule |
|---|---|---|---|
| `id` | `int` | `id` | identity; travels as `?level=` |
| `nameEn` | `String` | `name` | |
| `nameAr` | `String?` | `nameAr` | Arabic name; null → `nameEn` |
| `studyRank` | `int` | derived | 0–6 for Certificate…Doctor by English name, case-insensitive; others 100 + catalogue index (R7) |

`LevelRef` is the `{id, name}` pair on a programme. It is resolved against `Level` for the
Arabic name.

### Field

| Field | Type | Rule |
|---|---|---|
| `id` | `int` | the smallest department id in the group (R5) |
| `key` | `String` | trimmed, inner spaces collapsed, lower-case; the group identity |
| `displayName` | `String` | first non-all-caps spelling, else sentence case of the first (R5) |
| `departmentIds` | `List<int>` | every department id with this key, in catalogue order |

The domain service `FieldGrouping.group(List<Department>) → List<Field>` keeps catalogue order.
`Department` (`{id, name}`) is a data-layer value only.

### Programme

| Field | Type | From | Rule |
|---|---|---|---|
| `id` | `int` | `id` | identity |
| `name` | `String` | `name` | trimmed |
| `university` | `UniversityRef` | `university` | required |
| `level` | `LevelRef` | `degree` | required |
| `departmentId` | `int` | `department.id` | mapped to a `Field` in presentation for the tag |
| `departmentName` | `String` | `department.name` | fallback tag text if the field isn't found |
| `duration` | `ProgrammeDuration?` | `duration` | see below |
| `studyMode` | `String?` | `studyMode` | as sent; blank → null |
| `intakes` | `String?` | `intake` | as sent, trimmed; blank → null |
| `fee` | `String?` | `feePerYear` | as sent, trimmed; blank → null |
| `scholarship` | `Scholarship?` | `scholarshipFeePerYear`, `scholarshipPercentage` | null when both are missing |
| `description` | `String?` | `description` | blank → null |
| `imageUrl` | `Uri?` | `imageUrl` | through `CatalogueImageUrl.resolve` (relative → storage) |

`feePerYearUsd` is parsed by the DTO (it is in every fixture) but isn't mapped: the spec prints
`feePerYear` as sent.

### ProgrammeDuration (sealed)

The domain decides; presentation picks the string (Maro, 2026-11-07):

- `DurationYears(num years)`: the raw value is a bare number in Western or Arabic-Indic digits,
  with an optional `.`, and 0 < value ≤ 10. Shown as the `durationYears` plural.
- `DurationText(String text)`: anything else that isn't blank. Shown as sent, LTR.
- A bare number above 10 ("5200") or ≤ 0 → `duration` is null (left out).

### Scholarship

| Field | Type | Rule |
|---|---|---|
| `text` | `String?` | `scholarshipFeePerYear` trimmed; blank → null |
| `percentage` | `num?` | `scholarshipPercentage` if it is a number or a numeric string, else null (never seen filled: an unconfirmed field) |

Shown: `text` if present, else "{percentage}% scholarship". The fee figure never changes.

### ProgrammePage

`items: List<Programme>`, `page: int`, `lastPage: int`, `total: int`. `hasMore` is
`page < lastPage && items.isNotEmpty`.

### FieldResults

| Field | Type | Rule |
|---|---|---|
| `field` | `Field` | |
| `levelId` | `int?` | null = every level |
| `groups` | `List<UniversityProgrammes>` | in universities-list order; unlisted universities last, by name |
| `universityCount` | `int` | `groups.length` |
| `programmeCount` | `int` | the sum of the groups' programme counts |

`UniversityProgrammes`: `university: UniversityRef`, `listed: University?` (null when the
university isn't in the list), `programmes: List<Programme>`. U.2 shows `programmes.take(2)` and
"+ {programmes.length − 2} more".

### ExploreOverview

`universities: List<University>`, `levels: List<Level>` (visible ones, in study order),
`fields: List<Field>`, `totalProgrammes: int`, `programmesPerLevel: Map<int, int>`.

### UniversityDetails

`university: University` and `programmes: ProgrammePage` (the first page at the starting level),
plus `startLevelId: int?`, the level the section actually started on after the fallback (R8).

### ProgrammeLookup (sealed)

`ProgrammeFound(Programme programme, University? university)` (the university is null when it
isn't listed) | `ProgrammeNotFound()`.

`UniversityLookup` has the same shape: `UniversityFound(University)` | `UniversityNotFound()`.

### ApplyRequest

`programmeId: int`, `universityId: int`. What P.6 receives from its route and what spec 007
takes over (FR-022). It holds no personal data.

### AccountPrompt (app/router)

`title: String`, `message: String`. The copy that `requireAccount` puts in the account sheet; for
Apply, "Sign in to apply" and a message naming the programme and university. It lives in memory
only and is never stored (spec Edge Cases: pending Apply forgotten on close).

## 2. Repository contract (`features/catalogue/domain/repositories/catalogue_repository.dart`)

Every method returns `Future<Either<Failure, T>>` and never throws (CLAUDE.md §4). `refresh`
bypasses and replaces the session cache (R3).

| Method | Returns | Requests |
|---|---|---|
| `getExploreOverview({bool refresh})` | `ExploreOverview` | Universities, departments, degrees, `programs?page=1`, `programs?degree={id}&page=1` per level |
| `getUniversities({bool refresh})` | `List<University>` | Universities |
| `getUniversity(int id)` | `UniversityLookup` | Universities (cached) |
| `getFieldResults(int fieldId, int? levelId, {bool refresh})` | `FieldResults?` | departments (cached), then every page per department id (R6) |
| `getUniversityProgrammes(int universityId, int? levelId, int page)` | `ProgrammePage` | `programs?universityId=&degree=&page=` |
| `getProgramme(int id, {bool refresh})` | `ProgrammeLookup` | `programs/{id}` (+ Universities, cached) |
| `getLevels()` / `getFields()` | lists | from the overview (cached) |

A field id that matches no group returns `Right(null)`. U.2 then
replaces itself with Explore, because fields aren't link targets in the spec (US6 covers
universities and programmes only) and no copy exists for a missing field
(contracts/catalogue-routing.md §3).

## 3. Use cases (`features/catalogue/domain/usecases/`)

One public `call()` each (CLAUDE.md §4): `GetExploreOverviewUseCase`, `GetUniversitiesUseCase`,
`GetUniversityDetailsUseCase` (it runs the start-level fallback of R8: the level's first page, and
every level when that page is empty), `GetFieldResultsUseCase`, `GetUniversityProgrammesUseCase`,
`GetProgrammeUseCase`. The domain helpers `FieldGrouping`, `LevelOrdering`,
`ProgrammeDurationParser` and `UniversitySearch` (the fold-and-contains match, R11) are pure Dart
with unit tests.

## 4. DTOs (`features/catalogue/data/models/`)

All are written from the fixtures and tested against every one of them (CLAUDE.md §10). None is
PROVISIONAL.

| DTO | Fixture(s) | Notes |
|---|---|---|
| `UniversityModel` | `universities_all_200.json` | `annualFeeFromUsd`: `num?`; `studentsCount`, `programsCount`: `int?` |
| `DepartmentModel` | `departments_list_200.json` | `{id, name}` |
| `DegreeModel` | `degrees_list_200.json` | `{id, name, nameAr?}` |
| `ProgrammeModel` | every `program_by_id_*` and the list items | `feePerYearUsd`: `num?`; `scholarshipPercentage`: `Object?` (unconfirmed type); nested `IdNameModel` for university, degree and department |
| `ProgrammePageModel` | every `programs_*` | `{items, page, perPage, total, lastPage}`; a page past the last has `items: []` |
| `IdNameModel` | nested | `{id, name}` |

The `{success, message, data}` envelope is unwrapped by 001's `ApiResponseParser` in
`core/network/` only (CLAUDE.md §5). DTOs see `data`.

## 5. Presentation state (`features/catalogue/presentation/bloc/`)

All states are `freezed`. Each `toString` hides search text (FR-040).

| Bloc / Cubit | Screen | State |
|---|---|---|
| `ExploreCubit` | U.1 | `status` (loading / offline / failure / success), `overview`, `levelId?`. `selectLevel(id?)` changes only `levelId`; the count comes from `programmesPerLevel` |
| `UniversitiesBloc` | U.4–U.6 | events `Started`, `QueryChanged(text)` (debounced 250 ms), `Cleared`, `Refreshed`; state `status`, `all`, `query`, `matches`, `others` |
| `FieldResultsCubit` | U.2 / U.3 | `status`, `field`, `levelId?`, `results`, `expanded: Set<int>` (university ids); `selectLevel`, `expand(universityId)`, `retry`, `refresh` |
| `UniversityDetailsCubit` | U.7 | `status` (incl. `notFound`), `university`, `levels` (for the sheet), `section` (status incl. offline / failure with its `failure`, `levelId?`, first 3, `total`), `refreshFailure`; `selectLevel`, `retry`, `refresh` (amended 2026-11-08) |
| `UniversityProgrammesBloc` | P.2 / P.3 | events `Started`, `LevelChanged`, `NextPageRequested({retry})` (dropped while busy), `Retried`, `Refreshed({done})`, internal `LevelsLoaded`; state `status`, `university`, `levels`, `levelId?`, `items`, `page`, `lastPage`, `total`, `nextPageStatus` (idle / loading / failure), `failure`, `refreshFailure`; `hasMore` (amended 2026-11-08, research R9) |
| `ProgrammeDetailsCubit` | P.1 / P.5 and P.6 | `status` (incl. `notFound`), `programme`, `university?`, `levels` and `fields` (from the overview, to name the tags), `failure`, `refreshFailure`. "Read more" is widget state (`ReadMoreText`), as on U.7, not `descriptionExpanded` (T051) |
| ~~`ApplyPlaceholderCubit`~~ | P.6 | Not built (T055): P.6 needs exactly P.1's state (the programme from the cache through `GetProgrammeUseCase`, its university, the level's name), so its route gets its own `ProgrammeDetailsCubit` |

`status` values everywhere: `loading`, `success`, `empty` (where the screen has one: U.11, U.3,
P.3), `failure(Failure)`, `offline`, and `notFound` for U.2 (an unknown field), U.7, P.1 and P.6.

**U.2 / U.3 with no level chosen** (Explore's default):
- U.2 says "{n} universities offer this field" and "+ {n} more programmes";
- U.3 with a level chosen is the frame: "Show all {field} programmes" and "Keep {level}, change
  field";
- U.3 with no level means the field has no programmes at all ("Non-Engineering" today, the only
  one of 40). It says "No {field} programmes yet" with one action, "Change field", which returns
  to Explore.

These strings have no frame (plan Complexity Tracking). Pull to refresh keeps
`success` content visible and shows the indicator (US1 #7).

**Amended 2026-11-08 (T043):** `FieldResultsCubit` also holds `levels` (the visible levels, for
U.2's chips). It reads them and the field's name from Explore's overview, through
`GetExploreOverviewUseCase` and the session cache, so the header shows while the results load. An
unknown field uses `notFound` (no separate `unknownField` status), and U.2 replaces itself with
Explore. `levelId` is set from the route before anything loads, so leaving at once still returns
the level Explore sent. A level chosen while results load replaces them, and an older reply is
dropped. `expanded` is kept for the same level and cleared when the level changes.

## 6. Storage

Nothing is written. The session cache (R3) is memory only and public. No new preference or
secure-storage key. The chosen language keeps using 002's `LocaleCubit` preference.

## 7. State transitions

```text
Explore / U.2 / U.7 / P.1 / P.2:
  [open] → offline?  → offline ──Try again──→ loading
         → loading → success | empty | failure(→ "Try again" → loading) | notFound (U.7, P.1)
  success ──pull to refresh──→ success (indicator) → success | failure (content kept + error)

Guest Apply (US7):
  P.1 ──Apply (guest)──→ G.3 sheet
       G.3 ──Stay / swipe / outside──→ P.1
       G.3 ──Sign in──→ /sign-in?from=<apply> ──signed in──→ go(<apply>) → Explore › P.1 › P.6
                                               ──back──────→ P.1 (guest)
       G.3 ──Create an account──→ /sign-up?from=<apply> → Account created(from) → go(<apply>)
  App closed between → nothing stored → next launch: signed in → Explore
```
