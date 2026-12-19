# Quickstart: validating spec 007

**Updated 2026-11-29** (up to 10 attachments; the real delete and download on dev): QS 3, 4, 7 and
8 are rewritten below, the prerequisites and the automated checks gain lines, and the Results table
marks what they reset as "to rerun" (past results stay). The run is tasks.md Phase 14's device task.

## Prerequisites

- Branch `007-my-applications-documents`; Flutter 3.35.5 via FVM; `env/dev.json` (dev server).
- The dev server answering (`GET /api/Universities`; its first request can take ~15 s).
- **A test account Maro approves** for every signed-in check (his, or a new throwaway), with a
  maximum number of uploads, sends and deletes agreed first. Navigate by a masked UI dump where the
  email shows (Profile, A.7, A.9); never screenshot it.
- Specimen files only: a drawn "SPECIMEN" passport image, a 2-page PDF, a PNG, a `.txt`, a PDF of
  15.5 MB, a 12 MP camera photo (the emulator's camera), and on iOS a HEIC photo.
- For delete and preview: the backend's endpoints must exist and be captured (else those
  scenarios are skipped and recorded as blocked). *2026-11-29: both are on dev and captured
  (`DELETE Documents/{id}`, `GET Documents/file/{id}`), so QS 7 and QS 8 run on dev; prod has
  neither.*
- **2026-11-29 run budget (ask Maro first)**: a new throwaway, up to about **14 uploads** (10
  attachments to reach the limit, one 11th that the phone stops before sending, the passport, a
  replacement, one extra), **0 sends**, **up to 4 deletes** (one attachment of several, one to
  free a place, the passport, one extra). Specimen files only. Never keep credentials.
- Extra specimens: 11 small distinct images or PDFs (a few KB each) for the limit.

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
- *2026-11-29, added by Phase 14:* the new fixtures (`files[]`, `maxAttachments`, the limit 400,
  delete 200/404, download headers and the 404); the status entity (`attachments`, `max`, `missing`,
  `complete`); the store's per-job jobs and the limit check (start refused at the maximum, a failed
  job counted, the 400 → refresh → `attachmentLimit` or `server`); delete by id (200, 404 = gone,
  401); download by id (bytes, 404 → refresh); `Content-Disposition` never in a log line or a
  Sentry event; the router tests listed in `contracts/routing-and-slots.md`.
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
   D.13 offline (upload and delete disabled). *Rewritten 2026-11-29 (several attachments):* with a
   passport and three attachments: the Profile row reads "Passport · 3 attachments"; D.1 shows
   "Passport 1 of 1" with its one file and "Attachments 3 files" with the three, oldest first (two
   files with the same name stay two rows); with one attachment the counter reads "1 file"; with
   the passport only, the row reads "No attachments" and the Attachments group is not drawn; with
   attachments only, "Passport missing" and no Passport group; a new account: D.10 and "Nothing
   uploaded yet". Check EN and AR (counters with the plural forms, Western digits), 1.3 and
   360 × 640.
