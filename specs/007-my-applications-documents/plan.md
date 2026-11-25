# Implementation Plan: My Applications & My Documents

**Branch**: `007-my-applications-documents` | **Date**: 2026-11-25 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/007-my-applications-documents/spec.md`

## Summary

Signed-in students see the applications they sent (newest first, with details and a not-found
state) and manage their two documents, a **Passport** and an **Attachment**: upload from the
camera, photos or files (checked and reduced on the phone), see them, preview them, delete them.
Applying (spec 006) gains a documents step, because the server now refuses an application until
both documents are uploaded.

Approach:

- **Two new features**: `applications` (list, details; labels from the catalogue domain) and
  `documents` (status, upload store, picker/compressor, preview, delete). Neither imports the
  other; apply imports the documents domain for its documents step (research R5, R14).
- **Uploads live in `DocumentUploadStore`**, an app-lifetime lazy singleton with a stream (one job
  per type), read by route-scoped cubits, cleared through `UserDataCleaner`. Still two global
  blocs (R7).
- **On the phone**: content check by magic bytes; PDFs ≤ 15 MB as they are; images reduced under
  5 MB (never below 2200 px), HEIC/WebP → JPG; camera and photo-library photos named
  `{type}-{date}.jpg` (`.png` for a library PNG sent as it is; FR-015a amended 2026-11-25) (R6).
- **Preview** in memory: images in an `InteractiveViewer`, PDFs with `pdfx`; screenshots and
  recording blocked by own native code (R9, R10). **PROVISIONAL** until the backend's download
  exists.
- **Delete** UI and domain now; data layer once the backend's endpoint is captured (R15).
- **Routes**: `/applications/:id`, `/documents`, `/documents/:type`; Profile's row through a slot;
  a core notifier, fired by apply after a send, marks the applications list stale (R12, R13).

**Captured on 2026-11-25** on the dev server (research R1): 29 requests with two throwaway students
(Maro's approvals: "New throwaway, up to 12 uploads", "2nd throwaway + 1 send", "A sends 1, B reads
it"): 11 uploads, 2 sends (1 application created), no deletes. Redacted log:
`api-samples-2026-11-25.json`.

**Plan-time answers from Maro (2026-11-25)**, recorded in the spec (Session "plan"):

- the server keeps **one file per type**: build one Passport and one Attachment, replace with a
  sheet; ask the backend for many attachments;
- the server **refuses applications without both documents**: 007 adds a documents step to
  applying (User Story 10);
- **no download** exists: ask the backend; the preview is PROVISIONAL and blocks release;
- packages approved: `image_picker`, `file_picker`, `flutter_image_compress`, `pdfx`; screen
  privacy as own native code; no permission package.

**Baseline**: stacked on `006-apply-saved-compare` (PR #7, open); rebased onto `dev` once 006
merges; the PR targets `dev`.

**Spec 006 on dev today**: any student without both documents gets "couldn't send" (AP.11) when
applying, until 007's User Story 10 lands. 006's remaining checks (T084, iOS) wait for it (Maro,
2026-11-25).

## Technical Context

**Language/Version**: Dart 3.9.2, Flutter 3.35.5 (FVM)

**Primary Dependencies**: the approved set in `pubspec.yaml`, plus (Maro, 2026-11-25):
`image_picker ^1.2.2`, `file_picker ^11.0.3`, `flutter_image_compress ^2.5.1`, `pdfx ^2.11.0`
(Complexity Tracking). `url_launcher` (existing) opens iOS Settings. No permission package, no
`path_provider`.

**Storage**: none new. Uploads, lists and preview bytes in memory; picked files only in the
pickers' cache, deleted when their job ends.

**Testing**: `flutter_test`, `bloc_test`, `mocktail`; fixtures in
`test/fixtures/api/{applications,documents,apply}/`; goldens for `AppFileRow`.

**Target Platform**: Android and iOS phones (402 × 874 design; 360 × 640 checked).

**Project Type**: mobile app (Flutter), feature-first Clean Architecture.

**Performance Goals**: MA.1 in ≤ 3 s after the server's first reply (SC-001); camera photo to
listed passport < 1 min (SC-003); image reduction < 3 s for a 12 MP photo (native); uploads of up
to 15 MB complete on a 1 Mbps uplink (R8; send 300 s, receive 90 s, approved).

**Constraints**: CLAUDE.md v1.16 (constitution 1.16.1); no PII (file names, storage ids, names, phones) in logs or Sentry;
EN/AR RTL; text scale 1.3; nothing about a document left on the phone after its job or preview.

**Scale/Scope**: 7 MA frames, 19 D frames, 1 token-drawn notice, 1 sheet wording; 2 new features,
changes to apply, auth (Profile slot), router, core (network bytes, file row, screen privacy,
redactor); ~70 new strings.

## Constitution Check

*Gate: checked before Phase 0 and again after Phase 1 (this plan).*

**Scope & workflow**

- [x] Next spec in the roadmap (007, CLAUDE.md v1.16).
- [x] `spec.md` has no packages, classes or paths.
- [x] Nothing guessed: every used reply captured (R1); the download and the delete are
      **PROVISIONAL / waiting** (below), each a release blocker.
- [x] **Endpoints**: `Application/mine`, `Application/{id}`, `Documents/upload`, `Documents/mine`,
      the coming delete and the requested download (`Documents/file`, PROVISIONAL) are in §15 row
      007 (status-only edit, Maro, 2026-11-25); 005's catalogue reuse (`Universities`,
      `programs/{id}`) too.
- [x] Registration untouched.

**Stack & dependencies**

- [x] Pinned stack. Four packages added, each with Maro's approval (Complexity Tracking); none
      removed or swapped; `connectivity_plus`'s lower bound loosened to `^7.3.1` for `file_picker`
      (Maro, T004).
- [x] Added by the spec that first uses them.

**Architecture & state**

- [x] Feature-first: `features/applications/`, `features/documents/`; `core/` gains files only in
      existing folders (`network/`, `widgets/`, `utils/`, `logging/`).
- [x] Domain pure Dart (`Uint8List` from `dart:typed_data`); DTOs in `data/`; repositories return
      `Future<Either<Failure, T>>`.
- [x] Cubits use use cases only. Cross-feature: applications → catalogue domain; apply →
      documents domain (§4 "domain contract"); auth gets a widget slot from the app layer.
- [x] Cubits throughout (no debounced or event-stream flows); states `freezed`; no form inputs.
- [x] DI: `app/di/applications_dependencies.dart`, `documents_dependencies.dart`; stores, data
      sources, repositories, use cases lazy singletons; cubits factories. Still two global blocs.

**API contract & networking**

- [x] Captures done first (R1); fixtures + parsing tests are the first data-layer tasks.
- [x] PROVISIONAL items listed below as release blockers.
- [x] No integer enums; `Type` strings mapped with an unknown fallback.
- [x] Constants in `api_endpoints.dart` (unused `Data/*` and status dropdowns removed); envelope in
      `core/network/`; `Env` base URL. New `ApiClient.getBytes`.
- [x] **Timeouts**: default except `Documents/upload` (send 300 s, receive 90 s; §5 named-endpoint
      rule; R8), approved by Maro 2026-11-25 (Complexity Tracking).
- [x] Uploads: PDF/JPG/PNG by content, PDFs ≤ 15 MB, images < 5 MB, progress, cancel, retry;
      delete confirmed first.

**Security & privacy**

- [x] No new secure-storage data; `driveid` redacted; file names already redacted (R16).
- [x] Picked copies deleted when their job ends; preview bytes in memory; pdfx's possible cache
      file checked and deleted (R9).
- [x] Permissions at the moment of use: iOS camera / photos strings with the why (EN/AR); none on
      Android (R11).
- [x] No secrets committed; fixtures carry fake storage ids.

**UI & localization**

- [x] Frames linked in the spec; token-drawn parts approved (Complexity Tracking).
- [x] MA.1, MA.2, D.1, the preview: loading, empty, error, offline.
- [x] Tokens and `core/widgets/`; new `AppFileRow` (contracts/shared-components.md).
- [x] ARB EN + AR; file names LTR; directional layouts; `intl` dates; Western digits.
- [x] 48 × 48 targets, semantic labels on trash / cancel / retry / close / preview controls, 1.3.

**Testing & delivery**

- [x] Tests per quickstart "Automated checks"; ≥ 80% reachable.
- [x] Branch `007-my-applications-documents`, Conventional Commits, one PR into `dev`.

Re-check after Phase 1: **pass**, with the exceptions in Complexity Tracking (each approved).

## Project Structure

### Documentation (this feature)

```text
specs/007-my-applications-documents/
├── spec.md
├── plan.md                      # this file
├── research.md                  # R0–R17, captures
├── data-model.md
├── quickstart.md
├── backend-note.md              # for the backend team
├── api-samples-2026-11-25.json  # redacted capture log (29 requests)
├── contracts/
│   ├── applications-documents-api.md
│   ├── routing-and-slots.md
│   └── shared-components.md
├── checklists/requirements.md
└── tasks.md                     # /speckit-tasks
```

### Source Code (repository root)

```text
lib/
  app/
    di/applications_dependencies.dart, documents_dependencies.dart   # new; injection.dart calls them
    di/apply_dependencies.dart                                       # ReviewCubit gets GetDocumentsStatus
    router/
      app_routes.dart                         # applicationDetails, documents, documentPreview
      app_router.dart                         # /documents, /documents/:type (root)
      applications_routes.dart                # /applications/:id (new)
      documents_routes.dart                   # new
      tab_root_page.dart                      # Applications → ApplicationsPage; Profile slot
  core/
    network/api_client.dart, dio_api_client.dart   # getBytes; per-call upload timeouts
    network/api_endpoints.dart                      # application(id), documents*, Data/* removed
    logging/redactor.dart                           # + driveid
    utils/screen_privacy.dart                       # method channel wrapper
    utils/applications_changed_notifier.dart        # apply fires after a send; applications listens
    widgets/app_file_row.dart                       # new (3 states); widgets.dart exports it
  features/
    applications/
      data/{datasources,models,repositories}
      domain/{entities,repositories,usecases}       # GetApplications, GetApplication, labels, rows,
                                                    # WatchChanges
      presentation/{bloc,pages,widgets}             # MA.1–MA.7
    documents/
      data/{datasources,models,repositories,document_upload_store.dart,file_preparer.dart}
      domain/{entities,repositories,usecases}       # status, pick, start/retry/cancel/dismiss,
                                                    # watch, content (PROVISIONAL), delete
      presentation/{bloc,pages,widgets}             # D.1–D.19, Profile row
    apply/
      domain/entities/apply_outcome.dart            # + DocumentsMissing
      data/repositories/apply_repository_impl.dart  # maps the 400; notifies after a send
      presentation/bloc/review_cubit.dart, review_state.dart, pages/review_page.dart  # notice
    auth/presentation/pages/profile_sign_out_page.dart  # documentsEntry slot
  l10n/app_en.arb, app_ar.arb
  app/dev/                                          # gallery: AppFileRow; previews for new states
android/app/src/main/kotlin/…/MainActivity.kt       # FLAG_SECURE channel
ios/Runner/AppDelegate.swift, Info.plist, {en,ar}.lproj/InfoPlist.strings  # privacy cover,
                                                    # capture events, usage strings
test/  (mirrors lib/)
  fixtures/api/applications/*.json, documents/*.json, apply/apply_documents_missing_400.json
```

**Structure Decision**: feature-first, two new features; apply, auth and the router change at
their edges; `core/` gains files only in existing folders.

## Implementation phases (input for `/speckit-tasks`)

1. **Fixtures**: commit the fixtures in contracts/applications-documents-api.md from the
   2026-11-25 captures (fake storage and sheet ids), READMEs, parsing tests. No new request.
2. **Packages and core**: add the four packages (pub get, merged-manifest check for `CAMERA`,
   iOS usage strings EN/AR); `ApiEndpoints` changes; `ApiClient.getBytes`; per-call upload
   timeouts (`Documents/upload`: send 300 s, receive 90 s); `Redactor` `driveid`; `ScreenPrivacy` + native code;
   `AppFileRow` + gallery + goldens.
3. **Applications (US1–US3, P1/P2)**: data, domain (labels and rows over the catalogue), cubits,
   MA.1–MA.7, `/applications/:id`, Applications tab root, `ApplicationsChangedNotifier` (apply
   fires it after a send), `UserDataScope`.
4. **Documents list and Profile row (US4, P1)**: data (`Documents/mine`), status, `DocumentsCubit`,
   D.1, D.10–D.13, the Profile slot and summary, `/documents`.
5. **Upload (US5, US8, P1/P2)**: `FilePreparer` (pickers, magic bytes, compressor ladder, names,
   temp cleanup), `DocumentUploadStore`, upload use cases, `UploadFlowCubit`, D.2–D.7, D.9 (both
   wordings), the D.5 close, D.2's "Uploading…".
6. **Documents before applying (US10, P1)**: `DocumentsMissing` outcome and 400 mapping,
   `ReviewCubit` documents step (never blocks on failure), the token-drawn notice, recheck on
   return.
7. **Preview (US6, P2, PROVISIONAL)**: `getBytes` data source on the placeholder path, preview
   cubit, D.15–D.19, pdfx (with the cache-file check), screen privacy on/off, Replace.
8. **Delete (US7, P2, waits)**: D.8, use case, cubit flow with fakes now; data source, fixtures
   and capture once the endpoint exists (new approval).
9. **Guests and session (US9)**: guest deep links, expiry during upload, sign-out cleanup tests.
10. **Checks**: router tests, `strings-for-review.md`, quickstart scenarios on the emulator (EN/AR,
    1.3, 360 × 640), Maro's frame review, docs (design READMEs: one attachment, 15 MB, no size),
    CLAUDE.md §15 row 007 → 🟡 at the PR; ✅ only once the release blockers clear and Maro
    approves.

## Open questions for Maro

None open. Answered 2026-11-25 (plan):

- Upload timeouts for `Documents/upload`: **send 300 s, receive 90 s** (approved).
- The requested download: **use it as PROVISIONAL, and §15 lists it** (status-only edit applied;
  constitution 1.16.1).
- Spec 006's remaining checks (T084, iOS): **wait for 007's documents step** (US10).
- `backend-note.md`: **Maro forwards it** to the backend team.

## Complexity Tracking

| Exception | Why needed | Approved |
|---|---|---|
| **`image_picker ^1.2.2`, `file_picker ^11.0.3`** | Camera, photo library and Files: the current set has no picker. flutter.dev (160 pts, ~6.2M dl/30 d) and victorcarreras.dev (150 pts, ~5.5M); both named in CLAUDE.md §3. Latest versions compatible with Dart 3.9.2 / Flutter 3.35.5 (newer ones need Dart ≥ 3.10) | Maro, 2026-11-25 (plan): "image_picker + file_picker" |
| **`connectivity_plus ^7.3.2` → `^7.3.1`** (resolves 7.3.1) | `file_picker` 10.3+ (incl. the approved 11.0.3) needs `dbus ^0.7.11`; `connectivity_plus` 7.3.2 needs `nm ^0.6.0` → `dbus ^0.8.0`. Only the Linux desktop implementations use `dbus`; the app ships to Android and iOS (T004) | Maro, 2026-11-25 (implement, T004): "connectivity_plus ^7.3.1" |
| **`flutter_image_compress ^2.5.1`** | Images from any source must be reduced under 5 MB and HEIC/WebP turned into JPG; Flutter can't encode JPEG, and the pure-Dart `image` takes seconds per 12 MP photo and has no HEIC. fluttercandies.com, 150 pts, ~1.2M dl/30 d, July 2026 | Maro, 2026-11-25 (plan) |
| **`pdfx ^2.11.0`** | PDF preview (D.16): renders pages with the phone's own engine (PdfRenderer / PDFKit) from bytes, no bundled engine. 150 pts, ~530k dl/30 d, Aug 2026. Alternative `pdfrx` bundles PDFium (bigger app) | Maro, 2026-11-25 (plan) |
| **Own native code for screen privacy** (Kotlin `FLAG_SECURE`, Swift cover + capture events) | FR-022a; Maro preferred it to `no_screenshot` | Maro, 2026-11-25 (plan): "Own small native code" |
| **One file per type** (frames draw many attachments) | The server keeps one per type (R2); the backend is asked for many | Maro, 2026-11-25 (plan): "One slot each, ask backend for many" |
| **Documents step in spec 006's apply flow** (new outcome, Review notice, recheck), built in 007 | The server refuses applications without both documents (R3) | Maro, 2026-11-25 (plan): "007 adds a documents step" |
| **PROVISIONAL preview** against a requested download | No download exists (R9) | Maro, 2026-11-25 (plan): "Ask backend for a download" |
| **Delete without a data layer until the endpoint exists** | The endpoint is being added (R15) | Maro, 2026-11-25 (specify) |
| **Token-drawn parts**: Review's documents notice; D.9's Attachment wording; D.5's close (X); D.2's "Uploading…" row; D.18 without Try again | The spec needs them; no frame draws them | §8 v1.12 (token frames, Maro reviews): Maro, 2026-11-25 (clarify, plan) |
| **Frames drawn by Claude**, not Claude Design: all MA and D frames | Built for this spec on 2026-11-25 | §8 v1.12: Maro reviews them before release |
| **Departures from the frames**: 15 MB copy; no size in rows or footer; Attachment holds one file; "Your details" hidden; no status; no dashed upload tile (§8 expected one; no frame draws it) | Spec clarifications and captures | Maro, 2026-11-25 (specify, clarify, plan) |
| **Upload timeouts for `Documents/upload`**: send 300 s, receive 90 s (§5 named endpoint) | 14 MB took 25.8 s on dev, mostly after sending; 120 s send needs ~1 Mbps for 15 MB (R8) | Maro, 2026-11-25 (plan): "send 300 s, receive 90 s" |
| **Requested download used as PROVISIONAL**, listed in §15 row 007 | The preview's only source (R9) | Maro, 2026-11-25 (plan): "record it and edit §15" (CLAUDE.md status-only change, same day) |

No other violations.

## PROVISIONAL items and release blockers

| Item | Why | Handling |
|---|---|---|
| **Download** (`Documents/file?type=`) | Not on the server (backend note #1) | Built with fakes; data source on the placeholder; recaptured and renamed when it exists; **blocks release** |
| **Delete** | Not on the server yet (backend note #2) | UI and domain now; data source after capture (new approval); **blocks release** |
| **Documents on prod** | `Documents/*` dev only (CLAUDE.md §15) | **Blocks release**; no switch |
| **006's apply contract on prod** | §15 006 blocker | Also covers My applications |
| `createdDate` without offset | Server time zone unknown | Day as written; backend note #9 |
| Many attachments | Server keeps one | One slot; backend note #4; a later change if the backend adds it |
