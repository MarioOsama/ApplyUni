# Contract: server calls for spec 006

Every reply below was captured on the dev server: the saved (wishlist) and catalogue ones on
2026-11-10 (`../api-samples-2026-11-10.json`), the apply ones on 2026-11-21 (§2), unless marked
**PROVISIONAL**. Envelope handling stays in `core/network/` (003's
`ApiResponseParser`); repositories map failures and the named 400 messages below. All calls need
a session (`401`, empty body, without one → 003's expiry handling).

Endpoints already exist in `core/network/api_endpoints.dart` (`applicationApply`,
`applicationMine`, `dropdownCountries`); `wishlist` and `wishlistProgram(id)` are added. `GET programs` gains the `q`
parameter (catalogue data source).

## 1. Saved (`features/saved/data/`)

| Call | Request | Success | Named failures |
|---|---|---|---|
| list | `GET /api/Wishlist` | 200 `data: [WishlistItem]`, newest first; `[]` when none | — |
| add | `POST /api/Wishlist/{programId}`, no body | 200 `data: {id, programId, createdDate}`; again → same entry | 400 `"Program not found."` → `SaveOutcome.programmeGone` |
| remove | `DELETE /api/Wishlist/{programId}` | 200 `data: true` | 400 `"Program is not in the wishlist."` → `RemoveOutcome.removed` (already gone) |

`WishlistItem`: `{id, programId, createdDate, program: {id, name, imageUrl, duration, intake,
feePerYear, feePerYearUsd, universityId, universityName, universityLogoUrl, degreeId, degreeName,
departmentId, departmentName}}`. `program: null` is **PROVISIONAL** (never seen).

Not used: `GET /api/Wishlist/{id}`, `GET /api/Wishlist/program/{programId}` (400 for "not saved";
the list answers the same question).

Fixtures (`test/fixtures/api/saved/`): `wishlist_list_empty_200.json`,
`wishlist_list_three_200.json`, `wishlist_add_200.json`, `wishlist_add_again_200.json`,
`wishlist_add_unknown_program_400.json`, `wishlist_remove_200.json`,
`wishlist_remove_not_saved_400.json`, `wishlist_no_token_401.json`.

## 2. Apply (`features/apply/data/`)

The apply contract changed on 2026-11-21 (research R16): captured on the dev server in
`~/Projects/apply_uni/api-captures/2026-11-21/` (dev, dev-by-id, dev-errors). Prod is not
captured yet (release blocker).

### 2.1 Send

`POST /api/Application/apply`, JSON:

```json
{ "fullName": "…", "phone": "+201012345678", "countryCode": "EG", "departmentId": 1,
  "items": [ { "programId": 29, "universityId": 1 }, { "programId": 272, "universityId": 7 } ] }
```

`departmentId` is the department of the programme the student started from (the selection's
subject); each item names that university's own programme record, in selection order. The
`countryCode` is the student's country on the form (data-model §2.3): the **two-letter code in
capitals** (`id` of an entry of `Dropdowns/Countries`, §2.3 below), **always sent**. On 2026-11-22
the dev server accepted `EG`, `EGY`, `ARE`, `AND`, `SA`, `SAU`, `KSA` and `eg`, all with 200 (on
2026-11-21 every value answered 400 "Unknown country code '<v>'"); it keeps one value per student,
overwritten by each send (research R17). The server checks every item against the one department
(400 "program does not belong to department N"), which is why AP.3 lists only universities whose
record is in the subject's department (data-model §1.1: final for V1).

Every send creates a new application, an exact repeat included.

| Reply | Maps to |
|---|---|
| 200 `data: {applicationId, items[…]}` | `ApplicationSent(applicationId: int, universityIds from items)` |
| 400 "Invalid items: (…): university not found." or "…: program not found." | `UniversitiesGone` (FR-034; Review refreshes and names what went) |
| 400 "Full name is required." | `ValidationFailure` keyed `fullName` |
| 400 "Select at least one program and university." | `ValidationFailure` keyed `universities` |
| 400 "Unknown country code '<v>'." | `ValidationFailure` keyed `country` (the form marks the Country field "Choose your country again"; since 2026-11-22) |
| other 400s ("does not belong to …") and 5xx | `ServerFailure` |
| 400 problem+json (not seen since the change; kept) | `ValidationFailure`, keys lower-camel |

Errors are the plain envelope `{success: false, message, data: null}`; the message is matched,
never shown (the UI shows its own localized text).

**Note, 2026-11-26 (spec 007):** since 2026-11-25 the dev server also refuses a send with 400
"Required documents missing: Attachment, Passport. Upload them first." (the message lists the
ones missing) until both documents are uploaded (`Documents/upload`). The table above is
unchanged; spec 007 adds the reply `DocumentsMissing` (the types named, both when none can be
read), and Review's documents step stops it before the send. Fixture:
`test/fixtures/api/apply/apply_documents_missing_400.json`. After a 200 the repository also tells
spec 007's Applications list to reload.

Fixtures (`test/fixtures/api/apply/`, from the 2026-11-21 captures): `apply_success_200.json`,
`apply_duplicate_200.json`, `apply_empty_items_400.json`, `apply_blank_name_400.json`,
`apply_unknown_university_400.json`, `apply_unknown_programme_400.json`,
`apply_mismatch_400.json`, `apply_mixed_department_400.json`, `apply_country_code_400.json`
(2026-11-21: the real "Unknown country code" shape; keep), `apply_old_body_400.json`,
`apply_no_token_401.json` (kept from 2026-11-10), and from 2026-11-22
`apply_country_code_200.json` (the send with `countryCode` "EG", from `apply_cc_EG.json`; the request
used the fake name "Devcheck Tester" and phone "+201012345678").

Retired with the old contract: `apply_updated_200`, `apply_country_code_500`, the problem+json
400s, `mine_none_400`, `mine_one_two_universities_200`, `mine_list_PROVISIONAL`.

### 2.2 Past applications

`GET /api/Application/mine`

| Reply | Maps to |
|---|---|
| 200 `data: {fullName, phone, countryCode, applications: [ {applicationId, sheetId, department, createdDate, items[…]} ]}` | `[PastApplication]` (newest first) |
| 200 `applications: []` | `[]` |
| failures | `Failure` (the duplicate check is skipped) |

Fixtures (`test/fixtures/api/apply/`): `mine_empty_200.json`, `mine_one_200.json`,
`mine_three_200.json`.

`GET /api/Application/{id}` (new, the same shape as one application) is not used by 006; spec 007
will. Since 2026-11-22 `data.countryCode` of `mine` holds the student's last country in capitals
(null before the first send); the app doesn't map it (personal data, not needed).

### 2.3 Countries (the form's Country field)

`GET /api/Dropdowns/Countries`, no body, **session needed** (401 without one, seen on prod,
2026-11-13; handled as the note at the top of this file says).

| Reply | Maps to |
|---|---|
| 200 `data: [ {id, name, iso, phoneCode} ]`: 239 entries on dev (2026-11-22); `id` ISO alpha-2 ("EG"), `iso` alpha-3 ("EGY"), `name` English in capitals ("EGYPT"), `phoneCode` without "+" ("20") | `ApplyCountry(code: id, serverName: name)` list, in the server's order; `iso` and `phoneCode` are read, not mapped |
| 200 `data: []` (as on dev before 2026-11-22) | `[]`: treated like a failed load for validation (the catalogue's code is accepted; Send isn't held back); the sheet shows "Couldn't load the countries" with Try again |
| failures | `Failure` (the sheet shows the error with Try again, or the offline state) |

The app names the countries itself: it joins the entry's `id` with the app's country names
(`assets/data/countries.json`, `iso`) and shows those names in the active language. 9 of the 239
codes have no name there and are dropped (AN, AQ, BV, CS, GS, HM, PN, TF, UM); 15 of the app's
countries are missing from the list and are not offered (AC, AX, BL, BQ, CW, GG, IM, JE, ME, MF, RS,
SS, SX, TA, XK) (research R17).

Fixture (`test/fixtures/api/apply/`): `countries_200.json` (the full captured reply, all 239).

## 3. Catalogue: programme search (`features/catalogue/data/`)

`GET /api/programs?q={name}&degree={levelId}&page={n}` (005's endpoint; `q` newly used). Case-
insensitive substring match; 15 per page; extra spaces find nothing, so `q` is the programme's
own name trimmed. Fixtures (`test/fixtures/api/catalogue/`): `programs_q_degree_200.json`
(Diploma in Accounting, degree 6, 15 hits, one page), `programs_q_two_pages_p1_200.json` and
`…_p2_200.json` (Mechanical Engineering, 17 hits), `programs_q_spaces_200.json` (0 hits).
