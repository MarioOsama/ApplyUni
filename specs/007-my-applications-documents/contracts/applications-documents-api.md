# Contract: applications and documents API (spec 007)

All replies use the envelope `{success, message, data}` handled by `core/network/` (spec 001).
Every request carries the Bearer token. Shapes are from the 2026-11-25 captures (research R1)
unless marked **PROVISIONAL**.

**Updated 2026-11-29**: the four documents endpoints below are the contract captured on dev on
2026-11-27 and 2026-11-29 (research R1a, R2 2026-11-29). They replace the 2026-11-25 shapes of
`Documents/mine` and `Documents/upload` and the PROVISIONAL download and the waiting delete. Dev
only: **prod has no `Documents/*`** (a release blocker, unchanged).

## Endpoints (`ApiEndpoints`)

| Constant | Path | Status |
|---|---|---|
| `applicationMine` | `GET /api/Application/mine` | exists (006) |
| `application(int id)` | `GET /api/Application/{id}` | new constant |
| `documentsUpload` | `POST /api/Documents/upload` | new; reply shape changed 2026-11-27 |
| `documentsMine` | `GET /api/Documents/mine` | new; reply shape changed 2026-11-27 |
| `documentsFile(int id)` | `GET /api/Documents/file/{id}` | **captured 2026-11-29** (was the PROVISIONAL `Documents/file?type=`; the old constant is removed) |
| `documentsDelete(int id)` | `DELETE /api/Documents/{id}` | **captured 2026-11-27/29** (was "waits for the endpoint") |
| `Data/file/{id}` | `GET /api/Data/file/{id}` | **not the download, not used** (404 "File not found." for every Documents id; back-office, another id space; never probed again) |
| `dataUpload`, `dataFiles`, `dataDeleteFile`, `dropdownClientStatuses`, `dropdownRequestStatuses` | — | removed (unused; CLAUDE.md v1.16) |

## `GET Application/mine` → `List<ApplicationSummary>`

```json
{"success": true, "message": "", "data": {
  "fullName": "<string|null>", "phone": "<string|null>", "countryCode": "EG",
  "applications": [{
    "applicationId": 25, "sheetId": "<guid>",
    "department": {"id": 1, "name": "ACCOUNTING, BANKING, FINANCE"},
    "createdDate": "2026-11-25T13:24:46.7764799",
    "items": [{"programId": 29, "programName": "Diploma in Accounting", "universityId": 1,
               "universityName": "جامعة APU", "universityLogoUrl": "https://…/thumbs/….webp"}]
  }]}}
```

- Empty: `applications: []` → `empty`. 401 → session expiry (spec 003).
- Mapping: `applicationId` → `id`; `department.id` → `departmentId`; `createdDate` → `sentOn`
  (day part as written, R4); items in order. Top-level `fullName` / `phone` / `countryCode`,
  `sheetId` and `department.name` are not mapped.

## `GET Application/{id}` → `ApplicationLookup`

