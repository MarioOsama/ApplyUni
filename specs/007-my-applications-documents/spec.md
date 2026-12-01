# Feature Specification: My Applications & My Documents

**Feature Branch**: `007-my-applications-documents`

**Created**: 2026-11-25

**Status**: Draft

**Input**: User description: "My applications and My documents for the Apply Uni student app. Use
the designs in docs/design/applications/ and docs/design/documents/, plus the shell tabs, guest
states, App* components (incl. the upload tile and file row) and the apply flow from specs
002–006." (Full description: why, nine user stories, edge cases, the real-API-data rule,
acceptance criteria and out-of-scope list, captured in the requirements below as changed by the
clarifications.)

## Clarifications

### Session 2026-11-25 (Maro, during specify)

- Q: The dev server now has student endpoints for documents (upload with a type and a file, and
  "my documents"), which prod lacks and CLAUDE.md doesn't list; CLAUDE.md names the back-office
  style upload / files / delete-file trio, which needs a sheet id. They have no delete and no
  download. Which does 007 use? → A: **The new student documents endpoints** for upload and list.
  **A delete endpoint will be added by the backend while this spec is built**; deleting is built
  against it once it exists and is captured. CLAUDE.md v1.16 lists them (§1, §5, §15; approved by
  Maro 2026-11-25).
- Q: The brief says files up to 15 MB with camera photos reduced under 5 MB; CLAUDE.md §5 and the
  frames say 5 MB, and a PDF can't be shrunk on the phone. Which rule? → A: **15 MB per file;
  every photo or image (camera and photo library) is reduced to under 5 MB while staying readable;
  PDFs are sent as they are.** CLAUDE.md §5 carries this rule since v1.16 (2026-11-25), and the
  frames' "5 MB" copy becomes 15 MB. The 15 MB limit therefore only ever stops PDFs.
- Q: Prod doesn't serve the documents endpoints yet; the documents README hides the Profile row
  while they're off. → A: **No switch.** My documents always shows; 007 can't ship to the stores
  until prod serves the documents endpoints (a CLAUDE.md §15 release blocker, as 006 did for the
  favourites).

### Session 2026-11-25 (Maro, clarify)

- Q: Should the app block screenshots and screen recording (and hide the app-switcher thumbnail)
  while a document preview is open? → A: **Yes, on the preview only** (D.15–D.19). Lists stay
  normal. Where the phone can't stop a screenshot, the contents are at least hidden from
  recordings and the app switcher.
- Q: When does "Replace your passport?" (D.9) ask, for a student who already has one? → A: **Right
  after they pick Passport** in D.2, before the source (D.3). Replace continues to D.3; "Keep the
  current one" ends the upload. From the preview's Replace button, D.9 is skipped (that tap already
  chose to replace) and D.3 opens. The old passport stays until the new upload finishes.
  *Extended 2026-11-25 (plan): the same applies to the Attachment, which also holds one file.*
  *Changed 2026-11-29: D.9 asks for the passport only. An attachment upload adds a file and replaces
  nothing (session 2026-11-29, below).*
- Q: Can a student remove a failed upload's row (D.5) without retrying? → A: **Yes: a close (X)
  beside Retry** removes the row and its temporary copy, without confirmation (nothing was
  uploaded). D.5 gains the X; Maro reviews it with the other frames.
- Q: What name does a photo taken with the camera get? → A: **Its type and date, always in English**,
  for example `passport-2026-11-25.jpg` or `attachment-2026-11-25.jpg`, with `-2`, `-3` … added
  when the student already has a document of that name. Library photos and files keep their own
  names (a converted library photo keeps its name with `.jpg`). *Library photos were changed after
  the device checks (session below): they are named like camera photos.*
