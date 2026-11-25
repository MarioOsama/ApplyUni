# Contract: applications and documents API (spec 007)

All replies use the envelope `{success, message, data}` handled by `core/network/` (spec 001).
Every request carries the Bearer token. Shapes are from the 2026-11-25 captures (research R1)
unless marked **PROVISIONAL**.

## Endpoints (`ApiEndpoints`)

| Constant | Path | Status |
|---|---|---|
| `applicationMine` | `GET /api/Application/mine` | exists (006) |
| `application(int id)` | `GET /api/Application/{id}` | new constant |
| `documentsUpload` | `POST /api/Documents/upload` | new |
| `documentsMine` | `GET /api/Documents/mine` | new |
| `documentsFile` | `GET /api/Documents/file?type=` | **PROVISIONAL** placeholder for the backend's download (R9) |
| `documentsDelete` | not known | **waits for the endpoint** (R15); no constant until captured |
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

```json
{"success": true, "message": "", "data": {"complete": false, "documents": [
  {"type": "Attachment", "uploaded": false, "fileName": null, "driveId": null, "createdDate": null},
  {"type": "Passport", "uploaded": true, "fileName": "passport-specimen.jpg",
   "driveId": "FAKE-DRIVE-ID-01", "createdDate": "2026-11-25T13:09:08.9225517"}]}}
```

- A slot with `uploaded: true` and a non-empty `fileName` → `StoredDocument`; otherwise empty.
  `type` matched case-insensitively; an unknown type is skipped. `driveId` is never mapped.
- `complete` → `DocumentsStatus.complete` (the app also derives it from the two slots; the
  server's value wins when they disagree, and the disagreement is logged at `warning` without
  names).
- `kind` from `fileName`'s ending: `.pdf`, `.jpg`/`.jpeg`, `.png`, else `unknown`.
- 401 → session expiry; a 404 (prod today, no Documents service) → `ServerFailure(404)`, which
  apply's documents step treats as "unknown" (FR-023a).

## `POST Documents/upload` (multipart) → `UploadOutcome<StoredDocument>`

- Fields: `Type` = `Passport` | `Attachment`; `File` = the bytes, filename = the shown name,
  content type `application/pdf` | `image/jpeg` | `image/png`.
- 200 `{message: "Passport uploaded successfully", data: {type, fileName, driveId, createdDate
  (+02:00)}}` → `UploadCompleted`; the list is then reloaded.
- 400 "File is too large (max 15 MB)." → `UploadFailure.tooLarge`.
- 400 "Type must be 'Attachment' or 'Passport'." → `UploadFailure.server` (an app bug; logged).
- 401 → `sessionExpired`. Timeout / socket → `timeout` / `network`. Cancel → `UploadCancelled`.
- Timeouts: send 300 s, receive 90 s for this endpoint (R8; approved by Maro, 2026-11-25); default otherwise.
- The server replaces the type's existing file. It does **not** check the file type.

## `Application/apply` addition (spec 006 feature)

- 400 "Required documents missing: Attachment, Passport. Upload them first." →
  `ApplyOutcome.DocumentsMissing({passport, attachment})`; the named types are read from the
  message (case-insensitive "passport", "attachment"); none readable → both.

## Download (PROVISIONAL)

- Assumed: `GET Documents/file?type=Passport` → 200 raw bytes with a `content-type`; 404 when the
  slot is empty; 401 without a session. Read with the new `ApiClient.getBytes`. Replaced by the real
  contract when the backend ships it; fixtures and tests are recaptured then.

## Delete (waits)

- Expected by type. Maro approves the capture (count) once the endpoint appears; until then no
  data-layer code.

## Fixtures (`test/fixtures/api/`)

From `~/Projects/apply_uni/api-captures/2026-11-25/dev-docs/raw/` (names, phones masked; drive
and sheet ids faked):

| Fixture | Source |
|---|---|
| `applications/mine_empty_200.json` | `mine_empty_A` |
| `applications/mine_one_200.json` | `mine_one_A` |
| `applications/mine_three_200.json` | 006's `mine_three_200` (copied; still valid) |
| `applications/application_by_id_200.json` | `app_by_id_own_A` |
| `applications/application_by_id_404.json` | `app_by_id_other_B` (same as `app_by_id_nonexistent_A`) |
| `documents/mine_empty_200.json` | `docs_mine_empty` |
| `documents/mine_passport_only_200.json` | `docs_mine_after_u01` |
| `documents/mine_complete_200.json` | `docs_mine_after_u03` |
| `documents/mine_unknown_kind_200.json` | `docs_mine_after_u08` (attachment `notes.txt`) |
| `documents/upload_passport_200.json` | `u01_passport_jpg` |
| `documents/upload_attachment_200.json` | `u02_attachment_pdf` |
| `documents/upload_too_large_400.json` | `u09_pdf_16mb` |
| `documents/upload_bad_type_400.json` | `u07_type_unknown` |
| `apply/apply_documents_missing_400.json` | `apply_B_docs_missing` |
| `documents/file_PROVISIONAL.md` | note only: no capture exists |

Each folder's README lists the capture date, the account (throwaway, masked) and the redactions.
