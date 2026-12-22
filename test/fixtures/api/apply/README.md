# Apply API fixtures

Real responses from the Abeer System API **dev server** for spec 006's apply flow: sending one
application to several universities (`POST /api/Application/apply`), reading the student's
applications for the duplicate warning (`GET /api/Application/mine`) and the server's list of
countries (`GET /api/Dropdowns/Countries`)
(`specs/006-apply-saved-compare/contracts/apply-saved-api.md` §2.1, §2.2 and §2.3, research R16 and
R17). The
apply DTO, data source and repository tests parse and replay them.

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the headers recorded in the capture, with lower-case names.
- `body`: the captured body, unchanged.

## Source

Captured on the dev server (`API_BASE_URL` in `env/dev.json`) on 2026-11-21 and 2026-11-22 with a
throwaway student account (Maro approved the test sends on dev); the raw captures stay outside the
repo in `~/Projects/apply_uni/api-captures/2026-11-21/{dev,dev-errors}/raw/` and
`~/Projects/apply_uni/api-captures/2026-11-22/dev-country/raw/` (`countries_200` and
`apply_country_code_200`, from 2026-11-22; the send used the fake name "Devcheck Tester" and the
phone "+201012345678"). Credentials, tokens and the
sign-in requests are not kept. The name ("Devcheck Tester") and the phone number in the bodies are
throwaway values, not a real person's, and `sheetId` is a per-student id of that throwaway account.
`apply_no_token_401.json` is the one older file, from 2026-11-10 (the 401 did not change).

| File | Request (capture name) | Case |
|---|---|---|
| `apply_success_200.json` | `POST /api/Application/apply` (`apply_1_A_nocc`) | the app's body (`fullName`, `phone` with its code, `departmentId` 1, `items` for universities 1 and 7, no `countryCode`): "Application submitted successfully", `applicationId` 6 and one item per university |
| `apply_duplicate_200.json` | `POST /api/Application/apply` (`apply_dup_of_1`) | the same body sent again: a new application (`applicationId` 8); the server does not check for repeats |
| `apply_empty_items_400.json` | `POST /api/Application/apply` (`apply_empty_items`) | `items` []: 400 "Select at least one program and university." |
| `apply_blank_name_400.json` | `POST /api/Application/apply` (`apply_blank_name`) | `fullName` "": 400 "Full name is required." |
| `apply_unknown_university_400.json` | `POST /api/Application/apply` (`apply_unknown_university`) | university 99999: 400 "Invalid items: (programId 29, universityId 99999): university not found." |
| `apply_unknown_programme_400.json` | `POST /api/Application/apply` (`apply_unknown_programme`) | programme 9999999: 400 "Invalid items: (…): program not found." |
| `apply_mismatch_400.json` | `POST /api/Application/apply` (`apply_mismatch`) | programme 272 sent for university 1: 400 "Invalid items: (…): program does not belong to this university." |
| `apply_mixed_department_400.json` | `POST /api/Application/apply` (`apply_mixed_department`) | programmes of two departments in one send: 400 "Invalid items: (…): program does not belong to department 6." |
| `apply_country_code_400.json` | `POST /api/Application/apply` (`apply_cc_EG`, 2026-11-21) | a `countryCode` the server did not know then ("EG", "KSA", "SA", "SAU", "+20", "XX"): 400 "Unknown country code 'EG'." (the app maps this message to a country error; the dev server accepts "EG" since 2026-11-22, see `apply_country_code_200.json`) |
| `apply_country_code_200.json` | `POST /api/Application/apply` (`apply_cc_EG`, 2026-11-22) | the body with `countryCode` "EG" (alpha-2, upper case): "Application submitted successfully", `applicationId` 17 and one item |
| `countries_200.json` | `GET /api/Dropdowns/Countries` (`countries`, 2026-11-22) | the server's countries: 239 entries, each `id` (alpha-2, upper case: the code the apply body takes), `name` (upper case English), `iso` (alpha-3, except 13 entries where the server sends "0  "; the app joins on `id`) and `phoneCode`; `AD` first, `ZW` last; `KSA` is not an `id` |
| `prod_countries_200.json` | `GET /api/Dropdowns/Countries` (prod, `A17`, 2026-12-22) | captured on prod 2026-12-22 with the demo session: the same 239 entries as dev's `countries_200.json`, byte for byte once parsed |
| `prod_apply_success_200.json` | `POST /api/Application/apply` (prod, `B11`, 2026-12-22) | captured on prod 2026-12-22 by the "ApplyUni Review" demo account (department 1, programmes 54 at university 1 and 2649 at university 32): "Application submitted successfully", `applicationId` 1, the same keys as dev's `apply_success_200.json`; `sheetId` masked to `00000000-0000-0000-0000-000000000003` |
| `apply_old_body_400.json` | `POST /api/Application/apply` (`apply_old_shape`) | the 2026-11-10 body (`programId` string, `programName`, `universityIds`): 400 "Select at least one program and university." |
| `apply_documents_missing_400.json` | `POST /api/Application/apply` (`apply_B_docs_missing`, 2026-11-25, spec 007) | a student who has not uploaded both documents: 400 "Required documents missing: Attachment, Passport. Upload them first." (the dev server's rule since 2026-11-25; raw capture in `~/Projects/apply_uni/api-captures/2026-11-25/dev-docs/raw/`) |
| `apply_no_token_401.json` | `POST /api/Application/apply` (`apply_no_token_401`, 2026-11-10) | no session: 401, `www-authenticate: Bearer`, no body |
| `mine_empty_200.json` | `GET /api/Application/mine` (`mine_none`) | a student with no application: 200, `applications` [] |
| `mine_one_200.json` | `GET /api/Application/mine` (`mine_after_1`) | the application `apply_success_200` made: `applications` with `applicationId` 6 and its two items |
| `mine_three_200.json` | `GET /api/Application/mine` (`mine_after_dup`) | three applications, newest first: 8 and 6 (Diploma in Accounting at universities 1 and 7), 7 (Bachelor of Business Administration (Hons) at 3 and 11) |

Every error is the plain envelope `{ "success": false, "message": "…", "data": null }`; the app
matches the message and never shows it.

## Tests that use them

`test/features/apply/apply_fixtures.dart` lists every file (`applyFixtureNames`);
`apply_fixtures_test.dart` checks the folder and the list agree (17 files, README excepted), that
each file has `status`, `headers` and `body`, that a file's status matches its name, and the
envelope and fields of each fixture. Parsed and replayed by `data/models/apply_models_test.dart`,
`data/models/past_application_model_test.dart`, `data/datasources/apply_remote_data_source_test.dart`,
`data/repositories/apply_repository_impl_test.dart` and
`domain/usecases/duplicates_end_to_end_test.dart` (all under `test/features/apply/`);
`no_pii_in_logs_test.dart` pushes the send and `mine` bodies through the redactor.

Prod has not been captured yet: that is a release blocker for spec 006 (CLAUDE.md §15).