- Q: What happens when a student picks an attachment that looks like one already in My documents
  (same name and size)? → A: **Ask first**: "You've already uploaded {name}. Upload it again?" with
  Upload again / Cancel. The check is name and size (contents aren't compared), and it also covers
  an upload still in progress. Drawn from the D.8 / D.9 sheet style, for Maro's review.
  *Superseded 2026-11-25 (plan): with one file per type, the replace sheet (D.9) asks before every
  upload into a filled slot, so this check has nothing left to catch; no "Already uploaded" sheet
  is built (FR-018a).*
  *2026-11-29: that reason no longer holds, because attachments now add files and the same name can
  be uploaded twice (the server keeps both). No sheet is built. Maro decided on 2026-11-29 how to
  avoid the duplicate after a lost reply: check the list before Retry (session 2026-11-29, below;
  FR-018d).*

### Session 2026-11-25 (Maro, plan, after the dev-server captures)

Captured on the dev server with two new throwaway students (research R1): the documents list holds
**one slot per type** (a new upload of a type replaces that type's file), files go to the server's
cloud storage with no download through the API, uploads aren't checked for type, and **sending an
application now needs both documents** (400 "Required documents missing").

- Q: The server keeps one attachment per student; the frames draw any number. What does 007
  build? → A: **One slot each**: one Passport and one Attachment. A new file of a type that is
  already uploaded replaces it, after a "Replace your …?" sheet (D.9, with an Attachment wording).
  The backend note asks for many attachments; a later change lifts the limit if they add it.
  *This supersedes the clarify answer on "Already uploaded" (FR-018a): the replace sheet now asks
  before every upload into a filled slot, so a separate same-file check has nothing left to catch.*
  *Superseded 2026-11-29 for the Attachment: the backend delivered many attachments; see session
  2026-11-29. The Passport stays one file.*
- Q: The server refuses an application until both documents are uploaded; spec 006's flow shows a
  generic "couldn't send". → A: **007 adds a documents step to applying** (User Story 10): before
  Review and on that refusal, a token-drawn notice asks the student to upload their passport and
  attachment first, with "Go to My documents"; the selection and the form are kept.
- Q: The API has no way to download a document (the list carries only a storage id). How does the
  preview get the file? → A: **The backend is asked for an authenticated download**; the preview is
  built against it as PROVISIONAL and is a release blocker until it exists and is captured. The
  storage id is never used directly by the app.
  *Resolved 2026-11-29: the backend delivered the download (it opens one file by its own
  identifier). The preview is no longer PROVISIONAL. The storage id is still never used.*
- Q: For "isn't mine", may one throwaway send an application and the other read it? → A: **Yes**
  (captured): another student's application answers exactly like a missing one, so MA.7 covers both.

### Session 2026-11-25 (Maro, after the first device checks)

- Q: The Android photo picker gives the app names such as `46.jpg`, not the photo's own name, and
  the iOS photo library gives generated names too, so "library photos keep their own names" can't
  be met. What are they called? → A: **Like camera photos**: `{type}-{YYYY-MM-DD}`, with `.png` for a
  PNG sent as it is and `.jpg` otherwise. Files keep their own names.

### Session 2026-11-29 (Maro, after the backend's new documents replies)

Captured on the dev server on 2026-11-27 and 2026-11-29 with throwaway students (research R1): each
type now lists its **files, each with its own identifier**; the Passport is still one file (a new
upload replaces it in place); the Attachment holds **up to 10 files** (the list says the maximum;
the 11th is refused); one file can be **deleted** and one file can be **downloaded** by its
identifier, and both answer "not found" for another student's file. The 2026-11-25 rule "one slot
per type" is replaced for attachments.

- Q: The frames draw several attachments (Passport "1 of 1", Attachments "2 files") and the server
  now keeps up to 10. What does 007 build? → A: **Up to 10 attachments** (the maximum the server
  sends; 10 when it sends none); **the passport stays one file, with Replace**. D.1 follows the
  frame: a Passport group with "1 of 1" and an Attachments group with "{n} files", files oldest
  first, each with its trash. This replaces "one slot each" (plan session, 2026-11-25) for the
  Attachment, and removes the "Replace your attachment?" sheet and "combine your papers into one
  PDF" from the copy.
- Q: What happens at the limit? → A: **The Attachment option in D.2 is disabled, with a short note**
  ("You can keep up to 10 attachments. Delete one to add another."), counting the attachments on the
  account plus the attachment uploads running. If the server still refuses an attachment (another
  phone, a race), the app refreshes the list and, if the account is full, D.5 shows a limit reason
  instead of a generic failure; the app never reads the server's text. These two states have no
  frame: **Maro approved drawing them from the design tokens (2026-11-29) and approved them as built
  (2026-12-01)**
  (plan, Complexity Tracking).
- Q: D.14's summary and the preview and delete flows? → A: D.14 reads "Passport · {n} attachments"
  (or what is missing); the preview and delete work **on one file** (Replace only on the passport);
  a file that is already gone (deleted on another phone) leaves the list without an error. Both
  endpoints are delivered on dev, so the preview and delete are no longer PROVISIONAL or waiting;
  prod still has no documents endpoints (release blocker, unchanged).
- Q: A reply lost after the server stored an attachment would make Retry add it twice (the server
  keeps both). What does the app do? → A: **Check before Retry** (Maro, 2026-11-29): before an
  attachment is sent again by Retry, the app reloads the list; if an attachment with the same file
  name appears that was not in the list when the upload started, the upload counts as done and
  nothing is sent a second time. No new screen and no question to the student. Passport retries are
  unchanged (they replace).
- Q: D.5's limit reason: Retry or not? → A: **No Retry** (Maro, 2026-11-29): the row shows the limit
  reason and the close (X) only, because Retry would fail until a file is deleted.

### Resolved from the brief, the designs and the captured replies (2026-11-25)

- **No application status anywhere** in this spec (brief; applications README). 5.1's status
  badges, progress segments and "Action needed" row, 5.2's tracker, 5.3 (Closed) and the bell are
  left out. The roadmap row's status dropdowns are not used.
- **My documents is not a tab.** It opens from a "My documents" row on Profile (D.14). Guests get
  no such row (G.7), so "guest states on the documents tab" means: Profile shows G.7, and opening
  My documents as a guest asks them to sign in first. The Applications tab shows G.5 to guests.
- **After applying**, AP.13's "Go to Applications" opens the applications list (MA.1) with the new
  application at the top (brief story 3; applications README). The brief's acceptance line "leads
  to the new application" is read the same way.
- **"Your details" on the details screen** (MA.2: full name, phone) shows only when the server
  returns the details sent with *that* application. The captured replies don't: one application
  carries none, and the list carries only the student's latest details, which may not match an
  older application. Showing those could print the wrong personal data, so the section is left out
  until the server sends per-application details (backend note).
- **Field and level** (the card's "Accounting, banking & finance · Diploma") and **each
  university's fee** (MA.2) aren't in the application reply. They come from the catalogue when it
  still has the programme and university, and are left out otherwise. A programme or university
  that left the catalogue shows the name the application carries, or "Unavailable" with none
  (applications README).
- **Documents are two slots**, Passport and Attachment, one file each (D.1; plan session above). A
  second file of a type asks to replace the first (D.9); the first stays until the new one has
  finished uploading.
  *Changed 2026-11-29: the Passport is one file and keeps this rule (D.9, Replace). The Attachment
  holds up to 10 files and each upload adds one.*
- **No file size in the list** (still true 2026-11-29: the new replies carry none): the server
  doesn't return it, so rows and the preview footer show type · upload date. The file type comes from the name's ending; a name the app doesn't recognise
  (the server accepts any file) shows a plain file icon with no type.
- **Wording**: "Sign in" everywhere; Western digits in both languages; file names, sizes and
  programme names stay left-to-right inside Arabic; dates are formatted in the active language
  ("12 October 2026" / "12 أكتوبر 2026").

## Design Sources

The exports below are the source of truth for every screen in this spec. Where this spec and an
export disagree on a visual value, the export wins, except where CLAUDE.md, accessibility rules or
a decision above override it (the "5 MB" copy, the "Your details" section, every status
element and the size in rows). *Changed 2026-11-29: the Attachments group is drawn as the frame has
it, with several files and the counters "1 of 1" and "{n} files"; it is no longer a departure.*

| Screen | Exports (EN and AR, 402 × 874) |
| --- | --- |
| Notes | `docs/design/applications/README.md`, `docs/design/documents/README.md` |
| Source files | `Applications Screens.dc.html`, `Documents Screens.dc.html` |
| MA.1 Applications (list) | `docs/design/applications/en/MA1-applications-list.png`, `ar/…` |
| MA.2 Application details | `docs/design/applications/en/MA2-application-details.png`, `ar/…` |
| MA.3 / MA.4 / MA.5 / MA.6 Applications · empty / loading / error / offline | `docs/design/applications/en/MA3-applications-empty.png`, `MA4-applications-loading.png`, `MA5-applications-error.png`, `MA6-applications-offline.png`, `ar/…` |
| MA.7 Application · not found | `docs/design/applications/en/MA7-application-not-found.png`, `ar/…` |
| D.1 My documents (list) | `docs/design/documents/en/D1-documents-list.png`, `ar/…` |
| D.2 / D.3 Upload · pick a type / pick a source (sheets) | `docs/design/documents/en/D2-type-picker.png`, `D3-pick-source.png`, `ar/…` |
| D.4 / D.5 Upload · in progress / failed | `docs/design/documents/en/D4-upload-progress.png`, `D5-upload-failed.png`, `ar/…` |
| D.6 File rejected before upload | `docs/design/documents/en/D6-file-rejected.png`, `ar/…` |
| D.7 Camera or photos access off (sheet) | `docs/design/documents/en/D7-permission-denied.png`, `ar/…` |
| D.8 Delete confirmation (sheet) | `docs/design/documents/en/D8-delete-confirmation.png`, `ar/…` |
| D.9 Replace passport (sheet) | `docs/design/documents/en/D9-replace-passport.png`, `ar/…` |
| D.10 / D.11 / D.12 / D.13 My documents · empty / loading / error / offline | `docs/design/documents/en/D10-documents-empty.png`, `D11-documents-loading.png`, `D12-documents-error.png`, `D13-documents-offline.png`, `ar/…` |
| D.14 Profile · My documents row | `docs/design/documents/en/D14-profile-entry.png`, `ar/…` |
| D.15 / D.16 Preview · image / PDF | `docs/design/documents/en/D15-preview-image.png`, `D16-preview-pdf.png`, `ar/…` |
| D.17 / D.18 / D.19 Preview · opening / can't open / offline | `docs/design/documents/en/D17-preview-loading.png`, `D18-preview-error.png`, `D19-preview-offline.png`, `ar/…` |
| Replace your attachment? (sheet) | D.9 with the Attachment wording (plan session, 2026-11-25). **Withdrawn 2026-11-29**: an attachment upload adds a file and replaces nothing |
| Attachment limit reached: D.2's disabled Attachment option with its note, and D.5's limit reason | No export: drawn from the design tokens and D.2 / D.5, approved by Maro to be drawn on 2026-11-29 and approved as built on 2026-12-01 (CLAUDE.md §8; plan, Complexity Tracking) |
| Documents needed before applying (notice on Review) | No export: drawn from the design tokens and AP.9 / AP.11, for Maro's approval (CLAUDE.md §8; plan session, 2026-11-25) |
| G.5 Applications · guest, G.7 Profile · guest | `docs/design/guest/` (spec 005, reused) |
| AP.13 Sent (success) | `docs/design/apply/` (spec 006; its "Go to Applications" now opens MA.1) |

Every MA and D frame was drawn by Claude on 2026-11-25 from UI v2 · 1a and the design tokens. They
are not Claude Design exports, and Maro reviews them before release (see Dependencies). Their
values (names, dates, file names, sizes) are illustrative. The frames' "up to 5 MB" copy (D.1,
D.3, D.4, D.5, D.6) reads "up to 15 MB" under the clarification above.

## User Scenarios & Testing *(mandatory)*

An **application** is one send from spec 006: one programme sent to one or more universities. A
**document** is a file the student uploaded to their account, typed **Passport** or
**Attachment**. Both belong to the signed-in student and are read from the server each time; the
phone keeps no copy.

### User Story 1 - See my applications (Priority: P1)

On the Applications tab, a signed-in student sees the applications they've sent, newest first
(MA.1): the title with "{n} sent", and one card per application with the programme, its field and
level, the universities' logos and count, and the sent date. A card opens its details. While
loading, placeholders show (MA.4); pulling down refreshes; with none, MA.3 invites them to explore
universities; on error MA.5 and with no connection MA.6 offer Try again. No status shows anywhere.

**Why this priority**: Seeing what they've applied to, without calling Abeer Education, is the
main reason for this spec.

**Independent Test**: With an account that sent 3 applications, open Applications: 3 cards, newest
first, each with its programme, universities and date. Pull down: the list reloads. With a new
account: MA.3; its button opens Explore. Turn off the connection and reopen: MA.6.

**Acceptance Scenarios**:

1. **Given** a signed-in student with applications, **When** they open the Applications tab,
   **Then** MA.4 shows while loading and MA.1 lists every application newest first, with "{n}
   sent".
2. **Given** a card, **Then** it shows the programme name, field · level (each left out when
   unknown), up to 3 university logos with "{n} universities" (or "1 university"), and "Sent {date}".
3. **Given** MA.1, **When** the student pulls down, **Then** the list reloads, keeping the current
   cards visible until the new ones arrive.
4. **Given** no applications, **Then** MA.3 shows; **When** they tap its button, **Then** Explore
   opens.
5. **Given** the list can't be loaded, **Then** MA.5 shows with Try again; with no connection, MA.6
   shows with Try again.
6. **Given** any application screen, **Then** no status, progress, tracker or "Action needed"
   element shows.

---

### User Story 2 - See one application's details (Priority: P1)

Tapping a card opens the application (MA.2): the programme with field · level and "Sent on
{date}", "Sent to {n} universities" with each university's logo, name and fee per year (a row opens
that university's details), the details sent with it when the server provides them, and the note
on what happens next. The same screen opens directly from an application's identifier (for example,
later, from a notification). If that application doesn't exist or isn't the student's, MA.7 says so
and offers "Go to Applications".

**Why this priority**: Students need to check exactly where they applied and what they sent.

**Independent Test**: Open a card for an application sent to 3 universities: MA.2 lists the 3 with
logos and fees; tap one: its university details open. Open the details screen by the identifier of
an application that doesn't exist: MA.7; tap "Go to Applications": MA.1.

**Acceptance Scenarios**:

1. **Given** MA.1, **When** the student taps a card, **Then** MA.2 opens for that application.
2. **Given** MA.2, **Then** it shows the programme, field · level, the sent date and every
   university in the application; anything the server and the catalogue don't provide is left out,
   with no empty label.
3. **Given** a university row whose university is in the catalogue, **When** the student taps it,
   **Then** that university's details open; a university no longer in the catalogue shows the name
   the application carries (or "Unavailable") and its row doesn't open anything.
4. **Given** the server returns the name and phone sent with this application, **Then** "Your
   details" shows them; **given** it doesn't, **Then** the section is left out.
5. **Given** the details screen is opened by an identifier that doesn't exist or belongs to another
   account, **Then** MA.7 shows; **When** the student taps "Go to Applications", **Then** MA.1 opens.
6. **Given** the details can't be loaded (error, no connection), **Then** the screen shows the error
   or offline state with Try again, not MA.7.

---

### User Story 3 - Land on my applications after applying (Priority: P2)

After a successful send in spec 006, AP.13's "Go to Applications" opens MA.1, which loads fresh and
shows the new application at the top.

**Why this priority**: Closing the loop confirms the send and replaces 006's placeholder.

**Independent Test**: Send an application in the apply flow; on AP.13 tap "Go to Applications": MA.1
shows the new application first, with today's date.

**Acceptance Scenarios**:

1. **Given** AP.13, **When** the student taps "Go to Applications", **Then** the Applications tab
   opens on MA.1, reloaded, with the new application first.
2. **Given** MA.1 was already loaded earlier in the session, **When** a new application is sent,
   **Then** MA.1 shows it the next time it is opened, without a manual refresh.

---

### User Story 4 - See my documents (Priority: P1)

Profile has a "My documents" row (D.14) with a short summary ("Passport · 3 attachments", or what
is missing). It opens My documents (D.1): a **Passport** group with its one file (counter "1 of 1")
and an **Attachments** group with every attachment (counter "{n} files"), oldest first. Each row
has a file-type icon, the name (shortened with an ellipsis when long), type · upload date, and a
delete button; the privacy note; and "Upload a document" at the bottom. Loading (D.11), empty
(D.10), error (D.12) and offline (D.13) states show as drawn. *Changed 2026-11-29: several
attachments and the counters, as the frame draws them (session 2026-11-29).*

**Why this priority**: Students must see what the universities will receive before they can fix
or complete it.

**Independent Test**: With an account holding a passport and three attachments, open Profile: the
row reads "Passport · 3 attachments". Open it: D.1 with "Passport 1 of 1" and "Attachments 3
files", the three attachments oldest first. With a new account: D.10. Offline: D.13 with upload
and delete disabled.

**Acceptance Scenarios**:

1. **Given** a signed-in student on Profile, **Then** the "My documents" row shows, with the summary
   once the documents are known and without it while unknown.
2. **Given** D.1, **Then** the Passport group shows first with "1 of 1", then the Attachments group
   with "{n} files" ("1 file" for one); each file is one row with icon, name, type · date (each
   part left out when unknown) and delete; a group with no file is left out; attachments appear
   in the order the server lists them (oldest first), and files with the same name stay separate
   rows.
3. **Given** no documents, **Then** D.10 shows with an upload action.
4. **Given** the list can't be loaded, **Then** D.12 shows with Try again; with no connection, D.13
   shows with Try again, and upload and delete are disabled.
5. **Given** D.1, **When** the student pulls down, **Then** the list reloads.
6. **Given** the student has a passport and no attachment (or the reverse), **Then** the Profile
   summary names what is missing ("No attachments", "Passport missing"), and both missing reads
   "Nothing uploaded yet".

---

### User Story 5 - Upload a document (Priority: P1)

The student taps "Upload a document", picks the type (D.2: Passport or Attachment), then the source
(D.3: take a photo, choose from photos, choose a file). The file is checked on the phone: only PDF,
JPG and PNG; PDFs up to 15 MB; photos and images are always reduced to under 5 MB while staying
readable. A file that fails is rejected before anything is sent (D.6). Otherwise it uploads in the
list under its type with progress and a cancel button (D.4); a failure shows Retry (D.5). When it
finishes, it appears in the list as a normal row. If a passport already exists, D.9 asks before the
source is chosen. An attachment is **added** next to the others, up to the limit (10); several
attachments can upload at the same time. At the limit, D.2's Attachment option is disabled with a
note. *Changed 2026-11-29: several attachments, the limit, and D.9 for the passport only (session
2026-11-29).*

**Why this priority**: Universities need the student's documents; uploading from the phone is the
core of My documents.

**Independent Test**: Upload a PDF attachment from Files: progress, then a row. Upload a second and
a third attachment, one right after the other: both show progress at once, then three rows. Take a
photo of a passport: it uploads under 5 MB and shows under Passport. Choose a 20 MB PDF: D.6,
nothing sent. Upload a second passport: D.9, Replace: the new one replaces the old once uploaded.
With 10 attachments, open the type picker: Attachment is disabled with its note; delete one: it is
available again. Turn off the connection mid-upload: D.5; turn it on, Retry: it finishes.

**Acceptance Scenarios**:

1. **Given** D.1, **When** the student taps "Upload a document", **Then** D.2 opens; **When** they
   tap a type, **Then** D.3 opens titled "Add your passport" or "Add an attachment" (for the
   passport, after D.9 when one exists).
2. **Given** D.3, **When** they pick a PDF, JPG or PNG within the limits, **Then** it starts
   uploading at once, shown under its type with the name, a progress bar with percent, and cancel.
3. **Given** a photo or image (camera or library), **Then** it is reduced to under 5 MB before
   upload, keeping printed text readable; a library photo in another image format (for example an
   iPhone photo) is turned into a JPG rather than rejected. An image that can't be read or reduced
   is rejected with D.6's "can't use this file" message and nothing is sent.
4. **Given** a file that isn't a PDF, JPG or PNG by its content (whatever its name says), **Then**
   D.6 says the type isn't supported and nothing is sent.
5. **Given** a PDF over 15 MB, **Then** D.6 says it's too big, naming the file and its size, and
   nothing is sent.
6. **Given** an upload in progress, **When** the student taps cancel, **Then** it stops, its row
   goes, and nothing is kept on the phone; **When** it fails (server error, lost connection,
   timeout), **Then** the row shows D.5's message with Retry; **When** they tap Retry, **Then** the
   same file uploads again; **When** they tap the failed row's close (X), **Then** the row goes,
   without confirmation, and nothing is kept on the phone.
7. **Given** an upload finishes, **Then** the row becomes a normal document row (type, date) in its
   group (an attachment joins the end of the Attachments group), the group's counter updates, and
   the Profile row's summary updates.
8. **Given** a passport exists, **When** the student taps Passport in D.2, **Then** D.9 asks first
   ("Replace your passport?"); **Replace** opens D.3, and once the new file has uploaded the old
   one is gone from the list; **Keep the current one** closes the sheet and nothing is sent.
   **Given** attachments exist, **When** they tap Attachment, **Then** D.3 opens directly: no
   question, nothing is replaced.
9. **Given** a passport upload in progress, **When** the student taps "Upload a document" again,
   **Then** D.2 shows Passport as "Uploading…" and disabled, and Attachment stays available.
   **Given** attachment uploads in progress and room left, **Then** Attachment stays available, and
   each further file starts its own upload; each file is sent once.
10. **Given** the attachments on the account plus the attachment uploads running reach the limit
    (10), **When** the student opens D.2, **Then** Attachment is disabled with a short note that
    says the limit and to delete one to add another, and Passport is unaffected; **When** they
    delete an attachment, **Then** Attachment is available again.
11. **Given** the server refuses an attachment because the account is full (another phone filled it,
    or two uploads raced), **Then** the app reloads the list; **When** the list shows the limit
    reached, **Then** the row shows D.5 with the limit reason ("You already have 10 attachments.
    Delete one to add another.") and the close (X), with no Retry; **When** it doesn't, **Then** the
    row shows the usual refused or failed reason. The reason comes from the reloaded list, never from the server's text.
12. **Given** an attachment upload failed after the server had stored the file (the reply was
    lost), **When** the student taps Retry, **Then** the app first reloads the list; **When** the
    file is already there (same name, a new id), **Then** the row becomes a normal row and the
    file is not sent again; **When** it isn't, **Then** Retry sends it again.

---

### User Story 6 - Open and preview a document (Priority: P2)

Tapping a document row opens a full-screen preview of **that file**: close at the start, the file
name and type in the middle, delete at the end, and a footer with type · date (and Replace, for the
passport only). Images sit on a dark backdrop, fitted to the width, with pinch to zoom (D.15). PDFs
show page by page, scrolling vertically, with a "{page} / {pages}" pill (D.16). D.17 shows while it
opens, D.18 if it can't, D.19 with no connection.

**Why this priority**: Students need to check they uploaded the right, readable file; it's less
urgent than uploading itself. The server's download of one file was delivered on 2026-11-29, so
this story is no longer provisional (it was, until then).

**Independent Test**: Tap a passport photo: D.15, pinch to zoom. Tap a 2-page PDF attachment: D.16
with "1 / 2", scroll: "2 / 2". Turn off the connection and tap a row: D.19. Close: back to D.1.
Open the preview of one attachment among several: only that file shows.

**Acceptance Scenarios**:

1. **Given** D.1, **When** the student taps a row, **Then** D.17 shows and then that file's
   preview (D.15 for an image, D.16 for a PDF).
2. **Given** a PDF preview, **Then** the pill shows the current page and the page count as the
   student scrolls.
3. **Given** the file can't be opened (server error, damaged file, or a type the app doesn't show,
   such as a text file the server accepted), **Then** D.18 shows (with Try again unless the type
   can't be shown); with no connection, D.19 shows with Try again.
4. **Given** a preview, **When** the student taps delete, **Then** D.8 asks first (User Story 7);
   **When** they tap Replace (the passport's preview only), **Then** the passport's D.3 opens
   directly (no D.9). An attachment's preview has no Replace.
5. **Given** a preview is closed, **Then** nothing of the document stays on the phone.
6. **Given** a preview is open, **When** the student takes a screenshot, records the screen or
   opens the app switcher, **Then** the document's contents don't appear (where the phone allows);
   **given** D.1, **Then** screenshots work as usual.
7. **Given** the server says the file is gone (deleted on another phone), **Then** the preview
   closes to My documents and the list reloads, so the row goes (*changed 2026-11-30: not D.18,
   whose "it's still saved in your documents" would be false; seen on the device run*);
   **given** a link to a preview of a file the student no
   longer has (an old link), **Then** My documents opens instead.

---

### User Story 7 - Delete a document (Priority: P2)

The trash button on a row or in the preview opens D.8, which names **that file**. Confirming
deletes that file only: it leaves the list and the group's counter drops. If deleting fails, it
stays and an error shows. With no connection, delete is disabled. Deleting an attachment frees a
place under the limit.

**Why this priority**: Removing a wrong file matters, but students can work around it by uploading
the right one. The server's delete (by the file's identifier) was delivered on 2026-11-27, so this
story is no longer waiting on the backend.

**Independent Test**: With three attachments, delete the second, confirm: the other two stay, the
counter reads "2 files", and it doesn't come back on refresh. Delete the passport: its group goes
and Profile reads "Passport missing". Cancel D.8: nothing changes. Make the delete fail: the row
stays with an error.

**Acceptance Scenarios**:

1. **Given** a row or a preview, **When** the student taps delete, **Then** D.8 names that file and
   asks to confirm.
2. **Given** D.8, **When** they confirm, **Then** that file is deleted and leaves the list (and the
   preview closes), and the others stay; **When** they cancel or dismiss, **Then** nothing changes.
3. **Given** the server refuses or doesn't answer, **Then** the file stays and a localized error
   shows.
4. **Given** no connection, **Then** delete is disabled or shows the offline message, and nothing
   changes.
5. **Given** a passport replacement is uploading, **Then** the passport's trash is disabled until
   it ends; **given** attachment uploads are running, **Then** an attachment's trash is not
   affected by them.
6. **Given** the server says the file is already gone (deleted on another phone), **Then** it
   leaves the list as if the delete had worked, with no error.
7. **Given** a delete is running for a file, **When** the student taps its trash again, **Then**
   nothing is sent twice.

---

### User Story 8 - Camera and photo access (Priority: P2)

The app asks for camera access only when the student taps "Take a photo", and for photo access only
when they tap "Choose from photos" (where the phone requires it), each with a reason. If access is
off, D.7 explains how to turn it on, with "Open Settings" (where the phone allows it), "Choose a
file instead" and "Not now". Choosing a file never needs access.

**Why this priority**: Passports are often photographed; a refused permission must not dead-end the
flow.

**Independent Test**: On a fresh install, open My documents: no prompt. Tap Take a photo: the
camera prompt with its reason. Refuse: D.7; "Choose a file instead" opens the file picker. Turn
camera access on in Settings, come back, Take a photo: the camera opens.

**Acceptance Scenarios**:

1. **Given** the app has never asked, **When** the student opens Applications, Profile or My
   documents, **Then** no permission prompt shows.
2. **Given** D.3, **When** they tap "Take a photo" (or "Choose from photos"), **Then** the phone's
   prompt shows, explaining why, if it hasn't been answered.
3. **Given** access is refused or off, **Then** D.7 shows for that source; "Open Settings" opens the
   app's settings where possible (otherwise the message alone); "Choose a file instead" opens the
   file picker; "Not now" closes the sheet; nothing is uploaded.
4. **Given** access is turned on in Settings, **When** the student returns and taps the source
   again, **Then** it opens.

---

### User Story 9 - Guests (Priority: P3)

A guest's Applications tab shows G.5 with Sign in and Create an account. Their Profile tab is G.7,
with no "My documents" row. Opening an application, My documents or a document's preview directly as
a guest asks them to sign in; after signing in they land where they were going.

**Why this priority**: Guest browsing exists since spec 003; this only keeps it consistent.

**Independent Test**: As a guest, open Applications: G.5. Open Profile: G.7, no documents row. Open
an application's link: sign in, then MA.2 (or MA.7 if it isn't theirs).

**Acceptance Scenarios**:

1. **Given** a guest, **When** they open the Applications tab, **Then** G.5 shows; signing in from
   it shows MA.1.
2. **Given** a guest on Profile, **Then** G.7 shows and has no "My documents" row.
3. **Given** a guest opens an application or My documents directly, **Then** they are asked to sign
   in; **When** they sign in, **Then** that screen opens for the new account.

---

### User Story 10 - Documents needed before applying (Priority: P1)

The server only accepts an application once the student has uploaded a passport and an attachment.
When a student reaches Review in the apply flow (spec 006) without both, Review shows a notice in
place of sending: "Upload your passport and an attachment first", naming what is missing, with "Go
to My documents". Their selection and form are kept; after uploading, they come back (through the
selection bar) and send. The same notice shows if the server refuses a send for missing documents.
"Both" means a passport and at least one attachment (since 2026-11-29 a student may keep several
attachments; one is enough to apply).

