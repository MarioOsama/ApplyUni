# Apply API fixtures

Real responses from the Abeer System API **dev server** for spec 006's apply flow: sending one
application to several universities (`POST /api/Application/apply`) and reading the student's
past applications for the duplicate warning (`GET /api/Application/mine`)
(`specs/006-apply-saved-compare/contracts/apply-saved-api.md` §2, research R2, R7, R8). The apply
DTO, data source and repository tests parse and replay them.

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the headers recorded in the capture, with lower-case names.
- `body`: the captured body, unchanged.

## Source

`specs/006-apply-saved-compare/api-samples-2026-11-10.json`, captured 2026-11-10T14:30+02:00 on
the dev server (`API_BASE_URL` in `env/dev.json`) with throwaway student accounts (Maro approved
the test sends on dev). Credentials, tokens and the sign-in requests are not kept. The name
("Devcheck Tester") and phone numbers in the bodies are the throwaway values, not a real person's.

| File | Request (capture name) | Case |
|---|---|---|
| `apply_success_200.json` | `POST /api/Application/apply` (`apply_app_body_200`) | the app's exact body (name, `phone` with its code, `programId`, `programName`, two universities, no `countryCode`): "Application submitted successfully", `uniId` "1,5", `updated` false |
| `apply_updated_200.json` | `POST /api/Application/apply` (`apply_two_unis_plain_B`) | a second send by the same student: "Application updated successfully", `updated` true (the server replaces the student's one record) |
| `apply_empty_body_400.json` | `POST /api/Application/apply` (`apply_empty_body_400`) | `{}`: problem+json with `Phone`, `FullName`, `UniversityIds` errors |
| `apply_no_universities_400.json` | `POST /api/Application/apply` (`apply_no_universities_400`) | `universityIds` []: problem+json `UniversityIds` |
| `apply_blank_name_400.json` | `POST /api/Application/apply` (`apply_blank_name_400`) | `fullName` "": problem+json `FullName` |
| `apply_unknown_university_400.json` | `POST /api/Application/apply` (`apply_unknown_university`) | university 99999: 400 wrapper "One or more selected universities were not found." |
| `apply_country_code_500.json` | `POST /api/Application/apply` (`apply_one_uni_country_code_B`) | any body with `countryCode`: 500, no body (why the app never sends it) |
| `apply_no_token_401.json` | `POST /api/Application/apply` (`apply_no_token_401`) | no session: 401, `www-authenticate: Bearer`, no body |
| `mine_none_400.json` | `GET /api/Application/mine` (`mine_empty_200`) | no application yet: 400 wrapper "No application yet." (read as an empty list) |
| `mine_one_200.json` | `GET /api/Application/mine` (`mine_after_app_body_200`) | the record `apply_success_200` made: one object, `uniId` "1,5", `countryCode` null |
| `mine_one_two_universities_200.json` | `GET /api/Application/mine` (`mine_B_after_all`) | another student's record after the update: `uniId` "5,6", the earlier `programName` kept |

## PROVISIONAL (release blocker)

| File | Why |
|---|---|
| `mine_list_PROVISIONAL.json` | Today `Application/mine` returns **one object**, because the server keeps one application per student and replaces it on every send. The backend team is asked to keep one record per send and list them (`specs/006-apply-saved-compare/backend-note.md`). This file is the two captured `data` objects of `mine_one_200.json` and `mine_one_two_universities_200.json` put in an array: the shape the app expects after that change. The app reads `data` as a list **or** one object. Replace this file with a real capture once the change is live; spec 006 can't ship to the stores before that (CLAUDE.md §15). |

## Tests that use them

`test/features/apply/apply_fixtures.dart` lists every file (the 11 captures in
`applyFixtureNames`, the PROVISIONAL one in `applyProvisionalFixtureNames`);
`apply_fixtures_test.dart` checks the folder and the list agree (12 files, README excepted), that
each file has `status`, `headers` and `body`, and that a capture's status matches its name.
Parsed and replayed by `data/models/apply_models_test.dart`, `data/models/past_application_model_test.dart`,
`data/datasources/apply_remote_data_source_test.dart` and `data/repositories/apply_repository_impl_test.dart`
(all under `test/features/apply/`); `no_pii_in_logs_test.dart` pushes the send and `mine` bodies
through the redactor.

**Release blocker (CLAUDE.md §15, row 006):** `mine_list_PROVISIONAL.json` is the only file here
that is not a real capture. Spec 006 can't ship to the stores until the backend keeps one record per
send, `Application/mine` returns them as a list, and this file is replaced by that capture.
