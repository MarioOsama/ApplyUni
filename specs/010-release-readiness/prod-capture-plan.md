# Prod capture plan (spec 010, T011)

**Spec**: [spec.md](spec.md) FR-004, FR-005, FR-045a, FR-002a · **Research**: R17, R23, R24, R25 ·
**Tasks**: T011 (this plan), T013 (read-only), T014 (writing flows), T015 (what each capture
resolves), T046 (demo accounts) · **Date written**: 2026-12-15

**Status: APPROVED by Maro on 2026-12-15 (answers D1 to D5 in section 7); nothing has been sent yet.** No request has been made to prod for this plan.
Maro approved the requests, the accounts and the budget (section 7) on 2026-12-15, before T013 (tasks.md rule 4).

This plan only lists what Claude will ask prod, with which account, and what it will write. Every
"expected" reply below is the dev reading (the fixtures under `test/fixtures/api/`). A prod reply
that differs is the point of the capture, not a failure: it becomes its own audit item (T013).

---

> **Changed 2026-12-17 (Maro):** the backend has no test-account flag. Wherever this plan says
> "flagged", read: every prod test account has the first name "ApplyUni" ("ApplyUni Review",
> "ApplyUni Review Two", and "ApplyUni Test Capture" for B18), and Abeer staff have confirmed in
> writing that they ignore and never forward applications from such students (outside-messages.md,
> message 2, item 11). Precondition 2 is that confirmation plus the two mailboxes. Budget approved
> by Maro on 2026-12-17 (A-096).

## 1. Purpose and rules

**Purpose.** FR-004: prove with replies captured on prod that prod serves what the app always shows
(saved programmes, documents, applications, countries, notifications, Google and Apple sign-in,
account deletion). The app has no switch that hides a feature, so if prod lacks one, the release
waits. The same captures replace the PROVISIONAL readings that only prod can settle (section 6).

**Server.** Prod is `https://system.abeereducation.com` (the base URL of `env/example.json` and
`env/prod.json`). No other host. Nothing in this plan touches the dev server, except where a row
says "dev" (there are none). No secret is written in this file.

**Rules (all from the spec, restated so Maro approves them with the plan):**

1. **Accounts.** Writes happen only on the **demo accounts** (R23): "ApplyUni Review" (the
   *main* account), "ApplyUni Review Two" (kept for the store reviewers; only created and flagged
   here) and a **third throwaway** (the *throwaway*: created, used for the Google and deletion
   flows and deleted in this run), and only **after the backend has flagged them as test accounts** (OR-32, T046). Reads without a session use no account. No
   real student's account, data or id is ever used (FR-045a).
2. **Once.** Each writing flow runs once on prod. Repeats, edge cases (limits, refused files,
   wrong passwords, lost replies, offline sends) run on the dev server and are not repeated here.
3. **Announced.** Before each write in Table B, Claude says what it is about to send, to which
   account and which count it uses from the budget, and waits if the row says "ask". Rows marked
   "approved with the plan" do not need a second OK once Maro signs section 7.
4. **Credentials.** The demo passwords live in mode-600 files outside the repo (`~/Projects/apply_uni/
   api-captures/<date>/prod/` style, as in specs 008 and 009), come from Maro's password manager or the
   GitHub secrets, are never printed or logged, and are **shredded** when the run ends. Tokens
   likewise.
5. **Masking.** Replies are masked before they are saved in the repo, as earlier fixtures were:
   names, emails and phones become fixed fakes (`Test`, `Student`, `student@example.com`,
   `01000000000`); tokens become the fake token with the real claim names; storage ids
   (`driveId`) and GUIDs become `FAKE-…` or the zero GUID; file bytes are never stored (the
   `documents/file_*.json` format: content type, size and magic bytes only); no host, no push
   address, no Firebase ID token. The unmasked raw replies stay outside the repo in
   `~/Projects/apply_uni/api-captures/<date>/prod/raw/` and are deleted when the audit closes. The
   catalogue (universities, programmes, departments, degrees, countries) is public data and is kept
   unmasked, as in `test/fixtures/api/catalogue/`.