- 200: `data` = one application, same shape as above → `ApplicationFound`.
- 404 `{success: false, message: "Application not found.", data: null}` (missing id **and**
  another student's id) → `ApplicationNotFound`.
- Non-digit ids never reach the server (route rule) → `ApplicationNotFound`.
- 401 → session expiry. Other errors → `Failure`.

## `GET Documents/mine` → `DocumentsStatus`

*Shape changed 2026-11-27 (captured 2026-11-27 and 2026-11-29). The 2026-11-25 shape (one
`fileName` / `driveId` / `createdDate` per type slot) is gone.*

```json
{"success": true, "message": "", "data": {"complete": true, "maxAttachments": 10, "documents": [
  {"type": "Attachment", "uploaded": true, "files": [
    {"id": 20, "fileName": "certificate-specimen.png", "driveId": "FAKE-DRIVE-ID-02",
     "createdDate": "2026-11-29T19:23:35.1123816"},
    {"id": 21, "fileName": "transcript-specimen.pdf", "driveId": "FAKE-DRIVE-ID-03",
     "createdDate": "2026-11-29T19:23:38.2062742"}]},
  {"type": "Passport", "uploaded": true, "files": [
    {"id": 18, "fileName": "passport-specimen-2.png", "driveId": "FAKE-DRIVE-ID-01",
     "createdDate": "2026-11-29T19:23:23.2997566"}]}]}}
```

- Both types are always present (`Attachment` first); a type with nothing has `uploaded: false` and
  `files: []`. Files are **oldest first**. A new account: both empty, `complete: false`.
- `maxAttachments` (an int, 10 on dev) → `DocumentsStatus.maxAttachments`; missing → 10.
- `complete` = a passport **and** at least one attachment; it → `DocumentsStatus.complete` (the app
  also derives it from the files; the server's value wins when they disagree, and the disagreement
  is logged at `warning` without names).
- Each `files[]` item → `StoredDocument(id, type, fileName, kind, uploadedOn)`; `type` matched
  case-insensitively and an unknown type skipped; `createdDate` without an offset is read as the day
  it names (R4); `driveId` is never mapped. A file with an empty `fileName` is skipped.
- `kind` from `fileName`'s ending: `.pdf`, `.jpg`/`.jpeg`, `.png`, else `unknown`.
- 401 (no session; empty body, `WWW-Authenticate: Bearer`) → session expiry; a 404 (prod today, no
  Documents service) → `ServerFailure(404)`, which apply's documents step treats as "unknown"
  (FR-023a).

## `POST Documents/upload` (multipart) → `UploadOutcome<StoredDocument>`

*Reply shape changed 2026-11-27.*

- Fields: `Type` = `Passport` | `Attachment`; `File` = the bytes (one file), filename = the shown
  name, content type `application/pdf` | `image/jpeg` | `image/png`. (Swagger also lists a `Files`
  array field; the app doesn't use it.)
- 200 `{success: true, message: "Passport uploaded successfully", data: {type: "Passport", files:
  [{id: 18, fileName, driveId, createdDate (+02:00)}], failed: []}}` → `UploadCompleted`, from
  `files[0]`; `failed` stayed `[]` in every capture and is ignored; an **empty `files` is a
  failure** (`server`). The list is then reloaded.
- **Passport**: one file; a new upload **replaces** it in place (same `id`, new `fileName`,
  `driveId` and date).
- **Attachment**: each upload **adds** a file (a new `id`); the same name uploaded twice stays as two
  files. Up to `maxAttachments`.
- 400 `{success: false, message: "You can keep up to 10 attachments (10 already uploaded). Delete
  some first.", data: null}` for an 11th attachment → the job fails; the app **refreshes `mine`**
  and, when `attachments >= maxAttachments`, gives `UploadFailure.attachmentLimit`, else `server`.
  **The message is English server text: never shown and never matched** (R7a).
- 400 "File is too large (max 15 MB)." → `UploadFailure.tooLarge`.
- 400 "Type must be 'Attachment' or 'Passport'." → `UploadFailure.server` (an app bug; logged).
  The two messages above are matched as in 2026-11-25 (R2); the limit message is not.
- 401 (empty body) → `sessionExpired`. Timeout / socket → `timeout` / `network`. Cancel →
  `UploadCancelled`.
- Timeouts: send 300 s, receive 90 s for this endpoint (R8; approved by Maro, 2026-11-25); default otherwise.
- The server does **not** check the file type.

## `GET Documents/file/{id}` → `DocumentContent` (the download; was PROVISIONAL)

*Captured 2026-11-29 (dev). Replaces the PROVISIONAL section of 2026-11-25 below, which assumed
`GET Documents/file?type=`; that assumption was wrong and is removed.*

- `{id}` is a file id from `Documents/mine`. Read with `ApiClient.getBytes` (bytes, never logged).
- 200: the file's raw bytes (equal to the upload), `Content-Type` of the file (`image/jpeg`,
  `image/png`, `application/pdf`), and `Content-Disposition: attachment; filename=<name>;
  filename*=UTF-8''<name>`. The header carries a **file name: personal data**, never logged or sent
  to Sentry (R16). The app takes the kind from the bytes' magic (R6), not from the header.
- 404 `{success: false, message: "Document not found.", data: null}` for a missing, a deleted and
  **another student's** id (the same reply) → the file is gone: the app refreshes the status copy
  and the preview closes to My documents, like a file the lookup can't find (R9; 2026-11-30: not
  D.18, whose copy says the file is still saved).
- 401 (no session; empty body) → session expiry.

## `DELETE Documents/{id}` → `Unit` (was "waits")

*Captured 2026-11-27 and 2026-11-29 (dev).*

- `{id}` is a file id from `Documents/mine` (a passport or an attachment).
- 200 `{success: true, message: "Document deleted", data: {id: 14}}` → the file leaves the session
  copy; `statusChanges` emits the new status.
- 404 `{success: false, message: "Document not found.", data: null}` for a missing id, an already
  deleted id and another student's id → the file is gone: refresh `mine` and treat it as deleted
  (no error shown).
- 401 (no session; empty body, `WWW-Authenticate: Bearer`) → session expiry.
- Deleting the passport leaves `mine` with `Passport` `uploaded: false`, `files: []` and
  `complete: false`. Deleting an attachment frees a place under the maximum.

## `Application/apply` addition (spec 006 feature)

- 400 "Required documents missing: Attachment, Passport. Upload them first." →
  `ApplyOutcome.DocumentsMissing({passport, attachment})`; the named types are read from the
  message (case-insensitive "passport", "attachment"); none readable → both.

## Download (PROVISIONAL): replaced 2026-11-29

The 2026-11-25 section assumed `GET Documents/file?type=Passport` (raw bytes, 404 for an empty
slot). The backend delivered `GET Documents/file/{id}` instead (above, captured 2026-11-29), so the
assumption and its placeholder fixture note (`file_PROVISIONAL.md`) are removed.

## Delete (waits): replaced 2026-11-27

The 2026-11-25 section expected a delete by type. The backend delivered `DELETE Documents/{id}`, by
file id (above, captured 2026-11-27 and 2026-11-29).