**Why this priority**: Without it, every first-time applicant on the server's current rules hits a
generic "couldn't send" with no way forward.

**Independent Test**: With a new account (no documents), build a selection and reach Review: the
notice names both documents and Send is unavailable. Tap "Go to My documents", upload both, return
through the selection bar to Review: no notice, Send works. With the documents check failing
(offline or server error), Review shows without the notice and Send is allowed.

**Acceptance Scenarios**:

1. **Given** a signed-in student whose documents are known to be incomplete, **When** Review opens,
   **Then** the notice shows, naming the missing ones, Send is unavailable, and "Go to My documents"
   opens D.1 with the selection and form kept.
2. **Given** the documents can't be checked (no connection, server error, or the server has no
   documents service), **Then** Review shows as usual and Send is allowed; the server decides.
3. **Given** the server refuses a send for missing documents, **Then** the notice shows, as in #1,
   with the selection and form kept, and nothing else is reported as an error.
4. **Given** the student uploaded the missing documents, **When** they return to Review, **Then** the
   notice is gone and Send works.

---

### Edge Cases

- **No connection**: MA.1, MA.2, D.1 and the preview show their offline state; upload and delete are
  disabled with the offline message; an upload that loses the connection fails with Retry (D.5); it
  is never retried on its own.
- **Leaving during an upload**: the upload keeps running while the app is open, including on other
  screens and tabs; returning to My documents shows its progress or result. Closing the app stops
  it; nothing is resumed or kept on the phone.