6. **Stop and ask Maro** on anything unexpected: any 5xx, a different reply shape, an unexpected
   `401` with a valid session, a write whose reply looks like a failure but may have succeeded (a
   timeout on an upload, apply or create), or any reply that contains another person's data. Claude
   does not retry a write on its own and does not "clean up" by sending extra writes.
7. **Specimens only.** The documents are the specimen files from spec 007's tests (a JPG passport
   specimen, PDF and PNG attachment specimens). No real passport.
8. **Real back office.** The application lands in Abeer's real back office. That is why the account is
   flagged first (precondition 2). Claude does not send the application before the backend confirms
   the flag.

---

## 2. Preconditions

| # | Needed | Who | Gate for |
|---|---|---|---|
| 1 | CLAUDE.md v1.19 applied (§15 row 010 lists the re-checks on prod) | done | whole plan |
| 2 | The three accounts exist and the backend has **flagged all of them** (T046, OR-06, OR-32, OR-49). They are created in this plan's budget (rows B1, B17 and B18). The main account is flagged after B1 and before B3; "Review Two" after B17; the throwaway after B18 and before B19. Maro asks the backend once per account | Maro, backend | Table B from B3 on |
| 3 | Maro's OK of this plan and budget (section 7) | Maro | everything |
| 4 | Credentials in mode-600 files outside the repo | Claude, from Maro's password manager | rows with a session |
| 5 | **Google steps (B20 to B23):** prod Firebase done (R25 steps 1 and 2, T028), the first Play upload and the app-signing key's fingerprints (T039, T029), and a **Play-installed internal build** on an Android phone or emulator with Play services | Maro, Abeer's Android tester | B14, B15, B20 to B23 |
| 6 | A Google account whose email equals the **throwaway's** email (see decision D2) | Maro | B20 to B23 |
| 7 | Apple sign-in on prod needs the iPhone tester, the Apple services (OR-17, OR-18, OR-31) and a TestFlight build. **Out of this plan**: Apple is run by the iOS tester in the quality pass (T060) and recorded there. The prod Apple reply stays an audit item until then | iOS tester | not here |

If precondition 5 is late, Table A and the non-Google rows of Table B still run (T013, T014);
only B14, B15 and B20 to B23 wait.

---

## 3. Table A: read-only requests (writes: 0)

Every row is a `GET`. "Guest" means no `Authorization` header. "Main" means the main demo account's
session (the login in B2). Reads run in four steps: **A-1 probes**, **A-2 guest catalogue**, **A-3
main, before any write**, **A-4 main, after the writes of Table B** (they need the data the writes
create). T013 covers A-1 to A-3; A-4 runs at the end of T014 and is part of T014's evidence.

Fixture names are given without the folder `test/fixtures/api/`. A fixture is saved **only when the
reply is new or differs from dev's** (a prod `401` with no body that equals dev's is written as one
line in the audit, not as a second file).

### A-1. Route probes without a session (before any account is touched)

These answer one question cheaply: does prod have the route? `401` means it exists and wants a
session; `404` means it does not. A `404` on the documents routes stops the run (FR-004: the release
waits) and Claude reports to Maro before anything is created.

| # | Request | Account | Why (audit item or PROVISIONAL) | Fixture file | Writes |
|---|---|---|---|---|---|
| A1 | `GET /api/Dropdowns/Countries` | guest | 006: does prod serve the list; is it public. Dev answered `data: []` once, then codes | `apply/prod_countries_200.json` | 0 |
| A2 | `GET /api/Application/mine` | guest | 006 blocker: new application contract on prod (route exists?) | `applications/prod_mine_no_token_401.json` (only if not 401) | 0 |
| A3 | `GET /api/Application/999999999` | guest | 007: `Application/{id}` on prod (route exists?). The id is made up | `applications/prod_application_no_token_401.json` (only if not 401) | 0 |
| A4 | `GET /api/Documents/mine` | guest | 007 blocker: do the `Documents/*` routes exist on prod. Replaces the hand-made `documents/mine_prod_404.json` | `documents/prod_mine_no_token_401.json` | 0 |
| A5 | `GET /api/Documents/file/999999999` | guest | 007: the download route exists on prod. The id is made up | `documents/prod_file_no_token_401.json` (only if not 401) | 0 |

