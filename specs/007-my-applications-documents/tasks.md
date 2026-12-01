---

description: "Task list for spec 007: my applications and my documents"
---

# Tasks: My Applications & My Documents

**Input**: Design documents from `specs/007-my-applications-documents/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md),
[contracts/applications-documents-api.md](contracts/applications-documents-api.md),
[contracts/routing-and-slots.md](contracts/routing-and-slots.md),
[contracts/shared-components.md](contracts/shared-components.md), [quickstart.md](quickstart.md),
[api-samples-2026-11-25.json](api-samples-2026-11-25.json), [backend-note.md](backend-note.md)

**Tests**: required (CLAUDE.md §10). Each task names its source file **and** its test file; the
test is part of the task.

**Organization**: by user story, in the spec's priority order. The P1 stories come first: US1 (see
my applications), US2 (one application's details), US4 (see my documents), US5 (upload) and US10
(documents needed before applying). Then the P2 stories: US3 (land on my applications after
applying), US8 (camera and photo access), US6 (preview, **PROVISIONAL**) and US7 (delete, **waits
for the endpoint**). Last, the P3 story US9 (guests). Each story ends with a checkpoint.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase. That means a different file
  and no dependency on an unfinished task.
- **[Story]**: the user story (US1–US10, as numbered in spec.md).
- Paths are relative to the repo root. `features/documents/` means `lib/features/documents/`.
  Tests mirror `lib/` under `test/`.
- References: `R<n>` → research.md, `DM §<n>` → data-model.md, `API` →
  contracts/applications-documents-api.md, `RT §<n>` → contracts/routing-and-slots.md, `SC-C` →
  contracts/shared-components.md, `QS <n>` → quickstart.md's device scenario n.

## Rules every task must meet (definition of a finished task)

A task is checked off only when all of these hold. They are not repeated per task.

1. `fvm flutter analyze --fatal-infos --fatal-warnings` is clean: `very_good_analysis`, doc
   comments on public members, comments that explain *why*.
2. `fvm dart format --output=none --set-exit-if-changed lib test tool` passes.
3. `fvm dart run tool/check_design_tokens.dart` reports `0 violations`. That means no hardcoded
   colours, sizes or strings, and no `.w/.h/.r/.sp` outside `core/theme/`.
4. `fvm flutter test --exclude-tags golden` is green on the whole suite.
5. Structure and imports:
   - One public widget per file, ~300 lines max.
   - Domain files import no Flutter (`dart:typed_data` is fine), `dio`, `json_*` or `data/`.
   - Repositories never throw.
   - **No feature imports another feature's `data/` or `presentation/`**:
     - `applications` may import `features/catalogue/domain/` only.
     - `apply` may import `features/documents/domain/` (R5).
     - `documents` imports no other feature.
     - `auth` imports neither new feature.
   - Only `app/` composes them.
6. Layout and text:
   - Layouts are RTL-safe; all text comes from `context.l10n`.
   - Bidi goes through `core/utils/bidi.dart`: file names, sizes and programme names are LTR
     isolates; university names use `isolate()`.
   - Counts and sizes use Western digits (`NumberFormat.decimalPattern('en')`).
   - Dates use `intl` in the active locale, day only ("12 October 2026" / "12 أكتوبر 2026").
7. **No personal data in logs, `toString`, locations or Sentry** (FR-030, R16): file names, file
   bytes, sizes, storage ids (`driveId`), application details, names, phones. Entities and states
   that hold them override `toString`. Upload failures are logged by type and reason only.
8. Generated files (`*.g.dart`, `*.freezed.dart`, `lib/l10n/app_localizations*.dart`) are
   regenerated and left in the working tree.
9. **No request to a real server** from tests or tools. Use `test/helpers/fake_http_client_adapter.dart`
   and the fixtures only. Real requests happen only in T062 (the delete capture) and T071 (the device
   checks), each after Maro approves the account and the count of uploads, sends and deletes.
10. No package beyond the four Maro approved (plan, Complexity Tracking). Nothing committed unless
    Maro asks.

## Page test standard (PTS)

005's PTS (specs/005-university-discovery/tasks.md) applies to every page and sheet test here:

- Test in `en` and `ar` at 360 × 640 and text scale 1.3, with no exceptions.
- Use long names: "Bachelor of Mechanical Engineering with Honours"; the longest university name
  in `universities_all_200.json`; a 120-character file name with no spaces.
- Cover every state the frames draw, plus the token-drawn ones.
- Give icons semantics labels, and make every target at least `AppSizes.minTapTarget`.
- Missing optional data shows no empty label.
- Bloc tests use `bloc_test` with `mocktail` mocks of the use cases.

---

## Phase 1: Setup (strings, fixtures, packages)

**Purpose**: check in every 007 string, every 2026-11-25 capture and the four approved packages.
Nothing uses them yet.

- [X] T001 Add every 007 string to `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then run
  `fvm flutter gen-l10n`.
  - Give each key a `@key` description that says which placeholders keep Western digits or stay
    LTR.
  - **Copy sources**: `docs/design/applications/Applications Screens.dc.html` and
    `docs/design/documents/Documents Screens.dc.html` with their EN/AR PNGs. "Log in" reads "Sign
    in".
  - **Copy changes (R17)**:
    - "up to 5 MB" becomes "up to 15 MB".
    - D.1's group label "Attachment" (not "· {n} files").
    - D.3's Attachment note "One file. Several papers? Combine them into one PDF."
    - D.9's "Replace your attachment?" variant.
    - No size anywhere.
  - **Key groups**:
    - `applications*` (MA.1–MA.7):
      - Lists: `applicationsSentCount` `{count}`; `applicationsUniversityCount` `{count}` (ICU
        plural, "1 university"); `applicationsSentOn` `{date}`.
      - Details: MA.2's "Sent on {date}"; `applicationsSentTo` `{count}`; fee "{fee} / year";
        the next-steps note; "Unavailable".
      - States: MA.3 title, body and "Explore universities"; MA.5 / MA.6 copy and "Try again";
        MA.7 title, body and "Go to Applications".
    - `documents*` (D.1–D.19):
      - D.1: title, group labels Passport / Attachment, the privacy note, "Upload a document",
        row meta `{kind} · {date}`.
      - Sheets: D.2 title and type rows (with "Uploading…"); D.3 titles "Add your passport" /
        "Add an attachment", the three sources, the 15 MB hint, the Attachment note.
      - Upload rows: D.4 `{percent}%` and cancel; D.5 messages per `UploadFailure` (network,
        timeout, too large, server), "Retry", close.
      - D.6 wordings: unsupported type; too big with `{name}` `{size}`; can't use this file.
      - D.7 camera and photos variants: "Open Settings", "Choose a file instead", "Not now".
      - D.8: title `{name}`, body, "Delete", "Cancel", and the delete-failed message.
      - D.9: passport and attachment titles and bodies, "Replace", "Keep the current one".
      - D.10–D.13: copy for each state.
      - D.14: "My documents" and the summaries (R12).
      - Preview (D.15–D.19): "Replace"; the `{page} / {pages}` pill; D.17, D.18 and D.19 copy.
      - Offline: "You're offline" for upload and delete.
    - `applyDocuments*` (US10's notice): "Upload your passport and an attachment first" and the
      two single-missing variants, plus "Go to My documents".
    - Every semantics label: trash, cancel upload, retry, close failed row, close preview, the
      preview's delete, the file-type icons, a university row.
  - **No-frame copy** goes in a new `specs/007-my-applications-documents/strings-for-review.md`
    with key, EN, AR and where it shows. It is approved as token-drawn (plan Complexity Tracking)
    and written in the frames' tone:
    - the Review documents notice;
    - D.9's attachment wording;
    - D.5's close label;
    - D.2's "Uploading…";
    - D.18 without Try again;
    - the D.14 summaries;
    - the D.3 Attachment note;
    - D.5's per-reason messages;
    - every semantics label.
  - Test: `test/l10n/arb_parity_test.dart` (existing) stays green.
  *Notes (implement)*: 114 keys (22 `applications*`, 88 `documents*`, 4 `applyDocuments*`);
  42 no-frame keys and 8 R17 copy changes in `strings-for-review.md`. MA.3's button follows the frame
  ("Explore programmes"); offline messages reuse `offlineBanner`, MA.2's fee `programmeFeePerYear`.
  D.14: "Passport missing" / "Attachment missing" / "Nothing uploaded yet". Four placeholder-only
  keys added to `arb_parity_test.dart`'s `sameOnPurpose`. Open for US8 (T052): no string for a phone
  with no camera app (R11's D.7 variant without Settings).

- [X] T002 [P] Check in the applications fixtures under `test/fixtures/api/applications/` (API
  "Fixtures").
  - Use 005's file shape `{status, headers, body}` with the body unchanged.
  - Sources are in `~/Projects/apply_uni/api-captures/2026-11-25/dev-docs/raw/`. Names and phones
    are already masked; replace every `sheetId` with `00000000-0000-0000-0000-0000000000NN`.
  - Files:
    - `mine_empty_200.json`
    - `mine_one_200.json`
    - `mine_three_200.json` (copy of `test/fixtures/api/apply/mine_three_200.json`)
    - `application_by_id_200.json`
    - `application_by_id_404.json`
    - `application_no_token_401.json`
    - `mine_item_nulls_PROVISIONAL.json` (hand-made: one item with null `programName`,
      `universityName` and `universityLogoUrl`, plus one application with `items: []`)
    - `README.md`: capture date, throwaway (masked), redactions, a table of file → capture →
      case, and the PROVISIONAL note.
  - Test: `test/features/applications/applications_fixtures_test.dart` loads each one with
    `test/helpers/fixture.dart`.
  *Notes (implement)*: 7 fixtures + README; 2 fake sheet ids; `mine_three_200` keeps 006's throwaway
  "Devcheck Tester" and has its sheet id faked; `content-length` dropped as in older fixtures.

- [X] T003 [P] Check in the documents fixtures under `test/fixtures/api/documents/`.
  - Every `driveId` becomes `FAKE-DRIVE-ID-NN`; file names are the specimen names.
  - Files:
    - `mine_empty_200.json`
    - `mine_passport_only_200.json`
    - `mine_complete_200.json`
    - `mine_unknown_kind_200.json` (`notes.txt`)
    - `mine_no_token_401.json`
    - `upload_passport_200.json`
    - `upload_attachment_200.json`
    - `upload_too_large_400.json`
    - `upload_bad_type_400.json`
    - `upload_no_token_401.json`
    - `mine_prod_404.json` (hand-made, PROVISIONAL: the bare 404 prod gives a path it lacks; it
      stands for "no documents service")
    - `file_PROVISIONAL.md` (note only: no download exists, R9)
    - `README.md`
  - Also add `test/fixtures/api/apply/apply_documents_missing_400.json` (capture
    `apply_B_docs_missing`) and its row in `test/fixtures/api/apply/README.md`.
  - Tests: `test/features/documents/documents_fixtures_test.dart`; extend
    `test/features/apply/apply_fixtures_test.dart`.
  *Notes (implement)*: 11 fixtures + `file_PROVISIONAL.md` + README; 5 fake drive ids; 401s have a
  `null` body; `mine_prod_404` is `{404, {}, null}` like the bare 404 captured for `Application/abc`.

- [X] T004 Add the four approved packages to `pubspec.yaml` (Maro, 2026-11-25):
  `image_picker: ^1.2.2`, `file_picker: ^11.0.3`, `flutter_image_compress: ^2.5.1`,
  `pdfx: ^2.11.0`.
  - Run `fvm flutter pub get` and commit-ready `pubspec.lock`.
  - Build a dev debug APK and read the merged manifest
    (`build/app/intermediates/merged_manifests/devDebug/…/AndroidManifest.xml`).
    - Record in R11 whether any plugin declares `android.permission.CAMERA` or
      `READ_MEDIA_IMAGES`.
    - **If one does, stop and ask Maro** (R11's decision changes).
  - Record the iOS and Android minimum versions the packages need. If they raise
    `minSdkVersion` or the iOS deployment target, **stop and ask Maro**.
  - Test: `fvm flutter test` stays green.
  *Notes (implement)*: `file_picker` 10.3+ and `connectivity_plus` 7.3.2 conflict on `dbus`
  (Linux-only); Maro approved `connectivity_plus ^7.3.1` (resolves 7.3.1; plan Complexity Tracking).
  Resolved: file_picker 11.0.3, flutter_image_compress 2.5.1, image_picker 1.2.2, pdfx 2.11.0. Merged
  manifest: no CAMERA or storage permission (R11 holds); minimums within minSdk 24 / iOS 15.0 (R11
  note). Analyze, format, tokens clean; 7469 tests + 8 goldens pass.

- [X] T005 [P] Add the iOS usage strings (R11).
  - In `ios/Runner/Info.plist`, set `NSCameraUsageDescription` and
    `NSPhotoLibraryUsageDescription` in English, each saying *why*: "to photograph your passport
    or a document to upload" and "to choose a photo of a document to upload".
  - Add `ios/Runner/en.lproj/InfoPlist.strings` and `ios/Runner/ar.lproj/InfoPlist.strings`
    (Arabic from T001's tone).
  - Register both in `ios/Runner.xcodeproj/project.pbxproj` as a variant group, and add `ar` to
    `knownRegions`.
  - Write all the strings into `strings-for-review.md`.
  - Verification: `plutil -lint` is not available on Linux, so check that `Info.plist` parses
    with `python3 -I -c "import plistlib…"`. `project.pbxproj` can't be parsed that way: CI's
    macOS job (`flutter build ios --simulator`, `.github/workflows/ci.yml`) is its check, so
    push only when Maro asks and read that job's result. The prompts themselves stay open until an
    iOS simulator run (T071).
  *Notes (implement)*: `Info.plist` gained both keys; `en.lproj` / `ar.lproj` `InfoPlist.strings`;
  pbxproj: variant group, build file, Resources phase, `ar` in `knownRegions` (IDs `7B2A0001…4`).
  `Info.plist` parses; the pbxproj is checked by CI's macOS build when pushed. Not added:
  `CFBundleLocalizations` (out of scope; worth a look at T071's iOS run).

**Checkpoint**: strings generate; every fixture loads; the app builds and runs as before with the
packages added.

---

## Phase 2: Foundational (core, documents status, routes, DI)

**Purpose**: what several stories need. No user story starts before this phase ends.

### Core

- [X] T006 [P] Update `lib/core/network/api_endpoints.dart` (API "Endpoints").
  - Add:
    - `application(int id)` → `'/api/Application/$id'`;
    - `documentsUpload = '/api/Documents/upload'`;
    - `documentsMine = '/api/Documents/mine'`;
    - `documentsFile = '/api/Documents/file'`, with a doc comment that says **PROVISIONAL**
      (R9).
  - Remove `dataUpload`, `dataFiles`, `dataDeleteFile`, `dropdownClientStatuses` and
    `dropdownRequestStatuses`, after a grep shows nothing uses them.
  - None of the new endpoints are public.
  - Test: `test/core/network/api_endpoints_test.dart` checks paths and that none is in
    `publicEndpoints`.
  *Notes (implement)*: the removed constants still had users: `test_error_button.dart` and five network tests. They were retargeted, since the removal is approved (v1.16): `dataFiles` → `applicationMine` (the fake `sheetId` query is kept, so its redaction is still tested), `dataUpload` → `documentsUpload`, `dataDeleteFile` → `wishlistProgram(1)`. No reference is left.

- [X] T007 [P] `ApiClient.upload` gains optional `Duration? sendTimeout` and
  `Duration? receiveTimeout`.
  - With null, it keeps today's 120 s send and the default receive.
  - Add `ApiClient.getBytes(String path, {Map<String, Object?>? query, CancelToken?
    cancelToken})` → `Future<Uint8List>`:
    - dio `ResponseType.bytes` for that request only;
    - no envelope;
    - 401 and errors mapped exactly as `get` maps them;
    - never logged: the logging interceptor prints `<bytes: N>` only.
  - Files: `lib/core/network/api_client.dart`, `lib/core/network/dio_api_client.dart`,
    `lib/core/network/interceptors/logging_interceptor.dart`.
  - Tests: extend `test/core/network/dio_api_client_upload_test.dart` (timeouts passed through,
    defaults unchanged), `test/core/network/dio_api_client_test.dart` (bytes returned; 401 →
    `UnauthorizedException`; 404 → `ServerException(404)`; socket → `NetworkException`) and
    `test/core/network/logging_interceptor_test.dart` (no bytes, no multipart content). Use the
    exception names `lib/core/error/exceptions.dart` actually defines.
  *Notes (implement)*: `getBytes` shares one guarded path with `_send`, so it maps and reports errors the same way. `error_interceptor.dart` now decodes a bytes request's error body to text, so its message is read as `get`'s is. The logging interceptor prints `<bytes: N>` only.

- [X] T008 [P] `Redactor` masks the exact key `driveid`, matched case-insensitively (R16).
  - Confirm `fileName` is already masked by the `file` fragment.
  - Confirm file names ending `.pdf/.jpg/.jpeg/.png/.heic/.webp/.txt` are masked in free text.
  - File: `lib/core/logging/redactor.dart`.
  - Test: extend `test/core/logging/redactor_test.dart` with `driveId`, `DriveId`, a
    `Documents/mine` body and an upload reply: no file name or id survives.
  *Notes (implement)*: `fileName` was already masked by the `file` and `name` fragments. Added: the exact key `driveid`, and `.webp` and `.txt` names in free text. An old "ordinary text" sample, `notes.txt`, became `notes.md`.

- [X] T009 [P] Add `ApplicationsChangedNotifier` in `lib/core/utils/applications_changed_notifier.dart`
  (RT §3), using `lib/core/network/session_expired_notifier.dart`'s pattern:
  - `void notify()`;
  - `Stream<void> get changes` (broadcast);
  - `Future<void> dispose()`.
  - Register it in `registerCoreDependencies` (`lib/app/di/injection.dart`) as a lazy singleton.
  - Test: `test/core/utils/applications_changed_notifier_test.dart` (emits once per notify,
    several listeners, nothing after dispose).
  *Notes (implement)*: registered in `registerCoreDependencies`. Nothing calls `notify()` yet; apply's repository does that in US3/US10.

- [X] T010 [P] Add `AppFileRow` in `lib/core/widgets/app_file_row.dart` with its `AppFileKind`
  enum (SC-C).
  - Constructors: `.stored`, `.uploading`, `.failed`.
  - Layout:
    - names are ellipsised LTR isolates;
    - the danger-tone background in the failed state;
    - `progress == null` means indeterminate;
    - 48 × 48 targets for trash, cancel, retry and close;
    - `onDelete == null` shows the trash disabled with no tap.
  - Export it from `lib/core/widgets/widgets.dart`.
  - Add a gallery section in `lib/app/dev/gallery/sections/file_rows_section.dart`, linked from
    the gallery, with all three states in EN/AR and at 1.3.
  - Tests:
    - `test/core/widgets/app_file_row_test.dart`: each state; callbacks fire once; semantics
      labels; RTL; a 120-character name doesn't overflow at 360 × 640 / 1.3.
    - Goldens in `test/core/widgets/app_file_row_golden_test.dart` (`@Tags(['golden'])`): 3
      states × EN/AR.
  *Notes (implement)*: private parts are in `core/widgets/src/file_row_*.dart`. `app_file_row.dart` is 350 lines, mostly doc comments.
  - Additions to the contract:
    - `.failed` takes `retryText`, the visible "Retry" pill, apart from its semantics label, plus an optional `progress` for D.5's partly filled bar;
    - a new `AppRowLeading.tile` and the icons `trash2`, `file` and `image`.
  - Trash: drawn only with a `deleteLabel`, and dimmed when `onDelete` is null.
  - Goldens: `test/core/widgets/goldens/` (`file_rows_en/ar.png`), the existing goldens folder.
  - For US5: wrap "{percent}%" in an LTR isolate, or Arabic shows "%62".

- [X] T011 [P] Extend the existing sheets, rather than copying them (SC-C "Not added").
  - `AppPickerItem` gains optional `IconData? icon` and `bool enabled = true`:
    - a disabled item is drawn muted, doesn't tap, and its `subLabel` reads e.g. "Uploading…";
    - this covers D.2 and D.3.
  - `AppConfirmSheet` / `showAppConfirmSheet` gain an optional third, text-only action
    (`secondaryLabel` + result) for D.7's "Not now". Its result type tells the three choices
    apart.
  - Existing callers stay unchanged.
  - Files: `lib/core/widgets/app_picker_sheet.dart`, `lib/core/widgets/app_confirm_sheet.dart`.
  - Update the gallery sections that show them.
  - Tests: extend `test/core/widgets/app_picker_sheet_test.dart` and
    `test/core/widgets/app_confirm_sheet_test.dart` (icon, disabled item, third action, old
    callers unchanged).
  *Notes (implement)*: `AppPickerItem` gains `icon` (a Blush tile and a chevron, as D.2/D.3 draw it) and `enabled`. `AppConfirmChoice` and `showAppConfirmChoiceSheet` are new. `showAppConfirmSheet` keeps `Future<bool?>`, mapped from the choice, so no caller changed.

### Documents: domain and status (US4, US5, US10 and the Profile row need it)

- [X] T012 [P] Add the documents domain entities in `lib/features/documents/domain/entities/`
  (DM §2.1). One file each:
  - `document_type.dart`: `DocumentType { passport, attachment }`, with `wireValue` `Passport` /
    `Attachment` and `fromWire(String)`, which ignores case and returns null when unknown.
  - `file_kind.dart`: `FileKind { pdf, jpg, png, unknown }`, plus `fromFileName(String)` by
    ending (`.pdf`, `.jpg`/`.jpeg`, `.png`, else `unknown`).
  - `stored_document.dart`: `type`, `fileName`, `kind`, `uploadedOn: DateTime?`. "No size, no
    storage id in the entity"; `toString` hides `fileName`.
  - `documents_status.dart`: `passport`, `attachment` (both `StoredDocument?`), `complete`,
    `Set<DocumentType> get missing` (the null slots).
  - `document_content.dart`: `kind`, `bytes: Uint8List`; `toString` hides the bytes.
  - `upload_failure.dart`: `UploadFailure { network, timeout, tooLarge, server, sessionExpired }`.
  - `file_rejection.dart`: sealed `FileRejection` — `UnsupportedType`, `TooBig(int sizeBytes)`,
    `Unusable`.
  - `pick_source.dart`: `PickSource { camera, photos, files }`.
  - `picked_file.dart`: `name`, `lengthInBytes`, `kind`, `path` (temp); `toString` hides name
    and path.
  - `pick_result.dart`: sealed — `Picked(PickedFile)`, `Rejected(FileRejection, String name)`,
    `AccessDenied(PickSource)`, `PickCancelled()`.
  - `upload_job.dart`: `type`, `fileName`, `progress: double?`, `state: UploadJobState`.
    `UploadJobState` is sealed: `preparing` · `uploading` · `done` · `failed(UploadFailure)` ·
    `cancelled`. `toString` hides `fileName`.
  - Equatable throughout.
  - Tests: `test/features/documents/domain/entities/*_test.dart`:
    - `fromWire` handles case and unknown values;
    - `fromFileName` covers every ending, upper case and no ending;
    - `missing`;
    - no `toString` leaks a name.
  *Notes (implement)*: the sealed states are named `UploadJobPreparing`, `…Uploading`, `…Done`, `…Failed`, `…Cancelled`, because core already has `UploadCancelled<T>`. `FileRejection` is sealed, with `UnsupportedType`, `TooBig` and `Unusable`. `DocumentsStatus.of(type)` was added too.

- [X] T013 Add the `DocumentsRepository` contract in
  `lib/features/documents/domain/repositories/documents_repository.dart` (DM §2.3):
  - `getStatus({bool refresh = false})` → `Future<Either<Failure, DocumentsStatus>>`
  - **No `upload` method here.** `ApiClient.upload` takes dio's `CancelToken`, which the domain
    can't import. Uploads go through the `DocumentUploads` domain contract (T041:
    start / retry / cancel / dismiss / watch, by `DocumentType`, no tokens). Its data-layer
    implementation, `DocumentUploadStore`, owns the dio `CancelToken`s and calls the data source
    directly.
  - `fetchContent(DocumentType type)` → `Either<Failure, DocumentContent>` (**PROVISIONAL**)
  - `deleteDocument(DocumentType type)` → `Either<Failure, Unit>` (waits, R15)
  - `Stream<DocumentsStatus> get statusChanges`: emits after every successful reload.
  - Use case: `lib/features/documents/domain/usecases/get_documents_status_usecase.dart`
    (`GetDocumentsStatusUseCase(refresh)`). Apply uses it too (R14).
  - Test: `test/features/documents/domain/usecases/get_documents_status_usecase_test.dart`.
  *Notes (implement)*: `GetDocumentsStatusParams(refresh)`.

- [X] T014 Add the documents DTOs in `lib/features/documents/data/models/` (DM §2.2). Use
  freezed + json_serializable, all written from T003's fixtures:
  - `documents_mine_model.dart` ← `{complete: bool, documents: [DocumentSlotModel]}`
  - `document_slot_model.dart` ← `{type: String, uploaded: bool, fileName: String?, driveId:
    String?, createdDate: String?}`. "`driveId` parsed, never mapped".
  - `uploaded_document_model.dart` ← `{type, fileName, driveId, createdDate}` (the upload reply).
  - `toEntity()` rules:
    - a slot with `uploaded: true` and a non-empty `fileName` → `StoredDocument`, otherwise null;
    - an unknown `type` is skipped, not a crash;
    - `uploadedOn` is the `createdDate`'s day as written, with no zone conversion (R4). `+02:00`
      and no offset both give the written day;
    - `complete` comes from the server; when it disagrees with the two slots, the server wins and
      the mapper reports it so the repository can log it at `warning` without names.
  - Test: `test/features/documents/data/models/documents_models_test.dart` parses every T003
    fixture, plus unknown type, upper/lower case type, a null `createdDate`, and `uploaded: true`
    with an empty name → null.
  *Notes (implement)*: `uploadedOn` comes from the new `core/utils/written_day.dart` (`writtenDay`), which reads the written `yyyy-MM-dd` with no zone conversion; applications will reuse it. A disagreement on `complete` is reported by `DocumentsMineModel.completeDisagrees` and `filledSlots`.

- [X] T015 Add `DocumentsRemoteDataSource` in
  `lib/features/documents/data/datasources/documents_remote_data_source.dart`. For now it has
  `getMine()` only; upload, content and delete are added by their stories.
  - It throws typed exceptions.
  - Test: `test/features/documents/data/datasources/documents_remote_data_source_test.dart` with
    the fake adapter and T003's fixtures (200 ×4, 401, the prod 404).
  *Notes (implement)*: tested over the real `DioApiClient` and the fake adapter (`test/features/documents/documents_fixtures.dart`).

- [X] T016 Add `DocumentsRepositoryImpl.getStatus` in
  `lib/features/documents/data/repositories/documents_repository_impl.dart`.
  - Keep one in-memory copy per session; `refresh` reloads it.
  - `statusChanges` emits after each load.
  - Errors map through `exception_to_failure.dart`: 401 → `UnauthorizedFailure` (the existing
    expiry path); 404 → `ServerFailure(404)` (prod, FR-023a); offline → `NetworkFailure`.
  - Implement `UserDataScope`: clear the cache on sign-out and on expiry.
  - The methods the later stories need (`fetchContent`, `deleteDocument`) return
    `Left(UnknownFailure())` with a `TODO(T055)` or `TODO(T062)` until their tasks.
  - Test: `test/features/documents/data/repositories/documents_repository_impl_test.dart`:
    success; cache; refresh; each failure mapping; scope clears; never throws; the `complete`
    disagreement is logged without names.
  *Notes (implement)*: concurrent plain reads share one request. A failed refresh keeps the old copy. Answers that arrive after sign-out, or out of order, are dropped. The log carries counts and exception types only.

### Routes and DI

- [X] T017 Add route names and paths to `lib/app/router/app_routes.dart` (RT §1):
  - `applicationDetails` / `applicationDetailsPath(int id)`;
  - `documents` / `documentsPath = '/documents'`;
  - `documentPreview` / `documentPreviewPath(DocumentType)` → `/documents/passport|attachment`.
  - Confirm `accessOf` (`lib/app/router/route_access.dart`) makes all three account-only with no
    change (rule 4). If it doesn't, stop and fix there.
  - Test: extend `test/app/router/app_routes_test.dart` and the access tests (each path is
    account-only; `/applications` stays guest-allowed).
  *Notes (implement)*: also added `applicationDetailsPattern`, `documentPreviewPattern` and the param names, for the stories' routes. `accessOf` needed no change. No `GoRoute` yet.

- [X] T018 Add `lib/app/di/documents_dependencies.dart` with `registerDocumentsDependencies(GetIt
  sl)`.
  - Register the data source, the repository (lazy, and registered with `UserDataCleaner`) and
    `GetDocumentsStatusUseCase`.
  - Add `lib/app/di/applications_dependencies.dart` with `registerApplicationsDependencies`,
    empty for now.
  - Call both from `lib/app/di/injection.dart` after catalogue's and before apply's (RT §5).
  - Tests: `test/app/di/documents_dependencies_test.dart` and
    `test/app/di/applications_dependencies_test.dart` (in the pattern of
    `apply_dependencies_test.dart`): everything resolves; the repository is in the cleaner's
    scopes. Extend `test/app/di/injection_test.dart` for the call order.
  *Notes (implement)*: the order is documents, then applications, both after catalogue and before apply. The repository is created and registered with `UserDataCleaner` at registration, as apply's countries repository is.
  - The call order isn't asserted yet: `injection_test` only checks that the features compose,
    because nothing in apply reads documents until US10. T048 adds the check, when `ReviewCubit`
    takes `GetDocumentsStatusUseCase`.
  - Full checks on 2026-11-25: analyze, format and tokens clean; 7662 tests and 10 goldens pass.

**Checkpoint**: the app runs as before; all tests green; the documents status can be read in a
test.

---

## Phase 3: User Story 1 — See my applications (Priority: P1) 🎯 MVP

**Goal**: the Applications tab shows a signed-in student's applications, newest first (MA.1), with
loading, empty, error, offline and pull to refresh. No status.

**Independent Test**: sign in with an account that has applications → MA.4 then MA.1, newest
first, "{n} sent", each card with programme, field · level, logos, count and "Sent {date}". Pull
down → reload. New account → MA.3 → Explore. Offline → MA.6 → Try again.

- [X] T019 [P] [US1] Add the applications entities in `lib/features/applications/domain/entities/`
  (DM §1.1):
  - `application_summary.dart`: `id: int`, `departmentId: int`, `sentOn: DateTime` (date only),
    `programmeName: String?`, `firstProgrammeId: int?`, `universities:
    List<AppliedUniversity>`. "`programmeName` = the first item's; null when no items".
  - `applied_university.dart`: `universityId`, `programmeId`, `programmeName?`,
    `universityName?`, `logoUrl?`.
  - `application_labels.dart`: `fieldName?`, `levelName?`.
  - `toString` hides programme and university names (FR-030).
  - Test: `test/features/applications/domain/entities/applications_entities_test.dart`.
  *Notes (implement)*: `ApplicationLabels` holds `fieldName` and the catalogue's `Level?`, so the card can choose the English or Arabic name (data-model §1.1 updated). `ApplicationLabels.none` is new.

- [X] T020 [US1] Add the applications DTOs in `lib/features/applications/data/models/`
  (DM §1.2), from T002's fixtures:
  - `my_applications_model.dart` ← `{fullName, phone, countryCode, applications}`: "only
    `applications` is mapped".
  - `application_model.dart` ← `{applicationId, sheetId, department: {id, name}, createdDate,
    items}`: "`sheetId` and `department.name` are parsed but not mapped".
  - `application_item_model.dart` ← `{programId, programName, universityId, universityName,
    universityLogoUrl}`: "all nullable except the ids".
  - `sentOn` = the `createdDate`'s calendar day as written ("no zone conversion", R4). Use
    `writtenDay` from `lib/core/utils/written_day.dart` (added by T014); don't write a second
    parser.
  - "Items keep the server's order"; the list keeps the server's order ("the app doesn't
    re-sort").
  - Do **not** share 006's `PastApplicationModel`.
  - Test: `test/features/applications/data/models/applications_models_test.dart` covers every
    T002 fixture, the nulls fixture, and `items: []` → `programmeName` and `firstProgrammeId`
    null.
  *Notes (implement)*: also `application_department_model.dart`, which maps the id only. Blank names and logos become null. A missing or unreadable `createdDate` fails the list (`UnknownFailure`): every capture has one, and `sentOn` is required.

- [X] T021 [US1] Add `ApplicationsRemoteDataSource.getMine()` in
  `lib/features/applications/data/datasources/applications_remote_data_source.dart`.
  - Test: `test/features/applications/data/datasources/applications_remote_data_source_test.dart`
    (200 empty/one/three, 401).
  *Notes (implement)*: the 401 test replays `application_no_token_401` (captured on `Application/{id}`) for `mine`.

- [X] T022 [US1] Add the `ApplicationsRepository` contract
  (`lib/features/applications/domain/repositories/applications_repository.dart`) and its
  implementation (`lib/features/applications/data/repositories/applications_repository_impl.dart`),
  DM §1.3:
  - `getApplications({bool refresh = false})` keeps the list in memory per session; `refresh`
    or a stale mark reloads it.
  - `Stream<void> get changes` and `markStale()`. It listens to the core
    `ApplicationsChangedNotifier` from its constructor, marks the list stale and emits on
    `changes`.
  - Implement `UserDataScope`: clear on sign-out and on expiry, and cancel the subscription on
    dispose.
  - Failures are mapped; it never throws.
  - Test: `test/features/applications/data/repositories/applications_repository_impl_test.dart`:
    cache; refresh; the notifier marks stale and emits; each failure mapping; scope clears.
  *Notes (implement)*: stale marks are counted, so an older answer never clears a newer mark. Sign-out and expiry bump a generation counter and never emit on `changes`. `dispose()` cancels the notifier subscription.

- [X] T023 [US1] Add use cases in `lib/features/applications/domain/usecases/`:
  - `get_applications_usecase.dart`
  - `watch_applications_changes_usecase.dart`
  - `get_application_labels_usecase.dart` (`GetApplicationLabelsUseCase(departmentId,
    programmeId)`), over `CatalogueRepository` (R4):
    - field = the `Field` whose `departmentIds` contains `departmentId` (`getFields()`, cached);
    - level = `getProgramme(programmeId)`'s level;
    - "failures → nulls, never errors".
  - Tests: one per use case under `test/features/applications/domain/usecases/`. Labels: a field
    match; no match → null field (never the reply's capitalised name); programme not found → null
    level; a failure → nulls.
  *Notes (implement)*: level = `getProgramme` → `level.id` → `getLevels()`; when that id isn't listed, `Level(id, nameEn: ref.name)`; any failure gives null.

- [X] T024 [US1] Add `ApplicationsCubit` with its freezed `ApplicationsState` in
  `lib/features/applications/presentation/bloc/` (DM §1.4).
  - States: `loading` · `loaded(items, labels: Map<int, ApplicationLabels>, refreshing: bool)` ·
    `empty` · `failure(Failure)` · `offline`.
  - `load()`.
  - `refresh()` keeps the cards while `refreshing` (US1 #3).
  - Labels are fetched after the list shows, per application, and merged as they arrive.
  - It subscribes to `WatchApplicationsChangesUseCase` and reloads.
  - Offline is `NetworkFailure`, or connectivity offline before the request (as 006's cubits do).
  - Test: `test/features/applications/presentation/bloc/applications_cubit_test.dart` (bloc_test):
    loading → loaded / empty / failure / offline; refresh keeps items; labels arriving later; a
    change → reload; `close` cancels the subscription.
  *Notes (implement)*:
  - `load()` always passes through `loading`. The page calls it in `initState`, so a student who signs in after another never sees the earlier list.
  - A failed pull keeps the cards and sets a one-shot `ApplicationsLoaded.effect` (`ApplicationsRefreshFailedEffect`).
  - Labels are looked up after the list shows, once per (department, first programme), with at most 3 at a time (`BoundedPool`).

- [X] T025 [P] [US1] Add `ApplicationCard` in
  `lib/features/applications/presentation/widgets/application_card.dart` (MA.1):
  - the programme name (LTR isolate, 2 lines, ellipsis);
  - field · level, each part left out when null, with no stray "·";
  - up to 3 `AppLogoTile`s through `core/network/image_url.dart`;
  - `applicationsUniversityCount`;
  - "Sent {date}";
  - the whole card tappable, with no status element.
  - Test: `test/features/applications/presentation/widgets/application_card_test.dart` (PTS; 0, 1,
    3 and 5 universities; null labels; no status widget found).
  *Notes (implement)*:
  - Logos are 36 pt with a `logoStackOverlap` of 10 (new token); the first 3 are drawn.
  - With no universities, the logos and the count are left out (edge case). With no programme name, the title reads "Unavailable".
  - The bottom row wraps at 360 px and text scale 1.3.
  - Dates use the new `core/utils/long_day_format.dart` (`formatLongDay`), which folds Arabic-Indic digits to Western ones; MA.2 and documents reuse it.

- [X] T026 [US1] Add `ApplicationsPage` in
  `lib/features/applications/presentation/pages/applications_page.dart`:
  - MA.1: large app bar "Applications" with `applicationsSentCount`, a list of cards, and
    `RefreshIndicator`;
  - MA.4: `AppSkeletonCard` ×3;
  - MA.3: `AppEmptyState` with "Explore universities" → an `onExplore` callback;
  - MA.5: `AppErrorState`;
  - MA.6: `AppOfflineState`, both with Try again;
  - each card → an `onOpen(int id)` callback.
  - Test: `test/features/applications/presentation/pages/applications_page_test.dart` (PTS: every
    state; pull to refresh calls `refresh`; Try again calls `load`; no status text anywhere).
  *Notes (implement)*:
  - MA.4 is the page's own `ApplicationsSkeleton`, drawn from the frame (new skeleton-fraction tokens).
  - MA.5 and MA.6 use `AppEmptyState` with the frames' icons and an offline banner, as Saved does, rather than `AppErrorState` / `AppOfflineState`.
  - Tap-target and label audits are in the page test (en/ar, 360 × 640, 1.3).

- [X] T027 [US1] Wire the tab.
  - In `lib/app/router/app_router.dart`, add `BlocProvider<ApplicationsCubit>` to the shell's
    `MultiBlocProvider`, created lazily from `sl` as `SavedCubit` is (`sl<ApplicationsCubit>()`,
    then `load()`). It is read only for a signed-in student on Applications, so a guest never makes
    it or its request. `TabRootPage` has no `getIt` call and gets none (§4).
  - In `lib/app/router/tab_root_page.dart`, for `Authenticated()` on `AppTab.applications`, show
    `ApplicationsPage(…)`, which reads the shell's cubit.
    - `onExplore` → `context.go(AppRoutes.explorePath)`;
    - `onOpen` → `context.push(AppRoutes.applicationDetailsPath(id))`, which works from T030.
  - Remove the placeholder branch for Applications and update the class doc.
  - In `lib/app/di/applications_dependencies.dart`, register the data source, the repository
    (lazy, `UserDataCleaner` scope, injected with the notifier), the use cases, and
    `ApplicationsCubit` (factory).
  - Test: extend `test/app/router/tab_root_page_test.dart` (signed in → `ApplicationsPage`; guest
    → G.5 unchanged).
  *Notes (implement)*:
  - Sign-in is reached outside the shell, so signing out disposes the shell and its cubit. A router test shows that a second student sees only their own cards.
  - The new `test/helpers/no_applications.dart` is wired into the router tests that land on the signed-in tab; the tests that expected the placeholder now expect `ApplicationsPage`.
  - `TabPlaceholderPage` remains only for the no-session first build.
  - Dev check of QS 1, US1 part (2026-11-25, Android emulator, a new throwaway; Maro: 1 account, 2 uploads, 2 sends, no deletes; all used, applications 26 and 27):
    - Passed:
      - MA.3 for the new account, and its button opens Explore;
      - MA.1 newest first, with field · level filled in from the catalogue (Arabic level names in `ar`), the logo stack, the count and the date;
      - a pull keeps the cards;
      - a pull offline keeps the cards, with the offline banner and snackbar;
      - a cold start offline shows MA.6, and Try again loads the list;
      - EN and AR, text scale 1.0 and 1.3, 1080 × 2400 and 360 × 640 dp: no overflow.
    - Findings:
      1. A pull on MA.3 didn't reach the server: `refresh()` with no cards fell back to `load()`, which read the cached empty list. **Fixed** (Maro, 2026-11-25): a pull with no cards showing now asks the server (`refresh: true`), with cubit and page tests. Not re-run on dev, because the throwaway's credentials were shredded.
      2. On the 3-university card at 1.0, the date wraps under the logos, where MA.1 keeps it on one row.
    - Not checked here: opening a card (US2) and a send from the app (US3).
  - Full checks on 2026-11-25: analyze, format and tokens clean; 7856 tests and 10 goldens pass.

**Checkpoint**: US1's independent test passes in widget tests and on dev (QS 1, first half).

---

## Phase 4: User Story 2 — See one application's details (Priority: P1)

**Goal**: MA.2 opens from a card or from `/applications/:id`; MA.7 for a missing or foreign id;
error and offline states are not MA.7.

**Independent Test**: open a card sent to 3 universities → MA.2 with 3 rows, logos and fees; tap
one → U.7. Open `/applications/99999999` → MA.7 → "Go to Applications" → MA.1. Open
`/applications/abc` → MA.7, and no request in the log.

- [X] T028 [US2] Add the lookup entities and the data source.
  - Entities:
    - `lib/features/applications/domain/entities/application_lookup.dart`: sealed
      `ApplicationFound(ApplicationDetails)` / `ApplicationNotFound()`.
    - `application_details.dart`: `summary` only, since "Your details" has no field (spec).
    - `university_row_info.dart`: `name?`, `fee: String?` (the catalogue `Programme.fee`, as
      sent; the catalogue has no `Fee` entity, so the plan's `Fee?` was corrected on 2026-11-25),
      `opensDetails: bool`.
  - `ApplicationsRemoteDataSource.getApplication(int id)`.
  - `ApplicationsRepository.getApplication(int id)`:
    - 404 "Application not found." → `ApplicationNotFound` (missing **and** foreign id, R3);
    - other errors → `Failure`.
  - Tests:
    - the data source test with `application_by_id_200/404`;
    - the repository test: 200 → found; 404 → not found; 500 → `ServerFailure`; offline →
      `NetworkFailure`; 401 → `UnauthorizedFailure`.

- [X] T029 [US2] Add `GetApplicationUseCase`, plus `GetUniversityRowsUseCase(items)` over
  `CatalogueRepository` (R4):
  - name = the catalogue university's name, else the item's `universityName`, else null (the page
    shows "Unavailable");
  - fee = `getProgramme(programmeId)`'s fee;
  - `opensDetails` only when `getUniversity` finds it;
  - "failures → nulls, never errors".
  - Files: `lib/features/applications/domain/usecases/get_application_usecase.dart`,
    `get_university_rows_usecase.dart`.
  - Tests: each mix of found / not found / failure.

- [X] T030 [US2] Add `ApplicationDetailsCubit` + freezed state.
  - States: `loading` · `loaded(details, labels, rows)` · `notFound` · `failure(Failure)` ·
    `offline` (DM §1.4).
  - `load(String rawId)`: an id not matching `^[0-9]{1,9}$` → `notFound` with **no** use-case
    call (RT §1).
  - Labels and rows arrive after `loaded`.
  - Test: `test/features/applications/presentation/bloc/application_details_cubit_test.dart` (found;
    not found; `abc`, `''` and 10 digits → not found with no call; failure; offline; labels and
    rows merged later).

- [X] T031 [US2] Add `ApplicationDetailsPage` and its widgets in
  `lib/features/applications/presentation/`.
  - **MA.2**:
    - a back app bar;
    - the programme card: name, field · level, "Sent on {date}";
    - "Sent to {n} universities" as an `AppListCard` of rows: logo, name or "Unavailable",
      "{fee} / year" (LTR isolate) when known, and a chevron only when `opensDetails` →
      `onOpenUniversity(id)`;
    - the next-steps note (`AppBanner` info);
    - **no "Your details"**;
    - no status.
  - An application with no universities shows no universities card.
  - **MA.7**: `AppEmptyState` with "Go to Applications" → `onGoToApplications`.
  - Error and offline states with Try again.
  - Widgets: `application_programme_card.dart`, `applied_university_row.dart`; the page in
    `pages/application_details_page.dart`.
  - Test: `test/features/applications/presentation/pages/application_details_page_test.dart` (PTS;
    every state; "Unavailable"; no chevron when not found in the catalogue; no "Your details"
    text; no status).

- [X] T032 [US2] Add the route.
  - New `lib/app/router/applications_routes.dart`: `/applications/:id` as a child of the
    Applications branch (named `applicationDetails`).
  - Its builder creates `getIt<ApplicationDetailsCubit>()..load(state.pathParameters['id'])`.
  - `onOpenUniversity` → `CatalogueRoutes`' U.7 path; `onGoToApplications` →
    `context.go(AppRoutes.applicationsPath)`.
  - Register it in `lib/app/router/app_router.dart`, and the cubit and use cases in
    `applications_dependencies.dart`.
  - Test: `test/app/router/applications_routes_test.dart`:
    - `/applications/25` → MA.2 (fake repo);
    - `/applications/abc` → MA.7, and the fake records no call;
    - MA.7's button → `/applications`;
    - a university row → U.7.

- Phase 4 notes (2026-11-25):
  - **The data layer:**
    - A 404 from `Application/{id}` is matched by its status code, not its English message, and maps to `ApplicationNotFound`.
    - The details lookup isn't cached and leaves the list's copy alone.
    - `UniversityRowInfo.fee` is a `String?`, the catalogue's text as sent: there is no `Fee` entity, and data-model was corrected.
  - **The cubit:**
    - An id that isn't 1 to 9 digits goes straight to `notFound`, with no request or connectivity check.
    - Offline and failure are decided as in `ApplicationsCubit`, and a 401 is left to the session handler.
    - Labels and rows merge as they land, in either order.
    - An application with no universities gets `rows: []` and no rows call.
  - **The page:**
    - Rows show the item's own name, with no fee or chevron, until the catalogue answers.
    - A row gets a chevron only when `opensDetails` is true.
    - "Your details" is left out, though MA.2 draws it.
    - Back pops, or else goes to Applications (a cold link).
    - There is a new ARB key, `applicationsDetailLoading` (EN/AR), and a new icon, `AppIcons.fileSearch` (Lucide `file-search`, U+E0CF, checked against the bundled font) for MA.7.
  - **The route:**
    - `/applications/:id` is a child of the Applications branch on the root navigator, so it covers the tab bar as MA.2 draws, with its own `ConnectivityCubit`.
    - It is account-only through the existing `accessOf`: a guest goes to Sign in with `from`.
    - `dev_routes_config_test` now expects MA.7 for the prod `/applications/dev-sub`, since any non-number under `/applications/` is the details route.
  - **Full checks:** analyze, format and tokens are clean; 8008 tests and 10 goldens pass. MA.2 and MA.7 were rendered in EN and AR and compared with the frames.
  - **QS 2 on dev (2026-11-25, throwaway #20):** `/applications/abc` → MA.7 → "Go to Applications" → MA.3. `/applications/99999999` was not opened: Maro approved probing only ids that the throwaways own, and #20 has none (0 sends). See T071's partial run.

**Checkpoint**: US1 + US2 pass; QS 1 and QS 2 on dev.

---

## Phase 5: User Story 4 — See my documents (Priority: P1)

**Goal**: Profile's "My documents" row (D.14) with its summary; D.1 with one Passport row and one
Attachment row; D.10–D.13; pull to refresh.

**Independent Test**: an account with both documents → Profile reads "Passport · Attachment" →
D.1 with both groups. New account → D.10. Offline → D.13, with upload and delete disabled.

- [X] T033 [US4] Add `DocumentsCubit` + freezed `DocumentsState` in
  `lib/features/documents/presentation/bloc/` (DM §2.4).
  - States: `loading` · `loaded(status, uploads: Map<DocumentType, UploadJob>, offline: bool)` ·
    `failure(Failure)` · `offline`.
  - `load()`; `refresh()`.
  - It reads `statusChanges` and connectivity (`WatchConnectivityUseCase`), so `offline` disables
    upload and delete on a loaded list.
  - Uploads come from T041's store, so here `uploads` is always empty, wired through a
    `WatchUploadsUseCase` stub returning `Stream.value({})` until T041. Say so in a code comment
    tied to T041.
  - D.10 = loaded with both slots empty and no uploads.
  - Test: `test/features/documents/presentation/bloc/documents_cubit_test.dart`.

- [X] T034 [P] [US4] Add `DocumentGroup` in
  `lib/features/documents/presentation/widgets/document_group.dart`.
  - The group label (Passport / Attachment), then an `AppListCard` with one `AppFileRow.stored`:
    - kind icon from `FileKind` (unknown → generic);
    - meta = `{JPG|PDF|PNG} · {date}`, each part left out when unknown;
    - trash → `onDelete(type)`, disabled when offline;
    - tap → `onOpen(type)`.
  - A slot with no file and no upload is left out.
  - Test: `test/features/documents/presentation/widgets/document_group_test.dart` (PTS; unknown
    kind; no date; offline trash disabled).

- [X] T035 [US4] Add `DocumentsPage` in `lib/features/documents/presentation/pages/documents_page.dart`.
  - **D.1**:
    - a back app bar "My documents";
    - the Passport group, then the Attachment group;
    - the privacy note (`AppBanner` info, 15 MB copy);
    - the gradient "Upload a document" → `onUpload`, disabled offline with the offline message;
    - `RefreshIndicator`.
  - **D.10** (empty, with the upload action), **D.11** (skeleton), **D.12** (error + Try again),
    **D.13** (offline + Try again).
  - Test: `test/features/documents/presentation/pages/documents_page_test.dart` (PTS; every state;
    pull to refresh; upload disabled offline).

- [X] T036 [US4] Add the Profile row (RT §2, R12).
  - `ProfileSignOutPage` gains `Widget? documentsEntry`, placed between the account card and Sign
    out (D.14). Auth imports nothing from documents.
  - Add `DocumentsSummaryCubit` (`unknown` · `known(status)`), which reads `getStatus` and
    `statusChanges`.
  - Add `DocumentsEntryRow` (documents presentation): "My documents", plus the summary when known
    — "Passport · Attachment", or which one is missing (R12) — and no summary while loading or on
    error.
  - Files: `lib/features/auth/presentation/pages/profile_sign_out_page.dart`,
    `lib/features/documents/presentation/bloc/documents_summary_cubit.dart` (+ state),
    `lib/features/documents/presentation/widgets/documents_entry_row.dart`.
  - Tests:
    - extend `test/features/auth/presentation/pages/profile_sign_out_page_test.dart` (slot shown;
      absent → as before);
    - `documents_summary_cubit_test.dart`;
    - `documents_entry_row_test.dart` (PTS; each summary).

- [X] T037 [US4] Add the routes and wiring.
  - New `lib/app/router/documents_routes.dart`: `/documents` as a root full-screen route outside
    the shell. Its builder creates `getIt<DocumentsCubit>()..load()`; `onUpload` is a no-op until
    T046.
  - Add `BlocProvider<DocumentsSummaryCubit>` to the shell's `MultiBlocProvider` in
    `app_router.dart`, lazy, as T027 does (read only on a signed-in Profile).
  - `TabRootPage` passes `documentsEntry: DocumentsEntryRow(onOpen: () =>
    context.push(AppRoutes.documentsPath))`, which reads that cubit. Still no `getIt` in
    `TabRootPage`.
  - Register the cubits in `documents_dependencies.dart`; register the route in `app_router.dart`.
  - Tests: `test/app/router/documents_routes_test.dart` (signed in → D.1; the Profile row pushes
    `/documents`; back → Profile); extend `tab_root_page_test.dart`.

- Phase 5 notes (2026-11-25):
  - **`DocumentsCubit`:**
    - The offline, failure and 401 handling mirrors `ApplicationsCubit`; a 404 (prod has no documents service) is D.12.
    - A pull with no list asks the server (`refresh: true`). A failed pull keeps the list, with no message.
    - A new status from `statusChanges` also moves `failure` or `offline` to the list. It is ignored while loading.
    - Connectivity only sets `offline` on a list, which disables upload and delete. Coming back online doesn't reload.
    - `WatchUploadsUseCase` is a stub (`Stream.value({})`) with `TODO(T041)`.
  - **The page:**
    - `onOpen` and `onDelete` are optional. Null means no tap and no trash, and the route passes null until T058 and T061.
    - `onUpload` is a no-op until T046.
    - The list, D.10, D.11, D.12 and D.13 are built as listed; D.13 keeps a disabled Upload in the bottom bar.
  - **Added in shared code:**
    - `WatchDocumentsStatusUseCase`, over `statusChanges`.
    - `AppFileRow.stored` gains an optional `semanticLabel` ("Open {name}"), and the components contract is updated.
    - D.11's skeleton fractions in `AppSkeletonFractions`.
  - **The Profile row:**
    - `ProfileSignOutPage.documentsEntry` sits between the account card and the Change password / Sign out card.
    - `DocumentsSummaryCubit` (`unknown` · `known`) is lazy in the shell and loaded by the row's `initState`. It follows `statusChanges`, and a failed read shows the title alone.
    - Summaries are worked out from `status.missing`.
  - **The route:**
    - `/documents` is a top-level route (root navigator, its own `ConnectivityCubit`), account-only through the existing `accessOf`.
    - A guest gets no row and no `DocumentsSummaryCubit`.
    - The shell and Profile test harnesses register `test/helpers/no_documents.dart`.
  - **Frame calls** are recorded for T072 in contracts/shared-components.md: one file per type (singular labels, no counter, no size), the 15 MB note, the folder icon, no highlight border on D.14, and the start-aligned title.
  - **Known gap for T065:** a screen reader announces the file name twice on a tappable row: once in "Open {name}" and once in the row's own texts.
  - **Full checks:** analyze, format and tokens are clean; 8151 tests and 10 goldens pass. D.1 and D.10 were rendered in EN and AR and compared with the frames.
  - **Not done yet:** QS 3 on dev, which needs Maro's approval for an account.

**Checkpoint**: US4 passes; QS 3 on dev with Maro's account or a throwaway (T071).

---

## Phase 6: User Story 5 — Upload a document (Priority: P1)

**Goal**: type (D.2) → replace sheet when filled (D.9) → source (D.3) → checked and reduced on the
phone → upload under its type with progress, cancel, retry and close (D.4, D.5); rejection before
any send (D.6); one job per type that outlives the screen.

**Independent Test**: upload a PDF attachment from Files → progress → row. Photograph a passport
→ it uploads under 5 MB as `passport-<date>.jpg`. A 20 MB PDF → D.6, nothing sent. A second
passport → D.9 → Replace → the old one goes once the new one finishes. Airplane mode mid-upload →
D.5 → Retry finishes.

- [X] T038 [P] [US5] Add the file-content check in `lib/features/documents/data/file_inspector.dart`
  (pure Dart; R6):
  - `detectKind(Uint8List head)`:
    - `%PDF-` → pdf;
    - `FF D8 FF` → jpg;
    - `89 50 4E 47 0D 0A 1A 0A` → png;
    - an ISO-BMFF `ftyp` with `heic`/`heix`/`hevc`/`mif1`/`msf1`, or `RIFF….WEBP` →
      `convertible`;
    - empty → `empty`;
    - else → `unsupported`.
  - `const pdfLimitBytes = 15 * 1024 * 1024` and `const imageLimitBytes = 5 * 1024 * 1024`.
  - `cameraName(DocumentType, DateTime today, String? currentName)` → `passport-YYYY-MM-DD.jpg`
    (Latin digits, English, device date), with `-2`, `-3` … while it equals the type's current
    file name (FR-015a).
  - `convertedName(String original)` → the base + `.jpg`.
  - Test: `test/features/documents/data/file_inspector_test.dart`:
    - each signature, including a PDF named `.jpg` and a text file named `.pdf`;
    - 0 bytes;
    - limits at exactly 15 MiB and 15 MiB + 1;
    - names, including Arabic locale digits staying Latin, the `-2`/`-3` suffixes, and a name with
      no extension.

- [X] T039 [US5] Add `FilePreparer` in `lib/features/documents/data/file_preparer.dart`
  (DM §2.3, R6, R11).
  - It wraps `image_picker` (camera with `maxWidth: 3000, maxHeight: 3000, imageQuality: 85`, so
    the long side is ≤ 3000 px whatever the orientation; photos with `requestFullMetadata: false`), `file_picker` (`FileType.custom`, `pdf/jpg/jpeg/png`) and
    `flutter_image_compress`. Each sits behind a small injectable seam (`ImageSource`,
    `DocumentFileSource`, `ImageCompressor`), so tests fake them.
  - `pick(PickSource, DocumentType, {String? currentName})` → `PickResult`:
    - **PDFs**: never changed; > 15 MiB → `Rejected(TooBig(size))`.
    - **JPG/PNG from photos or files** under 5 MiB: sent as they are.
    - **Camera photos**: image_picker's quality-85, ≤ 3000 px encode *is* the re-encode; the
      ladder runs only if that result is still ≥ 5 MiB.
    - **Over 5 MiB, or HEIC/WebP**: run the ladder — long side 3000 → 2600 → 2200 px, quality 85
      → 75 → 65; the first result under 5 MiB wins; "**never below 2200 px on the long side**".
      Nothing under 5 MiB → `Rejected(Unusable)`.
    - **A decode failure or an empty file** → `Rejected(Unusable)`.
    - **Any other content** → `Rejected(UnsupportedType)`.
    - **A user cancel** → `PickCancelled`.
    - **`PlatformException` `camera_access_denied` / `photo_access_denied`** →
      `AccessDenied(source)`. The D.7 UI comes in US8.
  - Reduced bytes are written next to the picked copy as a temp file. `PickedFile.path` is the
    file to send.
  - `discard(PickedFile)` deletes the temp copy and calls `FilePicker.clearTemporaryFiles()`
    (FR-020).
  - Test: `test/features/documents/data/file_preparer_test.dart` with fakes:
    - every branch;
    - each ladder step;
    - the 2200 px floor;
    - a HEIC → `.jpg` name;
    - the camera name;
    - `discard` deletes the file, which is checked on a temp directory in the test.

- [X] T040 [US5] Upload in the data layer (API "POST Documents/upload").
  - **Data source**: `DocumentsRemoteDataSource.upload(type, file, onProgress, cancelToken)`:
    - multipart `Type` = `wireValue`, `File` = the bytes with the shown name and content type
      `application/pdf` | `image/jpeg` | `image/png`;
    - `sendTimeout: 300 s`, `receiveTimeout: 90 s` (R8, approved).
    It takes dio's `CancelToken` (data layer only) and returns `UploadedDocumentModel`.
  - **Mapping**: `lib/features/documents/data/upload_error_mapper.dart` (data), used by T041's
    store, turns what the call throws or returns into a job result:
    - 200 → done;
    - 400 "too large" → `UploadFailure.tooLarge`;
    - 400 "Type must be" → `UploadFailure.server` (logged as an app bug, without names);
    - 401 → `UploadFailure.sessionExpired`;
    - timeout → `timeout`; socket / offline → `network`; other errors → `server`;
    - `RequestCancelledException` → cancelled (not a failure).
  - Tests: the data source with the upload fixtures (the field names and values in the sent
    multipart, the timeouts passed); the mapper, one case each.

- [X] T041 [US5] Add `DocumentUploadStore` in `lib/features/documents/data/document_upload_store.dart`
  (R7, DM §2.3).
  - It implements the domain contract `DocumentUploads` and owns one dio `CancelToken` per job.
    It calls `DocumentsRemoteDataSource.upload` and T040's mapper; after a done upload it calls
    `DocumentsRepository.getStatus(refresh: true)`.
  - It is a lazy singleton and a `UserDataScope`. It exposes `Stream<Map<DocumentType,
    UploadJob>>` (with the current value on listen) and:
    - `start(type, PickedFile)`: checks connectivity first; offline → returns a
      `StartRefused.offline` and makes no job. A type with a running job → ignored (no second
      send).
    - `retry(type)`: only from `failed`; it reuses the same file.
    - `cancel(type)`.
    - `dismiss(type)`: only from `failed`.
  - Progress: `null` while preparing and from 100 % until the reply.
  - `done` → the repository has reloaded → the job is dropped and its temp file discarded.
  - Errors map to `UploadFailure`. A 401 drops the job; the session flow runs as usual.
  - Cancel / dismiss / sign-out / expiry discard the temp file.
  - Add the use cases in `lib/features/documents/domain/usecases/`: `StartUploadUseCase`,
    `RetryUploadUseCase`, `CancelUploadUseCase`, `DismissUploadUseCase`, `WatchUploadsUseCase`
    (the last replaces T033's stub), over `DocumentUploads`
    (`domain/repositories/document_uploads.dart`).
  - Test: `test/features/documents/data/document_upload_store_test.dart`:
    - one job per type, and two types at once;
    - a double `start` sends once;
    - retry reuses the file;
    - cancel and dismiss delete the temp file;
    - done → reload, then the job is gone;
    - sign-out and expiry cancel and clean up;
    - offline refuses;
    - 401 drops the job.
  - Plus a test per use case.

- [X] T042 [US5] Add `PickDocumentUseCase` (over a `DocumentPicker` domain contract that
  `FilePreparer` implements) and `UploadFlowCubit` + state in
  `lib/features/documents/presentation/bloc/` (DM §2.4).
  - `typePicker(disabled: Set<DocumentType>)`: the uploading types are disabled.
  - `confirmReplace(type)` when that slot is filled (FR-018, both types).
  - `sourcePicker(type)`; `skipReplace` from the preview's Replace.
  - `rejected(FileRejection, name)` → D.6 banner on D.1.
  - `accessDenied(source)` (US8 draws it).
  - `started` / `offline`.
  - Repeated taps act once: the cubit ignores events while a pick is open.
  - Test: `test/features/documents/presentation/bloc/upload_flow_cubit_test.dart`:
    - each path, including the "Keep the current one" path → nothing sent;
    - a filled attachment → replace;
    - an uploading passport → disabled in the picker;
    - double tap → one pick.

- [X] T043 [P] [US5] Add the sheets in `lib/features/documents/presentation/widgets/`. Each
  builds on T011's extended components:
  - `document_type_sheet.dart`: D.2 over `AppPickerSheet`, with icons and "Uploading…" disabled.
  - `document_source_sheet.dart`: D.3, titled "Add your passport" / "Add an attachment", with the
    15 MB hint and the Attachment note.
  - `replace_document_sheet.dart`: D.9 over `AppConfirmSheet`, with passport and attachment
    wordings.
  - Tests: one per sheet (PTS; each wording; a disabled row doesn't tap).

- [X] T044 [P] [US5] Add `UploadRow` and `FileRejectedBanner` in
  `lib/features/documents/presentation/widgets/`.
  - `UploadRow`: `AppFileRow.uploading` (D.4, `{percent}%` in Western digits; indeterminate when
    null) or `.failed` (D.5: the per-`UploadFailure` message, Retry, close X).
    - Pass `retryText` (the visible "Retry", `documentsRetry`) and `retryLabel` (the semantics
      label, `documentsRetryLabel`) separately (T010's API).
    - Wrap the `{percent}%` label in an LTR isolate, or Arabic shows "%62" (seen in T010's AR
      golden).
  - `FileRejectedBanner`: D.6's `AppBanner` in the danger tone with three wordings. Too-big names
    the file (LTR isolate) and its size (`{size} MB`, one decimal, Western digits).
  - Tests: per state and wording (PTS).

- [X] T045 [US5] Put uploads into D.1.
  - `DocumentsCubit` reads `WatchUploadsUseCase`. Each group shows the running or failed job
    **instead of** the stored row while uploading a first file, and **under** the stored row while
    replacing — the old one stays until done (FR-018).
  - A finished job disappears when the reloaded status arrives.
  - D.6 shows at the top until the next action.
  - Files: `documents_cubit.dart`, `documents_page.dart`, `document_group.dart`.
  - Tests: extend the cubit and page tests (uploading first file; replacing; failed with Retry
    and X; done → stored row; a rejection banner).

- [X] T046 [US5] Wire the flow.
  - `DocumentsPage`'s `onUpload` opens D.2 → D.9 → D.3 through `UploadFlowCubit` (created in the
    route builder beside `DocumentsCubit`).
  - Register `FilePreparer`, `DocumentUploadStore` (lazy, `UserDataCleaner` scope), the use cases
    and `UploadFlowCubit` (factory) in `documents_dependencies.dart`.
  - The `DocumentsSummaryCubit` refreshes on done through `statusChanges` (US5 #7).
  - Test: `test/features/documents/upload_flow_test.dart`, a widget flow over fakes:
    - a Files PDF → progress → row;
    - a camera photo → `passport-<date>.jpg`;
    - a too-big PDF → D.6 with no repository call;
    - replace → keep → no call;
    - replace → upload → the old row stays until done;
    - leave D.1 mid-upload and come back → progress is still shown.

- Phase 6 notes (2026-11-25):
  - **Picking (T038, T039):**
    - `file_inspector.dart` reads the first 64 bytes. HEIF brands (major or compatible) and WebP are `convertible`; an AVIF
      listing `mif1` is too, and is refused as Unusable if the engine can't decode it.
    - `FilePreparer` sits behind three seams (`DocumentImageSource`, `DocumentFileSource`, `ImageCompressor`) with real
      defaults, so DI builds `FilePreparer()`.
    - The ladder's long side is set through flutter_image_compress's `minWidth = minHeight = round(L × short / long)`
      (`image_scale.dart`). This was checked against the plugin's Android `calcScale` and iOS `scaleWithMinWidth`, and it
      never upscales.
    - The size is read with `dart:ui` `ImageDescriptor`. A HEIC the engine can't describe is first converted unscaled at
      quality 95. EXIF is not kept.
    - A camera file that isn't a JPG, or a camera JPG of 5 MiB or more, goes through the ladder.
    - An untouched file keeps its own name even when its extension disagrees with its content (FR-015a). The content type
      sent follows the bytes.
  - **Temp files (FR-020):**
    - The preparer deletes the picker's copy after reducing, and on a rejection or a cancel.
    - `discard` deletes only that path. `FilePicker.clearTemporaryFiles()` (a separate `clearPickerCache`) wipes every
      file_picker copy, so the store calls it only when no job is left: T039's "discard calls clearTemporaryFiles" would
      have deleted another job's file.
    - These live on a data-layer `PickedFileDiscarder` that the preparer implements and the store depends on.
  - **Upload (T040, T041):**
    - Multipart `Type`, `File`; send 300 s, receive 90 s.
    - `uploadAttemptOf` maps a 400 by the envelope's `message` ("too large" → `tooLarge`; "Type must be" → `server`,
      logged as an app bug without the text).
    - `DocumentUploads.start` returns `UploadStartResult { started, offline, busy }`. Offline and busy discard the new file.
    - A type whose job FAILED doesn't block a new pick: the failed job is replaced. `busy` is only for an uploading or
      done job.
    - Progress is emitted per whole percent; at 100 % it is null until the reply.
    - After a 200 the store reloads the status, then drops the job, even if the reload fails.
    - A 401 drops the job. Sign-out and expiry cancel every job and delete its file.
  - **Flow (T042, T046):**
    - `UploadFlowCubit` (`idle` · `typePicker` · `confirmReplace` · `sourcePicker` · `picking` · `rejected` ·
      `accessDenied` · `started` · `offline`) ignores calls that don't answer its current state, so double taps act once.
      A dismissed sheet goes back to `idle`.
    - `UploadFlowListener` opens the sheets.
    - D.6 belongs to `UploadFlowCubit.rejected`, not `DocumentsState` (data-model §2.4 updated). It shows on D.1 and on
      D.10, and the next Upload tap clears it.
    - Upload or Retry refused offline shows a snackbar with `offlineBanner`. AccessDenied has `TODO(T052)`.
  - **D.1 (T045):**
    - A slot shows the job instead of the row for a first file, and under the stored row while replacing.
    - A cancelled job isn't drawn, and `isEmpty` ignores cancelled jobs.
  - **Added in shared code:**
    - `AppFileRow.uploading` gains an optional `semanticLabel` ("Uploading {name}, {percent} percent"), and the
      components contract is updated.
    - `AppIcons.idCard`, `paperclip` and `camera`.
  - **Frame calls for T072:**
    - The D.3 Attachment note is a second line of the sheet's message.
    - The D.3 photos and files icons are `image` and `folder` (the frame draws `images` and `folder-open`).
    - D.9 uses the type's own icon.
    - D.5's close X truncates long names sooner.
    - D.6 on D.10 has no frame.
  - **Tests:** `tab_root_page_test` registers a `ConnectivityService` (the store is built when DI registers it with the
    cleaner) and a mock file_picker channel (sign-out clears the picker cache).
  - **Review fixes:**
    - A file prepared after D.1 closed (back, or expiry during compression) is discarded, not started:
      `DocumentPicker.discard` and `DiscardPickedFileUseCase` (FR-020).
    - Upload is disabled while the flow is `picking`. No row shows while a file is prepared, so `UploadJobPreparing` is
      never emitted (data-model §4 updated); a long HEIC or ladder wait is to be watched in QS 4.
  - **Full checks:** analyze, format and tokens are clean; 8452 tests and 10 goldens pass. Line coverage: documents
    domain 86.7 %, data 92.2 %, blocs 100 %. D.4, D.5 and D.6 were rendered in EN and AR and compared with the frames.
  - **Not done yet:**
    - QS 4 ran on dev on 2026-11-25 (T071's partial run). Two findings are open there: a dropped connection shows D.5's server line, and the Android Photo Picker's names.

**Checkpoint**: US5's independent test passes in tests; on dev in QS 4 (T071, with Maro's upload
count).

---

## Phase 7: User Story 10 — Documents needed before applying (Priority: P1)

**Goal**: Review checks the documents. Only a confirmed "incomplete" shows the notice and disables
Send. A failed check never blocks. The server's 400 shows the same notice. Coming back rechecks.

**Independent Test**: new account → selection → Review: the notice names both, and Send is
disabled → "Go to My documents" → upload both → back → no notice → Send. Offline on Review → no
notice; Send shows AP.12 as before.

- [X] T047 [US10] Add the `ApplyOutcome` `DocumentsMissing(Set<DocumentType>)` in
  `lib/features/apply/domain/entities/apply_outcome.dart` (DM §3; it imports documents'
  `DocumentType`).
  - `ApplyRepositoryImpl` maps a 400 whose message contains "required documents missing" (case
    insensitive). It reads "passport" and "attachment" from the message; when neither is readable,
    both.
  - After a 200, `ApplyRepositoryImpl` calls `ApplicationsChangedNotifier.notify()` (RT §3). The
    notifier is injected in `lib/app/di/apply_dependencies.dart`.
  - Files: `lib/features/apply/data/repositories/apply_repository_impl.dart`.
  - Test: extend `test/features/apply/data/repositories/apply_repository_impl_test.dart`:
    - `apply_documents_missing_400.json` → both;
    - a message naming Passport only → `{passport}`;
    - an unreadable message → both;
    - other 400s unchanged;
    - 200 → `notify()` called once;
    - failure → not called.

- [X] T048 [US10] Add the documents step to `ReviewCubit` (R14).
  - It takes `GetDocumentsStatusUseCase`.
  - `init` runs it beside its other checks.
  - `ReviewState` gains `documentsMissing: Set<DocumentType>?` (null = complete or unknown).
  - `recheckDocuments()` calls it with `refresh: true`, never the cached status.
  - Send is disabled while `documentsMissing` is non-empty.
  - `DocumentsMissing` from send → the same state, with no failure banner.
  - Files: `lib/features/apply/presentation/bloc/review_cubit.dart`, `review_state.dart`;
    `lib/app/di/apply_dependencies.dart`.
  - Test: extend `test/features/apply/presentation/bloc/review_cubit_test.dart`:
    - complete → no notice;
    - incomplete → notice + Send disabled;
    - **each failure (network, server 500, 404 as on prod, unauthorized) → no notice, Send
      allowed**;
    - the 400 outcome → notice and no `sendFailed`;
    - recheck after upload → notice gone, and it uses `refresh: true`.

- [X] T049 [US10] Add `DocumentsNeededNotice` in
  `lib/features/apply/presentation/widgets/documents_needed_notice.dart`.
  - It is token-drawn in AP.11's style (warning tone `AppBanner` + a button). Its text names the
    missing documents (three wordings) and it has "Go to My documents".
  - `ReviewPage` shows it in place of the send failure and disables Send.
  - The button awaits `onOpenDocuments()`, then calls `recheckDocuments()`.
  - In `lib/app/router/apply_routes.dart`, pass `onOpenDocuments: () =>
    context.push(AppRoutes.documentsPath)`. The selection and draft stay in apply's stores.
  - Add a dev preview entry for the notice in `lib/app/dev/apply/` (the AP.9 entries).
  - Tests:
    - `test/features/apply/presentation/widgets/documents_needed_notice_test.dart` (PTS; three
      wordings);
    - extend `test/features/apply/presentation/pages/review_page_test.dart` (notice shown, Send
      disabled, return → recheck);
    - extend `test/helpers/apply_flow_harness.dart` if needed.

- Phase 7 notes (2026-11-26):
  - **Outcome (T047):**
    - `DocumentsMissing(Set<DocumentType>)` matches "required documents missing" ignoring case, and reads
      only the text after it. With neither type named, both are missing.
    - It logs "Apply refused: documents missing" and never the message.
    - `ApplyRepositoryImpl` takes `applicationsChanged` and notifies only on a 200. `NotSentOffline` comes
      from the use case before the repository, so a network failure is the tested no-notify case.
  - **Review (T048):**
    - `ReviewState.documentsMissing` and `needsDocuments`. `init` runs the check inside its `Future.wait`,
      so nothing waits on it.
    - `recheckDocuments()` uses `refresh: true`.
    - Only `Right(complete: false)` sets the missing types. Every `Left` (network, timeout, 500, 404,
      401, unknown) gives null.
    - "Incomplete" with both slots filled gives null too, so nothing is blocked: there is nothing to
      name. This narrows data-model §3's `status.missing`.
    - A check asked for during a send, or one that answers after a send started or after it was sent,
      is dropped: the send's own answer decides. `send()` is guarded while documents are missing.
    - A refusal sets the types with status `ready`, and no failure banner shows.
  - **Notice (T049):**
    - `DocumentsNeededNotice` is the new `AppBanner.warning` (the Apricot Tint card with an Apricot
      border, a navy alert icon, and the error tone's layout) plus an outline "Go to My documents".
    - It stands in the send-failed banner's place, and Send is disabled while it shows.
    - The page awaits the push of `/documents`, then rechecks; a double tap pushes once.
    - Dev previews: "AP.9 token-drawn: documents needed" with three wordings.
  - **Tests:**
    - `review_cubit_documents_test.dart` is a new file, because `review_cubit_test.dart` is already
      850 lines.
    - The router test proves the selection, the draft and the same `ReviewCubit` survive the push and
      pop.
  - **Frame calls for T072:**
    - The warning tone, which is new on `AppBanner`.
    - The wording sits in the body style, not bold.
    - The preview's button opens the dev dead-end page.
  - **Full checks:** analyze, format and tokens are clean; 8528 tests and 10 goldens pass. Line coverage: apply
    domain 97.5 %, data 99.5 %, blocs 99.3 %; documents domain 92.0 %, data 91.3 %, blocs 100 %.
  - **Not done yet:** QS 6 on dev, in T071. It needs an account and an application send, which Maro must
    approve.

**Checkpoint**: US10 passes; QS 6 on dev. Spec 006's remaining checks (its T084 rerun, iOS) can
run after this (Maro, 2026-11-25).

---

## Phase 8: User Story 3 — Land on my applications after applying (Priority: P2)

**Goal**: AP.13's "Go to Applications" opens MA.1, reloaded, with the new application first. A
send also makes an already-loaded MA.1 reload.

**Independent Test**: send an application → AP.13 → "Go to Applications" → MA.1 with today's
application first. Send another from "Keep exploring" → open Applications → it is there without a
pull.

- [X] T050 [US3] Check the end-to-end flow:
  - AP.13's existing `onApplications` (`lib/app/router/apply_routes.dart:140`) goes to
    `/applications`;
  - T047's notify → T022's stale mark → T024's reload.
  - Update `ApplicationSentPage`'s doc comment if it still mentions a placeholder.
  - Test: `test/features/applications/after_apply_flow_test.dart`, a widget flow over a fake
    apply repository and a fake applications data source:
    - send → AP.13 → "Go to Applications" → the new card first;
    - MA.1 loaded earlier → send through "Keep exploring" → reopen the tab → reloaded with no
      pull (SC-002).

- Phase 8 notes (2026-11-26):
  - **Chain checked, no fix needed:**
    - AP.13's `onApplications` goes to `/applications`, MA.1.
    - A 200 calls `notify()` (T047). The applications repository marks its copy stale, then emits (T022).
    - `ApplicationsCubit` reloads with `refresh: true` when it has loaded before. Otherwise the tab's
      `load()` refetches through the stale mark (T024).
  - **Route detail:** the form, Review and Sent are reached with `context.go`, which disposes the shell and its
    `ApplicationsCubit`. After "Keep exploring", the tab opens with a fresh cubit, and the stale mark serves the
    new list. The live reload covers a list that stays open while a send happens.
  - **Changed:** `ApplicationSentPage`'s doc comment, a comment on `onApplications`, and an optional
    `submitApplication` on `ApplyFlowHarness` (existing tests unchanged).
  - **Test:** `after_apply_flow_test.dart` (3 tests) runs over the real router, shell and repositories, the real
    notifier and the real cubit. Only the two remote data sources are fake.
    - "Go to Applications" shows the new card first, with one `mine` call.
    - MA.1 loaded before, then a send and "Keep exploring", then the tab reopens: 2 calls in total, and no more
      after 5 s (SC-002).
    - An open list reloads by itself after a send.
  - **Full checks:** analyze, format and tokens are clean; 8531 tests and 10 goldens pass.
  - **Not done yet:** QS 1's last step on dev, in T071. It needs an application send, which Maro must approve.

**Checkpoint**: US3 passes; QS 1's last step on dev.

---

## Phase 9: User Story 8 — Camera and photo access (Priority: P2)

**Goal**: access is asked only on tapping the source, with a reason. If refused, D.7 shows "Open
Settings" (iOS, when it can), "Choose a file instead" and "Not now". Files never need access.

**Independent Test** (iOS simulator; Android shows no prompt): refuse the camera → D.7 → "Choose a
file instead" opens Files. Allow it in Settings → come back → the camera opens.

- [X] T051 [P] [US8] Add `AppSettingsOpener` in `lib/core/utils/app_settings_opener.dart`.
  - `Future<bool> canOpen()` / `Future<void> open()` over `url_launcher`:
    - iOS: `app-settings:` with `canLaunchUrl` first;
    - Android: `canOpen()` is false (R11).
  - Register it in core DI.
  - Test: `test/core/utils/app_settings_opener_test.dart` with `test/helpers/fake_url_launcher.dart`.

- [X] T052 [US8] Add `AccessDeniedSheet` in
  `lib/features/documents/presentation/widgets/access_denied_sheet.dart`: D.7 over T011's
  three-action `AppConfirmSheet`, opened with `showAppConfirmChoiceSheet` (it returns an
  `AppConfirmChoice`: `confirm`, `cancel` or `secondary`; null when dismissed).
  - Camera and photos variants.
  - "Open Settings" only when `canOpen()`.
  - "Choose a file instead" → `UploadFlowCubit.pick(files)`.
  - "Not now" closes; nothing is uploaded.
  - Wire `accessDenied(source)` from T042 to it in `DocumentsPage`.
  - Tests:
    - `access_denied_sheet_test.dart` (PTS; each variant; no Settings button when it can't
      open);
    - extend `upload_flow_cubit_test.dart` (access denied → choose a file → the Files pick runs).

- [X] T053 [US8] Check that no permission is requested at launch or on opening a screen (US8 #1).
  - Grep for any `requestPermission` or picker call outside `FilePreparer`.
  - Add `test/features/documents/no_early_permission_test.dart`: pump Applications, Profile and
    D.1 with a picker fake that fails if called.

- Phase 9 notes (2026-11-26):
  - **Settings opener (T051):**
    - `AppSettingsOpener` (`lib/core/utils/`, a core DI lazy singleton). On iOS it runs `canLaunchUrl('app-settings:')`,
      then `launchUrl` in external-application mode. On any other platform `canOpen()` is false.
    - It never throws, and its warning carries no data.
    - `FakeUrlLauncher` gains `canLaunchResult`, `checks` and error switches.
  - **D.7 (T052):**
    - `showAccessDeniedSheet` returns `AccessDeniedChoice` (`openSettings`, `chooseFile`, `notNow`), over
      `showAppConfirmChoiceSheet`.
    - The buttons follow the frame: Open Settings is the primary button, Choose a file instead the outline one, Not now
      the text one.
    - **Shared change:** `AppConfirmSheet.confirmLabel` may be null, which leaves the primary button out when the phone
      can't open Settings.
    - New icons `AppIcons.cameraOff` (U+E069) and `imageOff` (U+E1BF), checked against the bundled font.
    - The cubit gains `chooseFileInstead()` (the Files pick for the same slot; `accessDenied` now carries the slot's
      `currentName`) and `accessDeniedClosed()`. Both are ignored outside `accessDenied`.
    - `UploadFlowListener` takes the opener from the route builder and asks `canOpen()` when D.7 opens. "Open Settings",
      "Not now" and a dismissal all go back to idle: no auto-retry.
  - **No early permission (T053):**
    - A grep of `lib/` finds no picker or permission call outside `file_preparer*.dart`.
    - `no_early_permission_test.dart` pumps Applications, Profile and D.1 over the real router, with a picker that
      throws and recorders on the image_picker and file_picker channels: zero calls.
  - **Frame calls for T072:**
    - D.7's icon bubble is the shared blush one, not the frame's white bubble with a border.
    - The title uses `text.title`, not the frame's 24/800.
    - The photos variant (with `imageOff`) and the no-Settings variant have no frame. Without Settings, "Choose a file
      instead" stays an outline button.
  - **Full checks:** analyze, format and tokens are clean; 8579 tests and 10 goldens pass.
  - **Not done yet:** the iOS run (QS 5) in T071. On iOS, also check that `canLaunchUrl('app-settings:')` answers true
    with no `LSApplicationQueriesSchemes` entry; if it doesn't, "Open Settings" stays hidden.

**Checkpoint**: US8 passes in tests; the iOS part is recorded as open in T071 (no simulator on
Linux).

---

## Phase 10: User Story 6 — Open and preview a document (Priority: P2, PROVISIONAL)

**Goal**: tapping a row opens a full-screen preview:
- D.15: an image with pinch to zoom;
- D.16: a PDF, page by page, with the pill;
- D.17–D.19: opening, can't open and offline states;
- Replace (skipping D.9) and delete (D.8, US7);
- screen privacy while open.

The data source is **PROVISIONAL** until the backend's download exists (R9, a release blocker).

**Independent Test** (fakes until the download exists): a passport photo → D.15, pinch zoom. A
2-page PDF → "1 / 2", scroll → "2 / 2". Offline → D.19. A `.txt` slot → D.18 with no Try again.
Close → D.1. On Android a screenshot is blocked while open and works on D.1.

- [X] T054 [P] [US6] Add `ScreenPrivacy` in `lib/core/utils/screen_privacy.dart` (RT §6, R10).
  - The interface `{enable(); disable(); Stream<bool> captured}`.
  - `MethodChannelScreenPrivacy` on channel `apply_uni/screen_privacy`: methods `enable` and
    `disable`; iOS sends `captureChanged(bool)` to Dart.
  - **Android**: `android/app/src/main/kotlin/com/abeereducation/applyuni/MainActivity.kt` adds
    and clears `WindowManager.LayoutParams.FLAG_SECURE` on the UI thread.
  - **iOS**: `ios/Runner/AppDelegate.swift`:
    - while enabled, add a cover view in the app's background colour on `willResignActive` and
      remove it on `didBecomeActive`;
    - observe `UIScreen.capturedDidChangeNotification` and send `captureChanged`;
    - send the current state on `enable`.
  - Register it in core DI.
  - Test: `test/core/utils/screen_privacy_test.dart` with a mocked channel (calls, captured
    stream, a missing plugin → no throw). The native parts are checked in QS 7.

- [X] T055 [US6] Fetch content (PROVISIONAL).
  - `DocumentsRemoteDataSource.getContent(type)` → `ApiClient.getBytes(ApiEndpoints.documentsFile,
    query: {'type': type.wireValue})`, with `// PROVISIONAL(R9): placeholder path; recapture
    when the backend ships the download`.
  - `DocumentsRepositoryImpl.fetchContent`:
    - kind from the **bytes'** magic (T038), not the name;
    - 404 → `ServerFailure(404)`;
    - empty bytes → a `FileKind.unknown` content.
  - `GetDocumentContentUseCase`.
  - Tests: the data source with a hand-made bytes reply (marked PROVISIONAL); the repository
    (pdf / jpg / png / text → unknown; 404; offline; 401).
  - *Note 2026-11-29: the backend delivered the real download, `GET Documents/file/{id}`, captured on
    dev (research R1a, R9 rewritten). The recapture and the switch from `documentsFile?type=` to
    the id are **Phase 14, T074 (fixtures), T075 (endpoint), T080 and T081 (data source and
    repository)**; T091 and T086 move the preview to the file id. This box stays as it is until the
    lead ticks T055's recapture.*

- [X] T056 [US6] Add `DocumentPreviewCubit` + freezed state.
  - States: `opening` · `image(bytes)` · `pdf(bytes, page, pages)` · `cannotShow` ·
    `failure(retryable)` · `offline`, plus `captured: bool` from `ScreenPrivacy.captured`.
  - `open(type)`.
  - `pageChanged(page, pages)`.
  - On `close()`: drop the bytes (FR-022) and disable privacy.
  - Test: `test/features/documents/presentation/bloc/document_preview_cubit_test.dart` (each
    state; unknown kind → `cannotShow`; captured true/false; close → `disable` called).

- [X] T057 [US6] Build the preview page and chrome in `lib/features/documents/presentation/`.
  - Widgets:
    - `widgets/document_preview_bar.dart`: close at the start, name + type centred (LTR isolate,
      ellipsis), delete at the end;
    - `widgets/document_preview_footer.dart`: type · date, Replace;
    - `widgets/pdf_page_pill.dart`.
  - `pages/document_preview_page.dart`:
    - enables `ScreenPrivacy` in `initState` and disables in `dispose`;
    - images: `Image.memory` in `InteractiveViewer` on the ink backdrop, fitted to width;
    - PDFs: `pdfx` `PdfViewPinch`/`PdfView` from `PdfDocument.openData(bytes)`, vertical, with
      the pill;
    - D.17 (shimmer), D.18 (with Try again unless `cannotShow`), D.19;
    - while `captured`, the content is replaced by a plain cover.
  - **Check pdfx's Android cache file** (R9): open a PDF in a debug run and list the app's cache
    directory. If pdfx writes a copy, delete it on close (`PdfDocument.close()` plus a cleanup in
    `FilePreparer`'s temp helper). Record the finding in research R9 and in this task's notes.
  - Tests: `document_preview_page_test.dart` (PTS; each state; the pill updates; privacy
    enable/disable called; captured hides content); the PDF view behind a seam so tests don't need
    the platform renderer.

- [X] T058 [US6] Add the route and actions.
  - `/documents/:type` in `documents_routes.dart`: a root full-screen dialog; an unknown `:type`
    → redirect to `/documents`.
  - Builder: `DocumentPreviewCubit..open(type)`.
  - A row tap on D.1 → push it.
  - Replace → pop, then `UploadFlowCubit.skipReplace(type)` → D.3 (no D.9).
  - Delete → D.8 (T061).
  - Register the cubit in DI.
  - Test: extend `documents_routes_test.dart` (open, close → D.1, `/documents/foo` → `/documents`,
    Replace → D.3 with no D.9).

- Phase 10 notes (2026-11-26):
  - **Screen privacy (T054):**
    - `ScreenPrivacy` and `MethodChannelScreenPrivacy` (`apply_uni/screen_privacy`), reference-counted. A missing
      plugin or a platform error never throws.
    - Registered in core DI.
    - Android: `MainActivity.kt` sets and clears `FLAG_SECURE` on the UI thread. The dev x64 debug APK builds.
    - iOS: `AppDelegate.swift` adds a cover on `willResignActive`, using the hard-coded `AppColors.ghost` RGB, and
      sends `captureChanged`. **Unverified: no iOS toolchain here.**
  - **Content (T055, PROVISIONAL R9):**
    - `getContent(type)` gets the bytes of `Documents/file?type=`.
    - `fetchContent` reads the kind from the bytes; anything that isn't a PDF, JPG or PNG is `unknown`, including
      empty bytes and HEIC.
    - `GetDocumentContentUseCase` takes a `DocumentType`.
    - The tests use hand-made bytes; the fixtures README lists them as PROVISIONAL.
  - **Cubit (T056):**
    - `DocumentPreviewCubit` **owns screen privacy** (a deviation from T057's text and R10, recorded there): it
      enables privacy before fetching and disables it once on close.
    - States: `opening`, `image`, `pdf(page, pages; pages == 0 hides the pill)`, `cannotShow`,
      `failure(retryable)`, `offline`. Every state carries `captured`.
    - A 404 or any other failure gives D.18 with Try again; a 401 is left to the session handler.
    - `contentUnreadable()` handles a damaged file.
    - No state's `toString` prints bytes.
  - **Page and chrome (T057):**
    - Widgets: `DocumentPreviewPage`, `DocumentPreviewBar`, `DocumentPreviewFooter`, `PdfPagePill`,
      `DocumentPreviewLoading` (D.17), `DocumentPreviewMessage` (D.18 and D.19), `ImagePreviewView` and
      `PdfPreviewView`.
    - Images show in an `InteractiveViewer` with `BoxFit.contain`, not fit to width, so a tall photo fits the
      screen.
    - PDFs use pdfx `PdfViewPinch` behind the `PdfPreviewBuilder` seam. That viewer is checked on a device
      only, in T071.
    - `documentMeta()` moved to `widgets/document_meta.dart`, so D.1 and the footer share it.
    - pdfx finding: see research R9. On Android our own copy is deleted on close. A copy that can't be
      written fails to D.18 (lead's correction: the agent's fallback to `openData` would leave pdfx's copy).
  - **Route (T058):**
    - `/documents/:type` is a full-screen dialog; an unknown type redirects to `/documents`.
    - Its builder provides the preview cubit and `DocumentsSummaryCubit`, which gives the name and date and works
      on a cold link.
    - A stored row on D.1 opens it, guarded against double taps.
    - Replace pops with `DocumentPreviewResult.replace`, and D.1 calls `skipReplace`, which goes to D.3 with no
      D.9.
    - Replace shows only on a preview D.1 pushed, and not while that type is uploading. A cold link has none.
    - Delete is absent (`TODO(T061)`).
    - The cubit is a DI factory.
  - **Frame calls for T072:**
    - D.18 uses `circleAlert`, D.19 `cloudOff`, and D.18 without Try again `file`. The frame's file-with-x is not
      in the icon set.
    - D.18 and D.19 are `AppEmptyState` with a primary button, as on D.12.
    - The pill is navy, because the frame's light purple has no token.
    - PDF pages have no shadow, because there is no elevation token.
    - "Pinch to zoom" is text only.
    - Replace is on both types, where the frame's D.16 attachment has none.
    - D.17's footer has no size, which the server doesn't send.
    - D.19's offline bar is static.
  - **Full checks:** analyze, format and tokens are clean; 8722 tests and 10 goldens pass.
  - **Not done yet (T071, QS 7, blocked until the download exists):**
    - A PNG, a JPG and a PDF open; pinch zoom works; the pill works.
    - Android: the screenshot is blocked and the recents thumbnail is blank.
    - iOS: the cover shows in the app switcher, and the content hides while the screen is recorded.
    - No PDF copy is left in `cache` or `code_cache` after closing (research R9).

**Checkpoint**: US6 passes with fakes; QS 7 is **blocked** until the download exists (recorded in
T071). The PROVISIONAL list is in `test/fixtures/api/documents/README.md`.

---

## Phase 11: User Story 7 — Delete a document (Priority: P2, waits for the endpoint)

**Goal**: delete from a row or the preview after D.8. It leaves the list on success; it stays with
an error on failure; it is disabled offline. The data layer waits for the backend's endpoint
(R15).

**Independent Test** (fakes until the endpoint exists): delete the attachment → confirm → it
leaves the list. Cancel → nothing changes. A failure → the row stays and the error snackbar shows.

- [X] T059 [P] [US7] Add `DeleteDocumentUseCase(type)` in
  `lib/features/documents/domain/usecases/delete_document_usecase.dart`, over the contract from
  T013.
  - Test: `delete_document_usecase_test.dart`.

- [X] T060 [P] [US7] Add `DeleteDocumentSheet` in
  `lib/features/documents/presentation/widgets/delete_document_sheet.dart`: D.8 over
  `AppConfirmSheet`, naming the file as an LTR isolate.
  - Test: PTS, with a long name.

- [X] T061 [US7] Add the delete flow.
  - `DocumentsCubit.delete(type)`: `deleting(type)` → success → reload, or → `deleteFailed`
    (localized snackbar; the row stays). Offline → the offline message, with no call.
  - The trash on a row and the preview's delete both open D.8 first. Confirming from the preview
    closes the preview after success.
  - Test: extend `documents_cubit_test.dart` and `documents_page_test.dart`, and add a preview
    route test (confirm → gone; cancel → no call; failure → stays + snackbar; offline → no call).

- [X] T062 [US7] **Blocked until the backend's delete endpoint is on dev.** Build the data layer
  then:
  1. Ask Maro to approve the capture: the account and a maximum number of deletes.
  2. Capture success, an empty slot, an unknown type value and no token. For "another account's",
     follow the contract the endpoint shows.
  3. Add the redacted fixtures under `test/fixtures/api/documents/delete_*.json` and their README
     rows.
  4. Add `ApiEndpoints.documentsDelete…`, `DocumentsRemoteDataSource.delete` and
     `DocumentsRepositoryImpl.deleteDocument` (reload after success).
  5. Update API "Delete" and R15.
  - Tests: the data source and repository against the new fixtures.
  - Until this is done, 007 can't be released (CLAUDE.md §15).
  - *Note 2026-11-29 (dependencies cleared): the endpoint is on dev since 2026-11-27 (`DELETE
    Documents/{id}`, by file id) and Maro approved the captures; they exist
    (`~/Projects/apply_uni/api-captures/2026-11-27/` and `2026-11-29/`, research R1a). Steps 1 and 2
    are done; steps 3 to 5 are **Phase 14, T074 (fixtures `delete_*`), T075 (`documentsDelete(id)`),
    T080 (data source) and T081 (repository; a 404 is "already gone")**. This box stays unticked until
    the lead ticks it when that code lands.*

- Phase 11 notes (2026-11-26):
  - **Endpoint check:** the dev Swagger was read on 2026-11-26 and lists only `Documents/upload` and
    `Documents/mine`, so T062 stays blocked. `DocumentsRepositoryImpl.deleteDocument` keeps its `TODO(T062)` stub,
    which returns `UnknownFailure`: **in the dev build, every delete ends in "Couldn't delete this document"**. That
    is expected until T062, not a bug.
  - **Use case and contract (T059):** `DeleteDocumentUseCase` takes a `DocumentType` and is a DI lazy singleton.
    The repository contract now says that on success the file leaves the session's copy and `statusChanges` emits
    the status without it (T062 implements this); a failure changes nothing.
  - **D.8 (T060):** `showDeleteDocumentSheet(name:)` over `showAppConfirmSheet`, with `trash2`. The LTR-isolated
    name is the bold first line of the body, through the existing `emphasis`; `AppConfirmSheet` is unchanged. The
    type's label replaces the name when it is unknown.
  - **Flow (T061), with deviations from the task text:**
    - `DocumentsCubit.delete(type)` and `DocumentPreviewCubit.delete()` return a one-shot `DeleteOutcome`
      (`deleted`, `ignored`, `failed`, `offline`, `signedOut`), like `retryUpload`'s bool. data-model's transient
      `deleting(type)` is `DocumentsLoaded.deleting` (a set; every preview state has a `deleting` flag), and
      `deleteFailed` is the `failed` outcome.
    - **Success makes no reload of its own** (lead's decision, instead of "success → reload"): the repository's
      `statusChanges` is the single source of the new list, for D.1, the Profile row, Review and the preview path
      alike. A cubit reload would be a second `Documents/mine` call after T062's.
    - The `deleting` set and flag live in cubit fields, so a status, a refresh or a recording arriving during a
      request keeps the trash disabled. A second tap sends nothing (`ignored`). After `deleted` the preview cubit
      emits nothing more.
    - D.1 and the preview each own their flow (trash → D.8 → delete → snackbar); `DocumentsPage.onDelete` is gone.
      `failed` shows `documentsDeleteFailed`; `offline` shows the neutral offline note; `signedOut` and `ignored`
      say nothing. Each step checks `context.mounted`.
    - D.1's trash is drawn on every stored row, disabled while offline, while that slot is deleting, and while a
      replacement for it uploads (a failed or cancelled job doesn't count).
    - The preview's trash: an offline tap shows the offline note without D.8. The trash and Replace are disabled
      while deleting. Success pops with `DocumentPreviewResult.deleted`; D.1 does nothing more.
    - The route's `extra` is now `DocumentPreviewOptions(slotIdle)` (`app/router/document_preview_options.dart`).
      With a replacement uploading there is no Replace and the trash is disabled. A cold link has neither Replace
      nor trash.
  - **Frame calls for T072:**
    - The preview's trash is drawn in every state (D.15–D.19 all draw it), and stays enabled offline; a tap gives
      the offline note. D.1's trash is disabled offline.
    - D.8's gap between the name and the body is a line break, about 11 pt tighter than the frame.
  - **Goldens:** none changed; no golden renders D.1's rows or the preview bar.
  - **Full checks:** analyze, format and tokens are clean; 8793 tests (+71) and 10 goldens pass.

**Checkpoint**: US7 passes with fakes; QS 8 is blocked until T062.

---

## Phase 12: User Story 9 — Guests (Priority: P3)

**Goal**: guests see G.5 on Applications and G.7 (no documents row) on Profile. Deep links to an
application or My documents ask them to sign in, then open for the new account.

**Independent Test**: as a guest → Applications: G.5. Profile: G.7, with no documents row.
`/applications/25` → Sign in → MA.2 (or MA.7). `/documents` → Sign in → D.1.

  - *Done 2026-11-30: steps 3 to 5 landed with Phase 14 (T074, T075, T079–T081); the delete uses
    `DELETE Documents/{id}` on dev. The device check is T096 (QS 8).*
- [X] T063 [US9] Add the guest and deep-link tests. Change code only if a test fails.
  - Test: `test/app/router/spec007_guest_routing_test.dart`:
    - guest Applications → G.5, and signing in from it → MA.1;
    - guest Profile → `GuestProfilePage` with no `DocumentsEntryRow`;
    - guest `/applications/25` → sign in with `from` → `/applications/25`;
    - guest `/documents` → sign in → D.1;
    - guest `/documents/passport` → sign in → the preview;
    - `isValidReturnPath` accepts all three.

- [X] T064 [US9] Test session expiry and a switch of account across the two features (FR-027).
  - Expiry during an upload: the job stops, its temp file is deleted, and the spec 003 flow runs.
  - Sign-out → the lists and the store are cleared.
  - Signing in as another account → no previous applications, documents or uploads.
  - Test: `test/features/documents/session_cleanup_test.dart` (the real cleaner, fakes below it).

- Phase 12 notes (2026-11-26): tests only; no test found a bug, so no app code changed.
  - **Guests (T063):** `test/app/router/spec007_guest_routing_test.dart`, 11 tests on the real `AppRouter`,
    `AuthGuard`, Sign in page and `AuthBloc`, with mocked use cases.
    - Applications → G.5 → sign in → MA.1. Profile → G.7, with no documents row and no status request.
    - `/applications/25` → Sign in (`from`) → MA.2, or MA.7 when not found. `/documents` → D.1.
    - `/documents/passport` → the preview opened cold: no Replace, no trash; close → D.1.
    - `isValidReturnPath` is checked against the real route table. `/documents/foo` passes the path check (the
      pattern takes any type), and the route's redirect then lands on `/documents`. That is the intended behaviour.
  - **Session end (T064):** `test/features/documents/session_cleanup_test.dart`, 7 tests. Everything below the UI is
    real: the auth bloc and repository, `UserDataCleaner`, both repositories, `DocumentUploadStore`, the data
    sources, and the API stack with a scripted adapter, so a 401 goes through the real interceptors.
    - Expiry, from another request's 401 or from the upload's own: the upload is cancelled with no failed row, its
      temp file is deleted, the picker cache is wiped, and the spec 003 expiry path runs.
    - Sign-out clears the lists and the store.
    - Another account: late answers from the old session are dropped (generation counters), and nothing of the old
      account's applications, documents or uploads reaches the new one. The agent showed that removing those checks
      makes the tests fail.
    - Not covered by these tests: the real `FilePreparer` picker-cache wipe (a plugin call), and the spec 006 stores
      in the cleaner (already covered by their own tests).
  - **Full checks:** analyze, format and tokens are clean; 8811 tests (+18) and 10 goldens pass.
  - QS 9 and QS 10 on dev stay with T071's device run.

**Checkpoint**: US9 passes; QS 9 and QS 10 on dev.

---

## Phase 13: Polish & cross-cutting

- Phase 13 notes, T065–T070 (2026-11-26):
  - **Privacy (T065):** `no_pii_in_logs_test.dart` for documents (38 tests) and applications (30). Every captured
    reply goes through the real request log; every state, entity, job and outcome goes through `toString`; the real
    upload store logs only `"<type> upload failed: <reason>"`. **Two real leaks fixed:** `PickedFile.toString`
    printed the size, and `TooBig` (Equatable) printed the rejected size, which also reached the flow states. Both
    now print no size.
    One exception was left out of scope: a server failure's message can still appear in a freezed state's `toString`
    (e.g. `DocumentsFailure`). That is core behaviour shared by every feature, and nothing logs states.
  - **Dev previews (T066):** `/dev/applications` (15 entries, MA.1–MA.7) and `/dev/documents` (41 entries, D.1–D.19,
    D.8 and the delete states, the preview's trash and Replace rules, D.14's four Profile summaries, and Review's
    documents notice through the existing AP.9 entries). They are linked from the dev tools. They run the real
    cubits and pages over stubs, with nothing from get_it; the sample PNG and PDF are generated in code. D.6, D.7
    and D.9 open through a preview-only subclass of `UploadFlowCubit` with a `show(state)` method; every answer after
    that is the real cubit's. Prod imports nothing from `app/dev`.
  - **Routing (T067):** `spec007_routing_test.dart`, 8 tests, covering what the other route suites didn't:
    - the access of the four paths;
    - non-digit and ten-digit ids → MA.7 with no request; `/documents/foo` → `/documents`;
    - Profile → D.1 → preview → close → D.1 → back → Profile;
    - Review → My documents → back → Review checks again (`refresh: true`). No router test covered this before.
  - **Docs (T068):** both design READMEs gain an "As built (spec 007)" section: a code map, the departures from the
    frames, and the privacy note. The documents README also drops lines the final design contradicts (5 MB, several
    attachments, a size on rows, a hidden row). The fixture READMEs are updated; there are no delete fixtures yet
    (T062). Spec 006's contracts get dated notes: AP.13 opens MA.1, Review has a documents step, and the "Required
    documents missing" 400 and `AppBanner.warning` are recorded. `docs/design/apply/README.md`'s AP.13 line no longer
    says "placeholder". (The agent made that last edit outside its brief; the lead kept it, since it is accurate.)
  - **Strings (T069):** 007 adds **115 ARB keys** (23 `applications*`, 88 `documents*`, 4 `applyDocuments*`), counted
    against `3be49cf`, the tip of 006. `strings-for-review.md` lists 44 no-frame keys and 8 changed ones; the other 63
    come from the frames. The Arabic of those 63 is for Maro's review (T072).
  - **Coverage (T070):** `check_coverage` passes app-wide (domain + data 97.5 %, blocs 99.6 %). By feature, leaving out
    generated files:
    - applications: domain + data 99.1 %, blocs 100 %;
    - documents: domain + data 93.5 %, blocs 100 %;
    - apply: domain + data 98.5 %, blocs 99.5 %.
  - **Full checks:** analyze, format and tokens are clean; 9033 tests and 10 goldens pass.

- [X] T065 [P] Privacy (FR-030, R16, SC-008). Run every applications and documents state, entity
  and job through `toString`, and every reply and multipart body through `Redactor`/`AppLogger`.
  No file name, `driveId`, bytes, size, programme or university name, name or phone survives.
  - Upload failures are logged as `"<Type> upload failed: <reason>"` only.
  - Test: `test/features/documents/no_pii_in_logs_test.dart` and
    `test/features/applications/no_pii_in_logs_test.dart`.

- [X] T066 [P] Add dev previews of every state for Maro's review:
  - MA.1–MA.7;
  - D.1–D.19;
  - Review's documents notice;
  - D.5's X, D.9's attachment wording, D.2's "Uploading…" and D.18 without Try again.
  - Put them in `lib/app/dev/applications/` and `lib/app/dev/documents/`, with pages
    `applications_preview_page.dart` and `documents_preview_page.dart` at `/dev/applications` and
    `/dev/documents`, linked from `lib/app/dev/dev_tools_page.dart`, in the pattern of 006's
    previews.
  - Each preview runs the real cubits over stubs, with nothing from get_it.
  - Test: extend `test/app/dev/previews_smoke_test.dart`.

- [X] T067 [P] Add the router flows from RT §1 in one suite:
  `test/app/router/spec007_routing_test.dart`.
  - Access of the four paths.
  - The non-digit id → MA.7.
  - Unknown preview type → `/documents`.
  - Profile → D.1 → preview → close → D.1 → back → Profile.
  - Review → My documents → back → Review rechecked.

- [X] T068 [P] Update the docs:
  - `docs/design/applications/README.md` and `docs/design/documents/README.md`: the code map;
    "one file per type"; 15 MB; no size; no switch hides the row; the departures from the frames
    (plan Complexity Tracking);
  - the fixture READMEs;
  - `specs/006-apply-saved-compare/contracts/` (a note that AP.13 now opens MA.1, and the
    documents step on Review).

- [X] T069 Finish `specs/007-my-applications-documents/strings-for-review.md` with every no-frame
  string (key, EN, AR, where), and count the keys added by 007.

- [X] T070 Check coverage: run `fvm flutter test --coverage`, then `fvm dart run
  tool/check_coverage.dart`.
  - Gate: domain + data ≥ 80 % and blocs/cubits ≥ 80 % for `features/applications` and
    `features/documents`, and still met for `features/apply`.
  - Run the goldens too (`--tags golden`).

- [X] T071 Run the device checks on the Android emulator: QS 1–11, EN and AR, text scale 1.3, and
  the 360 × 640 AVD.
  - **Before any request, ask Maro** for the account (his or a new throwaway) and the maximum
    number of uploads, sends and deletes.
  - Use masked UI dumps where the email, name or phone shows (memory: device checks without
    exposing PII). Specimen files only.
  - Record the results in `quickstart.md`. Record QS 7 (preview) and QS 8 (delete) as **blocked**
    until their endpoints exist, and the iOS parts (QS 5, QS 7's iOS lines) as open (no simulator
    on Linux).
  - Close the emulator when done.
  - Afterwards, tell Maro that spec 006's remaining checks (its T084 rerun) can run.
  - **Partial run, 2026-11-25** (after Phase 6; dev server; throwaway #20 created in the app with Maro's
    approval; 11 of the 12 approved uploads used, 0 sends, 0 deletes; x64 profile APK, plus one debug run
    for QS 11; Medium_Phone_API_37.0; Profile checked by masked dumps only):
    - **QS 2:** `/applications/abc` → MA.7 → "Go to Applications" → MA.3. `/applications/99999999` was not
      opened (only the throwaways' own ids may be probed, and #20 has no applications).
    - **QS 3:** the Profile row reads "Nothing uploaded yet", then "Passport · Attachment". D.10 covers the
      tab bar. D.13 offline shows Connect, Try again, and Upload disabled.
    - **QS 4 passes:**
      - Refused, with no upload: a text file named `.pdf` → D.6 "type not supported". The `.txt` is
        hidden by the picker's filter. The 15.5 MB PDF → D.6 "… is 15.5 MB".
      - A camera passport → `passport-2026-11-25.jpg` (about 33 KB).
      - An 11 MB library photo → about 3.18 MB, the ladder's first step.
      - Files PDFs upload as they are.
      - No permission prompt for the camera or the photos.
      - Replace: D.9 → Replace → the new row shows under the old one, and the old one is gone when the
        upload is done. D.9 → Keep sends nothing.
      - During an upload, D.2 shows that type as "Uploading…" and disabled.
      - Cancel removes the row and keeps the old file.
      - Switching tabs mid-upload and coming back keeps the row and its progress.
      - D.5 Retry works. A Retry while offline shows the "You're offline" snackbar. D.5's X drops the row.
      - TalkBack label: "Uploading … 65 percent".
    - **QS 4 findings (all resolved 2026-11-25; Maro's calls):**
      - **Connection lost mid-upload → wrong D.5 line. Fixed in core.** Airplane mode mid-upload, and the app
        backgrounded for 10 s on a throttled link, both failed with the server line ("Couldn't
        upload…"), where the network line was expected. Log: "attachment upload failed: server". The
        likely cause: dio reports a dropped socket as `DioExceptionType.unknown` (a `SocketException` or
        `HttpException` in `error`). `mapDioException` turns that into `UnknownException`, and
        `uploadAttemptOf` maps that to `server`. Retry works.
        - Confirmed in dio 5.11.1's IO adapter. `mapDioException` now maps `unknown` with a `SocketException`
          or `HttpException` to `NetworkException`, for every endpoint. A `FileSystemException` and other
          errors stay unknown.
        - Sentry: such a drop is now reported at warning level, the same as offline.
        - Tests: the interceptor, the reporting, and the upload end to end.
        - Rechecked on dev with throwaway #21: airplane mode mid-upload gave "Upload failed. Check your
          connection.", and the log reads `<-- ERROR unknown` then "passport upload failed: network".
          Retry then uploaded.
      - **Android Photo Picker names (FR-015a). Changed.** The system Photo Picker hands the app media-id
        names (`46.jpg`), not the photo's own name, and iOS's image_picker gives generated names too.
        - Maro: library photos are named like camera photos. FR-015a and its clarification, plan,
          research and QS 4 are amended.
        - `cameraName` → `photoName(…, extension:)`: `.png` for a PNG sent as it is, `.jpg` otherwise.
          Files keep their own names.
        - Rechecked on dev: a library photo as Attachment → `attachment-2026-11-25.jpg`, and a Files PDF
          kept its name.
      - **Minor, closed as dev-only (Maro):** system back on `/documents`, when it is opened as a root
        (the dev tools' "Open location"), leaves the app and cancels a running upload. It is pushed
        from Profile in the app, so students don't hit this.
    - **After the fixes:**
      - analyze, format and tokens are clean; 8474 tests and 10 goldens pass.
      - Recheck account: throwaway #21, created in the app with Maro's approval (up to 4 uploads;
        used 3, 0 sends, 0 deletes). Its credentials were shredded, and the app's debug output held no
        personal data.
    - **Deferred to the full T071 run (Maro):** QS 1, QS 9, the 360 × 640 AVD, and EN at 1.3 for the
      sheets.
    - **QS 10:** "Simulate session expiry" during an upload → Sign in with "Your session has expired".
      After signing in again, no job is left (the app had restarted before D.1 was looked at).
    - **QS 11 passes:**
      - Profile run: the app logged only "Starting the dev flavor" and "attachment upload failed: server".
      - Debug run with `ENABLE_LOGGING`: `Documents/mine` and the upload reply show `fileName` and
        `driveId` as `[REDACTED]`, and the upload body as `<multipart: 1 fields, 1 files>`.
      - No name, phone, email, token, GUID or file name in the app's output. Only adbd's own `input
        text` lines carried the typed values, and that log was shredded.
    - **AR + text scale 1.3:**
      - D.1, D.2, D.3, D.4 and D.9 were checked in Arabic. The percent stays left to right ("جارٍ
        الرفع… 14%"), and the chevrons and rows mirror.
      - TalkBack: "جارٍ رفع … ، 14 بالمئة".
      - D.1 in Arabic at 1.3 shows no overflow.
    - **Still to run:** QS 1, QS 6 (US10 isn't built yet), QS 9, the 360 × 640 AVD, and EN at 1.3 for the
      upload sheets. QS 7 and QS 8 are blocked on the backend. QS 5 is iOS only.
    - The emulator is closed, its font scale and network are restored, the app's data is cleared, and the
      specimen files and credentials are deleted.

  - **Full run, 2026-11-26** (dev server; throwaway #22, created in the app with Maro's approval: up to 8 uploads, 2
    sends, 0 deletes; used 3 uploads, 1 send, 0 deletes; x64 profile APK; Medium_Phone_API_37.0, with 360 × 640 as
    `wm size 720x1280` at density 320; masked dumps wherever the account's details show). Results per QS are in
    quickstart.md "Results".
    - **QS 9:** a guest sees G.5 on Applications and G.7 with no documents row. `/documents` as a guest → Sign in →
      Create account → D.10.
    - **QS 1:** MA.3 → Explore → the application flow. After the send: AP.13 → "Go to Applications" → the new card,
      with field · level. MA.2 → U.7. Offline over a loaded list the cards stay. A cold start offline gives MA.6, and
      Try again loads the list.
    - **QS 6:** Review's notice names both documents and Send is disabled → "Go to My documents" → passport and
      attachment uploaded → back → the notice is gone and Send is enabled. Offline, Review shows no notice and Send
      shows AP.12. Sent once (application created on dev).
    - **D.8 (QS 8's screen only):** Cancel sends nothing. Delete ends in "Couldn't delete this document. Try again."
      (T062's stub; no request).
    - **QS 10:** the session expired during a throttled replacement upload → Sign in with the expired message. After
      signing in again there is no upload row and the old attachment is kept.
    - **360 × 640, text scale 1.3:** D.1, D.2, D.9, D.3, MA.1 and MA.2 in English, and MA.1, MA.2, D.1 and D.8 in
      Arabic. No overflow; names stay left to right and end in an ellipsis. The tab bar cuts "Applications" at 1.3,
      which is spec 002's tab bar, not 007.
    - **QS 11:** the app's output held only "Starting the dev flavor" and "Past applications failed: NetworkException".
    - **R9 cache check: pass** (2026-11-26, debug build, `/dev/documents` with its generated files, no server). D.15's
      PNG and D.16's PDF render on Android (two pages, the "1 / 2" pill). While the PDF is open the only copy is our
      own `code_cache/document_preview/preview_….pdf`. After closing, that folder is empty and pdfx left no `.pdf` in
      `cache`. For T072: the standalone preview entries pass no file name, so their bar shows only the type; opened
      from the D.1 entry, the name shows.
    - The emulator is closed, with its size, density, font scale and network restored. The app's data is cleared, the
      specimen files are removed, and the credentials and the raw log are shredded.
  - *Notes (2026-11-27, second run)*: Maro approved throwaway #23 for this run (up to 2 uploads, 1 send, 0 deletes,
    and the GET to the PROVISIONAL path). It used 2 uploads, 1 send, 0 deletes and 1 GET. Profile build on the emulator,
    created in the app through onboarding's Create account.
    - **006's apply check with the documents step: pass.** Programme → one university → form → Review shows the
      notice and a disabled Send → Go to My documents → passport JPG and transcript PDF uploaded → back → notice gone
      → Send → AP.13 → Go to Applications → the new card, "1 sent".
    - **QS 7's Android privacy lines: pass.** Opening the passport from D.1 sent the one GET; the server has no
      download yet, so the preview showed D.18 with Try again. With the preview open the window carries `SECURE`,
      `screencap` returns an all-black image, and the recents thumbnail is black. After closing, D.1's window no
      longer carries `SECURE`. The screen under the flag was D.18, since there is no download yet; the flag is set
      when the preview opens, before the fetch, so the result holds for a shown file too.
    - The emulator is closed, the app's data is cleared, the specimen files are removed and the credentials are
      shredded. No device setting was changed.
    - **Still open:**
      - QS 7's content (zoom, the page pill, D.19 offline) on the real server: blocked until the download exists
        (T055 recapture).
      - QS 8's delete: blocked by T062.
      - iOS, with no simulator on Linux: QS 5 and D.7, `canLaunchUrl('app-settings:')`, `ScreenPrivacy`'s Swift code
        (never compiled or run), and QS 7's iOS lines.

- [X] T072 Maro reviews the Claude-drawn MA and D frames, the token-drawn parts and
  `strings-for-review.md` on the emulator, using T066's previews and the real screens. Include
  the calls listed in contracts/shared-components.md, "For Maro's frame review". Apply his
  changes.
  - *Notes (2026-11-27)*: Maro approved the frames as built ("approve using these frames"), with the calls in
    contracts/shared-components.md and the 115 strings in `strings-for-review.md`. No changes requested.

- [X] T073 At the PR:
  - CLAUDE.md §15 row 007 → 🟡, with what it waits on: T071's blocked and iOS parts, T072, and
    the release blockers — the download (T055 recapture), the delete (T062), the documents on
    prod, and 006's prod contract. This is a status-only edit, so ask Maro first, then sync the
    constitution.
  - Open the PR into `dev`, rebased onto `dev` once PR #7 (006) merges. Include:
    - the spec link;
    - what changed;
    - EN + AR screenshots from the dev previews (no personal data);
    - test notes;
    - the release blockers.
  - **No Claude signature line** in the PR body.
  - ✅ only once the blockers clear and Maro approves.
  - *Notes (2026-11-27)*: Maro: "do T073". CLAUDE.md §15 row 007 → 🟡 with what it waits on (status only, stays
    v1.16); the constitution's 007 blocker line is synced (1.16.2). No rebase was needed: PR #7 merged into `dev`
    as a merge commit whose tree equals `3be49cf`, 007's base, and the branch merges cleanly. PR #8 opened into
    `dev` (https://github.com/MarioOsama/ApplyUni/pull/8), with no Claude signature line. Its 14 screenshots (MA.1,
    MA.2, D.1, D.2, D.5, D.8, D.16; EN and AR) are from the dev previews, on the `pr-assets` branch. Checks before the
    PR: analyze, format and tokens clean; 9033 tests and 10 goldens pass; coverage: domain + data 97.5 %, blocs
    99.6 %.

---

## Phase 14: Up to 10 attachments, the real delete and download (2026-11-29)

**Why**: on 2026-11-27 and 2026-11-29 the dev server changed (research R1a, R2 "2026-11-29"; API
contract): `Documents/mine` and the upload reply list each type's `files` with an `id`, the
Attachment holds up to `maxAttachments` (10), `DELETE Documents/{id}` and `GET Documents/file/{id}`
exist. Maro decided (2026-11-29): **up to 10 attachments, the passport stays one file with Replace,
the limit state is token-drawn** (spec, session 2026-11-29; plan, Complexity Tracking). This phase
switches the code to the real contract and removes every PROVISIONAL mark. **It finishes the work of
T055 (recapture, by id) and T062 (the delete data layer)**: the lead ticks those two once the code
here lands (decisions: T062's boxes stay unticked until then).

**Ids**: they continue after T073. (The "T084" the Phase 7 notes mention is spec 006's iOS task, not
this phase's T084.)

**Rules**:
- The rules at the top of this file apply, with two changes. Rule 9: no real request except the
  device run (T096), after Maro approves the account and the counts; the delete and download
  captures of T062 and T055 already exist (2026-11-27 and 2026-11-29), so no capture request is
  needed. Rule 5: unchanged.
- **T078–T081 are one compile unit.** The status shape (passport and a list of attachments) and
  the job ids touch every call site, so implement T078 to T081 in order in one session and tick
  them together when the whole suite is green again. Every other task is green on its own.
- Page tests follow the PTS. New widgets and states also run in `en` and `ar` at 360 × 640, 1.3,
  with a 120-character file name, and with the maximum count (10 attachments).
- Never log, print or send to Sentry a file name, `driveId`, an id with a name, bytes, or the
  download's `Content-Disposition` header (R16).

**Independent Test** (fakes in the suite; the device run T096 on dev): the QS 3, 4, 7 and 8
rewrites in quickstart.md.

### Fixtures, constants, privacy, strings (all [P])

- [X] T074 [P] Rebuild `test/fixtures/api/documents/` from the captures (API "Fixtures" table; raw
  files in `~/Projects/apply_uni/api-captures/2026-11-27/` and `2026-11-29/`).
  - Add, in the existing envelope format (`status`, `headers`, `body`) with every `driveId` →
    `FAKE-DRIVE-ID-NN`: `mine_passport_only_200`, `mine_attachment_only_200`, `mine_complete_200`,
    `mine_ten_attachments_200`, `mine_ten_attachments_no_passport_200`, `mine_empty_200`
    (**PROVISIONAL, hand-derived**: no capture of an empty account in the new shape exists; say so in
    the README and recapture it in T096 if Maro approves a new throwaway's first `mine`),
    `upload_passport_200`, `upload_passport_replace_200` (same `id` as the first),
    `upload_attachment_200`, `upload_attachment_limit_400`, `delete_200`, `delete_passport_200`,
    `delete_not_found_404`, `delete_no_token_401`, `file_pdf_200`, `file_png_200`, `file_jpg_200`
    (status and headers only, including `content-disposition` with a specimen name, plus a note of
    byte count and magic), `file_not_found_404`, `file_no_token_401`.
  - Keep `mine_no_token_401`, `mine_prod_404` (hand-made, PROVISIONAL: prod), `upload_too_large_400`,
    `upload_bad_type_400`, `upload_no_token_401`.
  - Delete the old-shape bodies that the new files replace, `mine_unknown_kind_200.json` and
    `file_PROVISIONAL.md`.
  - Rewrite `test/fixtures/api/documents/README.md` (source dates, redactions, a row per file, what
    is PROVISIONAL, no `Data/file/*` fixtures because it is not used).
  - Add `test/features/documents/specimen_files.dart`: small in-memory PDF, PNG and JPG byte arrays
    for the download tests (never committed as files).
  - Update `test/features/documents/documents_fixtures.dart` (a helper for header-only fixtures) and
    `documents_fixtures_test.dart` (status, envelope, key fields; no `driveId` other than
    `FAKE-DRIVE-ID-NN` or null; ids are ints; `maxAttachments` is 10; the `Content-Disposition`
    value is a specimen name).

- [X] T075 [P] Endpoint constants in `lib/core/network/api_endpoints.dart`: replace the
  PROVISIONAL `documentsFile` with `documentsFile(int id)` (`/api/Documents/file/{id}`) and add
  `documentsDelete(int id)` (`/api/Documents/{id}`); drop the PROVISIONAL doc comment.
  - Test: `test/core/network/api_endpoints_test.dart`.

- [X] T076 [P] Privacy of the download's `Content-Disposition` (R16, FR-030).
  - `lib/core/network/interceptors/logging_interceptor.dart`: a bytes reply's headers are
    redacted (`content-disposition` is dropped; the body is never printed).
  - `lib/core/logging/redactor.dart`: `content-disposition` is a redacted header name.
  - `lib/core/logging/sentry_scrubber.dart`: remove it from breadcrumbs and request/response
    headers.
  - Tests: `test/core/network/logging_interceptor_test.dart`,
    `test/core/logging/redactor_test.dart`, `test/core/logging/sentry_scrubber_test.dart`, and
    `test/features/documents/no_pii_in_logs_test.dart` (replay `file_pdf_200.json`'s headers
    through the request log and Sentry: no file name survives; also every new fixture and state
    through `toString`).

- [X] T077 [P] Strings, EN and AR (strings-for-review.md, section "2026-11-29").
  - `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`: add the Attachments group label, the "{n} files"
    counter and "{count} of {max}" counter, D.2's limit note, D.5's limit reason, D.14's
    "Passport · {n} attachments"; change D.3's Attachment note (no "combine") and
    `documentsSummaryNoAttachment` ("No attachments"); remove `documentsReplaceAttachmentTitle`,
    `documentsReplaceAttachmentBody` and `documentsSummaryBoth`. ICU plurals: English `=1`/`other`,
    Arabic `zero`/`one`/`two`/`few`/`many`/`other`. Write a `@key` description for each (Western
    digits; `{max}` and `{count}` meanings). Run `fvm flutter gen-l10n`.
  - Fix the three removed keys' users in the same change only if it still compiles; otherwise leave
    the removals to T088 and T090 (the first tasks that stop using them), and note it.
  - Update `strings-for-review.md` with the real key names and the new key count (mark "for Maro's
    review" until T097).
  - Tests: `test/l10n/arb_parity_test.dart` and `no_break_separator_test.dart` (existing), plus a
    new `test/l10n/documents_plurals_test.dart`: every new plural renders in `en` and `ar` for 0,
    1, 2, 3, 10, 11 and 100, with Western digits.

### Domain and data (T078 to T081: one compile unit)

- [X] T078 Entities, and every call site.
  - `lib/features/documents/domain/entities/stored_document.dart`: add `id: int` (`toString` still
    prints no name).
  - `lib/features/documents/domain/entities/documents_status.dart`: `passport: StoredDocument?`,
    `attachments: List<StoredDocument>`, `maxAttachments: int`, `complete: bool`; `missing`
    (passport if none, attachment if the list is empty), `attachmentsFull`, and a way to find a file by
    id; keep `of(type)` only if still useful.
  - `lib/features/documents/domain/entities/upload_job.dart`: a job id; one job per file.
  - `lib/features/documents/domain/entities/upload_failure.dart`: add `attachmentLimit`.
  - `lib/features/documents/domain/entities/upload_start_result.dart`: add `limitReached`; `busy`
    is for the passport only.
  - Update every call site of `DocumentsStatus(` and `UploadJob(` in `lib` and `test`, including
    `lib/features/documents/data/models/documents_mine_model.dart`,
    `lib/features/apply/presentation/bloc/review_cubit.dart`,
    `lib/app/dev/apply/apply_preview_documents.dart`, `lib/app/dev/documents/documents_preview_samples.dart`,
    `lib/app/dev/documents/documents_preview_repository.dart`, `test/features/apply/apply_mocks.dart`,
    `test/features/apply/presentation/bloc/review_cubit_documents_test.dart`,
    `test/features/apply/presentation/pages/review_page_test.dart`,
    `test/app/router/apply_routes_test.dart`, and the documents tests that build a status.
  - Tests: `test/features/documents/domain/entities/documents_status_test.dart` (`missing`, `complete`,
    `attachmentsFull`, find by id, a default maximum),
    `documents_entities_privacy_test.dart` (no name or id-with-name in `toString`).

- [X] T079 DTOs and mappers (R2 "2026-11-29"; API).
  - `lib/features/documents/data/models/documents_mine_model.dart` (`maxAttachments`),
    `document_slot_model.dart` (`files`), new `document_file_model.dart` (`id`, `fileName`, `driveId`,
    `createdDate`), `uploaded_document_model.dart` (`files`, `failed`), each with `toEntity()`;
    regenerate with `fvm dart run build_runner build --delete-conflicting-outputs`.
  - Rules: `driveId` parsed, never mapped; unknown `type` skipped; an empty `fileName` skipped;
    `createdDate` read as the day it names; a missing `maxAttachments` is 10; kind from the name.
  - Test: `test/features/documents/data/models/documents_models_test.dart`, against the new
    fixtures (every `mine_*`, both uploads, the limit 400 is not a model; a name edited to `.txt`
    gives `FileKind.unknown`).

- [X] T080 Data source (upload, `mine`, download by id, delete by id).
  - `lib/features/documents/data/datasources/documents_remote_data_source.dart`: parse the new
    `mine` and upload replies (the upload reads `files[0]`; an empty `files` is a failure);
    `getContent(int id)` calls `ApiClient.getBytes` on `ApiEndpoints.documentsFile(id)` (no
    `query`, remove every `PROVISIONAL(R9)` comment); `delete(int id)` calls the `DELETE`.
  - Test: `test/features/documents/data/datasources/documents_remote_data_source_test.dart` over the
    fake adapter and the new fixtures (a download with the specimen bytes and the
    `content-disposition` header; 404; 401; delete 200, 404 and 401; the 400s; no file name or
    header in any log).

- [X] T081 Repository, contract and use cases (finishes T062's data layer).
  - `lib/features/documents/domain/repositories/documents_repository.dart` (`fetchContent(int id)`,
    `deleteDocument(int id)`, doc comments without PROVISIONAL or waiting text) and
    `lib/features/documents/data/repositories/documents_repository_impl.dart`:
    - the session copy holds the passport and the attachments;
    - delete 200: the file leaves the copy and `statusChanges` emits;
    - **delete 404: the file is already gone: refresh `mine` and return success** (no error);
    - download 404: refresh `mine`, return `ServerFailure(404)` (the preview shows D.18);
    - remove the `TODO(T062)` stub.
  - `lib/features/documents/domain/usecases/delete_document_usecase.dart` and
    `get_document_content_usecase.dart` take the file id.
  - Tests: `test/features/documents/data/repositories/documents_repository_impl_test.dart` (success
    and each failure: 401, offline, timeout, 404 for both calls), `domain/usecases/delete_document_usecase_test.dart`,
    `get_document_content_usecase_test.dart`, `watch_documents_status_usecase_test.dart`,
    `get_documents_status_usecase_test.dart`.

### Uploads per job and the limit

- [X] T082 Upload contract, use cases, error mapper and store: one job per file, the limit (R7, R7a).
  - `lib/features/documents/domain/repositories/document_uploads.dart`: jobs keyed by job id;
    `retry`, `cancel`, `dismiss` take the id.
  - `lib/features/documents/domain/usecases/start_upload_usecase.dart`, `retry_upload_usecase.dart`,
    `cancel_upload_usecase.dart`, `dismiss_upload_usecase.dart`, `watch_uploads_usecase.dart`,
    `upload_type_params.dart` (job-id params).
  - `lib/features/documents/data/document_upload_store.dart`: at most one passport job (a new
    passport replaces a failed one); any number of attachment jobs; **`start` returns
    `limitReached` when attachments listed + attachment jobs running (including failed jobs kept for
    Retry) >= the maximum**, re-checked inside the store; a done job reloads the status; on a 400
    for an attachment it refreshes `mine` and fails with `attachmentLimit` when the list is full,
    otherwise `server`; the limit message is never read.
  - **Check before an attachment Retry (Maro, 2026-11-29; FR-018d, R7a)**: a job records the ids of
    the attachments listed when it started (`attachmentIdsAtStart`, ids only); `retry(jobId)` for an
    attachment first reloads the status (`refresh: true`); if an attachment with the job's file name
    is listed whose id is not in that set, the job ends as done (temp file discarded, **no send**);
    if the reload fails, the job stays failed with its usual reason; passport retries send
    directly; no new screen. A job failed with `attachmentLimit` is not retried.
  - `lib/features/documents/data/upload_error_mapper.dart`: only the "too large" and "Type must be"
    matches stay; the limit 400 maps to a plain refusal that the store then resolves from the list.
  - Tests: `test/features/documents/data/document_upload_store_test.dart` (several attachment jobs
    at once; the 11th stopped before sending; a failed job counted; cancel and dismiss of one job
    leave the others and delete its temp file; the 400 → refresh → `attachmentLimit` or `server`;
    sign-out and expiry cancel all; **Retry after a lost reply: the file is listed with a new id →
    done, nothing sent; not listed → sent; same name but an id already in the start set → sent;
    the reload fails → stays failed; two retries at once act once; a passport retry sends
    directly**), `upload_error_mapper_test.dart`, the four use-case tests under
    `test/features/documents/domain/usecases/`, `test/features/documents/upload_flow_test.dart`,
    `session_cleanup_test.dart`.

- [X] T083 [P] Photo names against every document and running upload (FR-015a, clarified
  2026-11-29).
  - `lib/features/documents/data/file_preparer.dart` and
    `lib/features/documents/domain/usecases/pick_document_usecase.dart`: the names to avoid are
    every listed document's and every running job's; `-2`, `-3` … follow.
  - Tests: `test/features/documents/data/file_preparer_test.dart`,
    `domain/usecases/pick_document_usecase_test.dart` (two photos on one day; a listed
    `attachment-<date>.jpg`; a job still running).

### Cubits (after T078 to T082; the three are [P])

- [X] T084 [P] `DocumentsCubit` and `DocumentsSummaryCubit` (per file).
  - `lib/features/documents/presentation/bloc/documents_cubit.dart`, `documents_state.dart`,
    `delete_outcome.dart`: `loaded.deleting` is a set of file ids; `delete(id)` (a second tap is
    `ignored`; a repository success after a 404 is `deleted`); jobs come as a list; the group data
    (passport, attachments, counts) is derived for D.1.
  - `lib/features/documents/presentation/bloc/documents_summary_cubit.dart`,
    `documents_summary_state.dart`: the summary knows the passport and the attachment count.
  - `DocumentsCubit.retryUpload(jobId)` goes through the store's check before Retry (T082): a job
    ended as done shows no error and the list shows the file once; a limit-failed job is not
    retried (its row has no Retry).
  - Tests: `test/features/documents/presentation/bloc/documents_cubit_test.dart` (retry after a lost
    reply → one row, no second send; retry of a limit job ignored),
    `documents_summary_cubit_test.dart` (3 attachments, 1, 0, passport only, attachments only,
    neither; delete one among several; delete the passport; delete of a file already gone).

- [X] T085 [P] `UploadFlowCubit`: passport-only replace and the limit.
  - `lib/features/documents/presentation/bloc/upload_flow_cubit.dart`, `upload_flow_state.dart`:
    `typePicker` carries `disabled` (Passport while a passport job runs; Attachment only at the
    limit) and the maximum for the note; D.9 (`confirmReplace`) for the passport only; an attachment
    goes straight to the source; `limitReached` from `start` returns to D.2 (or shows D.5 through the
    job) without sending; no "Uploading…" for attachments.
  - Test: `test/features/documents/presentation/bloc/upload_flow_cubit_test.dart`.

- [X] T086 [P] `DocumentPreviewCubit`: open by file id.
  - `lib/features/documents/presentation/bloc/document_preview_cubit.dart`,
    `document_preview_state.dart`: `open(id)` resolves the file (the `StoredDocument` passed in,
    else the cached status refreshed once; not found → a not-found outcome for the route);
    download 404 → D.18 (not retryable); delete by id (404 = deleted); Replace allowed for the
    passport only.
  - Test: `test/features/documents/presentation/bloc/document_preview_cubit_test.dart` (image, pdf,
    cannot show, offline, 404, resolved from `extra`, resolved after a refresh, not found, delete
    ok/404/failed/offline, privacy enable and disable as before).

### Screens (D.1, D.2, D.3, D.5, D.9, D.14)

- [X] T087 D.1: groups, counters, per-file rows.
  - `lib/features/documents/presentation/widgets/document_group.dart`, `documents_list_view.dart`,
    `lib/features/documents/presentation/pages/documents_page.dart`: Passport group (counter
    "{count} of {max}" = "1 of 1") and **Attachments** group (counter "{n} files"), rows oldest first,
    a row per file, each trash per file id (the passport's disabled while its replacement uploads;
    an attachment's not affected by other uploads; offline disabled), upload rows inside their
    group after the listed files, groups with no file left out, same names kept as separate rows.
  - Tests: `test/features/documents/presentation/widgets/document_group_test.dart`,
    `pages/documents_page_test.dart` (PTS; 1, 3 and 10 attachments; passport only; attachments only;
    D.10 for none; EN and AR counters).

- [X] T088 [P] D.2's limit row, D.3's wording, D.9 for the passport only (token-drawn; FR-018, FR-018a/b).
  - `lib/features/documents/presentation/widgets/document_type_sheet.dart`: Attachment as an
    `AppPickerItem` with `enabled: false` and the limit note as `subLabel` when the state says so;
    Passport keeps "Uploading…" while its job runs.
  - `lib/features/documents/presentation/widgets/document_source_sheet.dart`: the new Attachment
    note (no "combine").
  - `lib/features/documents/presentation/widgets/replace_document_sheet.dart`: passport wording
    only; remove the attachment variant.
  - `lib/features/documents/presentation/widgets/upload_flow_listener.dart`: an attachment skips D.9.
  - Tests: `document_type_sheet_test.dart`, `document_source_sheet_test.dart`,
    `replace_document_sheet_test.dart`, `test/features/documents/upload_flow_test.dart` (PTS; EN and
    AR; 1.3; the disabled row is announced as disabled and says why).

- [X] T089 [P] D.5's limit reason and per-job rows.
  - `lib/features/documents/presentation/widgets/upload_row.dart`: a row per job id; the message
    for `attachmentLimit`, which has **the close X only and no Retry** (Maro, 2026-11-29); every
    other failed row keeps Retry and the X.
  - Test: `test/features/documents/presentation/widgets/upload_row_test.dart` (the limit row shows
    the reason and the X and **no Retry**; other failed rows still show Retry; PTS).

- [X] T090 [P] D.14's summary.
  - `lib/features/documents/presentation/widgets/documents_entry_row.dart`: "Passport · {n}
    attachments", "Passport missing", "No attachments", "Nothing uploaded yet"; none while unknown.
  - Test: `test/features/documents/presentation/widgets/documents_entry_row_test.dart`,
    `test/app/router/tab_root_page_test.dart` if it asserts the text.

### Preview route `/documents/:id` and guests

- [X] T091 Route, resolution and return paths (RT §1; R13).
  - `lib/app/router/app_routes.dart`: the preview pattern is `/documents/:id`;
    `documentPreviewPath(int id)`; the param name is an id (drop `documentTypeParam`).
  - `lib/app/router/documents_routes.dart`: redirect any `:id` that isn't `^[0-9]{1,9}$`
    (including `/documents/passport`) to `/documents`; build the preview with the id and the
    `StoredDocument` from `extra` when it is there; D.1's row pushes `/documents/<id>` with the file.
  - `lib/app/router/document_preview_options.dart`: whether a passport replacement is uploading.
  - `lib/app/router/route_access.dart`: `isValidReturnPath` accepts `/documents/<digits>`
    (check `accessOf`; the path stays account-only).
  - `lib/features/documents/presentation/pages/document_preview_page.dart`,
    `widgets/document_preview_bar.dart`, `widgets/document_preview_footer.dart`: the bar's trash
    is per file; Replace in the footer for the passport only; no cold-link variant; remove the
    PROVISIONAL doc comment on the page.
  - Tests (router tests that change, RT §1): `test/app/router/documents_routes_test.dart`,
    `spec007_routing_test.dart`, `spec007_guest_routing_test.dart`, `app_routes_test.dart`,
    `route_access_test.dart`, `auth_guard_test.dart` if it lists return paths;
    `test/features/documents/presentation/pages/document_preview_page_test.dart`,
    `widgets/document_preview_bar_test.dart`, `document_preview_footer_test.dart` (PTS).
  - The preview's content for an attachment among several is the right file: a test with three files.

### Dev previews, goldens, docs, checks

- [X] T092 Dev previews (`/dev/documents`, `/dev/apply` where it builds a status).
  - `lib/app/dev/documents/documents_preview_samples.dart`, `documents_preview_repository.dart`,
    `documents_preview_bytes.dart` (no PROVISIONAL text), `documents_preview_entries_lists.dart`,
    `documents_preview_entries_preview.dart`, `documents_preview_entries_sheets.dart`,
    `documents_preview_uploads.dart`, `documents_preview_stubs.dart`, `documents_preview_profile.dart`,
    `documents_preview_openings.dart`, `documents_preview_kinds.dart`, `lib/app/dev/apply/apply_preview_documents.dart`:
    - D.1 with three attachments, with ten (and the D.2 limit row), with the passport only, with
      attachments only;
    - D.2 with the limit; D.5 with the limit reason; D.14's four or five summaries;
    - the preview of an attachment (no Replace) and of the passport (Replace);
    - remove the "D.9 attachment" entry and the cold-link entries.
  - Test: `test/app/dev/documents_preview_tests.dart`, `previews_smoke_test.dart`.

- [X] T093 [P] Goldens for the new D.1 groups and the disabled D.2 row (EN, AR, 1.3).
  - `test/core/widgets/goldens/documents_groups_golden_test.dart` (D.1's two groups with counters)
    and `documents_type_sheet_golden_test.dart` (D.2 with the disabled Attachment row), tagged
    `golden`, using `golden_helpers.dart` and writing PNGs next to the existing ones under
    `test/core/widgets/goldens/goldens/`; `AppFileRow`'s goldens (`file_rows_{en,ar}.png`) are
    unchanged.
  - Run `fvm flutter test --tags golden --update-goldens` once, then without the flag.

- [X] T094 Update the docs to what was built.
  - `docs/design/documents/README.md` ("As built": the code map rows marked "to be updated by the
    code tasks", the rules, the departures, the privacy note); `contracts/shared-components.md`
    ("For Maro's frame review": counters, the limit state, Replace for the passport only, no
    cold link, D.3's note, and drop the 2026-11-29 supersede note's "to update" line);
    `strings-for-review.md` (the real keys; the count); `data-model.md` and
    `contracts/*.md` where the code differs from the plan (plan first, then the code, per CLAUDE.md §2.7).
  - Mark T055 and T062's notes "done in Phase 14" only when the lead ticks them.

- [X] T095 The five checks and the coverage gate.
  - `fvm flutter analyze --fatal-infos --fatal-warnings`; `fvm dart format --output=none
    --set-exit-if-changed lib test tool`; `fvm dart run tool/check_design_tokens.dart` (0
    violations); `fvm flutter test --exclude-tags golden`; `fvm flutter test --tags golden`;
    `fvm flutter test --coverage` then `fvm dart run tool/check_coverage.dart` (domain + data ≥ 80 %
    and blocs ≥ 80 % for `features/documents`, still met for `applications` and `apply`).
  - `grep -rn "PROVISIONAL(R9\|TODO(T062" lib test` finds nothing; no `documentsFile` use
    with a `type` query remains.

- [X] T096 Device run on the dev server: QS 3, 4, 7 and 8 (quickstart, the 2026-11-29 rewrites),
  EN then AR, text scale 1.0 and 1.3, plus the 360 × 640 AVD; QS 6 and 11 again for the new
  documents shape.
  - **Before any request, ask Maro** for a new throwaway (never keep credentials; memory:
    dev check test account) and the maximum counts (about 14 uploads, 0 sends, up to 4 deletes).
  - Specimen files only; masked UI dumps where the email shows (memory); close the emulator at the
    end.
  - Add a second session (another throwaway login or a script) for the "another phone" checks:
    the server's 400 at the limit, a file deleted elsewhere, and a file the server already holds
    when Retry is tapped (QS 4: one row, nothing sent twice).
  - Record the results in `quickstart.md` ("Results", dated), and recapture the empty `mine`
    fixture if Maro approves (T074).

  - *Done 2026-11-30 (throwaway #30; Maro: 14 uploads, 4 deletes, 1 send; used 14, 3, 1): results in
    quickstart.md (Results rows 3, 4, 6, 7, 8, 11). One bug found and fixed the same day: a download
    404 showed D.18 ("still saved"); it now closes the preview to the refreshed D.1 (decision 16). Not
    done: the 360 × 640 AVD (widget tests cover it) and the empty `mine` recapture (the account was never
    empty; `mine_empty_200.json` stays hand-derived, PROVISIONAL).*
- [X] T097 Maro reviews the new and changed frames and strings: D.1's groups and counters, D.2's
  disabled Attachment option and note and D.5's limit reason (**token-drawn**, approved to be drawn
  on 2026-11-29), D.3's new Attachment note, D.14's summaries, D.9 for the passport only, and
  `strings-for-review.md` (section "2026-11-29"), using T092's previews and the real screens.
  Apply his changes.
  - *Done 2026-12-01: Maro approved the new frames and strings with no changes (from the PR #8
    screenshots, the goldens and the T096 device captures).*

- [X] T098 At the PR (#8 already open).
  - Update the PR body (what changed, the new contract, the release blockers now: prod's
    `Documents/*`, 006's prod contract, iOS) and add EN + AR screenshots from the dev previews (no
    personal data): D.1 with several attachments, D.2 at the limit, D.5's limit reason, an
    attachment's preview, D.14. **No Claude signature line** in the PR body.
  - CLAUDE.md §15 row 007 and the blocker text: a status-only edit, **ask Maro first**, then sync the
    constitution (the lead does it; sub-agents never touch CLAUDE.md or `.specify/memory/constitution.md`).
  - Commits only when Maro asks.

  - *Done 2026-12-01: the branch pushed; PR #8's body rewritten (a Phase 14 section, the real delete and
    download, the T096 results, the release blockers now prod's `Documents/*` and 006's prod
    contract); 12 new screenshots on `pr-assets` (D.1's groups, D.2 at the limit, D.5's limit row,
    D.8, an attachment's PDF preview, D.14; EN and AR, from the dev previews); the checks rerun on
    `da7a90a` (9,396 tests including 18 goldens; coverage domain + data 97.6 %, blocs 99.6 %).
    CLAUDE.md §15's 007 line and blocker updated (status only, stays v1.16, approved by Maro); the
    constitution synced as 1.16.4.*

**Checkpoint**: up to 10 attachments, the real delete and download pass with fakes; QS 3, 4, 7 and 8
pass on dev (T096); prod's documents endpoints remain the release blocker.

---

## Dependencies & execution order

### Phases

- **Phase 1 (Setup)**: no dependency. T004 before anything that imports the packages (T039, T057).
- **Phase 2 (Foundational)**: after Phase 1. Blocks every story.
- **US1 (Phase 3)** → **US2 (Phase 4)**: the applications MVP (MA.2 opens from MA.1's cards).
- **US4 (Phase 5)**: after Phase 2; independent of US1/US2.
- **US5 (Phase 6)**: after US4 (D.1 shows the jobs).
- **US10 (Phase 7)**: after Phase 2 (T013's use case). The end-to-end check (QS 6) needs US4 + US5.
- **US3 (Phase 8)**: after US1 and T047.
- **US8 (Phase 9)**: after US5 (T039's `AccessDenied`, T042's state).
- **US6 (Phase 10)**: after US4. Replace needs US5.
- **US7 (Phase 11)**: after US4; the preview's delete needs US6. **T062 waits for the backend.**
  *(2026-11-29: the endpoint is on dev; T062's data layer is built in Phase 14.)*
- **US9 (Phase 12)**: after US2, US4 and US6 (the paths it tests).
- **Polish (Phase 13)**: after the stories it covers; T071 → T072 → T073.
- **Phase 14 (2026-11-29)**: after Phases 1 to 13. Order: T074, T075, T076 and T077 together
  (different files); then T078 → T079 → T080 → T081 as one compile unit; T082 after T081
  (and T083 beside it); the cubits T084, T085 and T086 together after T082; then T087 (after T084),
  T088 and T089 (after T085) and T090 (after T084) together, and T091 (after T086);
  T092 and T093 after the screens; T094, then T095 → T096 (needs Maro's approval) → T097 → T098.

### Within a story

Entities → data sources → repositories → use cases → stores → cubits → widgets / pages → routes
and slots → DI.

### Task-level ordering worth knowing

- T013 → T014/T015 → T016 → T033 (status before the list).
- T038 → T039 → T040 → T041 → T042 → T045/T046.
- T047 must land before T050 (the notifier).
- T011 before T043 and T052 (extended sheets).

## Parallel examples

- **Phase 1**: T002, T003 and T005 together; T001 and T004 alone (shared files).
- **Phase 2**: T006, T007, T008, T009, T010, T011 and T012 together (different files); then T013 →
  T014 → T015 → T016.
- **US1**: T019 first, then T020 → T021 → T022 → T023 → T024; T025 (the card) beside T020–T024.
- **US5**: T038 first; T043 and T044 beside T039–T041.
- **Across stories**: once Phase 2 ends, the applications stories (US1, US2, US3) and the
  documents stories (US4, US5) touch different features and can run side by side. US10 touches
  `features/apply/` only.
- **US6 / US7**: T054, T059 and T060 can run any time after Phase 2.

## Implementation strategy

### MVP: see my applications (US1 + US2)

Phases 1–4. Stop and check QS 1–2 on dev. This replaces the Applications placeholder and needs no
new endpoint beyond `Application/{id}`.

### Next increment (urgent): documents and the apply unblock (US4 + US5 + US10)

Phases 5–7. Today, spec 006 on dev can't send for a student without both documents. This increment
fixes that, and it is what spec 006's remaining checks wait on. If Maro prefers, run it **before**
the MVP: it doesn't depend on Phases 3–4.

### Incremental delivery

1. MVP (US1 + US2).
2. Documents + the apply step (US4, US5, US10).
3. US3 (after applying) and US8 (permissions).
4. US6 (preview, PROVISIONAL) and US7 (delete with fakes; T062 when the endpoint lands).
5. US9 (guests), polish, device checks, Maro's review, PR.

## Notes

- **Release blockers** (CLAUDE.md §15, as of 2026-11-25):
  - the documents download (US6, PROVISIONAL);
  - the delete endpoint (T062);
  - the documents endpoints on prod;
  - 006's application contract captured on prod.
  - *As of 2026-11-29: the download and the delete are delivered on dev and captured; what is left
    of them is switching the code (Phase 14). Still blocking: all `Documents/*` endpoints on prod,
    006's prod contract, the iOS runs, and Maro's review of the new token-drawn limit states
    (T097).* *2026-12-01: Phase 14 is done (T097 approved, T098 at the PR); still blocking: all
    `Documents/*` endpoints on prod, 006's prod contract and the iOS runs.*
  
  No switch hides My documents.
- **Real requests** happen only in T062 (a new approval) and T071 (a new approval). The
  2026-11-25 captures cover everything else. *2026-11-29: T062's captures are done; the only real
  requests left are the device run T096 (a new approval, a new throwaway).*
- **Commits**: only when Maro asks. Use Conventional Commits: `feat(applications): …`,
  `feat(documents): …`, `feat(apply): …`, `test(…)`, `docs(007): …`.
- **Who implements**: tasks are implemented by Sonnet 5.5 sub-agents at high effort; Claude plans,
  reviews and corrects (memory).
