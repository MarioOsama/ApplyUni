# Documents screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Documents Screens.dc.html`.
Built for spec 007 (My documents).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| D.1 | My documents (list) | en/D1-documents-list.png | ar/D1-documents-list.png | new, 4.1's file rows |
| D.2 | Upload · pick a type (sheet) | en/D2-type-picker.png | ar/D2-type-picker.png | new, A.12's sheet |
| D.3 | Upload · pick a source (sheet) | en/D3-pick-source.png | ar/D3-pick-source.png | new, A.12's sheet |
| D.4 | Upload · in progress | en/D4-upload-progress.png | ar/D4-upload-progress.png | new, S.3 |
| D.5 | Upload · failed, retry | en/D5-upload-failed.png | ar/D5-upload-failed.png | new |
| D.6 | File rejected before upload (too big / wrong type) | en/D6-file-rejected.png | ar/D6-file-rejected.png | new |
| D.7 | Camera or photos access off (sheet) | en/D7-permission-denied.png | ar/D7-permission-denied.png | new, A.12's sheet |
| D.8 | Delete confirmation (sheet) | en/D8-delete-confirmation.png | ar/D8-delete-confirmation.png | new, A.12's sheet |
| D.9 | Replace passport (sheet) | en/D9-replace-passport.png | ar/D9-replace-passport.png | new, A.12's sheet |
| D.10 | My documents · empty | en/D10-documents-empty.png | ar/D10-documents-empty.png | new, S.5 |
| D.11 | My documents · loading | en/D11-documents-loading.png | ar/D11-documents-loading.png | new, S.1 |
| D.12 | My documents · error | en/D12-documents-error.png | ar/D12-documents-error.png | new |
| D.13 | My documents · offline | en/D13-documents-offline.png | ar/D13-documents-offline.png | new |
| D.14 | Profile · My documents row (entry) | en/D14-profile-entry.png | ar/D14-profile-entry.png | new, A.11 + 6.2's My files row |
| D.15 | Preview · image (passport) | en/D15-preview-image.png | ar/D15-preview-image.png | new |
| D.16 | Preview · PDF | en/D16-preview-pdf.png | ar/D16-preview-pdf.png | new |
| D.17 | Preview · opening | en/D17-preview-loading.png | ar/D17-preview-loading.png | new, from S.1 |
| D.18 | Preview · can't open | en/D18-preview-error.png | ar/D18-preview-error.png | new |
| D.19 | Preview · offline | en/D19-preview-offline.png | ar/D19-preview-offline.png | new |

UI v2 · 1a has no documents screens (4.1/S.3 only had a documents section inside the application
form). Every frame was built by Claude on 2026-11-25 from 4.1's file rows, 6.2's "My files" row,
A.12's sheet and the design tokens. They are not Claude Design exports: review them, or redraw
them in Claude Design.

## Preview (D.15–D.19, added 2026-11-25)

- A row in D.1 opens a full-screen preview: close (X) at the start, file name and type in the
  middle, delete at the end (opens D.8). The footer repeats type · size · date; a passport also
  gets Replace (D.3 for Passport, then D.9).
- D.15 images sit on an ink backdrop (#110C2D), fitted to the width, pinch to zoom. The passport
  in the frame is a drawn specimen, not a real document.
- D.16 PDFs show page by page on the line colour (#ECEAF5), scrolling vertically, with a
  "1 / 2" page pill. D.17 while it opens, D.18 if it can't, D.19 offline (nothing is cached).
- Preview needs the documents API to return the file (or a URL to it), and a PDF viewer may need
  a package: spec 007's plan proposes it for Maro's approval (its prompt's Open/preview
  question). Nothing is written to the phone beyond what the viewer needs while open.

## Flow

Profile → My documents (D.14 → D.1) → Upload a document → type (D.2: Passport or Attachment)
→ source (D.3: take a photo, choose from photos, choose a file) → the file is checked on the
phone (D.6 if it's not PDF/JPG/PNG or over 5 MB; D.7 if camera or photos access is off) → it
uploads in the list (D.4: progress and cancel; D.5: failed, Retry) → it appears under its type.
The trash button asks first (D.8). A second passport asks to replace the first (D.9).

Notes
- Entry: 1a's Profile (6.2) has a "My files" row; the app's Profile is still A.11, so D.14 adds
  a "My documents" row to it. Guests don't get the row (G.7).
- D.1 groups by type: Passport (one) and Attachments (any number). Each row: file type icon,
  name (ellipsised), type · size · upload date, delete. Tapping a row opens its preview (D.15–D.19).
- D.2: tapping a type goes straight to D.3; D.3's title follows the type ("Add your passport" /
  "Add an attachment").
- D.4: the upload keeps running while the app is open; the X cancels. The Upload button stays
  available for the next file.
- D.6 copy for a wrong type: "That file type isn't supported" + "Choose a PDF, JPG or PNG".
- D.7 is the same sheet for photos access ("Photos access is off"); "Open Settings" only where
  the app can open them, else the message alone.
- D.9 assumes one passport per student and that the API replaces it; spec 007's research
  confirms, and the frame goes if the API keeps both.
- D.13: documents aren't cached, so offline shows no list; upload and delete are disabled.
- Documents need the dev server's documents endpoints for now; with them off, D.14's row is
  hidden (spec 007 plan).
- Wording and digits as in the other folders: "Sign in", Western digits in both languages;
  file names, sizes, fees and programme names stay LTR inside Arabic (`<bdi dir="ltr">`).
  Dates are drawn as "12 October 2026" / "12 أكتوبر 2026"; the app formats them with `intl`.
- Values are illustrative (names, dates, file names and sizes).