- **Switching to another app during an upload**: the upload continues while the phone allows it. If
  the phone stops it, the row shows D.5 with Retry when the student comes back; it is never lost
  silently and never sent twice.
- **Never twice by accident**: double taps on a source, Retry, Replace or Upload act once; the
  passport can't be chosen again until its upload ends; a file is sent again only by Retry after a
  failure. A retry after a lost reply only replaces the passport again, so the account never ends
  up with two passports. *Changed 2026-11-29: the server replaces only the passport. An attachment
  sent again would be added again, so Retry of an attachment first reloads the list and, if the
  file is already there (same name, an id not in the list when the upload started), counts the
  upload as done instead of sending it again (Maro, 2026-11-29; FR-018d).*
- **Cancel at the last moment**: if the server already stored the file when cancel is tapped, the
  document appears in the list on the next load; the app doesn't hide it.
- **Replacing the passport fails or is cancelled**: the old passport stays.
- **Limit reached** (10 attachments, or the maximum the server says): D.2's Attachment option is
  disabled with its note, counting the attachments on the account and the attachment uploads
  running; deleting one frees a place. A file already being prepared when the limit is reached
  still ends in the server's decision (see the next two lines).
- **Another phone**: documents added or deleted on another phone show after the next load of the
  list; until then the phone's count may be stale. An attachment the server refuses for the limit
  reloads the list and shows the limit reason when the account is full (User Story 5 #11).
- **A deleted file opened from an old link**, or a preview or delete of a file already gone: the
  preview link goes back to My documents, and so does a preview whose download answers 404 (a stale
  list opened a file another phone deleted; 2026-11-30); a file the server no longer has leaves the list with no
  error (User Stories 6 #7 and 7 #6).
- **The session expires** on these screens or during an upload: the spec 003 flow runs (sign in
  again with "session expired"); uploads in progress stop and are dropped; after signing in as the
  same student they can upload again. A different account never sees the previous student's
  uploads, documents or applications.
- **Signing out** stops uploads, deletes any temporary copy and clears the lists.
- **Long names** (programme, university, file) wrap or shorten with an ellipsis and stay
  left-to-right in Arabic; **many applications or documents** scroll smoothly; EN/AR, text scale 1.3
  and a 360 × 640 phone show no overflow.
- **An application with no universities** in the reply shows its card and details without the
  universities part.
- **A programme or university that left the catalogue**: its name from the application (or
  "Unavailable"); its level, field and fee are left out; its row doesn't open.
- **An empty or unreadable file** (0 bytes, damaged image or PDF), or **an image that can't be
  reduced to under 5 MB while staying readable**, is rejected with D.6's "can't use this file"
  wording; nothing is sent. Only a PDF over 15 MB gets D.6's "too big" wording.
- **The server rejects an upload** (its size limit, an unknown type value): the row shows a
  localized failure, never the server's text.
- **Two uploads at once**: one passport upload at a time; any number of attachment uploads at once
  (within the limit); each has its own row, progress and cancel. *Changed 2026-11-29.*
- **A file the server holds that the app can't show** (another type, uploaded elsewhere): its row
  shows the name with a plain file icon; its preview shows D.18 without Try again.
- **Slow uploads**: a 15 MB file can take tens of seconds on the server's side after it is sent;
  the row stays on "Uploading…" at 100% until the server answers.
- **Dates**: the sent and upload dates show the day in the student's language; the time of day isn't
  shown.
- **Personal data**: file names, document contents, sizes, application details, names and phones
  never appear in logs or crash reports.

## Requirements *(mandatory)*

### Functional Requirements

**My applications**

- **FR-001**: The Applications tab MUST show a signed-in student's applications from the server,
  newest first (MA.1), with "{n} sent", replacing the tab's placeholder.
- **FR-002**: Each card MUST show the programme name, field · level, up to 3 university logos with
  the university count, and the sent date; it MUST open that application's details.
- **FR-003**: MA.1 MUST have loading (MA.4), empty (MA.3, whose button opens Explore), error (MA.5)
  and offline (MA.6) states, the last two with Try again, and pull to refresh.
- **FR-004**: The details screen (MA.2) MUST show the programme, field · level, sent date, every
  university (logo, name, fee per year) and the note on what happens next; "Your details" MUST show
  only the name and phone the server returns for that application, and be left out otherwise.
- **FR-005**: A university row MUST open that university's details when the catalogue has it, and
  open nothing otherwise.
- **FR-006**: Field, level and fee MUST come from the catalogue when it has the programme and
  university, and MUST be left out otherwise; names MUST fall back to the application's own, then
  "Unavailable".
- **FR-007**: The details screen MUST open from an application identifier; an identifier that
  doesn't exist or isn't the student's MUST show MA.7 with "Go to Applications". Loading errors and
  no connection MUST show error and offline states, not MA.7.
- **FR-008**: No application status, progress, tracker or status-related action MUST show anywhere.
- **FR-009**: AP.13's "Go to Applications" MUST open MA.1, freshly loaded, with the new application
  first; a send MUST make MA.1 reload the next time it shows.

**My documents**

- **FR-010**: Profile MUST show a "My documents" row for signed-in students (D.14) with the summary
  of their documents when known ("Passport · {n} attachments", or which is missing: "Passport
  missing", "No attachments", "Nothing uploaded yet"); it MUST open D.1. There is no switch that
  hides it. *Changed 2026-11-29 (the summary counts attachments).*
- **FR-011**: D.1 MUST list the student's documents from the server in two groups: **Passport**
  (at most one file, counter "1 of 1") and **Attachments** (up to the server's maximum, 10 when it
  sends none; counter "{n} files"), files in the order the server lists them (oldest first, same
  names kept as separate rows), a group with no file left out. Each row has a file-type icon (a
  plain icon for an unrecognised type), name (ellipsised), type · upload date (each left out when
  unknown) and delete; D.1 also has the privacy note and "Upload a document". *Changed
  2026-11-29 (groups, counters, several files).*
- **FR-012**: D.1 MUST have loading (D.11), empty (D.10), error (D.12) and offline (D.13) states, the
  last two with Try again, and pull to refresh.

**Uploading**

- **FR-013**: Upload MUST go type (D.2: Passport, Attachment) → source (D.3: take a photo, choose
  from photos, choose a file), and MUST send the chosen type with the file.
- **FR-014**: Before sending, the app MUST check each file on the phone: PDF, JPG or PNG judged by
  its content, not only its name; a PDF at most 15 MB. A file that fails MUST NOT be sent, and D.6
  MUST say why: unsupported type; too big (a PDF over 15 MB, with the name and size); or can't use
  this file (empty, damaged, or an image that can't be reduced).
- **FR-015**: Every photo or image (camera or library) MUST be reduced to under 5 MB before sending,
  keeping printed text (a passport's data page) readable; a library photo in another image format
  MUST be turned into a JPG. If an image can't be read or brought under 5 MB while readable, it MUST
  be rejected (FR-014). PDFs MUST be sent as they are.
- **FR-015a**: A camera photo or a photo from the photo library MUST be named
  `{type}-{YYYY-MM-DD}` in English (`passport-…`, `attachment-…`) whatever the app language, ending
  in `.png` for a PNG sent as it is and `.jpg` otherwise, with `-2`, `-3` … added when the student
  already has a document of that name. Files picked from Files MUST keep their own names; a file
  turned into a JPG keeps its name with the `.jpg` ending. *Clarified 2026-11-29: "already has a
  document of that name" covers every attachment listed and every upload running, since several
  attachments can now be taken on the same day.*
- **FR-016**: An upload MUST show its row under its type with the name, progress (percent) and
  cancel (D.4). Cancel MUST stop it and remove the row. A failure MUST show D.5's localized message
  with Retry, which sends the same file again, and a close (X) that removes the failed row without
  confirmation. A finished upload MUST become a normal row.
- **FR-017**: Uploads (several at once for attachments) MUST keep running while the app is open, whichever screen the student is on,
  and while the app is in the background for as long as the phone allows; an upload the phone stops
  MUST show D.5 with Retry. Uploads MUST stop when the app closes, the student signs out, or the
  session expires. Each file MUST be sent once per choice or Retry; repeated taps MUST act once.
- **FR-018**: With a passport on the account, tapping Passport in D.2 MUST ask first (D.9,
  "Replace your passport?"), before the source; the passport preview's Replace MUST skip D.9 and
  open D.3. The old passport MUST stay until the new one has uploaded and then MUST no longer be
  listed; a cancelled or failed replace MUST leave the old one. An attachment upload MUST add a
  file and MUST NOT ask, nor replace anything. *Changed 2026-11-29 (was: for either type).*
- **FR-018a**: *Rewritten 2026-11-29 (was: a type uploading is disabled in D.2).* While a passport
  upload runs, D.2 MUST show Passport as "Uploading…" and disabled. Attachment stays available
  while there is room under the limit, and several attachment uploads MAY run at once.
- **FR-018b**: *New 2026-11-29.* When the attachments on the account plus the attachment uploads
  running reach the maximum (the number the server's list says; 10 when it says none), D.2 MUST show
  Attachment disabled with a short note that names the limit and says to delete one to add another;
  Passport MUST stay available. The state and its note have no frame: token-drawn (CLAUDE.md §8),
  Maro approved it on 2026-11-29 and reviews it with the other frames.
- **FR-018c**: *New 2026-11-29.* If the server refuses an attachment upload (another phone filled
  the account, or two uploads raced), the app MUST reload the list. If the attachments then reach
  the maximum, the failed row (D.5) MUST give the limit reason ("You already have 10 attachments.
  Delete one to add another."); otherwise it MUST give the usual refused or failed reason. The app
  MUST decide from the reloaded list and MUST NOT read the server's message. That failed row
  (the limit reason) MUST show the close (X) only, with **no Retry** (Maro, 2026-11-29).
- **FR-018d**: *New 2026-11-29.* Before an attachment is sent again by Retry, the app MUST reload
  the list. If it holds an attachment with the same file name whose id was not in the list when
  that upload started, the upload MUST be treated as done (the row becomes a normal row, the job
  ends) and nothing MUST be sent again. Otherwise Retry sends as usual. This adds no screen.
  Passport retries are unchanged (they replace). If the reload fails (no connection, server error),
  Retry follows its usual failure.
- **FR-019**: With no connection, upload MUST be blocked with the offline message.
- **FR-020**: Temporary copies made to check, reduce or convert a file MUST be deleted when its
  upload finishes, is cancelled, or its failed row is closed (or the app closes); nothing of a document is kept on the phone.

**Preview**

- **FR-021**: A document row MUST open a full-screen preview (D.15 for images, fitted with pinch to
  zoom; D.16 for PDFs, page by page with the page pill), with close, name and type, delete, and the
  footer (type · date; Replace). It MUST show D.17 while opening, D.18 with Try again when it can't
  open (without Try again for a type the app can't show), and D.19 with no connection. The preview
  MUST show one file, named by its own identifier in the link, and Replace MUST show on the
  passport's preview only. A link to a preview of a file the student no longer has MUST open My
  documents instead; a file the server says is gone (the download answers 404) MUST close the
  preview to My documents and reload the list, never D.18 (*changed 2026-11-30*). *Changed
  2026-11-29: the server's download of one file is delivered, so the preview is no longer
  PROVISIONAL.*
- **FR-022**: The preview MUST NOT keep the document on the phone after it closes.
- **FR-022a**: While a preview is open, the app MUST block screenshots and screen recording, and
  MUST hide the preview's contents from the app switcher; where the phone doesn't allow blocking a
  screenshot, the contents MUST at least be hidden from recordings and the app switcher. Other
  screens are unaffected.

**Deleting**

- **FR-023**: Delete (row or preview) MUST ask first (D.8, naming the file). On confirm, that file
  MUST be deleted on the server (by its identifier) and leave the list, the others staying; on
  failure it MUST stay with a localized error; with no connection, delete MUST be blocked with the
  offline message. A file the server says is already gone MUST leave the list with no error. The
  passport's delete MUST be disabled while its replacement uploads; an attachment's delete MUST NOT
  be affected by other uploads; a delete in progress MUST NOT be sent twice. *Changed 2026-11-29
  (per file; was per type and waiting for the backend).*

**Documents before applying**

- **FR-023a**: When Review opens for a signed-in student, the app MUST check their documents ("complete" =
  a passport and at least one attachment, as the server says). Only a
  confirmed "incomplete" answer MUST show the notice (User Story 10) and make Send unavailable; a
  failed check (no connection, server error, or a server with no documents service) MUST NOT block
  Review or Send.
- **FR-023b**: A send the server refuses for missing documents MUST show the same notice, keep the
  selection and the form, and not be reported as an error.
- **FR-023c**: "Go to My documents" MUST open D.1 without clearing the selection or the form; coming
  back to Review MUST check the documents again.

**Permissions**

- **FR-024**: Camera access MUST be requested only on "Take a photo", and photo access only on
  "Choose from photos" when the phone needs it; never at launch or on opening a screen. The phone's
  prompts MUST say why.
- **FR-025**: With access refused or off, D.7 MUST show for that source with "Open Settings" (only
  where the phone lets the app open them), "Choose a file instead" and "Not now". Choosing a file
  MUST NOT need any access.

**Guests, session and shared rules**

- **FR-026**: Guests MUST see G.5 on Applications and G.7 (without "My documents") on Profile.
  Opening an application, My documents or a document's preview directly as a guest MUST ask them to
  sign in and then open it for the signed-in account.
- **FR-027**: A session that expires on these screens or during an upload MUST follow spec 003's
  flow; another account MUST never see the previous student's applications, documents or uploads.
- **FR-028**: Every screen MUST match its frame in English and Arabic (right to left) at text scale
  1.3 and on a 360 × 640 phone, without overflow; file names, sizes and programme names MUST stay
  left-to-right inside Arabic.
- **FR-029**: Every message MUST be localized; the server's raw text MUST never show.
- **FR-030**: File names, document contents, sizes, application details, names and phones MUST NOT
  appear in logs or crash reports.

### Key Entities

- **Application**: one send: identifier, sent date, department (field), the programme, and 1–5
  universities, each with that university's record of the programme (name, logo). Read only; no
  status.
- **Application details sent**: the name and phone sent with one application; shown only when the
  server returns them for that application.
- **Document**: one file the student uploaded: its own **identifier**, its type (Passport or
  Attachment), name, file type (from the name: PDF, JPG, PNG, or unknown), upload date, and a way to
  fetch its contents for the preview by that identifier. No size. *Changed 2026-11-29 (identifier;
  one per file, not one per slot).*
- **Documents status**: the passport (none or one), the attachments (a list, oldest first, up to the
  **maximum** the server says), and whether the student is "complete" (a passport and at least one
  attachment), used by Profile's summary and the apply flow's documents step.
- **Upload**: a file the student chose, while it is checked, reduced and sent: its type, name,
  progress and state (uploading, failed, done, cancelled). There is one per file: one passport
  upload at most, and several attachment uploads at once. Lives on the phone while the app is
  open. *Changed 2026-11-29 (was one per type).*

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Once the server has answered its first request of the session, a student with
  applications sees them on the Applications tab within 3 seconds on a normal connection, and can
  reach any application's details in 2 taps.
- **SC-002**: In 100% of test sends, the new application is first on MA.1 after "Go to
  Applications".
- **SC-003**: A student can photograph and upload their passport in under 1 minute, from tapping
  "Upload a document" to seeing it listed.
- **SC-004**: 100% of camera and library photos are sent under 5 MB, and a counsellor can read a
  passport's data page in each test upload; no PDF over 15 MB is sent.
- **SC-005**: 100% of wrong-type and too-big files, and every refused permission, are stopped on the
  phone before any data is sent; so is every attachment beyond the limit that the phone knows of
  (2026-11-29).
- **SC-006**: In 100% of cancel, failure-then-Retry and leave-the-screen tests, each file ends up on
  the server at most once per choice. *2026-11-29: for attachments, a reply lost after the server
  stored the file is covered by the check before Retry (FR-018d). The remaining exception is a
  cancel at the last moment (Edge Cases), after which the student may see the file listed.*
- **SC-007**: Every loading, empty, error, offline, not-found and guest state in this spec can be
  reached and matches its frame in English and Arabic.
- **SC-008**: No file name, document content, application detail, name or phone appears in any log
  line or crash report.
- **SC-009**: No status appears on any application screen.
- **SC-010**: In 100% of test runs, a student without both documents reaches Review and sees the
  notice instead of a generic failure, and after uploading both sends successfully; when the check
  fails, sending is never blocked by the app.
- **SC-011** (2026-11-29): A student can keep 10 attachments listed and open or delete any one of
  them; the 11th is stopped on the phone with a note, and when another phone made the account full,
  the student sees the limit reason and never the server's text, in 100% of test runs.

## Assumptions

- The student's applications come from the list used by spec 006's duplicate warning, newest
  first, and one application can be read by its identifier (both captured on the dev server,
  2026-11-21). Neither carries a status.
- The applications list isn't paged by the server (it returns them all); "many applications" means
  a long scrolling list.
- The sent date is shown as a day; how the server's time (sent without a time zone) is read is a
  plan question, and the backend note asks for a time zone.
- My documents lists only the student's own documents (the documents endpoint is per student); the
  documents aren't tied to an application.
- *Removed 2026-11-29:* "With one Attachment, a student combines several papers into one PDF".
  A student may keep up to 10 attachments, one file each; D.3's Attachment wording no longer asks
  to combine them (copy for Maro's review).
- The maximum number of attachments comes with the documents list (10 on dev); when a list doesn't
  carry it, the app uses 10. Attachments are listed oldest first, as the server sends them, and
  two files with the same name are two attachments (2026-11-29).
- A failed upload stays in the list with Retry and close (X) while the app is open, and is
  forgotten when the app closes.
- The note on MA.2 ("A counsellor calls you within two working days…") is the design's copy, the
  same promise as AP.9's note in spec 006.
- Reducing a photo may change its pixel size and compression but never crops it.

## Dependencies

- **Real API responses before building** (CLAUDE.md §5): every reply below MUST be captured on the
  dev server before its data layer is written, with a test account Maro approves (his or a new
  throwaway). Requests that upload or delete MUST be approved by Maro first, with a maximum count.
  - **Captured 2026-11-25** (research R1): the applications list (none, one), one application by its
    own identifier, another student's identifier and a nonexistent one (both 404), without a
    session; the documents list (empty, one type, both, after a replace, without a session);
    uploads (passport JPG/PNG, attachment PDF/PNG, a replace of each, a text file, lower-case and
    unknown and missing type values, 14 MB and 16 MB PDFs, without a session); a send refused for
    missing documents and one accepted.
  - **Captured 2026-11-27 and 2026-11-29** (research R1): the new upload and list replies (each
    type with its files and identifiers; up to 10 attachments; the 11th refused), deleting one
    file (own, already deleted, another student's, without a session), and downloading one file
    (PDF, JPG, PNG; another student's and a deleted one; without a session).
  - Delete: delivered by the backend (dev since 2026-11-27); no longer PROVISIONAL.
  - Fetching a document's contents for the preview: delivered (dev since 2026-11-29); no longer
    PROVISIONAL.
- **The delete endpoint** was added by the backend during this spec (Maro, 2026-11-25); it is on
  dev since 2026-11-27. *Prod still has no documents endpoints.*
- **Replacing**: the server replaces the **passport** on upload (captured), so no delete is needed
  to replace it. An attachment upload adds a file (2026-11-29).
- **The download** for the preview was asked of the backend (plan session) and delivered on dev on
  2026-11-29. It blocks release only until prod serves it too (below).
- **Documents before applying**: the dev server requires both documents before an application is
  sent (captured 2026-11-25). Whether prod will is asked in the backend note; spec 006's apply flow
  is affected on dev until User Story 10 is built, and 006's remaining checks (T084, iOS) wait for
  it (Maro, 2026-11-25).
- **Prod**: the documents endpoints (upload, list, delete, download) aren't on prod. 007 can't ship
  to the stores until prod serves them and they are captured there (no switch; Clarifications). Spec 006's prod blocker (the new
  application contract on prod) also covers My applications.
- **CLAUDE.md v1.16** (approved by Maro and applied 2026-11-25; `.specify/memory/constitution.md`
  regenerated as 1.16.0; a status-only §15 edit the same day lists the requested download and the
  documents-before-applying rule, constitution 1.16.1):
  - §5: the documents endpoints become the student documents upload / list / delete (not the
    sheet-id trio); 15 MB per file, photos reduced to under 5 MB, PDFs as they are.
  - §1 product and V1 scope, and §15 row 007: drop "status" and the status dropdowns; list the
    applications list, application by id, and the documents endpoints; add the prod documents
    release blocker.
  - *2026-11-29, status only (stays v1.16, approved by Maro): §15 row 007 names the delete and the
    download of one file, which dev serves since 2026-11-27 and 2026-11-29, and its blocker says
    what is left: switching the code to dev's new upload and list replies, the delete and the
    download (this spec's Phase 14), and prod.*
- **Backend note** (Maro forwards it to the backend team): per-application details sent (name,
  phone, country), a time zone on dates, the server's upload limit and passport rule, and prod's
  documents endpoints. *2026-11-29: the delete, the download and several attachments are delivered
  on dev (backend-note.md).*
- **Plan-level decisions for Maro** (raised in the plan, not here): any new package (for example a
  PDF viewer, opening the app's settings, image reduction), and keeping uploads running across
  screens, which may need app-wide state beyond the two global blocs CLAUDE.md allows.
- **Frame review**: Maro reviews the Claude-drawn MA and D frames, with the "15 MB" copy, the
  removed "Your details", status and size elements, D.5's added close (X), and the token-drawn
  documents notice on Review, before release. *Changed 2026-11-29: the single-file Attachment group
  and D.9's Attachment wording are gone; the new token-drawn parts for his review are D.2's
  disabled Attachment option with its note and D.5's limit reason, the counters, D.14's new
  summary and D.3's new Attachment wording (strings-for-review.md, section of 2026-11-29).*
- **Specs 002–006**: the tab shell, guest states (G.5, G.7), App* components (including the upload
  tile and file row, added here), the catalogue's university details and data, the sign-in return
  path and AP.13 are reused. This branch is stacked on `006-apply-saved-compare` (PR #7, open).

## Out of Scope

- Application status names, tracking, timelines and status notifications (a later spec).
- Editing, withdrawing or deleting an application.
- Uploads queued while offline, or resumed after the app closes.
- Documents tied to a single application, or document types beyond Passport and Attachment.
- Caching documents or applications for offline use.
- Notifications, in-app or push (spec 008).
- Downloading or sharing a document out of the app.
