# Contract: catalogue API (spec 005)

The requests the catalogue data source sends, what comes back, and how each reply maps to a
domain result. Captured on the dev server on 2026-11-07 without a session
(`api-samples-2026-11-07.json`; fixtures in `test/fixtures/api/catalogue/`). Nothing here is
documented by Swagger beyond the query names; every shape below is from a real reply.

## 1. Endpoints

New constants in `core/network/api_endpoints.dart` (`universities` exists since 001):

| Constant | Path | Query | Public? |
|---|---|---|---|
| `universities` | `GET /api/Universities` | `category` (not used) | no |
| `departments` | `GET /api/departments` | none | no |
| `degrees` | `GET /api/degrees` | none | no |
| `programs` | `GET /api/programs` | `universityId`, `degree`, `department`, `page` (`q` not used) | no |
| `program(int id)` | `GET /api/programs/{id}` | none | no |

**None joins `ApiEndpoints.publicEndpoints`.** That set means "never send a token" (003). A
signed-in student's catalogue requests keep their token, so a `401` on one still expires the
session (003, CLAUDE.md §5). A guest has no stored token, so nothing is sent and a `401` is never
an expiry: 003's `ErrorInterceptor` expires only when the failed request carried a stored token.
A test pins this for the new endpoints.

`departments`, `degrees` and `programs` exist on the dev server only (CLAUDE.md §15 blocker for
005's prod release). Prod's `Universities` answers `401` without a session.

Timeouts are CLAUDE.md §5's defaults (connect 15 s, receive 30 s). No exception is requested.

## 2. Replies

Every success is 001's envelope `{success: true, message: "", data: …}`, unwrapped in
`core/network/` only.

| Request | `data` | Fixture |
|---|---|---|
| `GET Universities` | list of university objects (11 keys) | `universities_all_200.json` |
| `GET departments` | list of `{id, name}` (158) | `departments_list_200.json` |
| `GET degrees` | list of `{id, name, nameAr}` (8) | `degrees_list_200.json` |
| `GET programs?page=1` | `{items: [programme], page, perPage: 15, total, lastPage}` | `programs_page1_200.json` |
| `GET programs?degree=6&page=1` | page | `programs_by_degree_200.json` |
| `GET programs?degree=4&page=1` | page, `total: 0`, `items: []` | `programs_by_degree_empty_200.json` |
| `GET programs?universityId=1&page=1` | page | `programs_by_university_200.json` |
| `GET programs?universityId=1&degree=6&page=1` | page | `programs_by_university_degree_200.json` |
| `GET programs?universityId=1&degree=10&page=1` | empty page | `programs_by_university_degree_empty_200.json` |
| `GET programs?department=1&page=1` | page | `programs_by_department_200.json` |
| `GET programs?department=1&degree=6&page=1` / `page=2` | page / last page | `programs_by_department_degree_200.json`, `…_last_page_200.json` |
| `GET programs?universityId=999999&page=1` | empty page | `programs_unknown_university_200.json` |
| `GET programs?universityId=1&page=999` | `items: []`, `page: 999` | `programs_page_beyond_last_200.json` |
| `GET programs/23` | one programme | `program_by_id_200.json` |
| `GET programs/264` | scholarship text | `program_by_id_scholarship_200.json` |
| `GET programs/1764` | odd fee text | `program_by_id_odd_fee_200.json` |
| `GET programs/284` | most fields null | `program_by_id_sparse_200.json` |
| `GET programs/1902` | relative `imageUrl` | `program_by_id_relative_image_200.json` |
| `GET programs/1273` | `studyMode: "4000"` | `program_by_id_study_mode_200.json` |
| `GET programs/999999` | **400** `{success: false, message: "Program not found.", data: null}` | `program_not_found_400.json` |

Programme object: `id, name, imageUrl, description, duration, studyMode, intake, feePerYear
(string), feePerYearUsd (number), scholarshipPercentage (never filled), scholarshipFeePerYear
(string), university {id, name}, degree {id, name}, department {id, name}`.

University object: `id, slug, name, category, country, location, programsCount, studentsCount,
annualFeeFromUsd (number), logoUrl, imageUrl`.

## 3. Reply → result

| Reply | Exception (003) | Failure | Domain result |
|---|---|---|---|
| 200 with data | none | none | entity / page |
| 200, empty list or page | none | none | empty (U.11, U.3, P.3) |
| `programs/{id}` → 400 wrapper | `ServerException(400, msg)` | `ServerFailure(400, …)` | **`ProgrammeNotFound`** (R10); the message isn't shown |
| any other 400 wrapper | `ServerException` | `ServerFailure` | error state, "Try again" |
| 400 problem details | `ValidationException` | `ValidationFailure` | error state, "Try again" |
| 401, signed in | `UnauthorizedException` | `UnauthorizedFailure` | 003 expires the session (A.10) |
| 401, guest | `UnauthorizedException` | `UnauthorizedFailure` | error state, "Try again", stays a guest (spec Edge Cases) |
| 404 (prod: `departments` etc. missing) | `ServerException(404)` | `ServerFailure` | error state, "Try again" |
| 5xx | `ServerException` | `ServerFailure` | error state |
| no connection | `NetworkException` | `NetworkFailure` | offline state |
| timeout | `TimeoutException` | `TimeoutFailure` | error state |
| unparseable body | `ParseException` | `UnknownFailure` | error state |
| university id not in the list | none | none | **`UniversityNotFound`** |

Each `Failure` maps to a localized message through 003's `failure_message_mapper`. No server
text is shown.

## 4. Data source (`features/catalogue/data/datasources/catalogue_remote_data_source.dart`)

```text
getUniversities()                                    → List<UniversityModel>
getDepartments()                                     → List<DepartmentModel>
getDegrees()                                         → List<DegreeModel>
getProgrammes({universityId?, degreeId?, departmentId?, page = 1}) → ProgrammePageModel
getProgramme(int id)                                 → ProgrammeModel
```

It throws 003's typed exceptions and adds no logic. The repository owns:

- the cache (R3);
- the pool of 4 (R6);
- field grouping, level ordering and the start-level fallback;
- the 400 → not-found mapping.

## 5. Not used

- `GET programs?q=` searches programmes, while the spec's search is for universities (R11).
- `GET departments/{id}`, `GET departments/{id}/programs` and `GET degrees/{id}` add nothing to
  the lists above.
- `Universities?category=` is out of scope.
- `POST Auth/remove-account` (dev only) belongs to spec 011.

## 6. Logging

001's logging interceptor logs method, path and status in debug builds. Query values of the
catalogue (ids, page) aren't personal, so they can appear. No search text is ever sent: search
runs on the phone (R11, FR-040).