### A-2. Catalogue as a guest (public data, no account)

CLAUDE.md §15 records that prod served `Universities` without a session (2026-11-13) and
`departments`, `degrees`, `programs` (same day, read-only). These rows capture the replies for the
tests and give the figures. If any of them answers `401` without a session, Claude repeats it once with
the main session (A-3 budget, spare read) and reports a guest-mode break to Maro.

| # | Request | Account | Why | Fixture file | Writes |
|---|---|---|---|---|---|
| A6 | `GET /api/Universities` | guest | 005: shape on prod; **count of universities for the Welcome figure (R24)** | `catalogue/prod_universities_all_200.json` | 0 |
| A7 | `GET /api/departments` | guest | 005: shape on prod | `catalogue/prod_departments_list_200.json` | 0 |
| A8 | `GET /api/degrees` | guest | 005: shape on prod | `catalogue/prod_degrees_list_200.json` | 0 |
| A9 | `GET /api/programs?page=1` | guest | 005: shape on prod; **`total` for the Welcome programmes figure (R24)** | `catalogue/prod_programs_page1_200.json` | 0 |
| A10 | `GET /api/programs?q=<one common word>&page=1` | guest | 006: the `q` search on prod | `catalogue/prod_programs_q_200.json` | 0 |
| A11 | `GET /api/programs/{id}` (an id from A9) | guest | 005: one programme's fields on prod (fees, images, study mode) | `catalogue/prod_program_by_id_200.json` | 0 |
| A12 | `GET /api/programs/9999999` | guest | 001 FR-015: the error envelope on prod for a missing programme (dev: `400 "Program not found."`) | `catalogue/prod_program_not_found_400.json` | 0 |

Up to **3 spare reads** (`programs` filtered by `department`, `universityId` or `degree`) may be
needed to choose the programmes for the one application (B11): it needs one department with a
programme at two universities. They use only public data and are counted in section 5.

### A-3. Main account, before any write (the account is empty)

The main account's first sign-in is B2. These reads run right after it. They show **the empty
states** the app must handle on prod.

| # | Request | Account | Why | Fixture file | Writes |
|---|---|---|---|---|---|
| A13 | `GET /api/Wishlist` | main | 006: the list on prod (route exists, `401` without a session; never tested with an account). Empty list | `saved/prod_wishlist_list_empty_200.json` | 0 |
| A14 | `GET /api/Documents/mine` | main | 007: **brand-new account's `mine`** in the current shape; replaces `documents/mine_empty_200.json` (hand-derived) and `mine_prod_404.json` | `documents/prod_mine_empty_200.json` | 0 |
| A15 | `GET /api/Application/mine` | main | 007/006: empty `mine`; replaces `applications/mine_empty_200.json` reading | `applications/prod_mine_empty_200.json` | 0 |
| A16 | `GET /api/Notifications/GetNotifications` | main | 008 R4: dev wrote a "Welcome" notification at each sign-in; does prod? What fields and what `createdAt`; **time zone** (see section 6) | `notifications/prod_list_200.json` | 0 |
| A17 | `GET /api/Dropdowns/Countries` (with session) | main | **Only if A1 refused a guest**; otherwise skipped | (as A1) | 0 |
| A18 | `GET /api/Wishlist` with a **made-up bearer token** | none (fake token, no account) | 001 FR-015: the `401` for an invalid token on prod (dev: `unauthorized_401_invalid_token.json`) | `core/prod_unauthorized_401_invalid_token.json` | 0 |

