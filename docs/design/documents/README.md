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
  middle, delete at the end (opens D.8). The footer repeats type · date (no size: the server
  sends none); both types get Replace (D.3 for the type, then D.9).
- D.15 images sit on an ink backdrop (#110C2D), fitted to the width, pinch to zoom. The passport
  in the frame is a drawn specimen, not a real document.
- D.16 PDFs show page by page on the line colour (#ECEAF5), scrolling vertically, with a
  "1 / 2" page pill. D.17 while it opens, D.18 if it can't, D.19 offline (nothing is cached).
- Preview needs the documents API to return the file. It does not yet: the app is built against
  an assumed download (`GET Documents/file?type=`, the raw bytes), **PROVISIONAL**, and the
  preview waits for the backend. PDFs are drawn by `pdfx`, approved in spec 007's plan. Nothing
  is written to the phone beyond what the viewer needs while open (see "Privacy" below).

## Flow

Profile → My documents (D.14 → D.1) → Upload a document → type (D.2: Passport or Attachment)
→ source (D.3: take a photo, choose from photos, choose a file) → the file is checked on the
phone (D.6 if it's not PDF/JPG/PNG or over 15 MB; D.7 if camera or photos access is off) → it
uploads in the list (D.4: progress and cancel; D.5: failed, Retry) → it appears under its type.
The trash button asks first (D.8). Uploading to a type that already has a file asks to replace it
(D.9).

Notes
- Entry: 1a's Profile (6.2) has a "My files" row; the app's Profile is still A.11, so D.14 adds
  a "My documents" row to it. Guests don't get the row (G.7).
- D.1 groups by type: Passport and Attachment, **one file each** (see "As built"). Each row: file
  type icon, name (ellipsised), kind · upload date, delete. Tapping a row opens its preview
  (D.15–D.19).
- D.2: tapping a type goes straight to D.3; D.3's title follows the type ("Add your passport" /
  "Add an attachment").
- D.4: the upload keeps running while the app is open; the X cancels. The Upload button stays
  available for the next file.
- D.6 copy for a wrong type: "That file type isn't supported" + "Choose a PDF, JPG or PNG".
- D.7 is the same sheet for photos access ("Photos access is off"); "Open Settings" only where
  the app can open them, else the message alone.
- D.9: the API keeps one file per type and an upload replaces it (spec 007 research R2), so D.9
  now also asks "Replace your attachment?".
- D.13: documents aren't cached, so offline shows no list; upload and delete are disabled.
- The documents endpoints are on the dev server only for now. No switch hides D.14's row (Maro,
  2026-11-25): on prod it opens D.12 until the endpoints ship (a release blocker, CLAUDE.md §15).
- Wording and digits as in the other folders: "Sign in", Western digits in both languages;
  file names, sizes, fees and programme names stay LTR inside Arabic (`<bdi dir="ltr">`).
  Dates are drawn as "12 October 2026" / "12 أكتوبر 2026"; the app formats them with `intl`.
- Values are illustrative (names, dates, file names and sizes).

## As built (spec 007): where the app differs from the frames

### Code map

Every screen is in `lib/features/documents/presentation/`; routes in `lib/app/router/documents_routes.dart`.

| Frame | Drawn by |
|---|---|
| D.1 My documents | `pages/documents_page.dart` → `widgets/documents_list_view.dart`, `document_group.dart` (one group per type, rows are the shared `AppFileRow` in `lib/core/widgets/app_file_row.dart`), `document_meta.dart` (kind · date); state: `bloc/documents_cubit.dart` |
| D.2 type picker | `widgets/document_type_sheet.dart` (over `AppPickerSheet`); flow: `bloc/upload_flow_cubit.dart`, `widgets/upload_flow_listener.dart` |
| D.3 source picker | `widgets/document_source_sheet.dart` |
| D.4 upload in progress, D.5 failed | `widgets/upload_row.dart` (`AppFileRow.uploading` / `.failed`) in `document_group.dart`; jobs live in `data/document_upload_store.dart`, so they outlive the page |
| D.6 file rejected | `widgets/file_rejected_banner.dart`, `file_size_text.dart` (above D.1 and D.10) |
| D.7 camera or photos access off | `widgets/access_denied_sheet.dart` |
| D.8 delete confirmation | `widgets/delete_document_sheet.dart` (from D.1's trash and the preview's) |
| D.9 replace | `widgets/replace_document_sheet.dart` (passport and attachment wording) |
| D.10 empty, D.12 error, D.13 offline | `widgets/documents_status_view.dart` |
| D.11 loading | `widgets/documents_skeleton.dart` |
| D.14 Profile row | `widgets/documents_entry_row.dart`, fed by `bloc/documents_summary_cubit.dart`; placed in Profile by the app layer (`lib/app/router/tab_root_page.dart`) |
| D.15 image, D.16 PDF | `pages/document_preview_page.dart` → `widgets/image_preview_view.dart`, `pdf_preview_view.dart`, `pdf_preview_document.dart`, `pdf_page_pill.dart`, `document_preview_bar.dart`, `document_preview_footer.dart`; state: `bloc/document_preview_cubit.dart` |
| D.17 opening | `widgets/document_preview_loading.dart` |
| D.18 can't open, D.19 offline | `widgets/document_preview_message.dart` |
| Review's documents notice (no frame) | `lib/features/apply/presentation/widgets/documents_needed_notice.dart` (see `../apply/` AP.9) |

### Rules the frames don't show

- **One file per type.** The server keeps one Passport and one Attachment, and an upload
  replaces that type's file, so the group labels are singular, there is no "1 of 1" / "2 files"
  counter, and D.2 and D.9 treat Attachment like Passport. The frames draw many attachments; the
  backend is asked for that (backend note #4).
- **15 MB, not 5 MB.** The privacy note (D.1), D.3 and D.6 say 15 MB. A photo is reduced on the
  phone to under 5 MB; a PDF is sent as it is. D.6 prints the refused size rounded up to one
  decimal ("15.1 MB" for 15 MB and one byte).
- **No size anywhere.** The server's replies carry no size, so D.1's rows and the preview's
  footer show kind · date only.
- **No switch hides the Profile row (D.14)** (Maro, 2026-11-25). With no documents service the
  row's summary is left out and D.1 shows D.12.
- **Guests** get no row (G.7) and `/documents` asks them to sign in.

### Departures from the frames (spec 007 plan, Complexity Tracking; for Maro's review)

- **Token-drawn, no frame:** Review's documents notice; D.9's Attachment wording; D.5's close
  (X); D.2's "Uploading…" row; D.18 without Try again; D.6 above D.10; the snackbar for an upload
  refused offline.
- **No dashed upload tile** (CLAUDE.md §8 expected one): D.1 and D.10 use the gradient "Upload a
  document" button, so `dotted_border` is not used.
- **D.1 / D.10–D.13:** the title starts after the back arrow (the shared back bar); D.10 uses the
  `folder` icon (no `folder-open`); D.11 draws one row per group; the empty, error and offline
  content sits a little higher than the frame.
- **D.14:** no pink highlight border (read as the designer marking the new row); the summary is
  "Passport · Attachment" or which one is missing, not "2 attachments"; the row sits between the
  account card and the Change password / Sign out card.
- **D.2 / D.3:** icons `idCard`, `paperclip`, `camera`, `image` and `folder` (the frame draws
  `images` and `folder-open`, not in the set) in a rounded-square tile with an end chevron; the
  Attachment note is a second line of the sheet's message.
- **D.4 / D.5:** "Uploading… 62%" keeps the percent left to right in Arabic; at 100 % the bar
  sweeps and the label has no number. D.5's close X leaves less room, so long names are cut
  sooner.
- **D.7:** the shared blush icon bubble and the `title` text style, not the white bordered bubble
  and 24/800 title. The photos variant (`imageOff`) and the no-Settings variant have no frame:
  without Settings, "Choose a file instead" stays an outline button.
- **D.8:** the gap between the name and the body is a line break, about 11 pt tighter than the
  frame. The preview's trash is drawn in every state and stays enabled offline (a tap gives the
  offline note); D.1's trash is disabled offline.
- **D.9:** uses the type's own icon (ID card or paperclip).
- **D.15–D.19:** D.18 and D.19 are the shared empty state with a primary Try again, as on D.12;
  icons `circleAlert`, `cloudOff` and `file` (the frame's file-with-x isn't in the set); the PDF
  page pill is navy (the frame's light purple has no token); PDF pages have no shadow (no
  elevation token); "Pinch to zoom" is text only; Replace is on both types; D.17's footer has no
  size; D.19's offline bar is static.
- **Pressed and focus:** a tapped stored row shows the repo's pressed overlay and focus ring, not
  a Material ripple.

### Privacy

- The preview's bytes live in memory only, and the screen is protected while it shows (Android
  `FLAG_SECURE`; on iOS a cover in the app switcher and while the screen is recorded).
- File names, storage ids, sizes and content never reach a log or Sentry (research R16;
  `test/features/documents/no_pii_in_logs_test.dart`).
- A picked file is copied to the pickers' cache and deleted when its job ends.
