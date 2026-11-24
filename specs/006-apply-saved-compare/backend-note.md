# Note for the backend team: applications and the wishlist (Apply Uni app)

This note started on 2026-11-10, while we were building multi-university applying, saved programmes
and compare. The dated sections below record each recheck on the dev server, in order. The "Status,
2026-11-23" section right below is the current list and the one to read first.

## Status, 2026-11-23

### Resolved

- One application per send, and `Application/mine` as a list, newest first, empty list when none
  (dev, 2026-11-21).
- Per-university items instead of comma-joined `uniId` / `uniName` (2026-11-21).
- `Application/{id}` (2026-11-21).
- Clear validation messages (2026-11-21).
- `countryCode` accepted, and `Dropdowns/Countries` lists 239 countries (2026-11-22).
- Prod serves the catalogue and `Universities` without a session, and `Wishlist` exists
  (2026-11-13).

### Open questions

The pointer after each question is the dated section where it was first raised.

*Countries and applications*

1. **Code form**: we send the two-letter `id` from `Dropdowns/Countries` ("EG", "SA"). The server
   also accepts three-letter codes ("EGY"). Is the two-letter code right? (2026-11-22, Q1)
2. **Validation**: "KSA" is accepted although the list has only "SA". Which values does the server
   still reject? (2026-11-22, Q2)
3. **One country per student**: `Application/mine` keeps one `countryCode` per student, and each
   send overwrites it. Intended, or should each application keep its own country? (2026-11-22, Q3)
4. **Missing countries**: the list lacks Serbia (RS), Montenegro (ME), South Sudan (SS), Kosovo
   (XK), Curaçao (CW) and Sint Maarten (SX), and still has dissolved entries CS (Serbia and
   Montenegro) and AN (Netherlands Antilles). Please update it. (2026-11-22, Q4)
5. **Broken three-letter codes**: 13 entries have `iso` "0  " instead of a code: AQ, BV, CC, CS, CX,
   GS, HM, IO, PS, TF, TL, UM, YT. (2026-11-22, Q6)
6. **Departments**: a send whose programmes sit in different departments is refused. The app offers
   only universities in one department, so this no longer blocks us. Could each programme be
   checked against its own department, or `departmentId` be dropped? (2026-11-21, Q2; 2026-11-22,
   Q5)
7. **Created date**: "+02:00" in the apply reply, no offset in `mine` and `Application/{id}`. Could
   it always carry an offset, or be UTC? (2026-11-21, Q5)
8. **Repeat sends**: the same application sent twice creates a second one. Intended? (2026-11-21,
   Q7)
9. **Typo**: a department comes back as "Buissness Administration". (2026-11-21, Q6)
10. **Prod**: is the new apply contract (`departmentId`, `items`, `countryCode`, `mine` as a list,
    `Application/{id}`) live on prod too? This is the app's remaining release blocker. (new)

*Needed for the next feature (my applications and documents)*

11. **Status**: neither `mine` nor `Application/{id}` has a status. Could each application carry
    one, with its list of values (for example from `Dropdowns/ClientStatuses` or
    `RequestStatuses`)? (2026-11-21, Q3)
12. **`sheetId`**: all of a student's applications share one `sheetId`. Is it the `SheetId` that
    `Data/upload` and `Data/files?sheetId=` need? (2026-11-21, Q4)

### Not rechecked since 2026-11-10

No answer yet on these from section 3. They are low priority.

- **Phone validation**: is `phone` checked, and in which format?
- **Duplicate programme records**: 77 repeated programme records at the same university and level.
- **Programme search**: `programs?q=` finds nothing when the text has extra spaces.
- **Slow first request**: 14.5 s after a quiet period, then 0.4-0.5 s.

## 1. One application per send (blocking)

*Resolved on dev, 2026-11-21: one application per send; `mine` lists them.*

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

*Resolved on dev, 2026-11-22: accepted; codes from `Dropdowns/Countries`.*

Any send that includes `countryCode` (for example `"+20"`) answers **500** with an empty body, and
nothing is saved. Sends without it work. `Dropdowns/Countries` returns an empty list on dev.

**Question**: what is `countryCode`? A dialling code, an ISO country code, or an id from
`Dropdowns/Countries`? Until we hear back, the app leaves it out and sends the full international
number in `phone` (`+201012345678`), the format `Auth/create` receives.

