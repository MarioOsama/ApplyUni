# Applications API fixtures

Real responses from the Abeer System API **dev server** for spec 007's "My applications": the
student's applications (`GET /api/Application/mine`) and one application by id
(`GET /api/Application/{id}`)
(`specs/007-my-applications-documents/contracts/applications-documents-api.md`, research R1 and R3).
The applications DTO, data source and repository tests parse and replay them.

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: the headers recorded in the capture, with lower-case names (`content-length` is left
  out: it is stale once the body is re-formatted).
- `body`: the captured body, unchanged except for the redactions below.

## Source

Captured on the dev server (`API_BASE_URL` in `env/dev.json`) on 2026-11-25 with two throwaway
students (Maro approved the test sends on dev); the raw captures stay outside the repo in
`~/Projects/apply_uni/api-captures/2026-11-25/dev-docs/raw/`. Credentials, tokens and the sign-in
requests are not kept. Names and phones in the bodies were already masked (`<masked>` or `null`).

## Redactions

- Every `sheetId` is replaced by a fake guid `00000000-0000-0000-0000-0000000000NN`, one per
  distinct real id (`01` for the account of `mine_one_200` and `application_by_id_200`, `02` for
  the account of `mine_three_200`).
- `mine_three_200.json` is the file from `test/fixtures/api/apply/` (006's capture of 2026-11-21),
  with its `sheetId` replaced the same way; its name and phone are the throwaway values described
  in that README.

| File | Request (capture name) | Case |
|---|---|---|
| `mine_empty_200.json` | `GET /api/Application/mine` (`mine_empty_A`) | a student with no application: 200, `applications` [], `fullName`, `phone` and `countryCode` null |
| `mine_one_200.json` | `GET /api/Application/mine` (`mine_one_A`) | one application (id 25, one item: Diploma in Accounting at university 1); top-level `countryCode` "EG" |
| `mine_three_200.json` | `GET /api/Application/mine` (006's `mine_after_dup`) | three applications, newest first: 8, 7, 6, two items each |
| `prod_mine_empty_200.json` | `GET /api/Application/mine` (prod, `A15`, 2026-12-22) | captured on prod 2026-12-22, a new demo account: identical to `mine_empty_200.json` |
| `prod_mine_one_200.json` | `GET /api/Application/mine` (prod, `A23`, 2026-12-22) | captured on prod 2026-12-22, one application (id 1, two items: programmes 54 and 2649): **prod adds `status` and `statusDate` (both null) to each application**; `createdDate` has no offset; `fullName` and `phone` masked as `<masked>`, `sheetId` `00000000-0000-0000-0000-000000000003` |
| `prod_application_by_id_200.json` | `GET /api/Application/1` (prod, `A24`, 2026-12-22) | captured on prod 2026-12-22: the same object as the one in `prod_mine_one_200.json` (with `status` and `statusDate` null) |
| `application_by_id_200.json` | `GET /api/Application/25` (`app_by_id_own_A`) | the student's own application: `data` is one application, the same shape as one entry of `mine` |
| `application_by_id_404.json` | `GET /api/Application/{id}` (`app_by_id_other_B`) | another student's application: 404 "Application not found."; a missing id (`app_by_id_nonexistent_A`) and id 0 (`app_by_id_zero_A`) gave the same reply |
| `application_no_token_401.json` | `GET /api/Application/{id}` (`app_by_id_no_token`) | no session: 401, `www-authenticate: Bearer`, no body |

The `prod_*` files were captured on **prod** on 2026-12-22 with the "ApplyUni Review" demo account
(spec 010, T013/T014; raw replies in `~/Projects/apply_uni/api-captures/2026-12-22/prod/raw/`, kept
outside the repo). Their `sheetId` is the fake guid `00000000-0000-0000-0000-000000000003`.

## PROVISIONAL

| File | Why |
|---|---|
| `mine_item_nulls_PROVISIONAL.json` | Hand-made from `mine_one_200.json`: one application with a second item whose `programName`, `universityName` and `universityLogoUrl` are `null`, and a second application with `items: []`. Never captured: it pins the rules "an item with no names is shown without them" and "an application with no items has no programme name". Replace it with a capture if the server ever sends one. |

It blocks nothing: it only pins how the app reads a missing name.

## Tests that use them

- `test/features/applications/applications_fixtures_test.dart` checks the status, the envelope and
  the key fields of each file.
- Parsed and replayed by `test/features/applications/data/models/applications_models_test.dart`,
  `data/datasources/applications_remote_data_source_test.dart` and
  `data/repositories/applications_repository_impl_test.dart`.
- `test/features/applications/no_pii_in_logs_test.dart` replays them through the request log to
  check that no name, phone, sheet id or programme and university name is logged (spec 007
  FR-030).
- Spec 006 keeps its own copies under `test/fixtures/api/apply/` (`mine_empty_200`, `mine_one_200`
  with its application 6, and `mine_three_200`, the same body as this folder's but with the real `sheetId`).
