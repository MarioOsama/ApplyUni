# Documents API fixtures

Real responses from the Abeer System API **dev server** for spec 007's "My documents": what the
student has uploaded (`GET /api/Documents/mine`), the upload (`POST /api/Documents/upload`,
multipart: `Type`, `File`), the delete (`DELETE /api/Documents/{id}`) and the download
(`GET /api/Documents/file/{id}`)
(`specs/007-my-applications-documents/contracts/applications-documents-api.md`, research R1a, R2
"2026-11-29"). The documents DTO, data source and repository tests parse and replay them.

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: the headers recorded in the capture, with lower-case names (`content-length` is left
  out: it is stale once the body is re-formatted).
- `body`: the captured body, unchanged except for the redactions below.

## Source

Captured on the dev server (`API_BASE_URL` in `env/dev.json`) with throwaway students (Maro
approved the test uploads on dev). The raw captures stay outside the repo in
`~/Projects/apply_uni/api-captures/`: `2026-11-27/dev-docs/` (the new `mine` and upload replies,
the delete), `2026-11-29/dev-docs/`, `dev-docs-curl/`, `dev-docs-owner/` and `dev-docs-multi/` (up to
10 attachments, the passport replaced in place, the 11th refused, the download). Credentials,
tokens and the sign-in requests are not kept. The files uploaded were drawn "SPECIMEN" images and
generated PDFs, so every file name is a specimen name (`passport-specimen.jpg`,
`passport-specimen-2.png`, `certificate-specimen.png`, `transcript-specimen.pdf`).

The first fixtures were captured on 2026-11-25 in an older shape (one file per type, no `id`); the
server changed on 2026-11-27, and the old bodies were replaced on 2026-11-29. The two files kept
from 2026-11-25 are `upload_too_large_400` and `upload_bad_type_400` (and the two bare 401s that
look the same in any shape).

The seven `prod_*` files (except `prod_mine_no_token_401.json`) were captured on **prod** on
2026-12-22 with the "ApplyUni Review" demo account (spec 010, T013/T014; raw replies in
`~/Projects/apply_uni/api-captures/2026-12-22/prod/raw/`, kept outside the repo). The files
uploaded were specimens (`passport-specimen.jpg`, `high-school-certificate-specimen.pdf`, a
temporary PNG deleted at once), so every file name is a specimen name.

## Redactions

- Every non-null `driveId` is replaced by `FAKE-DRIVE-ID-NN`, one per distinct real id and the
  same fake in every file: `01` is the passport (id 13) of `mine_passport_only_200` and
  `mine_complete_200`; `02` the attachment (id 14) of `mine_complete_200`; `03` the attachment
  (id 16) of `mine_attachment_only_200` and `upload_attachment_200`; `04` to `13` the ten attachments (ids 19 to 28) of `mine_ten_attachments_200`, and `05` to `13` are the same files (ids 20 to 28) in `mine_ten_attachments_no_passport_200`, whose tenth (id 29) is `15`;
  `14` the passport (id 18) after its replacement (`mine_ten_attachments_200`,
  `upload_passport_replace_200`); `16` the passport of `upload_passport_200`; `17` the prod passport (id 1) of `prod_mine_complete_200` and `prod_upload_passport_200`; `18` the prod attachment (id 2) of `prod_mine_complete_200` and `prod_upload_attachment_200`. The app never reads
  `driveId`.
- The download fixtures hold no bytes: `body` is a note with the byte count and the file's first
  bytes (`_magic`), and the tests build specimen bytes in memory
  (`test/features/documents/specimen_files.dart`). No binary file is committed.

## Files