### A-4. Main account, after the writes of Table B

| # | Request | Account | Why | Fixture file | Writes |
|---|---|---|---|---|---|
| A19 | `GET /api/Wishlist` | main | 006: the list with two saved programmes, newest first, and the programme's nested fields (the `program: null` item shape stays a hand-made edge case) | `saved/prod_wishlist_list_two_200.json` | 0 |
| A20 | `GET /api/Documents/mine` | main | 007: passport + one attachment, `uploaded`, `complete`, `maxAttachments` | `documents/prod_mine_complete_200.json` | 0 |
| A21 | `GET /api/Documents/file/{id}` (the passport) | main | 007: download on prod; content type and size (the preview uses it) | `documents/prod_file_jpg_200.json` | 0 |
| A22 | `GET /api/Documents/file/{id}` (the PDF attachment) | main | 007: the PDF preview path | `documents/prod_file_pdf_200.json` | 0 |
| A23 | `GET /api/Application/mine` | main | 006/007: one application with its items on prod | `applications/prod_mine_one_200.json` | 0 |
| A24 | `GET /api/Application/{id}` (own, from B11) | main | 007: one application by id, the shape the status notification will open (009) | `applications/prod_application_by_id_200.json` | 0 |
| A25 | `GET /api/Notifications/GetNotifications` | main | 008: after sign-ins, uploads and the send. Does an apply or upload create a notification on prod (dev: none)? Gives the own id for B12 | `notifications/prod_list_after_200.json` (only if it differs from A16) | 0 |

**Table A totals:** A-1 5 · A-2 7 · A-3 6 (A17 only if needed) · A-4 7 = **25 requests**, plus up to
3 spare catalogue reads. Writes: **0**.

---

## 4. Table B: writing flows, once each

"Script" means Claude sends the request from a capture script (as in specs 008 and 009), so the reply
is captured. "App" means the **Play-installed release build** sends it; its replies are not captured
(the release build hides bodies and has no dev tools), see decision D2. The "Writes" column says what
changes on prod. Order is the run order. Rows B3 to B12 run after A-3 and before A-4.

