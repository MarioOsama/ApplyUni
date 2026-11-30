# Data model: My Applications & My Documents (spec 007)

Pure-Dart entities (domain), the DTOs that feed them (data) and the presentation states. Field
names in DTOs match the captured JSON (research R1–R3). Nothing here is stored on disk.

**As built, 2026-11-30 (Phase 14, T094):** where §2 below says the code tasks "settle the exact Dart
names", they are settled; the table cells and notes name what the code does.

## 1. Applications (`features/applications/`)

### 1.1 Entities

| Entity | Fields | Notes |
|---|---|---|
| `ApplicationSummary` | `id: int`, `departmentId: int`, `sentOn: DateTime` (date only), `programmeName: String?`, `firstProgrammeId: int?`, `universities: List<AppliedUniversity>` | One card (MA.1). `programmeName` = the first item's; null when no items |
| `AppliedUniversity` | `universityId: int`, `programmeId: int`, `programmeName: String?`, `universityName: String?`, `logoUrl: String?` | One item of the reply |
| `ApplicationDetails` | `summary: ApplicationSummary` (+ nothing else today) | MA.2. "Your details" has no field: the reply has none per application (spec) |
| `ApplicationLabels` | `fieldName: String?`, `level: Level?` | From the catalogue (R4); both nullable. `Level` is the catalogue's entity (English and Arabic names), so the card picks by locale |
| `UniversityRowInfo` | `name: String?` (catalogue, else item), `fee: String?`, `opensDetails: bool` | MA.2 rows; `fee` is the catalogue programme's `fee`, the server's text as sent ("5800", "5800$"): the catalogue has no `Fee` entity |
| `ApplicationLookup` (sealed) | `ApplicationFound(details)` · `ApplicationNotFound()` | 404 "Application not found." and a non-numeric id → `ApplicationNotFound` |

Validation: `sentOn` is the `createdDate`'s calendar day (no zone conversion, R4); items keep the
server's order. A list is newest first as received (the server sorts; the app doesn't re-sort).

### 1.2 DTOs (data)

