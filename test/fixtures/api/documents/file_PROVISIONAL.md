# Document download: PROVISIONAL, no capture

The API has no download of an uploaded document (`GET Documents/mine` returns a `driveId` but no
way to read the bytes). The backend has been asked for one (research R9, `contracts/` "Download
(PROVISIONAL)"); Maro chose to ask rather than read Drive directly.

Until it ships there is no fixture. The preview is built against an assumed contract
(`GET Documents/file?type=Passport` returns the raw bytes with a `content-type`; 404 when the slot
is empty; 401 without a session). When the real endpoint exists, capture it on dev and prod, replace
this note with fixtures, and recheck the preview's tests: the `getContent (PROVISIONAL)` group of the
data source test and the `fetchContent (PROVISIONAL)` group of the repository test use hand-made
replies today (the code carries `PROVISIONAL(R9)` comments).

The preview's page, widget and route tests (`document_preview_page_test.dart`,
`image_preview_view_test.dart`, `pdf_preview_document_test.dart`, the preview group of
`documents_routes_test.dart`) never touch the download: they use a mocked content use case, a
fake PDF viewer and fakes of pdfx's document. What they can't show is checked on a device with the
dev flavor once the download exists (tasks T071): a PNG, a JPG and a PDF open, the PDF's pages and
pill work, and the app's cache folder holds no copy after the preview closes (pdfx's Android
`openData` leaves one; `PdfPreviewDocument` writes and deletes its own instead, research R9).

This is a release blocker for spec 007 (CLAUDE.md §15). Never ship it as is.