## Fixtures (`test/fixtures/api/`)

From `~/Projects/apply_uni/api-captures/2026-11-25/dev-docs/raw/` (names, phones masked; drive
and sheet ids faked). The `documents/*` rows below were **rebuilt on 2026-11-29** from
`2026-11-27/dev-docs/raw/` and `2026-11-29/{dev-docs,dev-docs-curl,dev-docs-owner,dev-docs-multi}/raw/`
(research R1a); the `applications/*` and `apply/*` rows are unchanged:

| Fixture | Source |
|---|---|
| `applications/mine_empty_200.json` | `mine_empty_A` |
| `applications/mine_one_200.json` | `mine_one_A` |
| `applications/mine_three_200.json` | 006's `mine_three_200` (copied; still valid) |
| `applications/application_by_id_200.json` | `app_by_id_own_A` |
| `applications/application_by_id_404.json` | `app_by_id_other_B` (same as `app_by_id_nonexistent_A`) |
| `documents/mine_empty_200.json` | **PROVISIONAL, hand-derived** (2026-11-29): no capture of an account with nothing in the new shape exists; same shape as `mine_passport_only_200` with both types `uploaded: false`, `files: []`. Replace with a capture (a new throwaway's first `mine`, Maro's approval) |
| `documents/mine_passport_only_200.json` | `2026-11-27/dev-docs` `mine3_A` (passport id 13, no attachment, `complete: false`) |
| `documents/mine_attachment_only_200.json` | `2026-11-29/dev-docs` `mine1` (one attachment, no passport) |
| `documents/mine_complete_200.json` | `2026-11-27/dev-docs` `mine2_A` (one passport, one attachment, `complete: true`) |
| `documents/mine_ten_attachments_200.json` | `2026-11-29/dev-docs-multi` `mine2_ten_attachments` (a passport and 10 attachments, ids 19-28: the limit) |
| `documents/mine_ten_attachments_no_passport_200.json` | `2026-11-29/dev-docs-multi` `mine5_no_passport` (10 attachments, passport `uploaded: false`, `complete: false`) |
| `documents/upload_passport_200.json` | `2026-11-29/dev-docs-multi` `u01_passport_jpg` (`files[0].id` 18) |
| `documents/upload_passport_replace_200.json` | `2026-11-29/dev-docs-multi` `u02_passport_png_second` (**same id 18**, new name: replaced in place) |
| `documents/upload_attachment_200.json` | `2026-11-27/dev-docs` `u2_A_attachment_pdf` (id 14) |
| `documents/upload_attachment_limit_400.json` | `2026-11-29/dev-docs-multi` `u13_attachment_11_over_limit` (400 "You can keep up to 10 attachments …") |
| `documents/upload_too_large_400.json` | kept: `u09_pdf_16mb` (2026-11-25; the 400 envelope is unchanged) |
| `documents/upload_bad_type_400.json` | kept: `u07_type_unknown` (2026-11-25) |
| `documents/upload_no_token_401.json`, `documents/mine_no_token_401.json` | kept: empty-body 401s (2026-11-25); `delete_no_token_401.json` and `file_no_token_401.json` join them (2026-11-27 headers) |
| `documents/delete_200.json` | `2026-11-27/dev-docs` `del_A_own_attachment` (`data: {id}`) |
| `documents/delete_passport_200.json` | `2026-11-29/dev-docs-multi` `del2_passport_18` |
| `documents/delete_not_found_404.json` | `2026-11-27/dev-docs` `del_A_already_deleted` (the same body for another student's id, `del_B_on_A_attachment`) |
| `documents/delete_no_token_401.json` | `2026-11-27/dev-docs` `delete_no_token.hdr` |
| `documents/file_pdf_200.json`, `file_png_200.json`, `file_jpg_200.json` | `2026-11-29/dev-docs-curl` `docfile_184355.hdr` (PDF), `dev-docs-multi` `file_passport_png_18`, `file_attachment_jpg_21`: **status and headers only** (`content-type`, `content-disposition` with a specimen name), plus a note of byte count and magic; the bytes come from small specimen files built in the test |
| `documents/file_not_found_404.json` | `2026-11-29/dev-docs-owner` `file_B_on_27s_17` (another student's id; a deleted id answers the same, `file_B_on_deleted_14`) |
| `documents/file_no_token_401.json` | `2026-11-27/dev-docs` `file_no_token.hdr` |

Removed 2026-11-29 (old shape or an assumption): `mine_unknown_kind_200.json` (the unknown kind is
now covered by a model test that edits a file name in `mine_complete_200`'s JSON),
`upload_passport_200.json` and `upload_attachment_200.json` in their 2026-11-25 form (replaced
above), and `file_PROVISIONAL.md` (the download exists). No `Data/file/*` fixture: that endpoint
is not used. Every `driveId` becomes `FAKE-DRIVE-ID-NN`; file names are specimen names.

Each folder's README lists the capture date, the account (throwaway, masked) and the redactions.
