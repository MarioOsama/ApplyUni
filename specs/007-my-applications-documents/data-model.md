# Data model: My Applications & My Documents (spec 007)

Pure-Dart entities (domain), the DTOs that feed them (data) and the presentation states. Field
names in DTOs match the captured JSON (research R1–R3). Nothing here is stored on disk.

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

### 2.1 Entities

| Entity | Fields | Notes |
|---|---|---|
| `DocumentType` (enum) | `passport`, `attachment` | Wire values `Passport` / `Attachment` (server ignores case). Unknown `type` strings in a reply are skipped, never a crash |
| `FileKind` (enum) | `pdf`, `jpg`, `png`, `unknown` | From the name's ending in lists; from magic bytes for picked files and preview bytes |
| `StoredDocument` | `type: DocumentType`, `fileName: String`, `kind: FileKind`, `uploadedOn: DateTime?` | One filled slot. No size, no storage id in the entity |
| `DocumentsStatus` | `passport: StoredDocument?`, `attachment: StoredDocument?`, `complete: bool` | `complete` from the server; `missing` = the null slots |
| `DocumentContent` | `kind: FileKind`, `bytes: Uint8List` | Preview only; never persisted. PROVISIONAL source (R9) |
| `PickedFile` | `name: String`, `bytes length`, `kind: FileKind`, `path: String` (temp) | After the content check and reduction |
| `UploadJob` | `type`, `fileName`, `progress: double?`, `state: UploadJobState` | One per type at most |
| `UploadJobState` (sealed) | `preparing` · `uploading` · `done` · `failed(UploadFailure)` · `cancelled` | `failed` keeps the file for Retry |
| `UploadFailure` (enum) | `network`, `timeout`, `tooLarge`, `server`, `sessionExpired` | Maps to D.5's localized line; `sessionExpired` drops the job |
| `FileRejection` (sealed; `TooBig` carries the size) | `UnsupportedType()`, `TooBig(sizeBytes)`, `Unusable()` | D.6's three wordings (FR-014) |
| `PickSource` (enum) | `camera`, `photos`, `files` | D.3 |
| `PickResult` (sealed) | `Picked(PickedFile)` · `Rejected(FileRejection, name)` · `AccessDenied(PickSource)` · `PickCancelled()` | |

Rules:
- `FileKind` by magic bytes: `%PDF-` → pdf; `FF D8 FF` → jpg; PNG signature → png; HEIC/HEIF/WebP → converted to jpg; else unsupported.
- Limits: PDF ≤ 15 × 1024 × 1024 bytes; images < 5 × 1024 × 1024 after reduction (research R6 ladder), never below 2200 px long side.
- Camera name: `{passport|attachment}-{yyyy-MM-dd}.jpg` (Latin digits, English, device date); `-2` if it equals the type's current file name.
- Converted image name: original base + `.jpg`.

### 2.2 DTOs

- `DocumentsMineModel` ← `{complete: bool, documents: [DocumentSlotModel]}`.
- `DocumentSlotModel` ← `{type: String, uploaded: bool, fileName: String?, driveId: String?, createdDate: String?}`; `driveId` parsed, never mapped.
- `UploadedDocumentModel` ← `{type, fileName, driveId, createdDate}` (the upload reply; used only to confirm, then the list is reloaded).

### 2.3 Repository, store and use cases

`DocumentsRepository`:
- `getStatus({bool refresh})` → `Either<Failure, DocumentsStatus>` (session cache; `UserDataScope`).
- No `upload` here: `ApiClient.upload` takes dio's `CancelToken`, which the domain can't import. Uploads go through the domain contract `DocumentUploads` (below), implemented by the store (tasks, 2026-11-25).
- `fetchContent(type)` → `Either<Failure, DocumentContent>` **PROVISIONAL** (no endpoint yet).
- `deleteDocument(type)` → `Either<Failure, Unit>` **waits for the endpoint** (R15).