- `ApplicationModel` ← `{applicationId, sheetId, department: {id, name}, createdDate, items: [ApplicationItemModel]}`; `sheetId` and `department.name` are parsed but not mapped (never shown).
- `ApplicationItemModel` ← `{programId, programName, universityId, universityName, universityLogoUrl}` (all nullable except the ids).
- `MyApplicationsModel` ← `{fullName, phone, countryCode, applications: [ApplicationModel]}`; only `applications` is mapped (the top-level details are the latest send's, not shown).
- Spec 006's `PastApplicationModel` keeps its own use (duplicate check); 007 doesn't share DTOs across features.

### 1.3 Repository and use cases

`ApplicationsRepository`:
- `Future<Either<Failure, List<ApplicationSummary>>> getApplications({bool refresh})`: cached in memory per session; `refresh` or a stale mark reloads.
- `Future<Either<Failure, ApplicationLookup>> getApplication(int id)`.
- `Stream<void> get changes` and `void markStale()`; it listens to core's `ApplicationsChangedNotifier` (fired by apply after a send).
- Cleared on sign-out / expiry (`UserDataScope`).

Use cases: `GetApplicationsUseCase`, `GetApplicationUseCase`,
`WatchApplicationsChangesUseCase`, `GetApplicationLabelsUseCase(departmentId, programmeId)`,
`GetUniversityRowsUseCase(items)` (both over `CatalogueRepository`; failures → nulls, never
errors).

### 1.4 States

- `ApplicationsState` (freezed): `loading` · `loaded(items, labels: Map<int, ApplicationLabels>, refreshing: bool)` · `empty` · `failure(Failure)` · `offline`.
- `ApplicationDetailsState`: `loading` · `loaded(details, labels, rows)` · `notFound` · `failure(Failure)` · `offline`.

## 2. Documents (`features/documents/`)

**Updated 2026-11-29** (research R1a, R2 2026-11-29, R7a): a document has an `id`; the status holds a
passport and a list of attachments with a maximum; uploads are per job, not per type; delete and
preview go by file id. Cells changed on that date say so; the names below are the plan's, and the
code tasks (tasks.md Phase 14) settle the exact Dart names.

### 2.1 Entities

| Entity | Fields | Notes |
|---|---|---|
| `DocumentType` (enum) | `passport`, `attachment` | Wire values `Passport` / `Attachment` (server ignores case). Unknown `type` strings in a reply are skipped, never a crash |
| `FileKind` (enum) | `pdf`, `jpg`, `png`, `unknown` | From the name's ending in lists; from magic bytes for picked files and preview bytes |
| `StoredDocument` | `id: int` (2026-11-29), `type: DocumentType`, `fileName: String`, `kind: FileKind`, `uploadedOn: DateTime?` | One file. No size, no storage id in the entity. Was "one filled slot"; the `id` is the server's file id, used for delete, download and the preview route. `toString` never prints `fileName` |
| `DocumentsStatus` | `passport: StoredDocument?`, `attachments: List<StoredDocument>` (oldest first, as sent), `maxAttachments: int` (10 when the reply has none), `complete: bool` (2026-11-29; was `attachment: StoredDocument?`) | `complete` from the server (a passport and at least one attachment); `missing` = `passport` if null, `attachment` if the list is empty (so apply's `Set<DocumentType>` keeps working); `of(id)` finds a file by id; `attachmentsFull` = `attachments.length >= maxAttachments`; `firstOf(type)` (the passport, or the oldest attachment) is for screens that still name a type; `maxPassportFiles` = 1 is D.1's "1 of 1" |
| `DocumentContent` | `kind: FileKind`, `bytes: Uint8List` | Preview only; never persisted. Source: `GET Documents/file/{id}` (2026-11-29; no longer PROVISIONAL), the kind read from the bytes' magic |
| `PickedFile` | `name: String`, `bytes length`, `kind: FileKind`, `path: String` (temp) | After the content check and reduction |
| `UploadJob` | `id` (a job id, 2026-11-29), `type`, `fileName`, `progress: double?`, `state: UploadJobState`, `attachmentIdsAtStart: Set<int>` (attachment jobs only; empty for the passport; 2026-11-29) | **One per file** (2026-11-29; was one per type): at most one passport job; any number of attachment jobs. `attachmentIdsAtStart` is the ids of the attachments listed when the upload started, so Retry can tell a file that arrived while the reply was lost (R7a). It holds ids only, never names; the entity's `toString` prints none of it |
| `UploadJobState` (sealed) | `preparing` · `uploading` · `done` · `failed(UploadFailure)` · `cancelled` | `failed` keeps the file for Retry |
| `UploadFailure` (enum) | `network`, `timeout`, `tooLarge`, `server`, `attachmentLimit` (2026-11-29), `sessionExpired` | Maps to D.5's localized line; `sessionExpired` drops the job. `attachmentLimit` is set only after a 400 on an attachment upload **and** a refreshed status with `attachmentsFull` (R7a); the server's text is never read |
| `FileRejection` (sealed; `TooBig` carries the size) | `UnsupportedType()`, `TooBig(sizeBytes)`, `Unusable()` | D.6's three wordings (FR-014) |
| `PickSource` (enum) | `camera`, `photos`, `files` | D.3 |
| `PickResult` (sealed) | `Picked(PickedFile)` · `Rejected(FileRejection, name)` · `AccessDenied(PickSource)` · `PickCancelled()` | |

Rules:
- `FileKind` by magic bytes: `%PDF-` → pdf; `FF D8 FF` → jpg; PNG signature → png; HEIC/HEIF/WebP → converted to jpg; else unsupported.
- Limits: PDF ≤ 15 × 1024 × 1024 bytes; images < 5 × 1024 × 1024 after reduction (research R6 ladder), never below 2200 px long side.
- Camera name: `{passport|attachment}-{yyyy-MM-dd}.jpg` (Latin digits, English, device date); `-2`, `-3` … if it equals a listed document's name or a running upload's name (2026-11-29: was "the type's current file name"; with several attachments it checks them all).
- Limit: attachments listed + attachment jobs running (uploading, or failed and kept for Retry) `>= maxAttachments` → no new attachment upload (R7a).
- Converted image name: original base + `.jpg`.

### 2.2 DTOs

- `DocumentsMineModel` ← `{complete: bool, maxAttachments: int?, documents: [DocumentSlotModel]}` (2026-11-29: `maxAttachments` added; missing → 10 in the mapper).
- `DocumentSlotModel` ← `{type: String, uploaded: bool, files: [DocumentFileModel]}` (2026-11-29: was `{type, uploaded, fileName, driveId, createdDate}`).
- `DocumentFileModel` ← `{id: int, fileName: String, driveId: String?, createdDate: String?}`; `driveId` parsed, never mapped (2026-11-29).
- `UploadedDocumentModel` ← `{type, files: [DocumentFileModel], failed: [...]}` (2026-11-29; was `{type, fileName, driveId, createdDate}`): the app reads `files[0]` to confirm (an empty `files` is a failure), ignores `failed`, then the list is reloaded.

### 2.3 Repository, store and use cases

`DocumentsRepository`:
- `getStatus({bool refresh})` → `Either<Failure, DocumentsStatus>` (session cache; `UserDataScope`).
- No `upload` here: `ApiClient.upload` takes dio's `CancelToken`, which the domain can't import. Uploads go through the domain contract `DocumentUploads` (below), implemented by the store (tasks, 2026-11-25).
- `fetchContent(id)` → `Either<Failure, DocumentContent>` (2026-11-29: by file id, `GET Documents/file/{id}`; was `fetchContent(type)` **PROVISIONAL**). A 404 refreshes the status copy (R9).
- `deleteDocument(id)` → `Either<Failure, Unit>` (2026-11-29: by file id, `DELETE Documents/{id}`; was `deleteDocument(type)` waiting for the endpoint). A 404 refreshes the status copy and counts as success (R15).

`DocumentUploads` (domain contract) / `DocumentUploadStore` (data, lazy singleton, `UserDataScope`, owns the dio `CancelToken`s and calls the data source): *(2026-11-25, replaced below)* `Stream<Map<DocumentType, UploadJob>>`, `start(type, PickedFile)`, `retry(type)`, `cancel(type)`, `dismiss(type)`; after a done upload it reloads `getStatus(refresh: true)`. Errors map to `UploadFailure`; a 400 "too large" → `tooLarge`; 401 → `sessionExpired` (the session flow runs too). `start` returns `UploadStartResult` (`started` · `offline` · `busy`); a running (uploading or done) job makes it `busy`, while a failed job of that type is replaced by the new file (Phase 6, 2026-11-25).

*Changed 2026-11-29 (per job); as built 2026-11-30.* The store keys jobs by a **job id**: `Stream<List<UploadJob>> jobs` (insertion order, oldest first) plus `List<UploadJob> currentJobs`, `start(type, PickedFile)`, `retry(jobId)`, `cancel(jobId)`, `dismiss(jobId)`; the use cases take an `UploadJobParams(jobId)` (`upload_job_params.dart`; `UploadTypeParams` is gone). The limit check is the one pure function `attachmentLimitReached(status, jobs)` in `domain/entities/attachment_limit.dart` (listed attachments plus the attachment jobs that hold a place), shared by the store, D.2 and the flow so they can't disagree; the store's per-file run is in `data/upload_run.dart`. `UploadStartResult` gains `limitReached` for an attachment that would pass the maximum (checked inside the store, from the status copy plus the running attachment jobs) and keeps `busy` for **passport** only (a running passport job); an attachment is never `busy`. A failed passport job is still replaced by a new passport file. After a 400 on an attachment the store refreshes the status and sets `UploadFailure.attachmentLimit` if the list is full, else `server` (R7a). A done job reloads `getStatus(refresh: true)` as before. Delete by id is not part of this contract. **Retry of an attachment job (Maro, 2026-11-29)** first calls `getStatus(refresh: true)`; if an attachment with the job's file name is listed whose id is not in `attachmentIdsAtStart`, the job ends as done (temp file discarded, no send); if the reload fails, the job stays failed with its usual reason; passport retries send directly. A job failed with `attachmentLimit` offers no Retry (the row has the close X only).

`FilePreparer` (data; wraps the pickers and the compressor): `pick(PickSource, DocumentType)` → `PickResult`.

Use cases: `GetDocumentsStatusUseCase` (also used by apply, R14), `PickDocumentUseCase`,
`StartUploadUseCase`, `RetryUploadUseCase`, `CancelUploadUseCase`, `DismissUploadUseCase`,
`WatchUploadsUseCase`, `GetDocumentContentUseCase`, `DeleteDocumentUseCase`.

### 2.4 States

- `DocumentsState`: `loading` · `loaded(status, uploads, offline, deleting)` · `failure(Failure)` · `offline` (D.11–D.13; D.10 when loaded with both slots empty and no uploads). Delete (Phase 11, 2026-11-26): `loaded.deleting` (the slots whose delete is running); a failure is the one-shot `DeleteOutcome.failed` from `delete(type)`, not a state. Success reloads nothing itself: the repository's `statusChanges` brings the list without the file. (D.6's rejection lives on `UploadFlowCubit`, below: Phase 6, 2026-11-25.)
  *Changed 2026-11-29:* `loaded.deleting` is a **set of file ids**; `delete(id)` (a 404 is `DeleteOutcome.deleted`, no error); `uploads` is the list of jobs, each shown in its type's group (a passport job in Passport, attachment jobs in Attachments, as rows after the listed files); the group counters read the listed files only ("1 of 1", "{n} files"), not the running jobs.
- `UploadFlowCubit` (sheets): `idle` → `typePicker(disabled: Set<DocumentType>)` → `confirmReplace(type, currentName)` → `sourcePicker(type)` → `picking(type)` → `started(type)` · `offline` · `rejected(FileRejection, name)` (the D.6 banner on D.1 and D.10, until the next Upload tap) · `accessDenied(source, type)`; a dismissed sheet returns to `idle`.
  *Changed 2026-11-29:* `typePicker(disabled, maxAttachments)`: `disabled` holds Passport while a passport job runs, and Attachment only when the limit is reached; `maxAttachments` (default 10) is the number D.2's note names. A store `limitReached` (a race) brings the flow back to D.2 with Attachment disabled and the note, with nothing sent. `confirmReplace` is for the passport only (an attachment goes straight to `sourcePicker`). `started(type)` and the D.5 reasons gain the limit reason.
- `DocumentPreviewState`: `opening` · `image(bytes)` · `pdf(bytes, page, pages)` · `cannotShow` · `failure` · `offline`; `captured: bool` (iOS recording hides contents).
  *Changed 2026-11-29:* `open(id)` resolves the file from the status (the `StoredDocument` passed in, else the cached status refreshed once; not found → a `notFound` outcome that the page turns into `/documents`); it keeps the resolved `StoredDocument` (type, name, `kind`) for the bar and footer. A 404 from the download → `notFound` after a status refresh (2026-11-30: was `failure(notRetryable)` / D.18; the page's `onNotFound` closes the preview). `delete()` uses the file id; a 404 counts as deleted.
- `DocumentsSummaryState` (Profile row): `unknown` · `known(status)` (unchanged shape). *Changed 2026-11-29:* the row's text is built from `passport` present or not and `attachments.length` ("Passport · {n} attachments", "Passport missing", "No attachments", "Nothing uploaded yet").

## 3. Changes to spec 006's apply feature

- `ApplyOutcome` gains `DocumentsMissing(Set<DocumentType>)` from the 400 "Required documents missing: …" (message matched, research R3). The apply domain imports `DocumentType` from the documents domain.
- `ReviewState` gains `documentsMissing: Set<DocumentType>?` (null = complete or unknown). Send is disabled while non-empty. A `complete: false` reply that names no missing type (both slots filled) is treated as null, so it never blocks (Phase 7).
- `ReviewCubit` takes `GetDocumentsStatusUseCase`; `init` runs it with the other checks; `recheckDocuments()` after My documents pops, with `refresh: true` (never the cached status).
- `ApplyRepositoryImpl` takes `ApplicationsChangedNotifier` (core) and calls `notify()` after a 200.

## 4. Lifecycles

- Applications list: loaded on the tab's first show; reloaded on pull, on `changes` (after a send), and after sign-in. Cleared on sign-out / expiry.
- Documents status: loaded by D.1, the Profile row and Review; one in-memory copy, refreshed after every finished upload, delete and pull (2026-11-29: also after a 400 on an attachment, after a 404 on delete or download).
- Upload job (2026-11-29: one per file; the lines below are per job): `uploading → done` (the file is prepared before the job exists, while D.1's Upload is disabled; `preparing` is not emitted, Phase 6) (dropped after the list reloads) · `→ failed` (Retry → `uploading`; X → removed) · `→ cancelled` (removed). Ends with the app, sign-out or expiry. Its temp file is deleted when it leaves the store.
- Preview bytes: in the cubit only; dropped on close.
