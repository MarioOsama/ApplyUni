# Note for the backend team: applications and the wishlist (Apply Uni app)

While building multi-university applying, saved programmes and compare (2026-11-10), we called
`Application/apply`, `Application/mine`, the `Wishlist` endpoints and `Dropdowns/Countries` on the
dev server with two test student accounts. The wishlist works well. Applications need two changes
before the app can ship. Ordered by impact.

## 1. One application per send (blocking)

Today each student has **one** application. A second `POST Application/apply` replaces it: same
`id`, `"Application updated successfully"`, `updated: true`, the new `universityIds` overwrite the
old ones, and fields left out keep their old values (`programId` from the first send survived a
second send without it). `GET Application/mine` returns that single record.

Students apply for one programme at several universities, and later for other programmes. Each
send replacing the last one loses their earlier applications.

**Request**:
- each `POST Application/apply` creates a new application (one per send, holding all its
  universities, or one per university, whichever suits the back office);
- `GET Application/mine` returns `data` as a **list** of the student's applications, newest
  first, `[]` when there are none (today: 400 `"No application yet."`);
- please keep `id`, `programId`, `programName`, `uniId` in each item, and add a created date and a
  status if you have them (spec 007 shows status).

The app is built for the list now and is held back from the stores until this ships.

## 2. `countryCode` makes the send fail (blocking)

Any send that includes `countryCode` (for example `"+20"`) answers **500** with an empty body, and
nothing is saved. Sends without it work. `Dropdowns/Countries` returns an empty list on dev.

**Question**: what is `countryCode`? A dialling code, an ISO country code, or an id from
`Dropdowns/Countries`? Until we hear back, the app leaves it out and sends the full international
number in `phone` (`+201012345678`), the format `Auth/create` receives.

## 3. Smaller points

- **`uniId` / `uniName` are comma-joined strings** (`"5,6"`, `"جامعة Mahsa, جامعة MSU"`). An array
  of ids would be safer; university names can contain commas.
- **Phone validation**: we couldn't tell whether `phone` is checked; please confirm the accepted
  format.
- **Duplicate programme records**: 77 times a university lists the same programme name at the same
  level more than once (e.g. three "Foundation in Design" records at one university, one without
  a fee). The app uses the first record with a fee. Please merge or remove the copies.
- **Programme search** (`programs?q=`) finds nothing when the text has extra spaces
  (`"  diploma  in accounting "`). Trimming and collapsing spaces on the server would help.
- **First request is slow**: after a quiet period the first call took 14.5 s on dev; the next ones
  0.4–0.5 s.

## What works well (no change needed)

- Wishlist: per student, `POST` is idempotent (same entry), `DELETE` and the not-found cases
  answer clear 400 messages, and the list embeds a programme summary with the university name and
  logo, so the Saved screen needs no extra calls.
- Validation errors on apply come as standard problem details keyed by field.

## Recheck on dev, 2026-11-13

- **Asked**: the team said both fixes (§1 one application per send, §2 `countryCode`) were done, so
  we tried them again on dev with two throwaway accounts.
- **§1 is not live**: `Application/mine` still returns one object. A second send with a different
  programme answers "Application updated successfully" (`updated: true`, same id) and replaces the
  first. With no application it answers 400 "No application yet.".
- **§2 is not live**: all seven `countryCode` values tried (`EG`, `KSA`, `SA`, `SAU`, `eg`, `XX`,
  `+20`) fail with 500 and an empty body. `Dropdowns/Countries` still returns `[]`.
- **Questions back**:
  - (a) Did the change reach the dev server at 93.127.138.18:2222, or another environment?
  - (b) What are the exact accepted `countryCode` values (we understand a letter code such as
    "KSA" or "EG"), and where does the list come from, for example `Dropdowns/Countries`, which is
    empty on dev?
  - (c) For our next spec (my applications), can each application carry a created date and a
    status?
  - (d) The server accepts a `programId` that belongs to a different university than the
    `universityIds` sent. Programme ids are per university ("Diploma in Accounting" is 29 at APU
    and 272 at MMU), so should the request carry one programme id per university?
- Thank you: prod's catalogue (`departments`, `degrees`, `programs`) and `Universities` now answer
  without a session.

## The new contract, 2026-11-21

Thank you: the new application contract works on dev, and we have updated the app to it. What we
saw: one application per send, `Application/mine` lists them newest first, an empty list instead
of the 400 "No application yet.", per-university items (this answers our earlier question (d)),
and `Application/{id}`.

Requests and questions:

1. **`countryCode`**: which exact values are accepted? Every value we tried answers 400 "Unknown
   country code" (`"EG"`, `"KSA"`, `"SA"`, `"SAU"`, `"+20"`, `"XX"`). Could `Dropdowns/Countries`
   return them (it is still empty on dev)? Until then the app leaves the key out.
2. **Departments**: the same programme sits in different departments at different universities
   (458 of 493 shared programmes in our 2026-11-07 crawl), and a send whose items span
   departments is refused ("program does not belong to department 6"). Could each item be
   checked against its own programme's department, or `departmentId` be dropped or derived?
   Until then the app only offers universities in one department per application.
3. **Status**: could each application carry a status (for the "My applications" screen)?
4. **`sheetId`**: it is the same on all of a student's applications. Is it the `SheetId` that
   `Data/upload` and `Data/files` use?
5. **`createdDate`** has a `+02:00` offset in the apply reply but none in `mine` and
   `Application/{id}`: could it always carry an offset, or be UTC?
6. The department name "Buissness Administration" is misspelt.
7. **Repeats**: a second identical send creates a new application (no server-side check). Is that
   intended? The app warns the student before sending a repeat.
