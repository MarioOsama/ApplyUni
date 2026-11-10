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
