# Research: My Applications & My Documents (spec 007)

Date: 2026-11-25. Every API fact below comes from a reply captured on the dev server that day
(R1). Raw captures stay outside the repo in `~/Projects/apply_uni/api-captures/2026-11-25/`;
`api-samples-2026-11-25.json` in this folder is the redacted log.

## R0. Corrections to the inputs

- **The documents endpoints are `Documents/upload` and `Documents/mine`**, not the `Data/*` trio
  (CLAUDE.md v1.16). The app's `ApiEndpoints` still has `dataUpload`, `dataFiles`,
  `dataDeleteFile`, `dropdownClientStatuses` and `dropdownRequestStatuses` from spec 001; 007
  removes them (nothing uses them) and adds the Documents and `Application/{id}` constants.
- **One file per type**, not "Attachments (any number)": the server's list has exactly two slots
  (R2). Spec updated (plan session, 2026-11-25).
- **The server now refuses an application without both documents** (R3). Spec 006's flow, on dev,
  shows "couldn't send" for every student without documents until User Story 10 is built.
- **Profile is `ProfileSignOutPage` in `features/auth/presentation/pages/`**, built by
  `TabRootPage` in `app/router/`. The "My documents" row reaches it through a slot from the app
  layer (R12), as 006's `CatalogueSlots` did.
- **Upload plumbing already exists** (spec 001): `ApiClient.upload` with `UploadProgress`,
  `CancelToken`, `RequestCancelledException` → `UploadCancelled`, and a 120 s send timeout. What's
  missing is a way to read raw bytes (for the preview, R9).
- **No permission package is needed** (R11), and screen privacy is own native code (Maro, R10).

## R1. Captures (2026-11-25, dev server)

Two new throwaway students (Maro: "New throwaway, up to 12 uploads"; "Yes, 2nd throwaway + 1
send"; then "A sends 1, B reads it"). Specimen files only (drawn "SPECIMEN" images, generated
PDFs). Credentials lived in a mode-600 scratch file, shredded after use; names, emails, phones and
tokens are masked in every saved reply. **29 requests: 11 uploads, 2 sends (1 application
created), no deletes.**

