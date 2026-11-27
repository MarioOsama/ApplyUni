# Documents API fixtures

Real responses from the Abeer System API **dev server** for spec 007's "My documents": what the
student has uploaded (`GET /api/Documents/mine`) and the two uploads (`POST /api/Documents/upload`,
multipart: `Type`, `File`)
(`specs/007-my-applications-documents/contracts/applications-documents-api.md`, research R1 and R2).
The documents DTO, data source and repository tests parse and replay them.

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
students (Maro approved the test uploads on dev); the raw captures stay outside the repo in
`~/Projects/apply_uni/api-captures/2026-11-25/dev-docs/raw/`. Credentials, tokens and the sign-in
requests are not kept. The files uploaded were drawn "SPECIMEN" images and generated PDFs, so every
`fileName` is a specimen name (`passport-specimen.jpg`, `certificate-specimen.png`,
`transcript-specimen.pdf`, `notes.txt`).

## Redactions

- Every non-null `driveId` is replaced by `FAKE-DRIVE-ID-NN`, one per distinct real id and the
  same fake in every file: `01` is the passport of `mine_passport_only_200`,
  `mine_complete_200` and `upload_passport_200`; `02` the attachment of `mine_complete_200`; `03`
  and `04` the attachment and passport of `mine_unknown_kind_200`; `05` the attachment of
  `upload_attachment_200`. The app never reads `driveId`.

| File | Request (capture name) | Case |
|---|---|---|
| `mine_empty_200.json` | `GET /api/Documents/mine` (`docs_mine_empty`) | nothing uploaded: `complete` false, two slots (`Attachment`, `Passport`) with `uploaded` false and `fileName`, `driveId`, `createdDate` null |
| `mine_passport_only_200.json` | `GET /api/Documents/mine` (`docs_mine_after_u01`) | the passport uploaded: `complete` false |
| `mine_complete_200.json` | `GET /api/Documents/mine` (`docs_mine_after_u03`) | both uploaded (a `.jpg` passport and a `.png` attachment): `complete` true |
| `mine_unknown_kind_200.json` | `GET /api/Documents/mine` (`docs_mine_after_u08`) | an attachment named `notes.txt` (the server does not check the file type): `complete` true; the app shows it with the "unknown" kind |
| `mine_no_token_401.json` | `GET /api/Documents/mine` (`docs_mine_no_token`) | no session: 401, `www-authenticate: Bearer`, no body |
| `upload_passport_200.json` | `POST /api/Documents/upload` (`u01_passport_jpg`) | `Type` Passport, a JPG: "Passport uploaded successfully", `data` with `type`, `fileName`, `driveId`, `createdDate` (with a `+02:00` offset) |
| `upload_attachment_200.json` | `POST /api/Documents/upload` (`u02_attachment_pdf`) | `Type` Attachment, a PDF: "Attachment uploaded successfully" |
| `upload_too_large_400.json` | `POST /api/Documents/upload` (`u09_pdf_16mb`) | a 16 MB PDF: 400 "File is too large (max 15 MB)." |
| `upload_bad_type_400.json` | `POST /api/Documents/upload` (`u07_type_unknown`) | an unknown `Type`: 400 "Type must be 'Attachment' or 'Passport'." |
| `upload_no_token_401.json` | `POST /api/Documents/upload` (`u11_no_token`) | no session: 401, `www-authenticate: Bearer`, no body |

Every error is the plain envelope `{ "success": false, "message": "…", "data": null }`; the app
matches the message and never shows it.

## PROVISIONAL

| File | Why |
|---|---|
| `mine_prod_404.json` | Hand-made: the bare 404 (no body, no headers) a server gives for a path it lacks, as the dev server did for `GET Application/{id}` with a text id (`app_by_id_text_A`). It stands for "prod has no documents service yet" (the documents endpoints are on dev only). Replace it with a capture of prod. |
| `file_PROVISIONAL.md` | Note only: the API has no download of an uploaded file yet (research R9), so there is no capture and **no real fixture exists**. The preview is built against an assumed contract (`GET Documents/file?type=`, the raw bytes). Its data source test (`documents_remote_data_source_test.dart`, `getContent (PROVISIONAL)`) and repository test (`documents_repository_impl_test.dart`, `fetchContent (PROVISIONAL)`) use hand-made replies (a few magic bytes, an ASCII PDF header) and are marked PROVISIONAL; recapture and replace them when the backend ships the download. The preview's page, widget and route tests (`document_preview_page_test.dart`, `image_preview_view_test.dart`, `pdf_preview_document_test.dart`, the preview group of `documents_routes_test.dart`) run on a mocked content use case and a fake PDF viewer, so they stand in for the same missing download; the device check is in the note. |

**No delete fixtures yet: T062.** The delete endpoint is not on the server yet, so there is no
delete reply to capture; `DocumentsRepositoryImpl.deleteDocument` is a stub (`TODO(T062)`) until
it lands, and its cubit and page tests run on fakes. Capture the delete (success, a missing file,
no session) and add the fixtures with T062. The missing download and the missing delete are both
release blockers for spec 007 (CLAUDE.md §15).

## Tests that use them

- `test/features/documents/documents_fixtures_test.dart` checks the status, the envelope, the key
  fields of each file and that no `driveId` is anything but `FAKE-DRIVE-ID-NN` or `null`.
- Parsed and replayed by `test/features/documents/data/models/documents_models_test.dart`,
  `data/datasources/documents_remote_data_source_test.dart`,
  `data/repositories/documents_repository_impl_test.dart` (the upload error mapper's test builds
  the exceptions by hand) and `test/features/documents/session_cleanup_test.dart`.
- `test/features/documents/no_pii_in_logs_test.dart` replays them through the request log to check
  that no file name and no `driveId` is logged (spec 007 FR-030).
- The real routing and Profile tests (`test/app/router/`) use mocked use cases, not the fixtures.