4. **Upload** (US5, US8): camera photo as Passport → under 5 MB, named `passport-<date>.jpg`;
   photo-library image as Attachment → named `attachment-<date>.jpg`; a PDF from Files keeps its
   name; the `.txt` → D.6 unsupported; the 15.5 MB PDF → D.6 too big with name and size; a second
   Passport → D.9 → Replace → old gone after upload; during an upload, D.2 shows that type
   "Uploading…"; cancel; airplane mode mid-upload → D.5 with the network line → Retry; D.5's X; switch tabs during an upload and come back; background the app for 10 s.
   *Rewritten 2026-11-29 (several attachments and the limit):*
   - **Several at once**: add attachments 1, 2 and 3 one right after the other: three rows with
     their own progress and cancel, then three listed rows, the counter "3 files" and Profile
     "Passport · 3 attachments". An Attachment never asks D.9 and never replaces. Two photos taken
     on the same day are named `attachment-<date>.jpg` and `attachment-<date>-2.jpg`.
   - **Passport**: a second passport → D.9 → Replace → the old one is gone after the upload ("1 of
     1" throughout); while it uploads, D.2 shows Passport "Uploading…" and disabled and Attachment
     stays available; the passport's trash is disabled until it ends.
   - **The limit (10)**: with 9 attachments listed, start 2 uploads at once: the second is stopped
     or D.2 shows the limit (the phone counts the listed files and the running uploads). With 10
     listed, open D.2: **Attachment is disabled with the note** ("You can keep up to 10
     attachments. Delete one to add another."), Passport is available. Delete one attachment: the
     option is available again. Check the disabled row in EN and AR, at 1.3 and 360 × 640.
   - **Server refusal at the limit** (another phone or a race): with the phone's list stale (9
     listed, the server already holding 10, for example a second session adding one), add one: the
     row shows D.5 with the limit reason ("You already have 10 attachments. Delete one to add
     another."); the list reloads and the option is disabled. With room left, an unrelated refusal
     shows the usual D.5 reason, never the server's text.
   - Failures, Retry and the X work per file: one failing upload leaves the others running.
   - **Lost reply, then Retry (Maro, 2026-11-29)**: start an attachment upload and cut the
     connection after the body is sent, or use the second session to add the same file name while
     the first upload shows D.5 (the server then holds the file); restore the connection and tap
     Retry: the list reloads first and **one row** results (the job ends as uploaded, nothing is
     sent twice); with the file not on the server, Retry sends it and one row results. A passport
     Retry still replaces.
   - **D.5's limit row** has the reason and the X only: **no Retry**.
5. **Permissions** (iOS simulator only, T-iOS): deny camera → D.7 → Open Settings / Choose a file
   instead / Not now. Android: confirm no permission prompt appears for camera or photos.
6. **Documents before applying** (US10): new account, build a selection, reach Review → notice
   naming both, Send disabled → Go to My documents → upload both → back → notice gone → Send.
   Airplane mode on Review → no notice, Send shows AP.12 (offline) as before.
7. **Preview** (US6, blocked until the download exists): image → pinch zoom; PDF → page pill;
   offline → D.19; the `.txt` slot → D.18 without Try again; Android: screenshot blocked and the
   recents thumbnail blank; iOS: recording hides the contents, app switcher shows the cover.
   *Rewritten 2026-11-29 (testable on dev, by file id; the download is delivered):* open the passport
   photo → D.15, pinch to zoom, the footer has Replace; open a PDF attachment among several → only
   that file, D.16 with the page pill, **no Replace**; open each of the 3 attachments and check the
   right file shows; offline → D.19; a file the server no longer has (delete it on a second
   session, then open or refresh it here) → the preview closes to D.1 and the row is gone (2026-11-30;
   not D.18); the `.txt`
   case → D.18 without Try again (use a unit/dev preview: the app never uploads a `.txt`); an old
   link `/documents/passport` → My documents; `/documents/99999999` → My documents; Android:
   screenshot blocked, recents thumbnail blank, no `document_preview/*.pdf` left (R9 check);
   **the log shows no file name and no `Content-Disposition`** (QS 11). iOS lines stay open.
8. **Delete** (US7, blocked until the endpoint exists): D.8 → confirm → gone after refresh;
   cancel; offline blocked; failure keeps the row.
   *Rewritten 2026-11-29 (real, by file id, on dev):*
   - **One attachment among several**: with 3 attachments, delete the second from D.1: D.8 names
     that file; confirm: it leaves, the other two stay, the counter reads "2 files", it doesn't
     come back on pull to refresh, and Profile reads "Passport · 2 attachments".
   - **From the preview**: delete the attachment from its preview: D.8, confirm, the preview closes
     and the row is gone.
   - **The passport**: delete it: its group goes, Profile reads "Passport missing", and Review (US10)
     shows the notice naming the passport.
   - **Frees a place**: with 10 attachments, delete one: D.2's Attachment option is available again.
   - **Already gone**: delete a file on a second session, then delete the same file here: it leaves
     the list with **no error**.
   - Cancel D.8 → nothing; offline → blocked with the note; the passport's trash is disabled while
     its replacement uploads; an attachment's trash is not affected by other uploads.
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
| 3 Documents list | **Pass** (2026-11-25; D.1 with both rechecked 2026-11-26). *2026-11-29: to rerun with the several-attachments D.1, the counters and the new Profile summary (Phase 14).* **Rerun 2026-11-30 (T096, throwaway #30): pass**: Passport "1 of 1", Attachments "2 files" … "10 files" oldest first with a trash per row; Profile reads "No attachments", "Passport · 9 attachments", "Passport missing"; AR at 1.3 without overflow. |
| 4 Upload | **Pass** (2026-11-25, with the two fixes rechecked); EN at 1.3 and 360 × 640 for D.1, D.2, D.3 and D.9 on 2026-11-26. *2026-11-29: to rerun for several attachments, the limit state, D.9 for the passport only and the D.5 limit reason (Phase 14).* **Rerun 2026-11-30 (T096): pass**: the D.2 Attachment option disabled with its note at 10; another session added the 10th while the app showed 9, the app's 11th was refused (400) → D.5 limit reason with Dismiss only, list refreshed to 10; a reply lost mid-upload (airplane mode while the server stored it) → failed row → Retry sent nothing and the row became the stored file (server: one copy); passport replaced after D.9 (same slot, "1 of 1"). |
| 5 Permissions | Android: no prompt (pass). **iOS open** (no simulator on Linux). |
| 6 Documents before applying | **Pass**: Review's notice names both and Send is disabled → My documents → both uploaded → back → notice gone, Send enabled; offline Review → no notice, Send shows AP.12. Rerun on 2026-11-27 with a new account (006's apply check): **pass**. **Rerun 2026-11-30 (T096): pass** with the new shape: with a passport and attachments Review had no notice and sent (1 send); after deleting the passport Review showed "Upload your passport first" and Send was disabled. |
| 7 Preview | *2026-11-29: the download exists on dev; the whole row is to rerun by file id (Phase 14), including the content and the Android privacy lines.* Content **blocked** until the download exists (T055 recapture). Android privacy lines **pass** (2026-11-27): with the preview open, `screencap` is all black and the recents thumbnail is black; D.1 is not secured after closing. The R9 cache check **passes** with the dev preview's PDF (see T071). iOS open. **Rerun 2026-11-30 (T096): content passes by file id** (a 2-page PDF with "1 / 2", a PNG, the passport JPG with Replace; attachments without Replace); window SECURE and `screencap` black while open, flag cleared on close; no PDF copy left in `cache`/`code_cache`. A file deleted by another session showed D.18 "It's still saved…" (wrong); **fixed the same day**: a download 404 now closes the preview to the refreshed D.1 (decision 16; tests). |
| 8 Delete | *2026-11-29: the delete exists on dev; to run (Phase 14).* **Blocked** until the endpoint exists (T062). D.8 itself was checked: Cancel sends nothing; Delete ends in "Couldn't delete this document" (the stub; no request). **Run 2026-11-30 (T096): pass**: D.8 → Delete removed one attachment of ten (10 → 9 files) and the passport; another session's delete showed up after a refresh. 3 deletes. |
| 9 Guests | **Pass**: G.5, G.7 with no documents row; `/documents` as a guest → Sign in → Create account → D.10. |
| 10 Session expiry | **Pass**: expiry during a throttled replacement upload → Sign in with the expired message; after signing in, no upload row and the old attachment kept. |
| 11 Logs | **Pass**: the app logged only "Starting the dev flavor" and "Past applications failed: NetworkException". **Rerun 2026-11-30 (T096): pass**: the app's 301 log lines held no file name, `Content-Disposition`, storage id, email or name. |
| AR, 1.3, 360 × 640 | **Pass**: MA.1, MA.2, D.1 and D.8 mirror, names stay LTR, no overflow. The tab bar cuts "Applications" to "Applicatio…" at 1.3 (spec 002's tab bar). |