| # | Request | Result |
|---|---|---|
| 1 | `GET Universities` (health) | 200 after **15.6 s** (cold start) |
| 2 | `GET Documents/mine`, new account | 200 `{complete: false, documents: [{type: "Attachment", uploaded: false, fileName: null, driveId: null, createdDate: null}, {type: "Passport", …}]}` |
| 3 | `GET Documents/mine`, no token | 401, empty body |
| 4 | `GET Application/mine`, new account | 200 `{fullName: null, phone: null, countryCode: null, applications: []}` |
| 5 | upload Passport, JPG 52 KB | 200 "Passport uploaded successfully", `data: {type, fileName, driveId, createdDate (+02:00)}`, 3.3 s |
| 6 | `Documents/mine` | Passport `uploaded: true`, its `fileName`, `driveId`, `createdDate` (no offset) |
| 7 | upload Attachment, PDF 1 KB | 200 "Attachment uploaded successfully" |
| 8 | upload Attachment, PNG 7 KB | 200 |
| 9 | `Documents/mine` | `complete: true`; **Attachment = the PNG only: the PDF is gone** |
| 10 | upload Passport, second (PNG) | 200; replaces the first |
| 11 | upload Attachment, `notes.txt` (`text/plain`) | **200: the server accepts any file type** |
| 12 | upload `Type=passport` (lower case) | 200, stored as "Passport": case-insensitive |
| 13 | upload `Type=Foo` | 400 "Type must be 'Attachment' or 'Passport'." |
| 14 | upload without `Type` | 400, same message |
| 15 | `Documents/mine` | Attachment `notes.txt`, Passport the JPG from #12 |
| 16 | upload Attachment, PDF **16.2 MB** | 400 "File is too large (max 15 MB).", **23.0 s** |
| 17 | upload Attachment, PDF **14.0 MB** | 200, **25.8 s** |
| 18 | upload without a token | 401 |
| 19 | `Documents/mine` | Attachment = the 14 MB PDF |
| 20 | `Application/{id}` 99999999 | 404 `{success: false, message: "Application not found.", data: null}` |
| 21 | `Application/0` | 404, same |
| 22 | `Application/abc` | 404, **empty body** (no route) |
| 23 | `Application/99999999`, no token | 401 |
| 24 | B (no documents) `Application/apply` | **400 "Required documents missing: Attachment, Passport. Upload them first."** No record created |
| 25 | A (both documents) `Application/apply` | 200, `applicationId: 25` |
| 26 | A `Application/mine` | 200, one application (shape as on 2026-11-21) |
| 27 | A `Application/25` | 200, the application |
| 28 | **B `Application/25`** (A's) | **404 "Application not found."**: the same as a missing id |
| 29 | A `Documents/mine` after sending | unchanged (sending doesn't consume the documents) |

The 2026-11-21 captures (spec 006 research R16) still hold for `mine` with several applications
and its `createdDate` without an offset.

## R2. The documents contract

- **Upload**: `POST /api/Documents/upload`, multipart `Type` (`Passport` | `Attachment`, case
  ignored) and `File`. The app sends `Passport` / `Attachment` exactly. 200 →
  `data: {type, fileName, driveId, createdDate}` (createdDate with `+02:00`). The file's name is
  the multipart filename as sent.
- **List**: `GET /api/Documents/mine` → `data: {complete: bool, documents: [{type, uploaded,
  fileName, driveId, createdDate}]}`. Always both types, Attachment first; an empty slot has
  `uploaded: false` and nulls. `complete` is true when both are uploaded.
- **One file per type; an upload replaces that type's file.** Whether the replaced file is
  removed from storage isn't visible (backend note).
- **Server checks**: the `Type` value, and size (15 MB, "File is too large (max 15 MB)."). **No
  type check**: a text file was accepted. The phone's checks are the only guard (FR-014).
- **No size, no content type, no download** in any reply. `driveId` is the file's id on the
  server's cloud storage (Google Drive); the app never uses it (Maro: preview waits for a
  download from the backend, R9). Its fixtures use fake ids.
- **Errors**: the plain envelope `{success: false, message, data: null}`, matched by message and
  never shown (as in 006): "Type must be" → `DocumentUploadRejected.badType` (an app bug: never
  expected); "too large" → `tooLarge` (the phone already stops these; mapped for safety). 401 → the
  existing session-expiry path.
- **Timings**: 2–3.3 s for files under 60 KB, **25.8 s for 14 MB** and 23 s to reject 16 MB, from a
  fast connection: the server reads the whole body, then writes to storage before replying (R8).

**Decision**: data layer from these replies (no PROVISIONAL), except the download (R9) and the
delete (R15).

## R3. The applications contract and the documents rule

- `GET Application/mine` and `GET Application/{id}`: as 006 R16 (`applicationId`, `sheetId`,
  `department {id, name}`, `createdDate` without offset, `items [{programId, programName,
  universityId, universityName, universityLogoUrl}]`). No status, no per-application name or
  phone: `mine`'s top-level `fullName` / `phone` / `countryCode` are the latest send's, so MA.2's
  "Your details" stays hidden (spec).
- **`Application/{id}` answers 404 "Application not found." for both a missing id and another
  student's id** (#20, #28). Both map to `ApplicationNotFound` → MA.7. A non-numeric id is decided
  on the phone (the route only accepts digits; anything else is MA.7 without a request), because
  the server answers that with a bare 404.
- **`Application/apply` → 400 "Required documents missing: Attachment, Passport. Upload them
  first."** when either is missing (the message lists the missing ones). 007 maps it in apply's
  repository to a new `DocumentsMissing` outcome, by matching "required documents missing" and
  reading which of "Passport" / "Attachment" it names (both when neither can be read).

**Decision**: the applications data layer is built on real fixtures; `DocumentsMissing` is a new
`ApplyOutcome` in spec 006's feature (User Story 10, R14).

## R4. Labels: field, level, fee, names

- **Field**: the catalogue's `Field` holds `departmentIds`; the application's `department.id` is
  looked up there (fields are loaded once and cached). The reply's own name ("ACCOUNTING,
  BANKING, FINANCE") is never shown in capitals: with no match, the field is left out.
- **Level and fee**: from `CatalogueRepository.getProgramme(programId)` (cached per id): the
  programme's level, and its fee for MA.2's rows. Each application needs its first item's
  programme for the card (same name and level for all items, spec 006 FR-002) and every item's for
  MA.2. Lookups run after the list shows; cards show without the level until it arrives, and a
  failed or not-found lookup leaves it out (FR-006).
- **University**: logo from the item's `universityLogoUrl` (through `core/network/image_url.dart`);
  name from the catalogue's university when found, else the item's `universityName`, else
  "Unavailable". The row opens U.7 only when `getUniversity` finds it.
- **Dates**: `createdDate` without an offset is read as the date it names (the day part, no time
  conversion), the time dropped. A student far from the server's zone could see the next or
  previous day near midnight; the backend note asks for an offset.

**Alternatives**: showing the department name re-cased (rejected: the catalogue's field names
are the reviewed wording); one `programs` page per card (rejected: `programs/{id}` is cached and
already used by 006).

## R5. Features and boundaries

- **`features/applications/`** (list, details) and **`features/documents/`** (list, upload,
  preview, delete, status). Neither imports the other.
- **applications → catalogue domain** for labels (as apply → catalogue in 006).
- **apply → documents domain** for the documents step: `GetDocumentsStatusUseCase` (R14). Documents
  imports nothing from apply.
- **auth stays unaware of documents**: Profile gets a `Widget? documentsEntry` slot (R12).
- `app/router/` composes: routes, the Profile slot, AP.13's refresh signal (R13).

## R6. Picking, checking and reducing a file

- **Sources**: camera and photos with `image_picker ^1.2.2`, files with `file_picker ^11.0.3`
  (Maro, 2026-11-25). `file_picker` is limited to `pdf`, `jpg`, `jpeg`, `png` (its filter is a
  convenience; the content check decides). Photos use `requestFullMetadata: false` (no photo
  permission on iOS 14+, R11).
- **Type by content** (magic bytes, read from the first bytes): PDF `%PDF-`, JPG `FF D8 FF`, PNG
  `89 50 4E 47 0D 0A 1A 0A`. HEIC/HEIF (`ftypheic`, `ftypheix`, `ftypmif1`…) and WebP from the
  photo library are converted to JPG; anything else is "unsupported". An empty file, or one whose
  image can't be decoded, is "can't use this file".
- **Reducing images** with `flutter_image_compress ^2.5.1` (Maro, 2026-11-25), in native code off the
  UI thread:
  - a camera photo is always re-encoded (JPG, long side ≤ 3000 px, quality 85), so it stays a few
    MB at most;
  - a library or file image that is a JPG or PNG **under 5 MB is sent as it is**; one that is over
    5 MB, or is HEIC/WebP, is encoded to JPG;
  - the encode ladder: long side 3000 → 2600 → 2200 px, quality 85 → 75 → 65, first result under
    5 MB wins. **Never below 2200 px on the long side**, so a passport's machine-readable lines stay
    legible. Nothing under 5 MB after the ladder → "can't use this file".
  - a reduced PNG becomes a JPG (still an allowed type); its name keeps the base with `.jpg`.
- **PDFs** are never changed; over 15 MB (15 × 1024 × 1024 bytes, the server's "15 MB") → "too
  big". The phone's limit equals the server's.
- **Names**: camera and photo-library photos `passport-YYYY-MM-DD.jpg` / `attachment-YYYY-MM-DD.jpg`,
  `.png` for a library PNG sent as it is (spec FR-015a, amended 2026-11-25: the pickers give no real
  names for library photos; Files keep theirs;
  the `-2` suffix only matters if a same-named file is listed, which with one slot per type means
  the type's current file).
- **Temporary files**: the pickers put copies in the app's cache; the compressor returns bytes.
  The upload job deletes the picked copy when it finishes, is cancelled or its failed row is closed
  (FR-020); `FilePicker.clearTemporaryFiles` runs too. No `path_provider` needed.

**Alternatives**: the pure-Dart `image` package (rejected: seconds per 12 MP photo, no HEIC);
`image_picker`'s own `maxWidth`/`imageQuality` alone (kept for the camera, but it can't reduce a
file from Files).

## R7. Uploads that outlive the screen

- **`DocumentUploadStore`** (documents/data, lazy singleton, like 006's `SelectionStore`) owns
  the running jobs: at most **one per type**. Each job: type, file name, the picked file, progress,
  state (`preparing` → `uploading` → `done` | `failed(reason)` | `cancelled`), its `CancelToken`.
  It exposes a stream; route-scoped cubits (D.1, the Profile row, D.2) read it. **Not a global
  bloc**: CLAUDE.md's "exactly two" stays true.
- A job runs in the store, not in a widget, so leaving D.1 or switching tabs doesn't stop it.
  Closing the app ends the process and the job with it (nothing resumed, FR-017).
- **Backgrounding**: dio keeps sending while the OS lets the process run. If iOS suspends it, the
  socket fails on resume → `failed(network)` → D.5 Retry. No background-transfer API (out of
  scope; it would need a new package and native work).
- **Once**: a type with a running job is disabled in D.2 (FR-018a); Retry reuses the same picked
  file; the server replaces per type, so a retry after a lost reply can't create a second copy.
- **Done** → the store asks the documents repository to reload the list (so the row shows the
  server's name and date), then drops the job and its temp file.
- **Sign-out / session expiry**: the store is a `UserDataScope` (006's `UserDataCleaner`): it
  cancels jobs and deletes their files. A new account starts empty.
- **Offline**: starting an upload checks connectivity first (`ConnectivityService`); offline →
  the offline message, no job.

## R8. Timeouts for 15 MB

Measured: 14 MB took 25.8 s end to end, 16 MB 23 s to be refused, from a fast line; the server
answers only after reading the whole body and writing it to storage.

- **Send**: `DioApiClient.uploadSendTimeout` is 120 s for every upload: 15 MB in 120 s needs about
  1 Mbps up, which mobile networks often don't give. **Decision: 300 s for `Documents/upload`**.
- **Receive**: the default 30 s starts once the body is sent; the storage write took most of the
  25.8 s. **Decision: 90 s for `Documents/upload`**.

Both use §5's named-endpoint rule ("a longer receive timeout when its plan records why and Maro
approves it"); the longer send timeout is covered by §5's "uploads use a longer send timeout".
**Approved by Maro, 2026-11-25** (plan, Complexity Tracking).

## R9. Preview without a download (PROVISIONAL)

- The API has no download; Maro chose to ask the backend for one (plan session). The app never
  touches `driveId`.
- **Built as**: `DocumentsRepository.fetchContent(DocumentType)` → `Either<Failure,
  DocumentContent>` (bytes + kind). Its data source calls a placeholder endpoint
  (`Documents/file?type=`), **PROVISIONAL**: renamed to the real path and recaptured when it
  exists. Presentation and domain are built and tested with fakes.
- **Bytes**: a new `ApiClient.getBytes(path, {query})` (dio `ResponseType.bytes` for that request
  only; 401 and errors mapped as for `get`; never logged). Bytes live in the preview cubit's
  state and are dropped on close (FR-022).
- **Images**: `Image.memory` in an `InteractiveViewer` (pinch to zoom), on the ink backdrop.
- **PDFs**: `pdfx ^2.11.0` (Maro, 2026-11-25), `PdfDocument.openData(bytes)`, pages rendered on
  demand, vertical scroll, page pill. **To verify in the first preview task**: whether pdfx's
  Android implementation writes the bytes to a cache file for `PdfRenderer`; if it does, that file
  is deleted when the preview closes (`PdfDocument.close()` and a check), and the task records it.
- **Type**: from the bytes' magic (R6), not the name. Anything else (a text file the server
  accepted) → D.18 with no Try again.
- **Checked 2026-11-26 (T057), from pdfx 2.11.0's source** (`~/.pub-cache/hosted/pub.dev/pdfx-2.11.0/`):
  - **Android `openData` writes a file and never deletes it.** `openDataDocument` in
    `android/src/main/kotlin/io/scer/pdfx/Messages.kt` (lines 359–364) writes the bytes to
    `File(cacheDir, "<32-hex>.pdf")`. Neither `Document.close()` nor `DocumentRepository.close()`
    deletes it.
  - **iOS `openData` stays in memory** (`CGDataProvider(data:)`, `SwiftPdfxPlugin.swift`
    lines 265–266).
  - **`PdfViewPinch` draws to textures and writes no page files.** Only the simple `PdfView`
    renders pages to files; pdfx deletes those after reading them, and the app doesn't use it.
- **So, on Android** `PdfPreviewDocument` writes the bytes itself to `<systemTemp>/document_preview/`,
  opens them with `openFile`, and deletes the copy on close. The folder is emptied on each open, so
  a copy left by a killed app goes on the next preview.
- **If the copy can't be written, the preview fails to D.18.** It never falls back to `openData`,
  whose copy would stay.
- **On iOS** the preview uses `openData`, so no file is written.
- **To confirm in T071:** that `Directory.systemTemp` is app-private on Android, and that no
  `document_preview/*.pdf` or 32-hex `.pdf` is left after closing a preview:
  `adb shell run-as <applicationId> ls -R cache code_cache`.

## R10. Screen privacy on the preview (own native code)

Maro chose own code over `no_screenshot` (plan question, 2026-11-25).

- A `MethodChannel('apply_uni/screen_privacy')` with `enable()` / `disable()`, wrapped by
  `ScreenPrivacy` in `core/utils/` (an existing folder, so no folder-structure change).
  **As built (T056):** the preview cubit enables privacy when it opens, before the bytes, and
  disables it when it closes. The page doesn't touch it, because a widget may not reach `getIt`
  (CLAUDE.md §4). Calls are reference-counted, so only the first enable and the last disable reach
  the native code.
- **Android**: `FLAG_SECURE` on the activity's window while enabled: blocks screenshots and
  recording, blanks the app-switcher thumbnail.
- **iOS**: while enabled, a native cover view is added on `willResignActive` (app-switcher
  snapshot) and removed on `didBecomeActive`; `UIScreen.capturedDidChangeNotification` is sent to
  Flutter as `captureChanged(bool)` and the preview hides its contents while captured. iOS
  screenshots can't be blocked without the secure-text-field trick; the spec allows that.
- Tests: the Dart wrapper with a mocked channel; the native parts in the device check
  (quickstart).

## R11. Permissions without a package

- **Android**: `image_picker` takes photos through the camera app's intent and picks through the
  system Photo Picker; neither needs a runtime permission, and no plugin in the app declares
  `CAMERA` (to recheck in the merged manifest after adding the packages; if one does, the camera
  needs the permission and this decision is revisited with Maro). D.7 doesn't appear on Android
  in normal use; a phone with no camera app shows the camera variant without "Open Settings".
- **iOS**: `NSCameraUsageDescription` and `NSPhotoLibraryUsageDescription` (required by
  `image_picker`) with the *why*, localized (`InfoPlist.strings` en/ar). A refused camera comes
  back as `PlatformException(code: 'camera_access_denied')` → D.7 (camera). Photos use PHPicker
  (`requestFullMetadata: false`): no permission; `photo_access_denied`, if ever, → D.7 (photos).
- **"Open Settings"**: iOS opens `app-settings:` through the existing `url_launcher`
  (`canLaunchUrl` first; hidden if it can't). Android: not offered (never needed).
- Requested only when the source is tapped (FR-024).

**Checked 2026-11-25 (T004).** Packages added: `file_picker 11.0.3`, `flutter_image_compress 2.5.1`,
`image_picker 1.2.2`, `pdfx 2.11.0`. `connectivity_plus` moved from `^7.3.2` to `^7.3.1` (resolves to
7.3.1; transitive `nm` 0.6.0 → 0.5.0 and `dbus` 0.8.0 → 0.7.15), because `file_picker` 10.3+ needs
`dbus ^0.7.11` while `connectivity_plus` 7.3.2 needs `nm ^0.6.0` → `dbus ^0.8.0` (Maro, 2026-11-25).

- **Merged manifest** (dev debug, x64): permissions `INTERNET` (the app's own manifests),
  `ACCESS_NETWORK_STATE` (`connectivity_plus`) and `com.abeereducation.applyuni.dev.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
  (androidx core, added by the build). **No `CAMERA`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` or
  `WRITE_EXTERNAL_STORAGE`, and no `uses-feature`.** The only addition from the new packages is a
  `<queries>` entry for `android.intent.action.GET_CONTENT` (`file_picker`). `image_picker_android`,
  `flutter_image_compress_common` and `pdfx` declare no permissions. The decision above holds.
- **Minimum versions**: Android: `image_picker_android` 24, `file_picker` 21,
  `flutter_image_compress_common` 21, `pdfx` 16; the app's `minSdk` is 24, so nothing is raised.
  iOS: `image_picker_ios` 13.0, `pdfx` 13.0, `file_picker` 12.0, `flutter_image_compress_common` 9.0;
  the app is 15.0, so nothing is raised.

## R12. Profile's "My documents" row

- `ProfileSignOutPage` gains an optional `Widget? documentsEntry`, placed between the account card
  and Sign out (D.14). `TabRootPage` passes `DocumentsEntryRow` (documents presentation) with its
  own `DocumentsSummaryCubit` (route-scoped), which reads the status and the upload store.
- Summary: "Passport · Attachment" when both; "Passport · Attachment missing" / "Passport missing ·
  Attachment" style wording for one (strings for review); no summary while loading or on error.
- Guests get `GuestProfilePage` (G.7), unchanged.

## R13. Routes and refresh

- `/applications/:id` (child of the Applications tab branch): `:id` digits only; otherwise MA.7
  without a request. Account-only by `accessOf` rule 4 (no change).
- `/documents` and `/documents/:type` (`passport` | `attachment`): root-level full-screen routes
  (outside the shell: D.1 and the preview have no tab bar), account-only by rule 4. Profile's row
  pushes `/documents`; Review's notice pushes it too and re-checks when it pops (FR-023c).
- **After a send**: a small `ApplicationsChangedNotifier` in `core/utils/` (the
  `SessionExpiredNotifier` pattern of spec 003) is fired by apply's repository when
  `Application/apply` answers 200. The applications repository listens (wired in `app/di/`), marks
  its cached list stale and emits on its change stream. `ApplicationsCubit` (scoped to the
  Applications tab root, like 006's `SavedCubit`) listens and reloads. So the list is fresh
  whether the student taps "Go to Applications" or "Keep exploring" (FR-009). No `getIt` call
  outside a bloc's creation, and no side effect in a route builder (§4).
- Deep link to `/applications/:id` as a guest → Sign in with `from` (003's guard) → MA.2 or MA.7.

## R14. Documents step in applying (User Story 10)

- `ReviewCubit.init` runs `GetDocumentsStatusUseCase` alongside its other checks;
  `recheckDocuments()` calls it with `refresh: true`, so a cached "incomplete" never outlives the
  uploads. State gains
  `documentsMissing: Set<DocumentType>?` (null = unknown or complete).
- **Only `complete: false` blocks.** `Left(failure)` of any kind (network, server, 404 on prod
  where `Documents/*` doesn't exist) → null → Review as before (FR-023a). Test cases cover each.
- Send → `DocumentsMissing(types)` outcome (R3) → same state; no error message (FR-023b).
- The notice: a token-drawn card on Review in AP.11's style (warning tone), "Upload your passport
  and an attachment first" (or the one missing), "Go to My documents"; Send is disabled while it
  shows.
- Returning: Review's page awaits the push and calls `recheckDocuments()`.

## R15. Delete (waits for the endpoint)

- No delete exists on dev (rechecked 2026-11-25 13:05). Maro: the backend adds it during 007.
- Built now: D.8, `DeleteDocumentUseCase(type)`, the cubit flow and their tests, against a
  repository contract. **The data source method and its fixtures are written only after the
  endpoint is captured** (a new approval for delete requests). Until then that task stays open and
  007 can't be released (it's in §15's blocker).
- Delete is by **type** (one file per type) unless the endpoint says otherwise.
- Built (Phase 11, 2026-11-26; endpoint still absent on dev that day): on success the repository's
  `statusChanges` is the single source of the new list (the cubits make no reload of their own), so
  T062's `deleteDocument` must take the file out of the session copy and emit the new status.

## R16. Privacy in logs and crash reports

- `Redactor` masks any key containing `name` or `file` (so `fileName` already), plus file names
  ending in `.pdf/.jpg/.png/.heic…` anywhere in text. It gains **`driveid`** as an exact key (a
  storage id that may open the file). Multipart bodies are logged only as `<multipart: N fields, M
  files>`. `SentryScrubber` uses the same `Redactor`.
- Upload failures are logged by type and reason only (`Passport upload failed: network`).
- Bytes from the preview are never logged.

## R17. Copy and frame changes (for Maro's review)

- "up to 5 MB" → "up to 15 MB" (D.1 note, D.3, D.6).
- D.1: "Attachments · {n} files" → "Attachment"; D.14: "Passport · Attachment".
- D.3 for Attachment: "One file. Several papers? Combine them into one PDF."
- D.9 gains "Replace your attachment?".
- D.5 gains a close (X).
- Review gains the documents notice (token-drawn).
- Rows and the preview footer drop the size.

All strings go to `strings-for-review.md` for Maro (as 005 and 006).
