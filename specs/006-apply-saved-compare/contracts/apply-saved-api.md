# Contract: server calls for spec 006

Every reply below was captured on the dev server on 2026-11-10 (`../api-samples-2026-11-10.json`)
unless marked **PROVISIONAL**. Envelope handling stays in `core/network/` (003's
`ApiResponseParser`); repositories map failures and the named 400 messages below. All calls need
a session (`401`, empty body, without one → 003's expiry handling).

Endpoints already exist in `core/network/api_endpoints.dart` (`applicationApply`,
`applicationMine`); `wishlist` and `wishlistProgram(id)` are added. `GET programs` gains the `q`
parameter (catalogue data source).

## 1. Saved (`features/saved/data/`)

| Call | Request | Success | Named failures |
|---|---|---|---|
| list | `GET /api/Wishlist` | 200 `data: [WishlistItem]`, newest first; `[]` when none | — |
| add | `POST /api/Wishlist/{programId}`, no body | 200 `data: {id, programId, createdDate}`; again → same entry | 400 `"Program not found."` → `SaveOutcome.programmeGone` |
| remove | `DELETE /api/Wishlist/{programId}` | 200 `data: true` | 400 `"Program is not in the wishlist."` → `RemoveOutcome.removed` (already gone) |

`WishlistItem`: `{id, programId, createdDate, program: {id, name, imageUrl, duration, intake,
feePerYear, feePerYearUsd, universityId, universityName, universityLogoUrl, degreeId, degreeName,
departmentId, departmentName}}`. `program: null` is **PROVISIONAL** (never seen).

Not used: `GET /api/Wishlist/{id}`, `GET /api/Wishlist/program/{programId}` (400 for "not saved";
the list answers the same question).

Fixtures (`test/fixtures/api/saved/`): `wishlist_list_empty_200.json`,
`wishlist_list_three_200.json`, `wishlist_add_200.json`, `wishlist_add_again_200.json`,
`wishlist_add_unknown_program_400.json`, `wishlist_remove_200.json`,
`wishlist_remove_not_saved_400.json`, `wishlist_no_token_401.json`.

## 2. Apply (`features/apply/data/`)

### 2.1 Send

`POST /api/Application/apply`, JSON:

```json
{ "fullName": "…", "phone": "+201012345678", "programId": "29",
  "programName": "Diploma in Accounting", "universityIds": [1, 5, 6] }
```

`countryCode` is never sent (500 on the server, research R2).

This exact body was captured on 2026-11-10 (`apply_app_body_200`, research R1): 200,
`uniId: "1,5"`.

| Reply | Maps to |
|---|---|
| 200 `data: {id, uniId, uniName, updated}` | `ApplyOutcome.sent` |
| 400 problem+json `errors: {FullName?, Phone?, UniversityIds?}` | `ValidationFailure`, keys lower-camel |
| 400 `"One or more selected universities were not found."` | `ApplyOutcome.universitiesGone` |
| 5xx | `ServerFailure` |

Fixtures (`test/fixtures/api/apply/`): `apply_success_200.json` (from `apply_app_body_200`: the
app's exact body, two universities), `apply_updated_200.json` (two, `updated: true`), `apply_empty_body_400.json`,
`apply_no_universities_400.json`, `apply_blank_name_400.json`,
`apply_unknown_university_400.json`, `apply_country_code_500.json`, `apply_no_token_401.json`.

### 2.2 Past applications — **PROVISIONAL list**

`GET /api/Application/mine`

| Reply | Maps to |
|---|---|
| 200 `data: {id, fullName, phone, countryCode, programId, programName, uniId, uniName}` (captured) | `[PastApplication]` |
| 200 `data: [ {…same…} ]` (**PROVISIONAL**, after the backend change) | `[PastApplication, …]` |
| 400 `"No application yet."` (captured) | `[]` |
| other failures | `Failure` (the duplicate check is skipped) |

Fixtures (`test/fixtures/api/apply/`): `mine_none_400.json`, `mine_one_200.json` (from
`mine_after_app_body_200`),
`mine_one_two_universities_200.json`, `mine_list_PROVISIONAL.json` (two captured objects in an
array, with a `PROVISIONAL` note in `README.md`).

## 3. Catalogue: programme search (`features/catalogue/data/`)

`GET /api/programs?q={name}&degree={levelId}&page={n}` (005's endpoint; `q` newly used). Case-
insensitive substring match; 15 per page; extra spaces find nothing, so `q` is the programme's
own name trimmed. Fixtures (`test/fixtures/api/catalogue/`): `programs_q_degree_200.json`
(Diploma in Accounting, degree 6, 15 hits, one page), `programs_q_two_pages_p1_200.json` and
`…_p2_200.json` (Mechanical Engineering, 17 hits), `programs_q_spaces_200.json` (0 hits).