| File | Request (capture name) | Case |
|---|---|---|
| `mine_passport_only_200.json` | `GET /api/Documents/mine` (`mine3_A`, 2026-11-27) | the passport (id 13, a `.jpg`) only: `complete` false, `maxAttachments` 10, the Attachment slot has `uploaded` false and `files: []` |
| `mine_attachment_only_200.json` | `GET /api/Documents/mine` (`mine1`, 2026-11-29) | one attachment (id 16, a `.pdf`) and no passport: `complete` false |
| `mine_complete_200.json` | `GET /api/Documents/mine` (`mine1_A`, 2026-11-27) | the passport (id 13) and one attachment (id 14): `complete` true |
| `mine_ten_attachments_200.json` | `GET /api/Documents/mine` (`mine2_ten_attachments`, 2026-11-29) | the passport (id 18) and ten attachments (ids 19 to 28, oldest first, three names repeated): the limit |
| `mine_ten_attachments_no_passport_200.json` | `GET /api/Documents/mine` (`mine5_no_passport`, 2026-11-29) | ten attachments (ids 20 to 29), the passport deleted: `complete` false |
| `mine_no_token_401.json` | `GET /api/Documents/mine` (no token, 2026-11-25) | no session: 401, `www-authenticate: Bearer`, no body |
| `prod_mine_no_token_401.json` | `GET /api/Documents/mine` (prod, no token, 2026-12-16) | captured on prod 2026-12-16, no session: **prod serves the documents route**; 401, `www-authenticate: Bearer`, no body (the same as dev's `mine_no_token_401.json`); replaces `mine_prod_404.json`'s reading that prod had no documents service |
| `prod_mine_empty_200.json` | `GET /api/Documents/mine` (prod, `A14`, 2026-12-22) | captured on prod 2026-12-22, a new demo account: identical to the hand-derived `mine_empty_200.json` (both slots, `uploaded` false, `files` [], `complete` false, `maxAttachments` 10); it confirms that reading |
| `prod_mine_complete_200.json` | `GET /api/Documents/mine` (prod, `A20`, 2026-12-22) | captured on prod 2026-12-22, the passport (id 1, a `.jpg`) and one attachment (id 2, a `.pdf`): `complete` true; `createdDate` has no offset |
| `prod_upload_passport_200.json` | `POST /api/Documents/upload` (prod, `B7`, 2026-12-22) | captured on prod 2026-12-22, `Type` Passport, a JPG: "Passport uploaded successfully", `data` has `type`, `files` and `failed` [], date with `+02:00`; the same shape as dev |
| `prod_upload_attachment_200.json` | `POST /api/Documents/upload` (prod, `B8`, 2026-12-22) | captured on prod 2026-12-22, `Type` Attachment, a PDF: "Attachment uploaded successfully", the same shape as dev |
| `prod_delete_200.json` | `DELETE /api/Documents/3` (prod, `B10`, 2026-12-22) | captured on prod 2026-12-22, a temporary PNG attachment deleted: `{success: true, message: "Document deleted", data: {id: 3}}`, the same as dev |
| `prod_file_jpg_200.json` | `GET /api/Documents/file/1` (prod, `A21`, 2026-12-22) | captured on prod 2026-12-22, a JPG (79 625 bytes, `FF D8 FF E0`): `image/jpeg`, `content-disposition: attachment; filename=passport-specimen.jpg; filename*=UTF-8''passport-specimen.jpg` |
| `prod_file_pdf_200.json` | `GET /api/Documents/file/2` (prod, `A22`, 2026-12-22) | captured on prod 2026-12-22, a PDF (667 bytes, `%PDF-`): `application/pdf`, the same `content-disposition` format with `high-school-certificate-specimen.pdf` |
| `upload_passport_200.json` | `POST /api/Documents/upload` (`u01_passport_jpg`, 2026-11-29) | `Type` Passport, a JPG: "Passport uploaded successfully", `data` has `type`, `files: [{id, fileName, driveId, createdDate}]` (a `+02:00` offset) and `failed: []` |
| `upload_passport_replace_200.json` | `POST /api/Documents/upload` (`u02_passport_png_second`, 2026-11-29) | a second passport upload: **the same `id` (18)**, a new name and date: the passport is replaced in place |
| `upload_attachment_200.json` | `POST /api/Documents/upload` (`u1_attachment_pdf`, 2026-11-29) | `Type` Attachment, a PDF: "Attachment uploaded successfully", a new id |
| `upload_attachment_limit_400.json` | `POST /api/Documents/upload` (`u13_attachment_11_over_limit`, 2026-11-29) | the 11th attachment: 400 "You can keep up to 10 attachments (10 already uploaded). Delete some first." (English; the app never reads it) |
| `upload_too_large_400.json` | `POST /api/Documents/upload` (`u09_pdf_16mb`, 2026-11-25) | a 16 MB PDF: 400 "File is too large (max 15 MB)." |
| `upload_bad_type_400.json` | `POST /api/Documents/upload` (`u07_type_unknown`, 2026-11-25) | an unknown `Type`: 400 "Type must be 'Attachment' or 'Passport'." |
| `upload_no_token_401.json` | `POST /api/Documents/upload` (no token, 2026-11-25) | no session: 401, `www-authenticate: Bearer`, no body |
| `delete_200.json` | `DELETE /api/Documents/14` (`del_A_own_attachment`, 2026-11-27) | 200 `{success: true, message: "Document deleted", data: {id: 14}}` |
| `delete_passport_200.json` | `DELETE /api/Documents/18` (`del2_passport_18`, 2026-11-29) | the passport deleted: the same reply |
| `delete_not_found_404.json` | `DELETE /api/Documents/14` (`del_A_already_deleted`, 2026-11-27) | a deleted, missing or another student's id: 404 "Document not found." |
| `delete_no_token_401.json` | `DELETE /api/Documents/{id}` (no token, 2026-11-27) | 401, `www-authenticate: Bearer`, no body |
| `file_pdf_200.json` | `GET /api/Documents/file/{id}` (`docfile_184355`, 2026-11-29) | a PDF (894 bytes, `%PDF-`): `content-type: application/pdf`, `content-disposition: attachment; filename=transcript-specimen.pdf; filename*=UTF-8''transcript-specimen.pdf` |
| `file_png_200.json` | `GET /api/Documents/file/18` (`file_passport_png_18`, 2026-11-29) | a PNG (19 246 bytes, the PNG signature): `image/png` |
| `file_jpg_200.json` | `GET /api/Documents/file/21` (`file_attachment_jpg_21`, 2026-11-29) | a JPG (53 517 bytes, `FF D8 FF E0`): `image/jpeg` |
| `file_not_found_404.json` | `GET /api/Documents/file/17` as another student (`file_B_on_27s_17`, 2026-11-29) | a deleted, missing or another student's id: 404 "Document not found." |
| `file_no_token_401.json` | `GET /api/Documents/file/{id}` (no token, 2026-11-27 and 2026-11-29) | 401, `www-authenticate: Bearer`, no body (the server's bare 401 is the same on every endpoint) |

Every error is the plain envelope `{ "success": false, "message": "…", "data": null }`; the app
matches the message where it must and never shows it. The `content-disposition` header carries a
file name: no log and no Sentry event may keep it (spec 007 FR-030).

There is no `Data/file/*` fixture: `GET Data/file/{id}` is a back-office endpoint in another id
space (it answers 404 "File not found." for every document id) and the app never calls it.

## PROVISIONAL

| File | Why |
|---|---|
| `mine_empty_200.json` | **Hand-derived.** No capture of a brand-new account's `mine` in the new shape exists (the 2026-11-25 capture has the old shape). It follows the captured rules (both types present, `files: []`, `uploaded` false, `complete` false, `maxAttachments` 10). Recapture it on the device run (T096) if Maro approves a new throwaway's first `mine`. |
| `mine_prod_404.json` | Hand-made: the bare 404 (no body, no headers) a server gives for a path it lacks, as the dev server did for `GET Application/{id}` with a text id (`app_by_id_text_A`). It stands for "prod has no documents service yet" (the documents endpoints are on dev only). Replace it with a capture of prod. |

All `Documents/*` endpoints are on dev only: capturing them on prod is a release blocker for spec
007 (CLAUDE.md §15).

## Tests that use them

- `test/features/documents/documents_fixtures_test.dart` checks the status, the envelope, the key
  fields of each file and that no `driveId` is anything but `FAKE-DRIVE-ID-NN` or `null`.
- Parsed and replayed by `test/features/documents/data/models/documents_models_test.dart`,
  `data/datasources/documents_remote_data_source_test.dart`,
  `data/repositories/documents_repository_impl_test.dart` (the upload error mapper's test builds
  the exceptions by hand) and `test/features/documents/session_cleanup_test.dart`.
- `test/features/documents/no_pii_in_logs_test.dart` replays them through the request log and the
  Sentry scrubber to check that no file name and no `driveId` is logged (spec 007 FR-030).
- The real routing and Profile tests (`test/app/router/`) use mocked use cases, not the fixtures.