| # | Request | Account | Why (audit item) | Fixture file | Writes |
|---|---|---|---|---|---|
| B1 | `POST /api/Auth/create` (script; `userType: 2`, name "ApplyUni Review", the OR-06 mailbox, a random password) | creates **main** | 003: registration on prod; 009: `Auth/create` reply. Needed by T046 | `auth/prod_create_success_200.json` | 1 account created |
| B2 | `POST /api/Auth/login` (script; **no** `deviceToken`) | main | 003/009: the login reply on prod, with `hasPassword`. On dev each sign-in adds a "Welcome" notification (and the same may happen here: that is a write the backend sees). The flag (OR-32) must be done before B3 | `auth/prod_login_success_200.json` | 1 sign-in (may add 1 notification) |
| B3 | `POST /api/Wishlist/{programId}` (programme X, **kept**) | main | 006: add on prod; the reply the app maps | `saved/prod_wishlist_add_200.json` | 1 saved programme |
| B4 | `POST /api/Wishlist/{programId}` (programme Y, **kept**) | main | 006: seeds the second saved programme (R23); same shape as B3, no new fixture | none | 1 saved programme |
| B5 | `POST /api/Wishlist/{programId}` (programme Z, temporary) | main | 006: a programme to remove in B6 | none | 1 saved programme |
| B6 | `DELETE /api/Wishlist/{Z}` | main | 006: remove on prod | `saved/prod_wishlist_remove_200.json` | 1 saved programme removed |
| B7 | `POST /api/Documents/upload` multipart `Type=Passport`, `File` = specimen JPG | main | 007: upload on prod (blocker); the passport reply | `documents/prod_upload_passport_200.json` | 1 upload |
| B8 | `POST /api/Documents/upload` `Type=Attachment`, specimen PDF (**kept**) | main | 007: the attachment reply; seeds R23's attachment | `documents/prod_upload_attachment_200.json` | 1 upload |
| B9 | `POST /api/Documents/upload` `Type=Attachment`, specimen PNG (temporary) | main | 007: a file to delete in B10; same shape as B8, no new fixture | none | 1 upload |
| B10 | `DELETE /api/Documents/{id of B9's file}` | main | 007: delete on prod (blocker) | `documents/prod_delete_200.json` | 1 file deleted |
| B11 | `POST /api/Application/apply` (**one** send: the demo's name and phone, a country from A1, one department, items for **two universities** chosen with A9 to A12) | main | 006 blocker: the application contract on prod (one application per send, listed by `mine`, `countryCode`); 007: does prod refuse an application without both documents (B7 and B8 are done first, so the refusal is **not** tested here: that edge runs on dev) | `apply/prod_apply_success_200.json` | **1 application**, in Abeer's real back office (flagged account) |
| B12 | `POST /api/Notifications/ReadNotification?id={own unread id from A25}` | main | **008 R3: the success reply of mark-read** (PROVISIONAL, `read_provisional_200.json`). Runs only if the main account has an own unread notification (the "Welcome" of B2 if prod creates it). If none exists, the row is **not** run and the item stays accepted (FR-002a) | `notifications/prod_read_200.json` | 1 notification marked read |
| B13 | `POST /api/ContactUs/PostContactUs` (script; one short message marked as a test, from the main demo account; approved by Maro 2026-12-15, D5) | main | 009: Contact us on prod (dev: `200 "Message Sent successfully"`; a guest gets `401`). **Prod availability unknown**: if it fails (any status but 200, or a timeout), stop, record the reply and tell Maro; **no retry** | `contact/prod_contact_success_200.json` (or the failing reply, saved as it is, masked) | 1 contact message |
| B14 | **App**: sign in as main on the Play build (the app sends `deviceToken`) | main | 008: `deviceToken` accepted on prod. Evidence is that sign-in succeeds and the list opens. Push receipt is the quality pass's job (T060), not this plan | none | 1 sign-in; the phone's push address is stored if the server keeps it |
| B15 | **App**: sign out of main (the app sends `Auth/logout` with the real push address) | main | 008: the app's own sign-out on prod ends cleanly. Whether the server forgets the address stays an open, non-blocking backend question (FR-006) | none | 1 sign-out |
| B16 | `POST /api/Auth/logout` (script; body: a fake placeholder string, never a real push address) | main | 008: the success reply (dev: 200 envelope since 2026-12-14) | `auth/prod_logout_200.json` | 1 sign-out |
| B17 | `POST /api/Auth/create` (script; name "ApplyUni Review Two", the second OR-06 mailbox, a random password) | creates **"Review Two"** | R23: the reviewers' second account. Nothing else is sent from it in this run; it survives. The backend flags it | none (same shape as B1) | 1 account created |
| B18 | `POST /api/Auth/create` (script; a throwaway name, an email that can have a Google account, a random password) | creates **throwaway** | 003/009: the account the Google and deletion flows use; deleted in B24. The backend flags it before B19 | none (same shape as B1) | 1 account created |
| B19 | `POST /api/Auth/login` (script) | throwaway | a session for B24 | none | 1 sign-in |
| B20 | **App**: Google sign-in on the throwaway's email (`Auth/social-login`) | throwaway | 009 T088: prod accepts ID tokens from the prod Firebase project; expected `LinkRequired` | none (see D2) | 1 sign-in attempt |
| B21 | **App**: link with the password (`Auth/social-link`) | throwaway | 009: link on prod | none (see D2) | 1 provider linked |
| B22 | **App**: sign out, then B23 | throwaway | needed to prove a Google-only sign-in | none | 1 sign-out |
| B23 | **App**: Google sign-in again (`Auth/social-login`) | throwaway | 009: a linked account signs in with Google on prod | none (see D2) | 1 sign-in |
| B24 | `POST /api/Auth/remove-account` (script; body: the password) | throwaway | 009 / Apple rule: deletion on prod works and is final; the reply | `account/prod_remove_account_success_200.json` | **1 account deleted** |
| B25 | `POST /api/Auth/login` (script) with the deleted account's credentials | throwaway (gone) | 009: after deletion the sign-in is refused (dev: `400 "Invalid Email or Password"`) | `account/prod_login_after_remove_400.json` | 0 (a refused sign-in) |

**Not in the table** (decided with Maro, 2026-12-15): Apple sign-in and the Apple deletion path (see
precondition 7). `Auth/forgot-password`, `verify-otp`, `reset-password`, `change-password` (spec 004):
not part of FR-004's list, they send emails and would need a mailbox; they were captured on dev and
are not re-run on prod here.

**Table B totals:** **25 rows**: 19 by script and **6 by the app** (B14, B15, B20, B21, B22, B23).

---

## 5. Budget summary (ask: approve these totals)

| Kind | Count | Rows |
|---|---|---|
| Accounts created | **3** (main, "Review Two", throwaway) | B1, B17, B18 |
| Accounts deleted | **1** (the throwaway; "Review Two" survives) | B24 |
| Documents uploaded | **3** (passport, attachment kept, attachment deleted) | B7, B8, B9 |
| Documents deleted | **1** | B10 |
| Applications sent | **1** (lands in the real back office; flagged account) | B11 |
| Saved programmes added / removed | **3 added, 1 removed** (2 stay, as R23 needs) | B3 to B6 |
| Notifications marked read | **1** (only if an own unread one exists) | B12 |
| Providers linked | **1** (Google, Android) | B21 |
| Contact messages sent | **1** (main; prod availability unknown, no retry) | B13 |
| Sign-ins | script 3 (B2, B19, B25 refused); app 3 (B14, B20, B23) | |
| Sign-outs | script 1, app 2 | B15, B16, B22 |
| **Record-changing writes** (creates, uploads, deletes, send, saves, remove, mark-read, link, contact) | **16** (3 + 1 + 3 + 1 + 1 + 3 + 1 + 1 + 1 + 1) | |
| **Read requests** | **25** + up to 3 spare catalogue reads | Table A |
| Requests to prod in all | about **53** (25 to 28 reads, 25 rows of B, 6 of them by the app) | |

Against FR-045a's budget ("about 3 uploads, 1 delete, 1 application send, 1 account created and
deleted"): uploads, delete, send and the one deletion match. Beyond it, and approved by Maro on
2026-12-15: three accounts created instead of one (the main demo account, "Review Two" for the
reviewers and the throwaway that is deleted), the Wishlist writes, one mark-read, the Google link and
one Contact us message.

**What this plan does not do on prod (and where it runs instead):**

- Repeats of any flow, upload limits (10 attachments, 15 MB), refused file types, a second
  application, a duplicate application, saving twice, removing something not saved: **dev**
  (FR-045a), not repeated here.
- Wrong passwords, expired sessions, an application refused for missing documents, a missing
  country, an empty `items` list, malformed bodies: **dev** (already captured there).
- Offline, slow-network and lost-reply behaviour: **dev**, on a release build (quality pass).
- Real students' data, a real passport, any other student's file or id.
- The `Documents` access check without a session (FR-008a): **dev** (T012).
- A non-student account (the "students only" refusal text): no such account is available on
  prod and it is pre-accepted (FR-002a).
- Push delivery from prod, the status notification, Apple: the quality pass (T059 to T061).
- Back-office and agent endpoints: never (CLAUDE.md §1).

The quality pass (FR-049) also wants "one run of each writing flow against prod". FR-045a speaks of
one budget for the audit and the quality pass together. This plan uses all of it with scripts, so
the quality pass's prod lines would be reads plus the Android tester's sign-in; its writing flows
would run on dev, unless the second budget of decision D4 (approved in principle on 2026-12-15, details
to be approved before the quality pass) is used. That second budget is **not** part of this plan's totals.

---

## 6. What each capture resolves

Each row names the audit item or PROVISIONAL mark the capture answers and the parsing test the
fixture gets in T013 and T014. T015 then edits the DTO or mapper and removes the PROVISIONAL mark
and the fixture suffix in the same change, and sets the audit item to `resolved` with the fixture as
evidence. A capture that matches the dev reading only confirms it; one that differs gets its own
audit item first.

| Capture (rows) | Resolves | Parsing test (existing file that takes the new fixture) |
|---|---|---|
| A4, A14, A20, B7, B8, B10, A21, A22 (documents on prod) | **007 release blocker** (`Documents/*` on prod). Replaces `documents/mine_prod_404.json` (hand-made) and `mine_empty_200.json` (hand-derived) with captures | `test/features/documents/documents_fixtures_test.dart` (status, envelope, key fields, `driveId` only `FAKE-DRIVE-ID-NN` or null), `data/models/documents_models_test.dart`, `data/datasources/documents_remote_data_source_test.dart` |
| A13, A19, B3, B6 (Wishlist) | **006** `Wishlist` untested with an account on prod; the `program` nested fields | `test/features/saved` (the folder's models and data source tests, as for `saved/wishlist_*`) |
| A1, B11, A23, A24, A15 (countries, apply, `mine`, by id) | **006 release blocker**: the application contract on prod (one per send, `countryCode`, `mine`, `Application/{id}`) (whether prod refuses an application without documents is **not** tested here: B11 runs after B7 and B8, and the refusal is asked of the backend, OR-37, and checked on dev) | `test/features/apply/apply_fixtures.dart` (`applyFixtureNames`) and `apply_fixtures_test.dart`, `data/models/apply_models_test.dart`, `data/models/past_application_model_test.dart`; for 007 `test/features/applications` |
| A16, A25, B12, B2 (notifications) | **008 R3**: the real success reply of mark-read (`read_provisional_200.json`); **008 R4: the time zone of `createdAt`**, by comparing each "Welcome" item's `createdAt` with the `Date` header of the sign-in that created it (B2), recorded in the audit with the server `Date` (UTC) and the `createdAt` side by side, never accepted late (FR-002a); also whether apply or upload creates a notification | `test/features/notifications` (model and data source tests that read `list_dev_200.json` and `read_provisional_200.json`); a new `prod_read_200.json` replaces the hand-made one |
| B14, B15, B16 (deviceToken, logout) | 008: `deviceToken` accepted on prod; the `Auth/logout` reply (dev: 200 since 2026-12-14) | `test/features/auth` (logout and login tests; `auth/prod_logout_200.json`, `auth/prod_login_success_200.json`) |
| B20, B21, B23 (Google, app-driven) | **009 T088**: social-login and social-link on prod with the prod Firebase project; the LinkRequired and linked flows | no fixture unless D2 allows one; if one is captured, `test/features/social` models and data source tests (`social/prod_*.json`) |
| B1, B17, B18, B2 (create, login) | 003/009 `Auth/create` and the login reply (`hasPassword`) on prod | `test/features/auth` (`auth/prod_create_success_200.json`, `auth/prod_login_success_200.json`) |
| B24, B25 (remove-account) | **009 / Apple deletion rule**: deletion works on prod (`Auth/remove-account`); the tail of the 009/010 blocker | `test/features/account` (`account/prod_remove_account_success_200.json`, `account/prod_login_after_remove_400.json`) |
| B13 (Contact us) | 009: `ContactUs/PostContactUs` on prod (FR-004 does not list it; OR-36 does). If it fails the reply is the evidence and the audit item stays open | `test/features/contact` (`contact/prod_contact_success_200.json`, next to `contact_success_200.json`) |
| A6 to A12 (catalogue) | 005 prod shape; R24: **universities count** and **programmes `total`** for the Welcome figures (T030) | `test/features/catalogue/data/models/models_test.dart` and the data source and repository tests |
| A12, A18 (error shapes) | 001 FR-015: the envelope and the `401` on prod. If seen, the `core` shapes match, nothing else is needed; if they differ, core gets a new reading | `test/core/network` (envelope tests against `core/` fixtures); `catalogue/prod_program_not_found_400.json` joins `models_test.dart` |
| (not captured here) | Connect with a session, the "students only" text, the real push payload, the status notification (FR-002a) | stay `accepted` with the app's current reading; a later capture replaces them |

**Welcome figures (R24).** The programme count is `data.total` in A9's reply; the universities count
is the length of A6's list. Claude reports both to Maro; he approves the rounded figures
("2,500+ programmes", "28 universities" are the placeholders) before T030 writes them. No extra
request is needed.

---

## 7. Decisions for Maro and approval

**Decisions (Maro, 2026-12-15).**

- **D1: DECIDED 2026-12-15, yes.** The deletion is captured on a **third throwaway** created and
  deleted in this run (B18, B24), flagged by the backend like the others. "ApplyUni Review Two" is
  created and flagged (B17) and **survives** for the store reviewers. Budget: 3 accounts created,
  1 deleted.
- **D2: DECIDED 2026-12-15, observation is the evidence** for the app-driven rows (B14, B15,
  B20 to B23). The release build hides reply bodies and the Google ID token action is dev-only
  (spec 009 R0, CLAUDE.md §5), so no body is captured from the Play build. The screens show
  LinkRequired, the link and the sign-in (masked UI dump, no email), and each audit item is resolved
  with that evidence and Maro's **dated sign-off** (Maro, 2026-12-15). A prod-Firebase debug build
  that replays the token is not used. Still unknown, to confirm before B18: whether the throwaway's
  email can have a Google account. If it cannot, the fallback is a spare Gmail that creates its
  account through `Auth/create` with `idToken` (deleted with a fresh Google token, as on dev); that
  would be one more create and B18 to B21 would change, so Claude asks Maro first.
- **D3: DECIDED 2026-12-15, two universities** in the one application (B11).
- **D4: DECIDED 2026-12-15, yes.** A second, similar prod budget (about 3 uploads, 1 delete, 1 send,
  1 account created and deleted) for the testers' in-app run of each writing flow on the demo
  accounts. It is **approved separately before the quality pass** and is **not part of this plan's
  totals**.
- **D5: DECIDED 2026-12-15, yes.** One `ContactUs/PostContactUs` message from the main account (B13).
  Prod availability is **unknown**: if it fails, Claude stops, records the reply and does not retry.

**Endpoints whose prod availability is not known today** (the plan's rows decide it):
`Documents/upload`, `Documents/mine`, `Documents/file/{id}` and `DELETE Documents/{id}` (dev only on
2026-11-29; no prod reply ever seen); `Application/{id}`; `Application/apply` in its current contract
and `Application/mine` with the current shape; `Dropdowns/Countries` (whether it is public and
non-empty on prod); `Wishlist` POST and DELETE with an account (the route answers `401` without a
session); `Notifications/ReadNotification` with a session (the route answers `401` without one);
`Auth/social-login`, `social-link` and `remove-account` with real tokens and sessions (their no-token
and made-up-token replies matched dev on 2026-12-08, so the routes exist); `ContactUs/PostContactUs`
(now row B13).

**Approval.**

Approved by Maro: 2026-12-15, budget as written, with D1, D3, D4, D5 below.

Decisions: D1 yes, third throwaway (2026-12-15) · D2 observation is the evidence (2026-12-15) ·
D3 two universities (2026-12-15) · D4 second prod budget for the testers, approved separately before
the quality pass (2026-12-15) · D5 one Contact us message from main (2026-12-15)

Accounts to be used: main = "ApplyUni Review", reviewers' account = "ApplyUni Review Two" (created and
flagged, then untouched), throwaway (created, used for Google and deletion, deleted). Each is flagged
by the backend before its first write (main before B3, throwaway before B19). Claude starts T013
now that this line is filled in.
