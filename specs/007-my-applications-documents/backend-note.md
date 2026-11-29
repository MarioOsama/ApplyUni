# Note for the backend team: documents and applications (Apply Uni app)

Written on 2026-11-25 while planning "My applications" and "My documents". We tested the dev
server with two throwaway student accounts and specimen files (no real documents): 11 uploads, 2
application sends. Thank you for the new `Documents` endpoints; they work well.

## Update 2026-11-29: what you delivered, and what is still open

Thank you. We captured the new dev server on 2026-11-27 and 2026-11-29 with throwaway students
(specimen files only):

- **Delivered (request 1, the download)**: `GET Documents/file/{id}` returns the file's bytes with its
  content type and a `Content-Disposition` header, and answers 404 "Document not found." for a
  missing, a deleted or another student's id (2026-11-29).
- **Delivered (request 2, the delete)**: `DELETE Documents/{id}` answers 200 "Document deleted", and 404
  "Document not found." for a missing, an already deleted or another student's id (2026-11-27).
- **Delivered (request 4, many attachments)**: `Documents/mine` lists each type's `files` with an `id`,
  and says `maxAttachments` (10); the 11th upload answers 400 (2026-11-27). The Passport stays one
  file, replaced in place.
- **`Data/file/{id}` is not the download**: it answers 404 "File not found." for every Documents id
  (another id space). The app does not use it.
- **Still open, blocking the release**: **all four `Documents/*` endpoints on prod** (`upload`, `mine`,
  `DELETE {id}`, `file/{id}`), and whether prod will require a passport and at least one
  attachment before an application is sent (request 3).
- **Still open, important**: requests 5, 6 and 7 below (file types checked by content; who can
  open a file by `driveId`; whether a replaced passport's old file is deleted from storage).
- **New, nice to have (12)**: the limit refusal and the other 400s carry English text only. A stable
  code (for example `"code": "attachment_limit"`) would let any client react without reading
  the text. The app does not read the message, so nothing is blocked.

The text below is the 2026-11-25 note, kept as it was sent.

## What we saw

- `POST Documents/upload` (multipart `Type`, `File`) and `GET Documents/mine` work. `Type` is
  checked (case-insensitive); files over 15 MB are refused with a clear message.
- `Documents/mine` always returns two slots, Attachment and Passport. **A second upload of a type
  replaces the first.**
- `Application/apply` now answers 400 "Required documents missing: Attachment, Passport. Upload
  them first." until both are uploaded.
- `Application/{id}` answers 404 "Application not found." for a missing id and for another
  student's id. Good: the app shows "not found" for both.
- `Documents/*` isn't on prod yet.

## Questions and requests

*Blocking the app's release*

1. **Download** *(delivered 2026-11-29: `GET Documents/file/{id}`)*: there is no way for the app to get a document's file to show it to the student.
   Could you add an authenticated download, for example `GET Documents/file?type=Passport`,
   returning the file's bytes with its content type (404 when the slot is empty)? The app is being
   built against that shape; any other shape is fine if you tell us.
2. **Delete** *(delivered 2026-11-27: `DELETE Documents/{id}`)*: the endpoint you're adding: what path and body (by type, we assume), and what does
   it answer for an empty slot?
3. **Prod** *(still open)*: when will `Documents/upload`, `Documents/mine`, the download and the delete be on
   prod? Will prod also require both documents before an application is sent?

*Important*

4. **Many attachments** *(delivered 2026-11-27: a `files` list per type, `maxAttachments` 10)*: students often have several supporting papers (transcripts,
   certificates, English test). Today only one attachment is kept. Could the Attachment slot hold
   several files (a list, each with its own id, and a delete by id)? Until then the app asks
   students to combine them into one PDF.
5. **File types**: the server accepted a `.txt` file as an attachment. Could it accept only PDF,
   JPG and PNG (by content, not only the name)? The app checks on the phone, but other clients
   might not.
6. **Storage privacy**: `Documents/mine` returns a `driveId`. Who can open a file with that id?
   Passports are sensitive; please confirm the files are not reachable by id without
   authorisation. The app never uses the id.
7. **Replaced files**: when a new passport replaces the old one, is the old file deleted from
   storage?

*Nice to have*

8. **Size**: could `Documents/mine` include each file's size in bytes? The design shows it.
9. **Dates**: `createdDate` has a `+02:00` offset in the upload reply but none in `Documents/mine`,
   `Application/mine` and `Application/{id}`. Could they always carry an offset, or be UTC?
10. **Details per application**: `Application/mine` returns `fullName`, `phone` and `countryCode`
    once, for the latest send. Could each application carry the name, phone and country it was
    sent with? The app would show them on the application's page.
11. **Timing**: a 14 MB upload took about 26 s, most of it after the file was received. If the
    storage write could happen after replying, uploads would feel faster.

Still open from the 2026-11-23 note (spec 006): application status, prod's new apply contract, the
"Buissness Administration" typo.