`DocumentUploads` (domain contract) / `DocumentUploadStore` (data, lazy singleton, `UserDataScope`, owns the dio `CancelToken`s and calls the data source): `Stream<Map<DocumentType, UploadJob>>`, `start(type, PickedFile)`, `retry(type)`, `cancel(type)`, `dismiss(type)`; after a done upload it reloads `getStatus(refresh: true)`. Errors map to `UploadFailure`; a 400 "too large" → `tooLarge`; 401 → `sessionExpired` (the session flow runs too). `start` returns `UploadStartResult` (`started` · `offline` · `busy`); a running (uploading or done) job makes it `busy`, while a failed job of that type is replaced by the new file (Phase 6, 2026-11-25).

`FilePreparer` (data; wraps the pickers and the compressor): `pick(PickSource, DocumentType)` → `PickResult`.

Use cases: `GetDocumentsStatusUseCase` (also used by apply, R14), `PickDocumentUseCase`,
`StartUploadUseCase`, `RetryUploadUseCase`, `CancelUploadUseCase`, `DismissUploadUseCase`,
`WatchUploadsUseCase`, `GetDocumentContentUseCase`, `DeleteDocumentUseCase`.

### 2.4 States

- `DocumentsState`: `loading` · `loaded(status, uploads)` · `failure(Failure)` · `offline` (D.11–D.13; D.10 when loaded with both slots empty and no uploads). Delete (Phase 11, 2026-11-26): `loaded.deleting` (the slots whose delete is running); a failure is the one-shot `DeleteOutcome.failed` from `delete(type)`, not a state. Success reloads nothing itself: the repository's `statusChanges` brings the list without the file. (D.6's rejection lives on `UploadFlowCubit`, below: Phase 6, 2026-11-25.)
- `UploadFlowCubit` (sheets): `idle` → `typePicker(disabled: Set<DocumentType>)` → `confirmReplace(type, currentName)` → `sourcePicker(type)` → `picking(type)` → `started(type)` · `offline` · `rejected(FileRejection, name)` (the D.6 banner on D.1 and D.10, until the next Upload tap) · `accessDenied(source, type)`; a dismissed sheet returns to `idle`.
- `DocumentPreviewState`: `opening` · `image(bytes)` · `pdf(bytes, page, pages)` · `cannotShow` · `failure` · `offline`; `captured: bool` (iOS recording hides contents).
- `DocumentsSummaryState` (Profile row): `unknown` · `known(status)`.

## 3. Changes to spec 006's apply feature

- `ApplyOutcome` gains `DocumentsMissing(Set<DocumentType>)` from the 400 "Required documents missing: …" (message matched, research R3). The apply domain imports `DocumentType` from the documents domain.
- `ReviewState` gains `documentsMissing: Set<DocumentType>?` (null = complete or unknown). Send is disabled while non-empty. A `complete: false` reply that names no missing type (both slots filled) is treated as null, so it never blocks (Phase 7).
- `ReviewCubit` takes `GetDocumentsStatusUseCase`; `init` runs it with the other checks; `recheckDocuments()` after My documents pops, with `refresh: true` (never the cached status).
- `ApplyRepositoryImpl` takes `ApplicationsChangedNotifier` (core) and calls `notify()` after a 200.

## 4. Lifecycles

- Applications list: loaded on the tab's first show; reloaded on pull, on `changes` (after a send), and after sign-in. Cleared on sign-out / expiry.
- Documents status: loaded by D.1, the Profile row and Review; one in-memory copy, refreshed after every finished upload, delete and pull.
- Upload job: `uploading → done` (the file is prepared before the job exists, while D.1's Upload is disabled; `preparing` is not emitted, Phase 6) (dropped after the list reloads) · `→ failed` (Retry → `uploading`; X → removed) · `→ cancelled` (removed). Ends with the app, sign-out or expiry. Its temp file is deleted when it leaves the store.
- Preview bytes: in the cubit only; dropped on close.
