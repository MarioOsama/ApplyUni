# Catalogue API fixtures

Real responses from the Abeer System API **dev server** for spec 005 (university and programme
discovery), used by the catalogue DTO, data source and repository tests
(`specs/005-university-discovery/contracts/catalogue-api.md`), plus four spec 006 searches
(see "Search captures" at the end). The 20 spec 005 replies below parse to
their DTOs in `test/features/catalogue/data/models/models_test.dart`; the data source and
repository tests (`catalogue_remote_data_source_test.dart`, `catalogue_repository_impl_test.dart`)
answer requests with them and map `program_not_found_400.json` to not found. The audits and flow tests reuse them too. Checked against the final tests
on 2026-11-09 (T072).

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the headers recorded in the capture, with lower-case names.
- `body`: the captured body, unchanged.

None is provisional: every file is a capture. The catalogue is public data (universities and
programmes), so nothing was masked.

## Source

`specs/005-university-discovery/api-samples-2026-11-07.json`, captured
2026-11-07T16:25:24+02:00 on the dev server (`API_BASE_URL` in `env/dev.json`) with **no
token**. Every request is a `GET`; nothing was created or changed.

The universities captures of 2026-11-05 (held outside the repo, see the spec's Dependencies) are
superseded by `universities_all_200.json`. The full crawl of 2026-11-07 (171 pages, 2,565
programmes), used for research R1 and R6, also stays outside the repo. Only its counts are cited.

| File | Request | Case |
|---|---|---|
| `universities_all_200.json` | `GET /api/Universities` | 28 universities, catalogue order; some `studentsCount` / `annualFeeFromUsd` null |
| `departments_list_200.json` | `GET /api/departments` | 158 entries, 40 distinct names, typos and capitals as sent |
| `degrees_list_200.json` | `GET /api/degrees` | 8 levels with `nameAr` |
| `programs_page1_200.json` | `GET /api/programs?page=1` | first page, `perPage` 15, `total` 2565 |
| `programs_by_degree_200.json` | `GET /api/programs?degree=6&page=1` | one level |
| `programs_by_degree_empty_200.json` | `GET /api/programs?degree=4&page=1` | a level with no programmes: `total` 0, `items` [] |
| `programs_by_university_200.json` | `GET /api/programs?universityId=1&page=1` | one university |
| `programs_by_university_degree_200.json` | `GET /api/programs?universityId=1&degree=6&page=1` | university + level |
| `programs_by_university_degree_empty_200.json` | `GET /api/programs?universityId=1&degree=10&page=1` | university + level with none |
| `programs_by_department_degree_200.json` | `GET /api/programs?department=1&degree=6&page=1` | department + level, page 1 of 2 |
| `programs_by_department_degree_last_page_200.json` | `GET /api/programs?department=1&degree=6&page=2` | the same, last page |
| `programs_by_department_200.json` | `GET /api/programs?department=1&page=1` | one department, every level |
| `programs_unknown_university_200.json` | `GET /api/programs?universityId=999999&page=1` | unknown university: 200, empty |
| `programs_page_beyond_last_200.json` | `GET /api/programs?universityId=1&page=999` | past the last page: 200, `items` [] |
| `program_by_id_200.json` | `GET /api/programs/23` | a typical programme |
| `program_by_id_scholarship_200.json` | `GET /api/programs/264` | `scholarshipFeePerYear` text, percentage null |
| `program_by_id_odd_fee_200.json` | `GET /api/programs/1764` | `feePerYear` as text with a currency |
| `program_by_id_sparse_200.json` | `GET /api/programs/284` | duration, intake and fee null |
| `program_by_id_relative_image_200.json` | `GET /api/programs/1902` | `imageUrl` is a path without an address |
| `program_by_id_study_mode_200.json` | `GET /api/programs/1273` | the only `studyMode` in the catalogue ("4000") |
| `program_not_found_400.json` | `GET /api/programs/999999` | 400 wrapper "Program not found." |

## Search captures (spec 006)

Added for spec 006 (finding the universities that offer a programme, research R6). Source:
`specs/006-apply-saved-compare/api-samples-2026-11-10.json`, captured 2026-11-10T14:30+02:00 on
the dev server with **no token**; every request is a `GET`. Parsed and replayed by the catalogue
search tests (`contracts/apply-saved-api.md` §3). None is provisional.

| File | Request | Case |
|---|---|---|
| `programs_q_degree_200.json` | `GET /api/programs?q=Diploma+in+Accounting&degree=6&page=1` | name + level: 15 hits, one page; includes "Diploma In Accounting" and near names such as "(ODL)" |
| `programs_q_two_pages_p1_200.json` | `GET /api/programs?q=Bachelor+of+Mechanical+Engineering+with+Honours&degree=5&page=1` | 17 hits, page 1 of 2 |
| `programs_q_two_pages_p2_200.json` | `GET /api/programs?q=Bachelor+of+Mechanical+Engineering+with+Honours&degree=5&page=2` | the same, last page |
| `programs_q_spaces_200.json` | `GET /api/programs?q=++diploma++in+accounting+&degree=6&page=1` | `q` with extra spaces: 0 hits, so the app sends the name trimmed |

The search captures are listed in `test/features/catalogue/catalogue_fixtures.dart` and used by
`test/features/apply/domain/usecases/find_offerings_usecase_test.dart` (finding the universities
that offer a programme).

## Prod captures (spec 010)

Added for spec 010 (prod capture plan, rows A6 to A12). Source: the raw replies in
`~/Projects/apply_uni/api-captures/2026-12-16/prod/raw/` (outside the repo), `GET` requests to the
prod server with **no session**; nothing was created or changed. Parsed by the same models as dev's
(`test/features/catalogue/data/models/models_test.dart`, "prod captures"). Catalogue data is
public, so nothing was masked. None is provisional.

| File | Request | Case |
|---|---|---|
| `prod_universities_all_200.json` | `GET /api/Universities` | captured on prod 2026-12-16, no session: 28 universities, all Malaysia; the same body as dev's `universities_all_200.json` |
| `prod_departments_list_200.json` | `GET /api/departments` | captured on prod 2026-12-16, no session: **40 entries, one per name** (dev lists 158, with each name repeated under several ids) |
| `prod_degrees_list_200.json` | `GET /api/degrees` | captured on prod 2026-12-16, no session: 8 levels with `nameAr`; the same body as dev's |
| `prod_programs_page1_200.json` | `GET /api/programs?page=1` | captured on prod 2026-12-16, no session: first page, `perPage` 15, `total` 2565, `lastPage` 171; the same body as dev's |
| `prod_programs_q_200.json` | `GET /api/programs?q=business&page=1` | captured on prod 2026-12-16, no session: the `q` search, `total` 318, `lastPage` 22 |
| `prod_program_by_id_200.json` | `GET /api/programs/23` | captured on prod 2026-12-16, no session: the same body as dev's `program_by_id_200.json` |
| `prod_program_not_found_400.json` | `GET /api/programs/9999999` | captured on prod 2026-12-16, no session: 400 wrapper "Program not found."; the same as dev's |