## 3. Smaller points

- **`uniId` / `uniName` are comma-joined strings** (`"5,6"`, `"جامعة Mahsa, جامعة MSU"`). An array
  of ids would be safer; university names can contain commas.
  *Resolved 2026-11-21 (per-university items).*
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

*Both points were resolved later (2026-11-21, 2026-11-22).*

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
   *Resolved 2026-11-22.*
2. **Departments**: the same programme sits in different departments at different universities
   (458 of 493 shared programmes in our 2026-11-07 crawl), and a send whose items span
   departments is refused ("program does not belong to department 6"). Could each item be
   checked against its own programme's department, or `departmentId` be dropped or derived?
   Until then the app only offers universities in one department per application.
   *No longer blocking (2026-11-22): see Status, question 6.*
3. **Status**: could each application carry a status (for the "My applications" screen)?
4. **`sheetId`**: it is the same on all of a student's applications. Is it the `SheetId` that
   `Data/upload` and `Data/files` use?
5. **`createdDate`** has a `+02:00` offset in the apply reply but none in `mine` and
   `Application/{id}`: could it always carry an offset, or be UTC?
6. The department name "Buissness Administration" is misspelt.
7. **Repeats**: a second identical send creates a new application (no server-side check). Is that
   intended? The app warns the student before sending a repeat.

*Still open on 2026-11-23: see Status, questions 7-9, 11, 12.*

## Recheck, 2026-11-22: countryCode works

Thank you: `countryCode` and `Dropdowns/Countries` now work on dev, and we have updated the app. We
checked with one throwaway student and 8 sends.

What we saw:
- `GET Dropdowns/Countries` answers 200 with 239 entries `{id, name, iso, phoneCode}`: `id` is the
  two-letter code ("EG"), `iso` the three-letter code ("EGY"), `name` English in capitals, `phoneCode`
  without "+".
- `POST Application/apply` with `countryCode` `AND`, `ARE`, `EG`, `EGY`, `KSA`, `SA`, `SAU` and `eg`:
  all 200 "Application submitted successfully" (on 2026-11-21 every value answered 400 "Unknown
  country code").
- `GET Application/mine` shows `data.countryCode` once per student: null before the first send, "EG"
  after the last send ("eg"), so it is stored in capitals and each send overwrites it.

The app now asks the student for a country (starting on their phone's) and sends the list's two-letter
`id`. Questions and requests:

1. **Which code form should we send?** The server accepted the two-letter and three-letter codes and
   `KSA`. We send the two-letter `id` from `Dropdowns/Countries` (for example "EG", "SA"). Please
   confirm.
2. **`KSA` is accepted although it is not in the list** (the list has "SA"). What does the server
   still reject, and which values must we avoid?
3. **`countryCode` is stored once per student and overwritten by each send.** Is that intended, or
   should each application keep its own country (so "My applications" can show it)?
4. **The list lacks Serbia (RS), Montenegro (ME), South Sudan (SS), Kosovo (XK), Curacao (CW) and Sint
   Maarten (SX)**, and has dissolved entries (CS, Serbia and Montenegro; AN, Netherlands Antilles).
   Please update it. Until then the app doesn't offer the missing countries, and a student whose phone
   is from one of them has to choose another country.
5. **Departments** (question 2 of 2026-11-21): this stays open, but it no longer blocks us. We keep
   "same department only" for V1 (the app lists only universities whose record of the programme is in
   the department of the programme the student started from). If you start checking each item against
   its own programme's department, or drop `departmentId`, we can lift the rule in a later release.
6. **Odd `iso` values in `Dropdowns/Countries`**: 13 entries have `iso` `"0  "` (a zero and two
   spaces) instead of a three-letter code: AQ, BV, CC, CS, CX, GS, HM, IO, PS, TF, TL, UM, YT. The app
   uses only `id`, so nothing breaks, but the field looks broken for them. Please fix or confirm.

Emulator check from the app, 2026-11-22 (one throwaway student, two sends): `Application/mine`
showed `countryCode` "SA" after the first send (the student picked Saudi Arabia) and "EG" after the
second (left on the phone's Egypt), with two applications. One value per student, overwritten by
each send: this is question 3 above.
