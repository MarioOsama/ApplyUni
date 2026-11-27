# Quickstart: validating spec 007

## Prerequisites

- Branch `007-my-applications-documents`; Flutter 3.35.5 via FVM; `env/dev.json` (dev server).
- The dev server answering (`GET /api/Universities`; its first request can take ~15 s).
- **A test account Maro approves** for every signed-in check (his, or a new throwaway), with a
  maximum number of uploads, sends and deletes agreed first. Navigate by a masked UI dump where the
  email shows (Profile, A.7, A.9); never screenshot it.
- Specimen files only: a drawn "SPECIMEN" passport image, a 2-page PDF, a PNG, a `.txt`, a PDF of
  15.5 MB, a 12 MP camera photo (the emulator's camera), and on iOS a HEIC photo.
- For delete and preview: the backend's endpoints must exist and be captured (else those
  scenarios are skipped and recorded as blocked).

## Automated checks

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
fvm flutter analyze
fvm dart format --set-exit-if-changed lib test
fvm flutter test --coverage
```

They cover:
- DTO parsing for every fixture in `contracts/applications-documents-api.md` (incl. the unknown
  file kind and the documents-missing 400).
- Repositories: success and each failure mapping (404 → not found, 401, network, timeout, the two
  upload 400s, cancel → `UploadCancelled`, apply's `DocumentsMissing`).
- `FilePreparer`: magic-byte detection (PDF/JPG/PNG/HEIC/WebP/other/empty), the 15 MB PDF limit, the
  reduction ladder (a fake compressor: under 5 MB at each step, never below 2200 px, failure →
  unusable), camera naming (`passport-2026-11-25.jpg`, `-2`), converted names.
- `DocumentUploadStore`: one job per type, retry reuses the file, cancel/dismiss delete the temp
  file, done → list reload, sign-out/expiry cancel, offline refuses to start.
- Cubits (`bloc_test`): applications list (loading/loaded/empty/failure/offline, refresh, change
  stream), details (found/not found/offline, labels arriving later), documents, upload flow (type
  disabled while uploading, replace sheet, access denied, offline), preview (image/pdf/cannot
  show/offline, captured hides content), summary; `ReviewCubit`'s documents step: complete →
  no notice; incomplete → notice + Send disabled; each failure (network, server, 404) → no notice;
  the 400 → notice; recheck clears it, reading the server again (not the cached status).
- `ApplicationsChangedNotifier`: a 200 send notifies; the applications repository goes stale and
  the cubit reloads.
- Widgets: each page's loading/success/empty/error/offline state; `AppFileRow` goldens (3 states,
  EN/AR, 1.3); router access tests.
- `ScreenPrivacy` with a mocked channel.

Coverage ≥ 80% for domain + data and for the cubits.

## Device scenarios (Android emulator, EN then AR, text scale 1.0 and 1.3, plus a 360 × 640 AVD)

1. **Applications** (US1–US3): sign in with an account that has applications → MA.1 newest first,
   field · level filling in; pull to refresh; open a card → MA.2, tap a university → U.7; airplane
   mode → MA.6, Try again. New account → MA.3 → Explore. Send an application → AP.13 → "Go to
   Applications" → new card first.
2. **Not found** (US2): open `/applications/99999999` (dev deep link) → MA.7 → "Go to
   Applications"; `/applications/abc` → MA.7, no request in the log.
3. **Documents list** (US4): Profile row summary; D.1 with both slots; D.10 for a new account;
   D.13 offline (upload and delete disabled).
4. **Upload** (US5, US8): camera photo as Passport → under 5 MB, named `passport-<date>.jpg`;
   photo-library image as Attachment → named `attachment-<date>.jpg`; a PDF from Files keeps its
   name; the `.txt` → D.6 unsupported; the 15.5 MB PDF → D.6 too big with name and size; a second
   Passport → D.9 → Replace → old gone after upload; during an upload, D.2 shows that type
   "Uploading…"; cancel; airplane mode mid-upload → D.5 with the network line → Retry; D.5's X; switch tabs during an upload and come back; background the app for 10 s.
5. **Permissions** (iOS simulator only, T-iOS): deny camera → D.7 → Open Settings / Choose a file
   instead / Not now. Android: confirm no permission prompt appears for camera or photos.
6. **Documents before applying** (US10): new account, build a selection, reach Review → notice
   naming both, Send disabled → Go to My documents → upload both → back → notice gone → Send.
   Airplane mode on Review → no notice, Send shows AP.12 (offline) as before.
7. **Preview** (US6, blocked until the download exists): image → pinch zoom; PDF → page pill;
   offline → D.19; the `.txt` slot → D.18 without Try again; Android: screenshot blocked and the
   recents thumbnail blank; iOS: recording hides the contents, app switcher shows the cover.
8. **Delete** (US7, blocked until the endpoint exists): D.8 → confirm → gone after refresh;
   cancel; offline blocked; failure keeps the row.
9. **Guests** (US9): G.5 on Applications; G.7 without the documents row; `/documents` as a guest →
   Sign in → D.1.
10. **Session expiry**: expire the token during an upload (dev tools) → spec 003 flow; the job is
    gone after signing in again.
11. **Logs**: run with logging on during 4 and 6; no file name, storage id, name or phone in the
    output (only `<redacted>`).

Close the emulator when done; record results (and what was blocked) in `tasks.md`.

## Results (Android emulator, dev server)

Partial run on 2026-11-25 (QS 2, 3, 4, 10, 11 and Arabic for the upload sheets); full run on 2026-11-26 (T071,
throwaway #22, created in the app with Maro's approval: up to 8 uploads, 2 sends, 0 deletes; used 3 uploads (one stopped
by the expiry), 1 send, 0 deletes; x64 profile APK on Medium_Phone_API_37.0, with 360 × 640 as `wm size 720x1280` at
density 320). Details are in tasks.md under T071.

| QS | Result |
|---|---|
| 1 Applications | **Pass**: MA.3 for the new account → Explore; send → AP.13 → "Go to Applications" → the new card first, with field · level; MA.2 → U.7; offline over a list keeps the cards; a cold start offline → MA.6 → Try again. |
| 2 Not found | **Pass** for `/applications/abc` (2026-11-25). Another student's or a missing id was not probed (own ids only). |
| 3 Documents list | **Pass** (2026-11-25; D.1 with both rechecked 2026-11-26). |
| 4 Upload | **Pass** (2026-11-25, with the two fixes rechecked); EN at 1.3 and 360 × 640 for D.1, D.2, D.3 and D.9 on 2026-11-26. |
| 5 Permissions | Android: no prompt (pass). **iOS open** (no simulator on Linux). |
| 6 Documents before applying | **Pass**: Review's notice names both and Send is disabled → My documents → both uploaded → back → notice gone, Send enabled; offline Review → no notice, Send shows AP.12. Rerun on 2026-11-27 with a new account (006's apply check): **pass**. |
| 7 Preview | Content **blocked** until the download exists (T055 recapture). Android privacy lines **pass** (2026-11-27): with the preview open, `screencap` is all black and the recents thumbnail is black; D.1 is not secured after closing. The R9 cache check **passes** with the dev preview's PDF (see T071). iOS open. |
| 8 Delete | **Blocked** until the endpoint exists (T062). D.8 itself was checked: Cancel sends nothing; Delete ends in "Couldn't delete this document" (the stub; no request). |
| 9 Guests | **Pass**: G.5, G.7 with no documents row; `/documents` as a guest → Sign in → Create account → D.10. |
| 10 Session expiry | **Pass**: expiry during a throttled replacement upload → Sign in with the expired message; after signing in, no upload row and the old attachment kept. |
| 11 Logs | **Pass**: the app logged only "Starting the dev flavor" and "Past applications failed: NetworkException". |
| AR, 1.3, 360 × 640 | **Pass**: MA.1, MA.2, D.1 and D.8 mirror, names stay LTR, no overflow. The tab bar cuts "Applications" to "Applicatio…" at 1.3 (spec 002's tab bar). |

