# Note for the backend team: the catalogue API (Apply Uni app)

While building the app's university and programme discovery (2026-11-07), we read the whole
catalogue on the dev server (`Universities`, `departments`, `degrees`, all 171 pages of
`programs`). The app works with the data as it is. The points below would make it faster and
cleaner for students. They are ordered by impact.

## 1. Prod needs the catalogue, publicly

- `departments`, `degrees` and `programs` exist on the dev server only. The app's discovery can't
  ship to the stores until prod serves them.
- Prod's `GET /api/Universities` answers `401` without a session (checked 2026-11-05). Guests
  browse before signing in, so the catalogue endpoints must answer without a token on prod, as
  they do on dev.

## 2. Page size is fixed at 15 programmes

`GET /api/programs` always returns 15 items per page. To show "Engineering" with the universities
that teach it, the app has to read every page of every department named Engineering: **27
requests** for the biggest field, about 3 seconds even 4 at a time.

**Request**, either of:
- a `perPage` parameter (up to 500, say), or
- a field filter by name (or a field id shared by all its entries) that returns programmes
  grouped by university.

## 3. Field (department) names repeat, with typos and overlaps

158 department entries carry only 40 distinct names. The same name appears under up to 8 ids,
and one id holds programmes from up to 21 universities. The app merges entries by name and shows
every distinct name as spelled. Students will see the problems below until they are fixed at the
source:

- typos: "Buissness Administration";
- overlaps: "BUSINESS, MANAGEMENT, MARKETING", "Marketing Management", "Buissness
  Administration", "Human Resource"; "EDUCATION, PSYCHOLOGY", "Psychology", "Teaching", "Childhood
  Education"; "ENGINEERING", "Non-Engineering";
- mixed capitals: 49 entries are all upper case.

**Request**: one entry per field with a clean name (and an Arabic name, as degrees have), and
programmes pointing at it.

## 4. Data in the programme records

| Finding | Count | Request |
|---|---|---|
| `imageUrl` is a path without an address (`programs_images/…jpg`), while universities send full addresses | 2 of 2 images | Send full addresses. The app resolves paths against `https://abeereducation.com/storage/` meanwhile |
| `scholarshipPercentage` is never filled; `scholarshipFeePerYear` holds free text ("10% discount, $4170 after discount per year.", " $1000 discount on the first year") | 0 / 84 | Fill the percentage and the reduced fee as numbers, and keep the text as a note. The app shows the text as sent meanwhile |
| `studyMode` holds "4000" | the only filled one | Check the record (programme 1273) |
| `duration` is mostly a bare number ("3", "1.5") but sometimes text ("Full-time: 3 Years Part-time: 4 Years"), Arabic-Indic digits ("١") or a fee ("5200") | 1,920 numbers, 273 texts | Confirm the unit is years; fix the stray values. The app shows a bare number as "{n} years" and hides values above 10 |
| `feePerYear` mixes "2650", "7000$" and "USD14,829" | 2,166 filled | Agree one format, or send the currency separately. The app prints it as sent |
| `description` is never filled | 0 | Fill it if the website has it. The app shows "About this programme" when present |

## 5. Universities list vs programmes

- University **37** ("London South Bank of Malaysia") has 35 programmes but is **missing from
  `GET /api/Universities`**. The app shows those programmes with the name only, no logo or
  location, and can't open the university's page.
- University **8** is in the list but has no programmes.
- No university has a description, and the list has no single-university endpoint. Both are
  fine for now.

**Request**: add university 37 to the list (or hide its programmes), and check university 8.

## For reference: what works well (no change needed)

- The `{success, message, data}` envelope is consistent across every catalogue endpoint.
- `programs` reports `total` and `lastPage`, and a page past the last returns an empty list.
- An unknown programme id returns 400 "Program not found.", which the app shows as "We can't
  find this programme".
