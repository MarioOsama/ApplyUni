# Release audit — Apply Uni 1.0 (spec 010)

- **Version**: 2.0.0 (the iOS app updates Abeer's live app, A-164)
- **Created**: 2026-12-15
- **Updated 2026-12-18** (Maro, Apple first): every row has a `platform` (`ios`, `android`, `both`) and the
  sign-off is per platform; new rows A-165 to A-169
- **Updated 2026-12-19**: A-060, A-100 and A-166 resolved; A-169 note (dry runs 50454006890 and 50455473198);
  A-169 resolved by the `v2.0.0-testflight` run 50484515070 (TestFlight builds 26495 and 26638)
- **Release candidate**: not built yet (commit and build numbers are filled when `v2.0.0` is tagged)
- **Sources**: spec.md "Release audit seed", the 90 PROVISIONAL lines in 45 files (2 by file name
  only) found on 2026-12-15, the code audit of 2026-12-15, CLAUDE.md §15 (the source of truth where
  spec documents disagree), `docs/backend-note-2026-12-14.md`,
  `specs/007-my-applications-documents/backend-note.md`, [outside-requests.md](outside-requests.md)
  (OR-nn)

Sign-off (FR-009), per platform (Maro, 2026-12-18: Apple first). Each row has a `platform`: `ios`,
`android` or `both`. The iOS line can be dated when no row that blocks iOS (platform `ios` or `both`)
is `open-blocks`; the Android line when no row that blocks Android (platform `android` or `both`) is
`open-blocks`. A-052 is the last row on each list: it is closed by the dating itself. The iPhone app
goes out first; Android-only rows stay open for the Android launch.

- iOS: ______
- Android: ______

## Summary

Rules (data-model.md): status is only `resolved`, `accepted`, `open-blocks` or `open-no-block`.
`accepted` and `open-no-block` need `Maro, YYYY-MM-DD` in `signoff`. `resolved` needs evidence.
`platform` is `ios`, `android` or `both`. Every file with a PROVISIONAL mark (content or file name, any
case) is named in a row (`tool/check_provisional_audit.dart`).

| Status | Count |
|---|---|
| open-blocks | 86 |
| open-no-block | 8 |
| accepted | 23 |
| resolved | 52 |
| **total** | **169** |

By platform (`both` rows count for each line):

| Platform | resolved | accepted | open-blocks | open-no-block | total |
|---|---|---|---|---|---|
| ios | 11 | 2 | 22 | 0 | 35 |
| android | 5 | 2 | 16 | 1 | 24 |
| both | 36 | 19 | 48 | 7 | 110 |

Open-blocks per line:

| Line | open-blocks |
|---|---|
| Blocks iOS (`ios` + `both`) | 70 |
| Blocks Android (`android` + `both`) | 64 |
| Android only (`android`, does not block iOS) | 16 |
| All open-blocks | 86 |

By area:

| Area | resolved | accepted | open-blocks | open-no-block | total |
|---|---|---|---|---|---|
| Provisional server replies | 4 | 5 | 3 | 4 | 16 |
| Prod captures | 4 | 0 | 7 | 0 | 11 |
| iOS lines never run | 0 | 0 | 10 | 0 | 10 |
| Android lines never run | 0 | 0 | 6 | 1 | 7 |
| Reviews by Maro | 11 | 1 | 4 | 0 | 16 |
| Hand-offs to release and release work | 15 | 1 | 13 | 0 | 29 |
| Backend answers | 1 | 1 | 1 | 3 | 6 |
| Store compliance, listings and store build | 4 | 0 | 18 | 0 | 22 |
| Abeer | 4 | 0 | 14 | 0 | 18 |
| Release pipeline and tooling | 9 | 1 | 10 | 0 | 20 |
| Known limitations | 0 | 14 | 0 | 0 | 14 |

### Blocks iOS (`open-blocks`, platform `ios` or `both`): 70

- A-004 (Claude, both): Documents list of a new account, and prod's documents replies
- A-006 (backend, both): Time zone of notification dates
- A-011 (iOS tester, ios): Everything Apple
- A-020 (backend, both): Application contract and country list on prod
- A-021 (Claude, both): Saved programmes on prod
- A-022 (backend, both): Documents endpoints on prod
- A-023 (Claude, both): Notifications on prod
- A-024 (Claude, both): Google sign-in, linking and account creation on prod
- A-025 (iOS tester, ios): Apple sign-in on prod
- A-026 (Claude, both): Account deletion and contact form on prod
- A-027 (iOS tester, ios): Both flavors side by side
- A-028 (iOS tester, ios): Arabic bold on iOS
- A-029 (iOS tester, ios): Auth device checks on iOS in EN and AR, including that a reinstall clears the old session...
- A-030 (iOS tester, ios): Password recovery on iOS
- A-031 (iOS tester, ios): Discovery on iOS
- A-032 (iOS tester, ios): Apply, Saved and Compare on iOS, including 006's T113 open cases (a country the server...
- A-033 (iOS tester, ios): Documents on iOS
- A-034 (iOS tester, ios): Push on a real iPhone
- A-035 (iOS tester, ios): Apple sign-in and the other iOS lines
- A-036 (iOS tester, ios): Full quality checklist on the TestFlight build
- A-049 (Maro, both): EN and AR store listings
- A-052 (Maro, both): Audit sign-off
- A-153 (Maro, both): Launch-screen copy promises status
- A-162 (Maro, both): Device-run setup for T059 and T060
- A-055 (Maro, both): Install id and location in crash reports
- A-057 (Maro, both): Sentry project settings
- A-058 (Claude, both): Readable crash reports
- A-065 (Claude, both): In-app Privacy and Terms links and the listings' privacy URL
- A-066 (Abeer, both): Public contact points re-check
- A-068 (Claude, both): Build-only failures the pull request checks cannot catch
- A-071 (Maro, both): Outside requests not sent yet
- A-076 (Claude, both): Quality checklist
- A-077 (Claude, both): Fails from the quality pass
- A-150 (Claude, both): Firebase user record left after deletion
- A-154 (Claude, both): Secure-storage log line
- A-155 (Claude, both): Image decoding errors
- A-156 (Claude, both): Release log scan for personal data
- A-079 (backend, both): What account deletion removes or keeps
- A-085 (Claude, both): Launch screen
- A-086 (Claude, both): App icons
- A-087 (Claude, ios): iOS privacy manifest
- A-088 (Claude, ios): Encryption key
- A-089 (Claude, ios): Declared languages
- A-090 (Maro, ios): Apple build checks
- A-092 (Claude, both): Privacy facts sheet
- A-093 (Claude, both): Store answers
- A-094 (Maro, both): Store answers entered in App Store Connect and Play Console by hand, with date and who...
- A-095 (Claude, ios): Review information
- A-096 (Maro, both): Prod demo accounts
- A-097 (Claude, both): EN and AR listings drafted in fastlane's metadata tree, within each field's limit, about...
- A-101 (Claude, both): Listings and screenshots uploaded and both consoles' previews checked in EN and AR....
- A-102 (Claude, both): Links check
- A-103 (Claude, both): Store rule re-check
- A-165 (Claude, ios): iPad support
- A-107 (Abeer, ios): APNs key and the Sign in with Apple Services ID and key
- A-111 (Abeer, both): Privacy policy in EN and AR at a public URL, from `privacy-facts.md`. Update 2026-12-18...
- A-113 (Abeer, ios): Encryption answer confirmed in writing, and whether a year-end self-classification report...
- A-114 (Abeer, both): Third-party content rights
- A-116 (Abeer, both): Two mailboxes on an Abeer domain for the demo accounts. Update 2026-12-18: a...
- A-117 (Abeer, both): Role-based review contact (team name, company phone, role mailbox) for the store...
- A-118 (Abeer, both): Testers named with dates
- A-151 (Abeer, both): Applications passed on to universities
- A-167 (Abeer, ios): The live 1.0.0's privacy policy URL replaced by Abeer's
- A-120 (Claude, both): Fastfile
- A-124 (Claude, both): `submit-review.yml` and `.github/workflows/README.md`
- A-128 (Claude, both): Prod Firebase in R25's order
- A-129 (Maro, ios): iOS signing secrets
- A-132 (Claude, both): Refusal checks
- A-133 (Maro, both): First tag `v2.0.0`
- A-135 (Maro, both): Repository setting "require actions pinned to a full-length SHA" turned on, Maro the only...

### Android only (`open-blocks`, platform `android`): 16

These do not hold the iOS line. Rows marked `both` that hold up the Android line are in the list above.

- A-037 (Android tester, android): Arabic bold on a real Android phone, isolated names, and TalkBack in EN and AR (icon-only...
- A-038 (Android tester, android): Auth checks on a real Android device (the emulator passed in October); account creation...
- A-039 (Android tester, android): Notifications on the device
- A-041 (Android tester, android): Apply form open cases
- A-042 (Android tester, android): Full quality checklist on the Play internal build on a real phone
- A-043 (Claude, android): Emulator sweep on the release candidate
- A-098 (Claude, android): Play icon and EN and AR feature graphics copied into the Play metadata tree.
- A-099 (Claude, android): Android screenshots on a 1080 x 1920 emulator with the demo account, EN and AR, no...
- A-108 (Abeer, android): Google Play account type
- A-109 (Abeer, android): Play Console account, app record and a service account limited to this app.
- A-110 (Abeer, android): Closed test
- A-112 (Abeer, android): Account-deletion request page in EN and AR, naming what is deleted and kept (waits for...
- A-160 (Abeer, android): IARC correspondence email
- A-126 (Maro, android): Upload keystore and Android secrets
- A-127 (Maro, android): First Play upload by hand from a dry-run AAB to Internal testing.
- A-130 (Claude, android): 16 KB page alignment


## Items

### Provisional server replies

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-001 | 001 FR-015 | Envelope edge replies — a 2xx reply that says it failed, and the 403 and 5xx error bodies, were never seen from the server; the parser reads them as server rejections (`lib/core/network/api_response_parser.dart`), so it needs a capture or Maro's acceptance. Accepted (2026-12-17): ships on the current reading. | Maro | both | accepted | close-out answers, Maro, 2026-12-17 | Maro, 2026-12-17 |
| A-002 | 006 FR-034 | Saved programme that left the catalogue — a wishlist item with `program: null` was never captured; the app drops it with a notice (`lib/features/saved/data/models/wishlist_item_model.dart`, `lib/features/saved/data/repositories/saved_repository_impl.dart`, `lib/features/saved/domain/entities/saved_fetch.dart`, `lib/features/saved/presentation/bloc/saved_effect.dart`, `test/fixtures/api/saved/README.md`, `test/fixtures/api/saved/wishlist_item_null_program_PROVISIONAL.json`); the README says it blocks nothing, but that is not a dated decision by Maro, so it stays open until he accepts it or a capture arrives. | Maro | both | open-no-block | Maro's decision of 2026-12-15 (does not block 1.0) | Maro, 2026-12-15 |
| A-003 | 006, 007 | Application list with missing names — a hand-made application item with null names and an application with no items was never captured (`test/fixtures/api/applications/README.md`, `test/fixtures/api/applications/mine_item_nulls_PROVISIONAL.json`); the README says it blocks nothing, but Maro has not recorded that, so it stays open until he accepts it or a capture arrives. | Maro | both | open-no-block | Maro's decision of 2026-12-15 (does not block 1.0) | Maro, 2026-12-15 |
| A-004 | 007 | Documents list of a new account, and prod's documents replies — `mine_empty_200.json` is hand-derived and `mine_prod_404.json` is hand-made; only dev was captured (`test/fixtures/api/documents/README.md`, `test/fixtures/api/documents/mine_empty_200.json`, `test/fixtures/api/documents/mine_prod_404.json`), to be replaced by the prod captures in A-022 (010 T015). Prod's no-session probe of `Documents/mine` answered 401, not 404, on 2026-12-16 (A-1 rows), so the hand-made 404 fixture is outdated; the reads with an account still wait on the demo accounts (T046). | Claude | both | open-blocks | — | — |
| A-005 | 008 R3 | Mark-read success reply — no successful reply of `ReadNotification` was ever captured; the app treats any 2xx as success (`lib/features/notifications/data/datasources/notifications_remote_data_source.dart`, `test/fixtures/api/notifications/read_provisional_200.json`, `test/fixtures/api/notifications/README.md`). | backend | both | accepted | spec 010 FR-002a (clarify, 2026-12-15); merged backend note item 1 | Maro, 2026-12-15 |
| A-006 | 008 R4 | Time zone of notification dates — `createdAt` has no offset or `Z`; the app shows it as written, so a phone outside Egypt can show a wrong "3h ago" (`lib/features/notifications/data/models/notification_model.dart`, `test/fixtures/api/notifications/README.md`), and the backend must answer because it is never accepted early (FR-002a). | backend | both | open-blocks | — | — |
| A-007 | 008 R11 | Real push message — no push was ever received from the backend; the app reads `notification: {title, body}` and `data.notificationId` (`lib/features/notifications/data/models/push_message_mapper.dart`, `lib/features/notifications/data/datasources/push_messaging_data_source.dart`, `lib/features/notifications/domain/entities/push_message.dart`, `test/fixtures/push/push_provisional.json`, `test/fixtures/push/README.md`). | backend | both | accepted | spec 010 FR-002a (clarify, 2026-12-15); merged backend note item 5 | Maro, 2026-12-15 |
| A-008 | 009 R16 | Application-status notification — `contentType` 3 and `value` = application id come from the backend guide, never from a real notification (`lib/app/push_tap_router.dart`, `lib/features/notifications/data/models/push_message_mapper.dart`, `lib/features/notifications/data/models/notification_model.dart`, `lib/features/notifications/domain/entities/notification_target.dart`, `lib/features/notifications/domain/entities/push_tap_intent.dart`, `lib/features/notifications/domain/entities/push_message.dart`, `lib/features/notifications/domain/entities/app_notification.dart`, `lib/features/notifications/presentation/bloc/notifications_list_state.dart`, `lib/features/notifications/presentation/pages/notifications_page.dart`). | backend | both | accepted | spec 010 FR-002a (clarify, 2026-12-15); merged backend note item 6; 009 T087 | Maro, 2026-12-15 |
| A-009 | 009 R1 | "Students only" refusal text — the reply for a staff (non-student) account on login, social login and create was never seen; no mark in the code today (`lib/features/auth/data/repositories/social_auth_repository_impl.dart`). | backend | both | accepted | spec 010 FR-002a (plan, 2026-12-15); merged backend note item 11 | Maro, 2026-12-15 |
| A-010 | 009 R2 | Connect with a session — the 200 body and the "already linked to this account" reply of `social-link` with a bearer were never saved (`lib/features/auth/data/repositories/social_auth_repository_impl.dart`, `lib/features/auth/domain/repositories/social_auth_repository.dart`, `test/fixtures/api/social/README.md`); Maro ruled it not a blocker, so the code mapping stays PROVISIONAL (backend note item 16). | backend | both | open-no-block | CLAUDE.md §15 (009 blockers); 009 plan, PROVISIONAL table | Maro, 2026-12-12 |
| A-011 | 009 R7, R24 | Everything Apple — Sign in with Apple, hints, Hide My Email, authorization withdrawal on deletion and AD.5b were built against fakes, with no Apple setup or iPhone run (`lib/core/auth/firebase_social_auth_service.dart`, `lib/features/auth/domain/entities/delete_account.dart`), closed by the iOS run A-035 and the Apple setup A-107. Update 2026-12-18 (Maro): the Hide My Email relay address may not receive the backend's emails until the backend's sending domain is registered with Apple; accepted as a known limitation, to be fixed after launch (A-168). | iOS tester | ios | open-blocks | — | — |
| A-012 | 009 R6 | Google client on Android — no `serverClientId` is passed on purpose; the app relies on the `default_web_client_id` that the Google services Gradle plugin generates from the web client (type 3) of the flavor's `google-services.json`, as dev does (`lib/core/auth/firebase_social_auth_service.dart`, `android/app/src/prod/google-services.json`). Prod's file had no OAuth client; it now has the upload key's Android client (type 1) and the web client (type 3). Still to do on a Play-signed build: add the Play app-signing key's SHA after the first Play upload (T029) and check Google sign-in on a device. | Maro | android | resolved | prod Firebase configs downloaded 2026-12-17 (Google enabled, upload key SHA registered); real REVERSED_CLIENT_ID in the prod xcconfigs | — |
| A-013 | 009 R6 | Prod iOS URL scheme — `GOOGLE_REVERSED_CLIENT_ID` held the placeholder `provisional-spec009`; it is now the prod plist's `REVERSED_CLIENT_ID` (`ios/Flutter/Debug-prod.xcconfig`, `ios/Flutter/Profile-prod.xcconfig`, `ios/Flutter/Release-prod.xcconfig`, `ios/Flutter/Debug.xcconfig`, `ios/Flutter/Release.xcconfig`). The iPhone check of Google sign-in is the iOS tester's (A-025, A-035). | Maro | ios | resolved | prod Firebase configs downloaded 2026-12-17 (Google enabled, upload key SHA registered); real REVERSED_CLIENT_ID in the prod xcconfigs | — |
| A-014 | 008 R2; 010 T008 | Stale notification-item marks — the list shape was captured on 2026-12-05 (`list_dev_200.json`), so the two R2 marks were stale and are removed (`lib/features/notifications/domain/entities/app_notification.dart`, `lib/features/notifications/data/repositories/notifications_repository_impl.dart`). | Claude | both | resolved | 008 plan R2 row (captured 2026-12-05); marks removed in 010 T008 | — |
| A-015 | 008 R2 | Hand-made edge-case notification list — `list_provisional_200.json` invents five items for parser edge cases (the field names are real) and four dev-only preview files copy it (`test/fixtures/api/notifications/list_provisional_200.json`, `lib/app/dev/notifications_preview_page.dart`, `lib/app/dev/notifications/notifications_preview_fixture.dart`, `lib/app/dev/notifications/notifications_preview_kinds.dart`, `lib/app/dev/notifications/notifications_preview_repository.dart`), so Maro decides whether to keep them as test data or accept them. | Maro | both | open-no-block | Maro's decision of 2026-12-15 (does not block 1.0) | Maro, 2026-12-15 |
| A-016 | 010 T006 | Files that only use the word "provisional" — iOS's provisional notification permission (`lib/features/notifications/data/datasources/push_permission_status.dart`, `lib/features/notifications/data/datasources/firebase_push_messaging_data_source.dart`, `lib/features/notifications/data/repositories/push_repository_impl.dart`) and two fixture READMEs saying "None is provisional" (`test/fixtures/api/auth/README.md`, `test/fixtures/api/catalogue/README.md`); no server reading is involved. | Claude | both | resolved | Read in each file on 2026-12-15: the word names an Apple permission state or says every fixture is a capture | — |

### Prod captures

Progress of 2026-12-16 (T013, read-only, no session, 13 requests): the A-1 route probes and the A-2 guest
catalogue are done and summed up in A-004, A-019, A-020, A-022, A-023 and A-062. The rows that need an
account wait on the flagged prod demo accounts (T046, A-078, A-096).

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-017 | 010 FR-005, R17 | Prod capture plan and budget — every prod request, its account and its writes (about 3 uploads, 1 delete, 1 application send, 1 account created and deleted) need Maro's written approval before T013 (T011, OR-50); the dev budget for T010 and T012 too. | Maro | both | resolved | prod-capture-plan.md approved by Maro 2026-12-15 (D1 third throwaway, D2 observation, D3 two universities, D4 second budget for the testers later, D5 one contact message) | — |
| A-018 | 003 | Guest browsing on prod — prod answers `GET Universities` without a session (read-only check 2026-11-13). | Claude | both | resolved | CLAUDE.md §15 (003's guest-mode blocker cleared); changelog 2026-11-13 | — |
| A-019 | 005 | Prod catalogue — prod serves `departments`, `degrees` and `programs` (read-only check 2026-11-13). | Claude | both | resolved | CLAUDE.md §15 (005's prod catalogue blocker cleared); changelog 2026-11-13; counted again as a guest on 2026-12-16 (A-2 rows done): 28 universities, all in Malaysia, 2,565 programmes, 40 departments, 8 degrees; `programs/{id}` with a made-up id answers 400 "Program not found.", as on dev | — |
| A-020 | 006 | Application contract and country list on prod — one application per send, a department and one programme per university, `countryCode`, `Application/apply`, `Application/mine` and `Dropdowns/Countries` captured with an account (inherited by 007). A-1 rows done 2026-12-16 (no session): `Application/mine` and `Application/{id}` each answer 401 on prod, so the routes exist; `Dropdowns/Countries` also answers 401 without a session (not public), so it is read with the main demo account (row A17) once T046 is done. | backend | both | open-blocks | — | — |
| A-021 | 006 | Saved programmes on prod — `Wishlist` list, add and remove with an account (prod answers 401 without a session, never tried with one). | Claude | both | open-blocks | — | — |
| A-022 | 007 | Documents endpoints on prod — `Documents/upload`, `Documents/mine`, `DELETE Documents/{id}`, `Documents/file/{id}` (dev only since 2026-11-29), and whether prod refuses an application until both documents are uploaded. Route existence answered on 2026-12-16 (A-1 rows done, no session): `Documents/mine` and `Documents/file/{id}` each answer 401 without a session on prod, not 404, so prod has the documents routes (the upload and delete routes stay unprobed); how they behave with an account, and the application refusal, still wait on the flagged demo accounts (T046) and the backend's answer (OR-37). | backend | both | open-blocks | — | — |
| A-023 | 008 | Notifications on prod — `GetNotifications`, `ReadNotification`, `Auth/login` with `deviceToken` and `Auth/logout` with the push address captured with a prod account (prod answers 401 without a session); merged backend note item 12. Prod's no-session probes on 2026-12-16 matched dev: a made-up bearer token answers 401 `invalid_token` (prod's `www-authenticate` adds `error_description="The signature key was not found"`, dev has none; body and mapping identical); nothing with an account yet. | Claude | both | open-blocks | — | — |
| A-024 | 009 | Google sign-in, linking and account creation on prod — `Auth/social-login`, `Auth/social-link`, `Auth/create` with `idToken`, using the prod Firebase project on a Play-installed Android build (R25 step 5). | Claude | both | open-blocks | — | — |
| A-025 | 009 | Apple sign-in on prod — the same endpoints with an Apple token from an iPhone, and whether the backend needs anything for it (merged backend note item 12). | iOS tester | ios | open-blocks | — | — |
| A-026 | 009 | Account deletion and contact form on prod — `Auth/remove-account` (password and a fresh provider token) and `ContactUs/PostContactUs` captured on a disposable account and a demo account; the approved plan (2026-12-15) includes one contact message and the deletion on a third throwaway. | Claude | both | open-blocks | — | — |
| A-158 | 010 T013 | Departments on prod — prod's `GET departments` lists 40 entries, one per name (ids 1, 44, 2, 4, 29, …); dev's fixture lists 158 entries with the same 40 names repeated under several ids. The app reads departments from the server it talks to, so it only ever sends prod's own ids. | Claude | both | resolved | prod 2026-12-16, no session: `test/fixtures/api/catalogue/prod_departments_list_200.json` parses (40 entries); `programs?department=1&page=1` on prod → 200, 134 programmes (one spare public read) | — |

### iOS lines never run

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-027 | 001 T075 | Both flavors side by side — `pod install`, run dev and prod on an iOS 15+ simulator, check "ApplyUni Dev" and "ApplyUni" install together. | iOS tester | ios | open-blocks | — | — |
| A-028 | 002 T103 | Arabic bold on iOS — primary button, ActionBar and tab labels in true bold, isolated names and `ltr()` values with no boxes or gaps. | iOS tester | ios | open-blocks | — | — |
| A-029 | 003 T076 | Auth device checks on iOS in EN and AR, including that a reinstall clears the old session and account creation. | iOS tester | ios | open-blocks | — | — |
| A-030 | 004 T051 | Password recovery on iOS — one-time-code autofill, save-password prompt and screen-reader announcements. | iOS tester | ios | open-blocks | — | — |
| A-031 | 005 T076 | Discovery on iOS — Explore, filters, programme and university pages in EN and AR (iOS part of the device checks). | iOS tester | ios | open-blocks | — | — |
| A-032 | 006 T084, T113 | Apply, Saved and Compare on iOS, including 006's T113 open cases (a country the server does not list, the field following the phone). | iOS tester | ios | open-blocks | — | — |
| A-033 | 007 QS 5, QS 7 | Documents on iOS — camera and photo permissions and their Arabic reasons, screen privacy in the app switcher, the Settings link, and whether iOS and the App Store list Arabic as a language. | iOS tester | ios | open-blocks | — | — |
| A-034 | 008 T064 | Push on a real iPhone — QS 1 to 19 with the APNs key (foreground banner, background, closed, tap, sign-out). | iOS tester | ios | open-blocks | — | — |
| A-035 | 009 T090 | Apple sign-in and the other iOS lines — QS16: Apple sign-in, Google URL scheme, Apple authorization withdrawal on deletion, "Continue with Apple" beside every Google button. | iOS tester | ios | open-blocks | — | — |
| A-036 | 010 T060, FR-047 | Full quality checklist on the TestFlight build — every line, EN and AR, text scale 1.3, slow and off network, fresh install and over an earlier build, push in all three states, camera and photos refused and allowed. Update 2026-12-18: the iPhone lines are also run on an iPad (simulator at least; a real iPad if the tester has one) with the iPad lines of A-165; the tester is an Abeer colleague (A-118). | iOS tester | ios | open-blocks | — | — |

### Android lines never run

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-037 | 002 T103 | Arabic bold on a real Android phone, isolated names, and TalkBack in EN and AR (icon-only controls read their labels, skeletons read "Loading"). | Android tester | android | open-blocks | — | — |
| A-038 | 003 T076 | Auth checks on a real Android device (the emulator passed in October); account creation needs Maro's approval for one more account. | Android tester | android | open-blocks | — | — |
| A-039 | 008 QS 5, QS 17 | Notifications on the device — QS 5 (guest, apply form, sign-in) and QS 17 (FCM unreachable: the 3 s limit) were never run on a device. | Android tester | android | open-blocks | — | — |
| A-040 | 008 QS 4 | Notification permission on an Android 12 phone — no API 32 image was run; Maro said skip because the permission states are unit-tested (decision 22). | Android tester | android | open-no-block | 008 quickstart (device checks table); 008 plan Complexity Tracking, decision 22 | Maro, 2026-12-14 |
| A-041 | 006 T113 | Apply form open cases — the +381 (Serbia) case, the country field following the phone while untouched, EN at 360 x 640, and the Arabic step indicator drawn "2 / 1". | Android tester | android | open-blocks | — | — |
| A-042 | 010 T059, FR-047 | Full quality checklist on the Play internal build on a real phone — every line, EN and AR, with the FR-047 conditions. | Android tester | android | open-blocks | — | — |
| A-043 | 010 T058 | Emulator sweep on the release candidate — 360 x 640 and a large AVD, EN and AR, text scale 1.3, offline and slow network (dev server for writes). | Claude | android | open-blocks | — | — |

### Reviews by Maro

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-044 | 002 T102 | Gallery sign-off — Maro signs the gallery against Claude Design and approves every derived state and theme value. Approved by Maro on 2026-12-17. | Maro | both | resolved | close-out answers, Maro, 2026-12-17 | — |
| A-045 | 003 T077 | Auth screens and strings review — Maro reported "All passed" on A.10 to A.13 on 2026-10-28 but never ticked the task; he decides: done (date) or accepted. Approved by Maro on 2026-12-17. | Maro | both | resolved | close-out answers, Maro, 2026-12-17 | — |
| A-046 | 005 T075 | Discovery frames, strings and plan-time decisions — U.17 was approved on 2026-11-09; the other drawn frames, the level sheet, the strings and the decisions are still to review. Approved by Maro on 2026-12-17. | Maro | both | resolved | close-out answers, Maro, 2026-12-17 | — |
| A-047 | 004 SC-006 | Stopwatch of a real password change — Maro times one real change to close SC-006. Approved by Maro on 2026-12-17. | Maro | both | resolved | close-out answers, Maro, 2026-12-17 | — |
| A-048 | 010 R11 | Release artwork — icon, Android themed and adaptive layers, iOS dark and tinted icons, Play icon, white launch screen, EN and AR feature graphic (`docs/design/release/`) wait for his review. Approved by Maro on 2026-12-17. | Maro | both | resolved | close-out answers, Maro, 2026-12-17 | — |
| A-049 | 010 FR-033, T052 | EN and AR store listings — Maro approves the texts before any upload. | Maro | both | open-blocks | — | — |
| A-050 | 010 T030 | Welcome screen copy — Maro approves the EN and AR figures once counted on prod (A-062). Approved (2026-12-17): "2,500+ programmes in Malaysia" in EN and AR. | Maro | both | resolved | close-out answers, Maro, 2026-12-17; T030 | — |
| A-051 | 005–009 | Native-reader check of the Arabic left by 005 to 009 — closed: Maro approved all of it. | Maro | both | resolved | spec 010 Clarifications (specify and plan, 2026-12-15) | Maro, 2026-12-15 |
| A-052 | 010 FR-009, T067 | Audit sign-off — Maro dates the iOS line and the Android line once the summary shows zero open-blocks. Update 2026-12-18 (Maro, Apple first): the sign-off is per platform. The iOS line can be dated when every row that blocks iOS (platform `ios` or `both`) is closed; the Android line when every row that blocks Android (`android` or `both`) is closed. Android-only rows stay open for the Android launch. This row is the last one on each platform's list: the line is dated when it is the only row left for that platform. | Maro | both | open-blocks | — | — |
| A-152 | 010 T011 D4 | Second prod budget for the testers — a second budget for the testers' in-app run of each writing flow, approved before the quality pass (FR-045a, D4). Approved (2026-12-17): the testers use TestFlight and Play internal testing, with one prod account per platform for the writing flows (about 2 uploads, 1 delete, 1 application, Saved add and remove, then the account is deleted); lines that need a dev build are recorded blocked. | Maro | both | resolved | close-out answers, Maro, 2026-12-17 | — |
| A-153 | 010 T010 (seen on device) | Launch-screen copy promises status — A.4 "You're in" says "Track every application — We'll tell you when anything changes", but 1.0 has no application status (FR-031); Maro decides the copy. T058 saw it on device (2026-12-16): the "You're in" screen after sign-up says "Track every application / We'll tell you when anything changes", and the notifications sheet promises news "when a university replies". Reworded on 2026-12-17 per Maro's choice (status and "university replies" promises removed in EN and AR); stays open until Maro checks the Arabic. | Maro | both | open-blocks | close-out answers, Maro, 2026-12-17 | — |
| A-157 | 010 T010 | Force-stopped app gets no pushes — an app force-stopped by the student receives no pushes until it is opened again (an Android rule); support can tell students to open the app once after a force stop, and Maro decides whether it becomes a known limitation. Accepted as a known limitation (2026-12-17). | Maro | android | accepted | close-out answers, Maro, 2026-12-17 | Maro, 2026-12-17 |
| A-159 | 010 FR-026, T044 (store-answers section 3) | Apple age rating override to 16+ — Apple calculates 4+ from the questionnaire; the app's audience is 16 and over (FR-026), so the draft uses "Override to Higher Age Rating" with 16+. Maro confirms that the override is wanted and that the 16+ statement goes on both listings and in Abeer's privacy policy (store-answers section 9). Confirmed (2026-12-17): override to 16+, and 16+ stated in both listings and Abeer's privacy policy. | Maro | ios | resolved | close-out answers, Maro, 2026-12-17; store-answers.md section 3 | — |
| A-161 | 010 FR-027, T044, T045 (store-answers section 7) | Second demo account for Play's App access — lead decision of 2026-12-16 (Maro may override): the App Store notes ask reviewers to create their own account to try deletion; "ApplyUni Review Two" goes only into Play's App access, entered by Maro by hand, with its credentials in his password manager only. No new secrets are needed. Maro confirms or overrides. Confirmed by Maro (2026-12-17). | Maro | android | resolved | close-out answers, Maro, 2026-12-17; store-answers.md section 7 | — |
| A-162 | 010 T057, T059, T060 (quality-checklist section 1) | Device-run setup for T059 and T060 — Maro answers: (1) how the testers get dev builds (an iOS dev build may not exist; then the iPhone `dev` lines are recorded `blocked: no dev build`); (2) the prod write budget per platform, one journey account each (password on Android, Apple on iPhone); (3) a prod Google test account for Q-SOC-01; (4) who sends a push to a store build (Claude may send test pushes to dev only); (5) a small iPhone for Q-DEVICE-01. The device runs cannot start without these answers. Partly answered (2026-12-17): Abeer staff run both platforms from TestFlight and Play internal testing, one prod account each (A-152); dev-build lines are recorded blocked. Still open: a prod Google test account for Q-SOC-01, who sends a push to a store build, and a small iPhone for Q-DEVICE-01 (asked in Abeer's message). | Maro | both | open-blocks | close-out answers, Maro, 2026-12-17 | — |
| A-163 | 010 T009 (privacy-facts open question 9), T044 | Privacy category choices — Apple has no government-ID type: Maro confirms the passport goes under Photos or Videos (images) and Other User Content (PDFs), and the push token under Device ID (Apple's own category for it is unverified, R1); Play's matching choices (Photos, Files and docs, Device or other IDs) too. Confirmed again on the submission date (A-103). He decides whether this blocks. Confirmed (2026-12-17): the drafted categories in both stores; re-checked on the submission date (A-103). | Maro | both | resolved | close-out answers, Maro, 2026-12-17; store-answers.md sections 1 and 11 | — |

### Hand-offs to release and release work

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-053 | 001 FR-018; 010 T022 | Release signing — the release build is signed with the debug key; needs a `release` signing config from env and a prod build that refuses the debug key. Done (T022): a prod release build refuses to build without `ANDROID_KEYSTORE_PATH`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD`. | Claude | android | resolved | 010 Phase 4, 2026-12-16; QS1.4: `flutter build appbundle --flavor prod --release` failed with the message naming all four; with a throwaway test key (keytool) the prod AAB is signed by that key; the dev release is still signed by the Android Debug certificate (apksigner) | — |
| A-054 | 001; 010 FR-013, T026 | Empty crash key accepted — a prod build with no `SENTRY_DSN` builds and runs with crash reporting off; prod release must refuse it. Done (T026): `Env` refuses an empty or missing `SENTRY_DSN` for a prod release build; the release workflow's own assert comes with T035 (A-122). | Claude | both | resolved | 010 Phase 4, 2026-12-16; `test/core/config/env_test.dart` | — |
| A-055 | 001; 010 FR-016, T025 | Install id and location in crash reports — the Dart scrubber drops the user but native events skip it; drop `contexts.device.id` and any `geo`, and set the native hooks where `sentry_flutter` 9.30.x allows. Dart side done (T025): the scrubber drops `contexts.device.id`, `device_unique_identifier`, `app.deviceAppHash` and the user (including geo, ip and id). Not reachable from Dart in `sentry_flutter` 9.30.1: native crash events (Android Java and NDK, iOS) skip Dart `beforeSend`, the plugin's native hooks take no Dart input, and the native SDKs add their installation id (`user.id`, device context) to native events. Maro must add server-side Advanced Data Scrubbing rules in Sentry removing `$user.id`, `$device.id` and `$user.geo.*` (with A-057); proved on raw events in T043 (A-058). Both stores' crash and diagnostics answers in `store-answers.md` (Apple's Crash Data and Performance Data "not linked", Play's crash logs and diagnostics "no ids") are entered as "not linked" only after T043 proves it. Server-side rules set on 2026-12-17 (A-057); proof on raw events in T043. | Maro | both | open-blocks | Dart side: 010 Phase 4, 2026-12-16; server rules and the T043 proof pending | — |
| A-056 | 010 FR-016, T025 | Session tracking — `enableAutoSessionTracking` is on by default and carries an install id; turn it off. Done (T025): automatic session tracking is off, forwarded to both native SDKs (no crash-free-sessions figure, A-146). | Claude | both | resolved | 010 Phase 4, 2026-12-16; `lib/app/bootstrap.dart` and the Sentry options tests | — |
| A-057 | 010 FR-016, T025, OR-46 | Sentry project settings — turn off geo enrichment and keep "Prevent storing IP addresses" on; record in this audit. Also: Advanced Data Scrubbing rules removing `$user.id`, `$device.id` and `$user.geo.*` (A-055); proved on raw events in T043. Both stores' crash and diagnostics answers in `store-answers.md` depend on these settings: "not linked" is entered only after T043 proves it (A-055, A-058). Done in Sentry on 2026-12-17 (Claude, Maro's request, his browser session): project `mario-osama/apply-uni-app` (id matches the prod DSN) has "Prevent storing IP addresses" and the data scrubber on, and an Advanced Data Scrubbing rule removing `user.id`, `user.geo.**` and `contexts.device.id`. Sentry has no separate geo switch; the location is removed by that rule. An organization token (`org:ci`, "applyuni-github-release-symbols") is in `SENTRY_AUTH_TOKEN`, with `SENTRY_ORG` and `SENTRY_PROJECT` set; the token file was shredded. Proof on raw events in T043. | Maro | both | open-blocks | Sentry project settings read back after saving, 2026-12-17 | — |
| A-058 | 001; 010 FR-017, T043 | Readable crash reports — prove SC-007 with a forced Dart error and a forced native crash from a crash-test build, and that raw events hold no personal field. | Claude | both | open-blocks | — | — |
| A-059 | 010 SC-007, T027 | Crash-test switch — a build-time flag that shows the test-error and native-crash actions only in a crash-test build; the strings must be absent from the store build. Done (T027): the `APPLYUNI_CRASH_TEST` const define (`lib/core/config/crash_test_build.dart`) shows the test-error and native-crash buttons on prod only when true. The SC-007 proof itself is T043 (A-058). | Claude | both | resolved | 010 Phase 4, 2026-12-16; in the prod release AAB's arm64 `libapp.so`, "Crash natively" and "Send test error" both occur 0 times while "Start exploring" occurs | — |
| A-060 | 001 FR-015; 010 QS3 | No development code in the store build — the 2026-12-15 prod APK held no dev strings and the import-graph test passes; to be re-proved on the signed store build. Update 2026-12-19: the signed dry run 50454006890 (dev 1f0f424) showed the AAB clean (no integration_test classes) and the IPA free of dev strings and of the dev server's host, but the IPA embedded `integration_test.framework`: Flutter 3.35's iOS pod helper installs dev_dependency plugins too. The release `ios` job now removes the dev-only plugins on the runner before building and refuses an app that still embeds one; re-proved by dry run 50455473198 (PR #19): the step logged "Left out of the iOS store build: integration_test" and the guard passed. | Claude | both | resolved | IPA build 26319 (run 50455473198): no `integration_test.framework`, no dev-tool strings, no dev server host, the only XCTest mention is Sentry's test-environment check; AAB of run 50454006890: no integration_test classes, no dev-tool strings, no dev server host | — — |
| A-061 | 009; 010 FR-018, T031 | Store ids for "Rate ApplyUni" — `playPackage` is known now; `appStoreId` waits for the App Store Connect record (A-106). Done in code (T031): `playPackage` is `com.abeereducation.applyuni`, so Rate now shows on Android (010 Phase 4, 2026-12-16); `appStoreId` is now `6757854719`, Abeer's existing App Store app (A-106, A-164), so Rate shows on iPhone as well (2026-12-17). | Maro | both | resolved | `AppContacts.defaultAppStoreId`; `app_contacts_test.dart`, `store_link_test.dart`, `about_section_test.dart`; T031 | — |
| A-062 | 003; 010 R24, T013, T030 | Welcome figures — "2,565 programmes" and "28 universities" are fixed text; count on prod read-only, write rounded figures in EN and AR ARB, update goldens. Counted on 2026-12-16 as a guest (A-2 rows): 28 universities and 2,565 programmes, which are the figures the Welcome text already carries; the ARB and goldens are not touched yet, and Maro approves the copy in A-050. Copy written (T030, 2026-12-16): EN "2,500+ programmes in Malaysia…", AR "أكثر من 2,500 برنامج…", "28 universities" unchanged; Maro's approval of the copy is still open (A-050). Figures approved with A-050 (2026-12-17). | Maro | both | resolved | prod count 2026-12-16 (2,565 / 28); close-out answers, Maro, 2026-12-17 | — |
| A-063 | 003; 010 R24 | "Synced across your devices" line — true since 006 (Saved is stored on the account); no change. | Claude | both | resolved | research R24; 006 Wishlist endpoints | — |
| A-064 | 003; 010 T021 | Welcome logo resolution — the 160 px mark is soft on 3x screens; re-export at 1x/2x/3x from `docs/design/brand/` and refresh goldens. Done (T021): the Welcome logo and mark are re-exported at 1x, 2x and 3x from `docs/design/brand/`. | Claude | both | resolved | 010 Phase 4, 2026-12-16 | — |
| A-065 | 009; 010 FR-019a, T047 | In-app Privacy and Terms links and the listings' privacy URL — move to the pages Abeer publishes for the app, per language, once A-111 is published. | Claude | both | open-blocks | — | — |
| A-066 | 009; 010 FR-029 | Public contact points re-check — support email, phones, WhatsApp numbers, support and marketing URLs confirmed before release (OR-08). | Abeer | both | open-blocks | — | — |
| A-067 | 009 plan (patched `firebase_auth`) | Patched `firebase_auth` 7.0.1 kept until the Flutter pin reaches 3.38 — the copy in `third_party/firebase_auth/` drops one iOS line that needs Flutter 3.38. | Claude | both | accepted | 009 plan, Complexity Tracking ("Patched copy") | Maro, 2026-12-12 |
| A-068 | 002; 010 T036, T040 | Build-only failures the pull request checks cannot catch — prod flavor compile, release signing and the iOS archive have never run in CI; the dry runs prove them. Partly proven (2026-12-16): the prod flavor compiled and the iOS archive built (unsigned) in dry run 1, and the AAB was signed with a throwaway key; real signing waits on T038 and T040. Signed Android build proven on 2026-12-17 (real upload key); the signed iOS IPA waits on T040. | Claude | both | open-blocks | release run 49751688826; release run 50054260090 on `dev` (`fff1e1a`, Run workflow, dry run), 2026-12-17 | — |
| A-069 | 010 T001 | CLAUDE.md v1.19 (release tooling, release command, row 010) applied with constitution 1.19.0, before any prod capture. | Claude | both | resolved | commit b73dbf4 | — |
| A-070 | 010 T002–T004 | Outside-requests note, ignore rules and the fastlane skeleton (Gemfile, Appfile) written. | Claude | both | resolved | commits 4ceec9c and 950e65c; `specs/010-release-readiness/outside-requests.md` | — |
| A-071 | 010 T002, OR-52 | Outside requests not sent yet — Maro sends each section to its owner and records the "Asked" dates. Update 2026-12-18: the Apple-first messages to Abeer and to the backend team are in `outside-messages.md`, section "Apple-first messages (2026-12-18)". | Maro | both | open-blocks | — | — |
| A-072 | 010 FR-008 | Stale statement in 004 — `specs/004-password-recovery/tasks.md` (T052 notes) says `Universities` is still 401 on prod; CLAUDE.md §15 cleared it on 2026-11-13; noted here, not rewritten. | Claude | both | resolved | CLAUDE.md §15 changelog 2026-11-13; spec 010 "Resolved from the brief" | — |
| A-073 | 010 FR-008 | Stale statements in 005 — `specs/005-university-discovery/spec.md`, `plan.md` and `backend-note.md` say prod lacks the catalogue and answers 401; §15 cleared it on 2026-11-13; noted here, not rewritten. | Claude | both | resolved | CLAUDE.md §15 changelog 2026-11-13; spec 010 "Resolved from the brief" | — |
| A-074 | 010 FR-008 | Stale statement in 006 — `specs/006-apply-saved-compare/spec.md` says §15's 005 blocker stays until prod is checked; checked read-only on 2026-11-13; noted here, not rewritten. | Claude | both | resolved | CLAUDE.md §15 changelog 2026-11-13; 006 plan (answered 2026-11-13) | — |
| A-075 | 010 FR-008 | Spec numbering — "spec 011" in 001 to 003 means today's 010, and "spec 010" in 004 and 005 means 008 or 009; noted, not rewritten. | Claude | both | resolved | spec 010 Clarifications, "Resolved from the brief" | — |
| A-076 | 010 T057 | Quality checklist — `quality-checklist.md` with lines from every quickstart of 003 to 009, the open iOS and Android lines and FR-047's conditions. | Claude | both | open-blocks | — | — |
| A-077 | 010 T061, FR-051 | Fails from the quality pass — each fail becomes an item here, is fixed and re-run on a new candidate, or Maro accepts it. | Claude | both | open-blocks | — | — |
| A-150 | 010 T009 (privacy-facts open question 3) | Firebase user record left after deletion — Google and Apple sign-in create a user record (provider id, email, name) in the Firebase Authentication project, and nothing deletes it when the student deletes their account; needs a decision (delete the Firebase user in the app at account deletion, or a backend or console clean-up) and must be declared in the privacy answers meanwhile. The deletion page must list the Firebase record as kept until this is decided (`store-answers.md` sections 2, 8 and 11); it adds no data type to either label. | Claude | both | open-blocks | — | — |
| A-154 | 010 T010 | Secure-storage log line — the release build logs `FlutterSecureStorage: Could not decrypt key` at each start after a data clear while the session still restores; confirm it is a stale entry and not a release-mode fault. | Claude | both | open-blocks | — | — |
| A-155 | 010 T010 | Image decoding errors — the release log shows `unimplemented` and `Invalid image data`, likely a university image format the decoder cannot read; check which image it is and that a fallback shows. | Claude | both | open-blocks | — | — |
| A-156 | 010 T010 | Release log scan for personal data — T010 counted 13 app log lines containing an at sign but the buffer was cleared before they were read; re-run a log scan on a release build in the quality pass. | Claude | both | open-blocks | — | — |

### Backend answers

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-078 | 010 FR-027, OR-32 | Demo accounts flagged as test accounts — the backend flags the two prod demo students (names given privately) so reviewers never touch real data. Superseded (Maro, 2026-12-17): the backend has no flag; every prod test account has the first name "ApplyUni" and Abeer staff ignore and never forward their applications. Getting staff to confirm that in writing is a precondition of A-096. | backend | both | resolved | close-out answers, Maro, 2026-12-17; `outside-messages.md` message 2, item 11 | — |
| A-079 | 009 note item 14 | What account deletion removes or keeps — applications, documents, saved items, notifications, push addresses, and for how long; the deletion page and the privacy facts cannot be written without it. | backend | both | open-blocks | — | — |
| A-080 | 007 requests 5-7; 010 FR-008a, T012 | Document access by storage id — checked on dev on 2026-12-16 with two throwaway students (A uploaded one specimen passport image; B is the second). Through the app's own endpoint the file is private: `GET Documents/file/{id}` answers 401 without a session, 200 with the image's bytes for A, and 404 "Document not found." for B, and B's `Documents/mine` does not list it. **But the file is also stored in Google Drive and is shared "anyone with the link"**: `Documents/mine` sends the phone the file's Drive id (`driveId`, 33 characters), and with that id alone, with no session and no Google sign-in, Drive's public download link answered 200 with exactly the uploaded bytes, Drive's thumbnail link answered 200 with a picture, and Drive's view page answered 200 and showed the stored file name. So an uploaded passport can be read by anyone who has its Drive id; the id is long and random (not guessable), but it travels to the phone in `Documents/mine` and is held by the back office. The result goes to the backend (docs/backend-note-2026-12-16.md, item 3, OR-34) with the question whether the files can be restricted. Whether prod's storage is shared the same way is unknown (not checked, no prod writes yet). Maro decides whether this blocks release; the decision is deferred to the end of the spec run. Accepted for 1.0 by Maro (2026-12-17); the backend is asked to make the files private after 1.0 (`outside-messages.md`). Checked the same day: neither store's form asks whether a stored file can be opened by link (Play asks about encryption in transit, which stays true over HTTPS, and about deletion requests), so `store-answers.md` stays accurate; the review notes and listings make no "only you can see" claim; Abeer's privacy policy must not claim documents are visible only to staff. | Maro | both | accepted | close-out answers, Maro, 2026-12-17; dev check 2026-12-16 (T012) | Maro, 2026-12-17 |
| A-081 | 009 note items 3, 4, 8, 9, 10, 15, 18 | Non-blocking backend questions — notification field meanings, test notifications, a push-address update endpoint, one address per phone, FCM tokens versus installation ids, refused-token replies, the Welcome notification on each sign-in; the note marks them "no" but Maro has not recorded that, so he decides whether to list them as open-no-block. | Maro | both | open-no-block | Maro's decision of 2026-12-15 (does not block 1.0) | Maro, 2026-12-15 |
| A-082 | 007 requests 5, 7-12 | Non-blocking documents requests — file types checked by content, old passport deleted from storage, size, date offsets, details per application, upload timing, a stable error code; Maro decides whether to list them as open-no-block. | Maro | both | open-no-block | Maro's decision of 2026-12-15 (does not block 1.0) | Maro, 2026-12-15 |
| A-083 | 008 note item 7 | `Auth/logout` and the push address — the backend confirms the address is removed (it answers 200 since 2026-12-14); not a release blocker, the question stays open. | backend | both | open-no-block | docs/backend-note-2026-12-14.md item 7; 010 FR-006 | Maro, 2026-12-15 |

### Store compliance, listings and store build

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-084 | 010 FR-014, T023 | Biometric permissions — the merged manifest carries `USE_BIOMETRIC` and `USE_FINGERPRINT` from `androidx.biometric`; remove with `tools:node="remove"` and add a merged-manifest check against an approved list. Done (T023): `USE_BIOMETRIC` and `USE_FINGERPRINT` removed with `tools:node="remove"`. Their source is `androidx.credentials:credentials:1.6.0`, pulled in by `google_sign_in_android` 7.2.11 and `firebase-auth` 25.0.0 (research R9 corrected). Google sign-in on a device after the change is re-checked in T058 (A-043). Re-checked (T058, 2026-12-16): Google sign-up passed on the emulator on the dev release build (`quality-results.md` Run 1, Q-SOC-01); the check on a real phone is Q-SOC-01 in T059 (A-042). | Claude | android | resolved | 010 Phase 4, 2026-12-16; T058 Run 1, Q-SOC-01 (emulator, API 37, dev release build, 2026-12-16); the merged prod release manifest has 8 permissions, all on `tool/android_permissions_allowed.txt` (`tool/check_android_permissions.sh` ok, `test/tool/check_android_permissions_test.sh` passes); the CI check joins `release.yml` with T035 (A-122) | — |
| A-085 | 010 FR-011, T019, T020 | Launch screen — still navy on both platforms; replace with the white launch screen and full-colour logo, no colour flash into Welcome. File work done (T019, T020): white splash on all API levels (`values-night` now has light parents), `LaunchImage` 1x/2x/3x and a white `LaunchScreen.storyboard`. Stays open until the look is seen on an installed build (T058, iOS tester A-036). | Claude | both | open-blocks | — | — |
| A-086 | 010 FR-011, T019, T020 | App icons — the Android adaptive icon has no monochrome layer and the iOS icon set has no dark or tinted variants; place the release artwork (A-048). File work done (T019, T020, `tool/place_release_art.py`): Android legacy icons, adaptive foreground and a new monochrome layer; iOS AppIcon 1024 any (no alpha) plus dark and tinted. Stays open until the icons are seen on an installed build (T058, iOS tester A-036). | Claude | both | open-blocks | — | — |
| A-087 | 010 FR-024, T024 | iOS privacy manifest — the app has no `PrivacyInfo.xcprivacy`; add one matching the privacy facts, then read the archive's privacy report. Added (T024): `ios/Runner/PrivacyInfo.xcprivacy` in the Runner target — no tracking; linked: Name, EmailAddress, PhoneNumber, PhotosorVideos, OtherUserContent, CustomerSupport, UserID, DeviceID; not linked: CrashData and PerformanceData (app-hang reports); APIs UserDefaults CA92.1 and FileTimestamp C617.1 + 3B52.1 (the app reads picker files' size). Stays open until the iOS archive's privacy report (T040) and Apple's mail (T042, A-090) prove it. | Claude | ios | open-blocks | — | — |
| A-088 | 010 FR-025, T024 | Encryption key — `ITSAppUsesNonExemptEncryption` is absent from `Info.plist`; set it to `NO` (Abeer confirms, A-113). Set (T024): `ITSAppUsesNonExemptEncryption` is `NO` in `Info.plist`; stays open until the iOS archive (T040) and Abeer's confirmation (A-113). | Claude | ios | open-blocks | — | — |
| A-089 | 010 R10, T024 | Declared languages — `CFBundleLocalizations` is absent; add `en` and `ar` so iOS and the App Store list Arabic. Set (T024): `CFBundleLocalizations` lists `en` and `ar`; stays open until the iOS archive (T040) and the iOS run show Arabic is listed (A-033). | Claude | ios | open-blocks | — | — |
| A-090 | 010 R8, R10, T042 | Apple build checks — ITMS-90111 (attach the first TestFlight build to version 2.0.0 in App Store Connect, no review; the iOS app updates Abeer's live app (A-164), so Apple may not raise it) and Apple's ITMS-91053 privacy mail after the first upload. Update 2026-12-19: builds 26495 and 26638 are uploaded; build 26495 finished processing ("Ready to Submit" in TestFlight), and no build is attached to version 2.0.0 yet; Maro checks the mailbox for any ITMS mail. | Maro | ios | open-blocks | — | — |
| A-091 | 010 R22, T010 | R8 shrinking — release-mode shrinking has never run with push, Google sign-in, upload and deletion; run a dev-flavor release build on the emulator and add keep rules if anything is stripped. | Claude | android | resolved | 010 T010, 2026-12-15: dev release APK on emulator — Google sign-in + Complete your account (Auth/create with token), notifications permission, Explore, passport upload via system photo picker (compressed), PDF attachment via Files, PDF preview (2 pages, FLAG_SECURE set), dev pushes: background + tap → list, foreground banner shown, cold start (process killed) + tap → list; account deletion with a Google proof → Welcome + toast. No keep rules needed. Dev throwaway #38 created and deleted; 5 dev pushes; 2 Google sign-ins; 2 uploads; nothing left on dev. | — |
| A-092 | 010 T009 | Privacy facts sheet — `privacy-facts.md` from research R15, the source for Abeer's pages and both stores' privacy answers. | Claude | both | open-blocks | — | — |
| A-093 | 010 T044 | Store answers — `store-answers.md`: App Privacy label, Data safety, age rating, target audience 16 and over, IARC, declarations, App access, review notes. Written (T044, 2026-12-16): `store-answers.md`, 12 sections, every answer traced to `privacy-facts.md` or a decision, with the drafts for Maro marked; stays open until Maro enters the answers in both consoles (T049, A-094). | Claude | both | open-blocks | `store-answers.md` (T044, 2026-12-16); entry record (section 12) still empty | — |
| A-094 | 010 T049 | Store answers entered in App Store Connect and Play Console by hand, with date and who recorded. Maro enters them himself with App Manager access in App Store Connect (2026-12-17). Update 2026-12-18: the live 1.0.0 record already has an App Privacy label (Name, Email, Phone, Contacts, Photos or Videos) that must be replaced by the answers in `store-answers.md`; its age rating is 4+ and Apple will ask the new Location Sharing and Dating questions (A-159 keeps the 16+ override); content rights already say Yes; only English (U.K.) exists, so Arabic (`ar-SA`) is added by 2.0.0. The Play half stays open for the Android launch. | Maro | both | open-blocks | — | — |
| A-095 | 010 FR-027, T045 | Review information — role-based contact and English review notes in `fastlane/metadata/review_information/`; demo credentials only from secrets. Update 2026-12-19: the 2.0.0 version page in App Store Connect still carries the App Review information copied from 1.0 (an old contact, an old demo account and a note about another login), which a TestFlight-mode upload leaves alone; the review upload must replace all of it with A-116 and A-117 before anything is submitted. | Claude | ios | open-blocks | — | — |
| A-096 | 010 FR-027, T046 | Prod demo accounts — create and seed the main and the disposable account (specimen passport, one attachment, one application, two saved programmes); passwords only in secrets. Budget approved (2026-12-17): 2 demo accounts and seeding (2 uploads, 1 application, 2 saved programmes), captures (1 upload, 1 delete, Wishlist add and remove, 1 contact message) and 1 disposable account created then deleted. No backend flag: Abeer staff ignore applications from the demo names. Waits on the two role mailboxes Abeer staff create. | Maro | both | open-blocks | close-out answers, Maro, 2026-12-17 | — |
| A-097 | 010 FR-030, T050, T051 | EN and AR listings drafted in fastlane's metadata tree, within each field's limit, about 1.0 only. | Claude | both | open-blocks | — | — |
| A-098 | 010 FR-036, T053 | Play icon and EN and AR feature graphics copied into the Play metadata tree. | Claude | android | open-blocks | — | — |
| A-099 | 010 FR-034, T054 | Android screenshots on a 1080 x 1920 emulator with the demo account, EN and AR, no personal data. | Claude | android | open-blocks | — | — |
| A-100 | 010 FR-034, T055 | iOS screenshots from the tester's simulators at 1320 x 2868 and 1206 x 2622 from `screenshot-shot-list.md`. Update 2026-12-18 (Maro): the screenshots are taken by the manual workflow `.github/workflows/store-screenshots.yml` on GitHub's macOS runners (iPhone 17 Pro Max at 1320 x 2868 and iPad Pro 13-inch at 2064 x 2752, EN and AR) with `integration_test`, signed in to the dev server with a throwaway dev account; the 6.3-inch size (1206 x 2622) is no longer needed because the 6.9-inch set scales down. The owner is now Claude (A-169); the iOS tester no longer takes them. Maro reviews them, then the account, its secrets and its local credential file are deleted. Update 2026-12-18 (Maro): the screenshots show only universities with English names (18 of the 28 have Arabic names in the catalogue, which dev and prod share); Abeer is asked to rename them (`outside-messages.md`, message A item 6), not a release blocker. Shot 07 is Profile with the email hidden by the test, not Notifications. Update 2026-12-19: Maro approved the 28 screenshots and merged PR #18; the dev account, its three `SHOTS_*` secrets and its local credential file were deleted the same day. | Claude | ios | resolved | `fastlane/screenshots/{en-GB,ar-SA}/` (iPhone69 and iPad13, 7 each) from run 50400248127, approved by Maro 2026-12-19 (PR #18) | — |
| A-101 | 010 T056 | Listings and screenshots uploaded and both consoles' previews checked in EN and AR. Update 2026-12-18: the iOS listing texts and screenshots (iPhone 6.9-inch and iPad 13-inch, EN and AR) go up first with a `vX.Y.Z-testflight` tag (A-169); the row closes when both consoles' previews are checked. Update 2026-12-19: the iOS half is uploaded (run 50484515070: `en-GB` and `ar-SA` texts, 28 screenshots, all processed); Apple's preview and the Play half are still to check. | Claude | both | open-blocks | — | — |
| A-102 | 010 SC-008, T064 | Links check — privacy, deletion, support and marketing URLs open and match the privacy facts on the submission date. | Claude | both | open-blocks | — | — |
| A-103 | 010 FR-029, T063 | Store rule re-check — every rule in the table below, including the items research R1 marks unverified, re-read on the submission date and recorded. Update 2026-12-18: re-read also Apple's iPad rule (QA1623) and the screenshot sizes now required for this app (iPhone 6.9-inch and iPad 13-inch; 6.1 or 6.3-inch optional). | Claude | both | open-blocks | — | — |
| A-165 | 010 Session 2026-12-18; R28; T071 | iPad support — the live App Store app 1.0.0 (`com.abeerEducation`) supports iPad, and Apple refuses an update that supports fewer devices (Apple QA1623), so 2.0.0 is built for iPhone and iPad. The phone layout runs on the iPad, portrait only, full screen; there is no tablet layout (Maro, 2026-12-18). Claude builds it universal, checks it on an iPad simulator (and on a real iPad if the tester has one) and takes the iPad 13-inch screenshots (A-169). | Claude | ios | open-blocks | — | — |
| A-166 | 010 Session 2026-12-18; T075 | China mainland removed from availability — Apple asks apps that are live in China mainland for a security assessment and an AI-content declaration by 2027-01-31, so the app is removed from that storefront (Maro, 2026-12-18). Done in App Store Connect, Pricing and Availability, with Maro's OK at the time (`store-answers.md` section 4). | Maro | ios | resolved | China mainland unticked alone in App Store Connect, Pricing and Availability, and confirmed on 2026-12-19 with Maro's OK; status "Processing to Not Available", 174 countries or regions left | — |

### Abeer

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-104 | 010 OR-10, OR-11 | Apple organization account — active, with Admin access for the release owner, and the Team ID. | Abeer | ios | resolved | OR-10 and OR-11 done 2026-12-17: account active, Maro has Admin, Team ID in the `APPLE_TEAM_ID` variable; the signed iOS dry run used it (2026-12-18, release run 50315054744) | — |
| A-105 | 010 OR-12, OR-14 to OR-16 | App ID capabilities (Push, Sign in with Apple), Apple Distribution certificate from our CSR, App Store profile "ApplyUni AppStore" and an App Manager API key. Done on `com.abeerEducation` (done by Claude with Maro's admin access, 2026-12-17): certificate expires 2027-12-17; profile "ApplyUni AppStore"; API key "ApplyUni CI". | Abeer | ios | resolved | OR-12, OR-14, OR-15, OR-16 done 2026-12-17; `apple-admin-guide.md` status; T040 notes | — |
| A-106 | 010 OR-13 | App Store Connect record — the record already exists: "Applyuni", Apple ID 6757854719, bundle id `com.abeerEducation`, primary language English (U.K.); the iOS app is its version 2.0.0 (A-164), so no record is created. The Apple id is in `AppContacts`. | Abeer | ios | resolved | OR-13 done 2026-12-17; `lib/core/config/app_contacts.dart` | — |
| A-107 | 010 OR-17, OR-18 | APNs key and the Sign in with Apple Services ID and key — needed for iOS push and Apple sign-in in both Firebase projects. Done 2026-12-17 (done by Claude with Maro's admin access, 2026-12-17): APNs key CF9NCV2Q82, Services ID `com.abeerEducation.signin`, Sign in with Apple key 2G9JV8W5JT; the Apple provider is enabled in prod Firebase Auth. Left: upload the APNs key to the new prod Firebase iOS app (and to dev), and the Sign in with Apple email relay registration (needs the backend's sending domain). | Abeer | ios | open-blocks | — | — |
| A-108 | 010 OR-01 | Google Play account type — organization or personal (a personal one needs a closed test of 12 testers for 14 days before production). | Abeer | android | open-blocks | — | — |
| A-109 | 010 OR-20 to OR-22 | Play Console account, app record and a service account limited to this app. | Abeer | android | open-blocks | — | — |
| A-110 | 010 OR-23, FR-044 | Closed test — only if the Play account is personal: 12 testers opted in for 14 days, then the production application. | Abeer | android | open-blocks | — | — |
| A-111 | 010 OR-02, FR-019 | Privacy policy in EN and AR at a public URL, from `privacy-facts.md`. Update 2026-12-18 (Maro): Abeer writes its own policy (we send `privacy-facts.md`). The live 1.0.0 already lists a generic TermsFeed page from 2025-09-03 that does not mention crash reports, Google or Apple sign-in, documents or universities; Abeer's policy must replace it before review (A-167). | Abeer | both | open-blocks | — | — |
| A-112 | 010 OR-03, FR-020 | Account-deletion request page in EN and AR, naming what is deleted and kept (waits for A-079). Update 2026-12-18: a web deletion page is a Google Play rule only; Apple needs in-app deletion, which spec 009 built, so this row no longer blocks iOS. | Abeer | android | open-blocks | — | — |
| A-113 | 010 OR-04, FR-025 | Encryption answer confirmed in writing, and whether a year-end self-classification report applies to Abeer. | Abeer | ios | open-blocks | — | — |
| A-114 | 010 OR-05 | Third-party content rights — Abeer may show the universities' names, logos and photos in the app and screenshots. Update 2026-12-18: the live 1.0.0 record already answers content rights Yes. | Abeer | both | open-blocks | — | — |
| A-115 | 010 OR-09 | EU trader declaration — verified business phone, email and a business document, entered in App Store Connect (an Admin or the Account Holder can). Filed by the Account Holder on 2026-12-18. | Abeer | ios | resolved | OR-09 done: App Store Connect, Business, ABEER AL GHADA SDN. BHD., Compliance: Digital Services Act, 27 countries or regions, Active, last updated 2026-12-18 | — |
| A-116 | 010 OR-06 | Two mailboxes on an Abeer domain for the demo accounts. Update 2026-12-18: a TestFlight-mode upload leaves out the App Review information (A-169), so this does not hold the TestFlight build; it is needed before review. | Abeer | both | open-blocks | — | — |
| A-117 | 010 OR-07 | Role-based review contact (team name, company phone, role mailbox) for the store reviewers. Update 2026-12-18: a TestFlight-mode upload leaves out the App Review information (A-169), so this does not hold the TestFlight build; it is needed before review. | Abeer | both | open-blocks | — | — |
| A-118 | 010 OR-19, OR-42, OR-43 | Testers named with dates — an iOS tester (Mac and iPhone, added to App Store Connect) and an Android tester (phone, on the Play internal list). Update 2026-12-18 (Maro): the iPhone tester is an Abeer colleague (OR-19), who also checks the iPad (simulator at least, a real iPad if they have one). | Abeer | both | open-blocks | — | — |
| A-151 | 010 T009 (privacy-facts open question 7) | Applications passed on to universities — applications may be passed on to universities, and if so both stores count it as sharing with third parties. Draft answer in `store-answers.md` (T044, 2026-12-16): Play Data safety "not shared", under Google's exemption for a transfer based on a specific user-initiated action the student reasonably expects. It holds only if Abeer forwards an application only to the universities the student chose in it, only to process that application, and its privacy policy says so. If any of the three fails, Name, Phone number, Photos, Files and docs, and Other user-generated content (applications and saved programmes) become "shared". The Data safety form is not submitted until Abeer answers. Apple's label does not change either way, but the policy must say who receives applications. Answered (2026-12-17): Abeer does not forward applications automatically, but when staff contact a university for a student they send the student's details and documents to the universities the student applied to. Play Data safety stays "not shared" under the exemption for a transfer the student initiates, on the condition that Abeer's privacy policy says those universities receive them for that application only (tracked with the policy, A-111); the condition is in Abeer's message. | Abeer | both | open-blocks | close-out answers, Maro, 2026-12-17 | — |
| A-160 | 010 T044 (store-answers sections 5 and 11), OR-07 | IARC correspondence email — the Play content rating questionnaire asks for an email; it needs a role mailbox on an Abeer domain (not a person's address). Linked to A-117 (OR-07, OR-08). | Abeer | android | open-blocks | — | — |
| A-167 | 010 Session 2026-12-18; OR-02; T049 | The live 1.0.0's privacy policy URL replaced by Abeer's — the record lists a generic TermsFeed page from 2025-09-03 that does not mention crash reports, Google or Apple sign-in, documents or universities. Abeer's own policy (A-111) must replace that URL in App Store Connect before review. | Abeer | ios | open-blocks | — | — |

### Release pipeline and tooling

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-119 | 010 T007 | PROVISIONAL gate — `tool/check_provisional_audit.dart` with its test, run in `ci.yml` and the release `prepare` job. Ran in both dry runs: `prepare` listed the `provisional` marks and, on a dry run, warned instead of refusing. | Claude | both | resolved | `test/tool/check_provisional_audit_test.dart`; `ci.yml` green on the branch; release run 49751688826 on `36dc389` (dry run 1) and 49764805707 on `75bf2bc` (dry run 2), 2026-12-16 | — |
| A-120 | 010 T033 | Fastfile — `ios release` and `android release` lanes that read env vars only. | Claude | both | open-blocks | — | — |
| A-121 | 010 T034 | Store metadata check — `tool/check_store_metadata.dart` for limits (keywords in bytes), required files and image sizes, in `ci.yml`. Runs in `ci.yml`; the release `prepare` job adds `--strict` (warning on a dry run, refusal for an upload). | Claude | both | resolved | `test/tool/check_store_metadata_test.dart` (55 tests, over-limit fields refused); `ci.yml` green on the branch; release run 49751688826 on `36dc389` (dry run 1) and 49764805707 on `75bf2bc` (dry run 2), 2026-12-16 | — |
| A-122 | 010 T035 | `release.yml` — tag trigger, `dry_run`, green-CI check, Android and iOS jobs, symbols, the temporary branch trigger. Done (T035): both dry runs green. Uploads are proven by the first tag (A-133); the temporary branch trigger goes in T062 (A-134). | Claude | both | resolved | release run 49751688826 on `36dc389` (dry run 1) and 49764805707 on `75bf2bc` (dry run 2), 2026-12-16; actionlint clean | — |
| A-123 | 010 T036 | First branch dry run — AAB refused for no keystore as designed, unsigned iOS archive, `Gemfile.lock` committed, minutes recorded. Done (T036), with one change from the plan: the AAB is signed with a throwaway key (artifact `android-aab-THROWAWAY-KEY-NOT-UPLOADABLE`) instead of being refused, so the signer, 16 KB and permission checks run before the real keystore exists. | Claude | both | resolved | release run 49751688826 on `36dc389`, 2026-12-16 (all jobs green; unsigned iOS prod archive, privacy manifest and entitlements checked); `Gemfile.lock` committed in `ffb2b00`; minutes in OR-44 | — |
| A-124 | 010 T037, FR-045 | `submit-review.yml` and `.github/workflows/README.md` — secrets, rotation, re-runs, adding a language, crash-test build. | Claude | both | open-blocks | — | — |
| A-125 | 010 T005, OR-44 | GitHub Actions minutes — Maro chose "skip for now" on the macOS minutes check; the first dry run records the real figure. Update 2026-12-18 (Maro): the repository is public, so GitHub Actions minutes are free (history scanned: no secrets or personal data). | Maro | both | resolved | OR-44: dry run 1 used about 12 macOS and 128 Linux minutes (2026-12-16). Maro made the repository public on 2026-12-18, so GitHub-hosted runners (macOS included) cost no minutes and the billing block is gone: CI and the signed dry run ran the same day (CI run 50308605396, release run 50315054744) | — |
| A-126 | 010 T038, OR-45, OR-46 | Upload keystore and Android secrets — Maro creates the keystore, adds the secrets and variables, and a signed dry run passes. Keystore made by Claude on 2026-12-17 (RSA 2048, 10 000 days, PKCS12, alias `upload`) in a mode-700 folder outside the repo; upload certificate SHA-256 `23:86:E5:3B:35:74:4E:4A:88:52:D0:57:C5:73:B3:B5:44:7A:B0:23:00:9A:3B:FD:57:B2:27:43:AA:EB:4C:7F`. Maro backs it up and adds the secrets; then a signed dry run. Signed dry run passed (2026-12-17): the AAB signer SHA-256 equals `UPLOAD_CERT_SHA256` ("The signer is the upload certificate"), 16 KB and permission checks passed, symbols uploaded to Sentry, build number 23796. Left: Maro's offline backup of the keystore folder. | Maro | android | open-blocks | release run 50054260090 on `dev` (`fff1e1a`, Run workflow, dry run), 2026-12-17 | — |
| A-127 | 010 T039, OR-27 | First Play upload by hand from a dry-run AAB to Internal testing. | Maro | android | open-blocks | — | — |
| A-128 | 010 T028, T029, OR-25 to OR-29 | Prod Firebase in R25's order — Google enabled and the upload key's SHA, config files, app signing key's SHA after the first upload, Google sign-in checked on a Play build. Maro (2026-12-17): Claude does these steps with the gcloud and Firebase command-line tools on the prod project, only these steps. Step 1 partly done (2026-12-17, Claude with the Firebase CLI): the upload key's SHA-1 and SHA-256 are registered on the prod Android app. Prod has no Firebase Authentication configuration yet (`CONFIGURATION_NOT_FOUND`); enabling Google sign-in creates the OAuth web client and consent screen, which only the Firebase console can do, so Maro clicks Authentication, Get started, Sign-in method, Google, Enable (with a support email); then Claude downloads the config files and wires them in (T028). | Claude | both | open-blocks | `firebase apps:android:sha:list` on abeer-applyuni, 2026-12-17 | — |
| A-129 | 010 T040, OR-47 | iOS signing secrets — certificate, profile, API key and review demo secrets added; a signed iOS dry run passes. Maro (2026-12-17): Abeer's Apple account admin creates the API key, certificate and profile for CI and gives Maro App Manager access in App Store Connect. Update 2026-12-17: the certificate, profile, API key and the GitHub secrets (not the review demo secrets) are set (done by Claude with Maro's admin access, 2026-12-17); the signed iOS dry run is left, and GitHub Actions billing must be fixed first. Update 2026-12-18: the signed iOS dry run passed on `dev` (`b287702`, release run 50315054744): a signed IPA (Apple Distribution, manual; 31 MB), certificate and profile "ApplyUni AppStore" both expire 2027-12-17, the app carries `aps-environment` and `com.apple.developer.applesignin`, the privacy manifest check passed. Left: the review demo secrets `REVIEW_DEMO_USER` and `REVIEW_DEMO_PASSWORD`, which wait on the prod demo accounts (A-096, T046). | Maro | ios | open-blocks | — | — |
| A-130 | 010 T035, T038 | 16 KB page alignment — check every `.so` in the AAB, plugins included, and `PAGE_ALIGNMENT_16K`; verify Google's enforcement date on the submission date. Dry runs: the 16 KB check passed on the AAB (throwaway key). Passed again on the signed AAB (2026-12-17). | Claude | android | open-blocks | dry runs 1 and 2, job android (2026-12-16); Google's enforcement date is checked on the submission date; release run 50054260090 on `dev` (`fff1e1a`, Run workflow, dry run), 2026-12-17 | — |
| A-131 | 010 R8, T036 | Xcode 26.6 on `macos-26` — the release job selects it explicitly; a toolchain bug means asking Maro about Flutter 3.35.7. Done: dry run 1 selected `/Applications/Xcode_26.6.app` and archived the prod iOS app; no toolchain bug. | Claude | ios | resolved | release run 49751688826, job ios, 2026-12-16 | — |
| A-132 | 010 T041 | Refusal checks — `v0.0.1`, a listing over its limit, a `provisional` value for an upload, and a re-run with a higher build number. Proven on the branch (2026-12-16): a re-run of the Android job alone got build number 22172 after 22171 (QS4.8; `prepare` computes one base per run, each job adds `run_attempt - 1`); dry run 1's `prepare` found the `provisional` marks in the five `ios/Flutter/*.xcconfig` files (prod iOS URL scheme, T028) and the listings failing `--strict`, and warned that an upload would be refused (the refusal path runs only for a tag); over-limit listing fields are refused by the check's tests and by `ci.yml`. Left: QS4.5 (`v0.0.1` refused, tag deleted), a fourth run that waits for Maro's go-ahead. | Claude | both | open-blocks | release run 49751688826 (dry run 1, warnings) and 49764805707 attempts 1 and 2 (dry run 2, build numbers 22171 and 22172); `test/tool/check_store_metadata_test.dart` | — |
| A-133 | 010 T042 | First tag `v2.0.0` — TestFlight build and Play draft, minutes and both results recorded. Update 2026-12-18 (Maro, Apple first): the iOS half is first done with a `vX.Y.Z-testflight` tag (A-169, iOS only, never submitted), then the strict tags; the Play draft half waits for the Android launch. Kept `both` because the row names both stores: Maro decides whether to split it when the first strict tag is cut. Update 2026-12-19: the iOS half's TestFlight-mode runs passed: 50471500809 (build 26495; iOS job 14 min) and 50484515070 (build 26638, texts and screenshots; iOS job 11 min). The strict `v2.0.0` tag and the Play draft are still to come. | Maro | both | open-blocks | — | — |
| A-134 | 010 T062, R26 | Temporary `push: branches: [010-release-readiness]` trigger removed from `release.yml` before the PR merges. Done (T062, 2026-12-17): both branch triggers removed from `release.yml` and `ci.yml`; a branch push is refused by `prepare`; docs updated. | Claude | both | resolved | T062 commit; actionlint clean | — |
| A-135 | 010 OR-51 | Repository setting "require actions pinned to a full-length SHA" turned on, Maro the only writer. Not switched on yet (2026-12-17): `subosito/flutter-action` (a composite action) calls `actions/cache@v5` by tag, and GitHub's rule is reported to apply to actions nested in composite actions, so CI and releases would fail. Fix first: replace that action with a pinned Flutter install step, then switch the setting on. | Maro | both | open-blocks | — | — |
| A-136 | 010 FR-042 | Free-plan residual risk — repo secrets without environment protection; a workflow on a branch could read them in principle, mitigated by Maro as the only writer, SHA-pinned actions, least-privilege keys, and no secret in `ci.yml`. | Maro | both | accepted | spec 010 FR-042; research R19; plan Complexity Tracking (P3) | Maro, 2026-12-15 |
| A-164 | 010 plan; Maro's decision | iOS ships as version 2.0.0 of Abeer's existing App Store app `com.abeerEducation` (Apple ID 6757854719, "Applyuni", primary language English (U.K.)) instead of a new app. The iOS prod bundle id, `ExportOptions.plist`, `fastlane/Appfile`, the iOS Sentry release, the prod `GoogleService-Info.plist` and the App Store id are changed to match; iOS listing texts are `en-GB`; the version is 2.0.0 for both platforms; Android keeps `com.abeereducation.applyuni`. | Maro | ios | resolved | `ios/Flutter/*-prod.xcconfig`, `release.yml` `IOS_BUNDLE_ID`, `fastlane/metadata/en-GB/`, `pubspec.yaml`; `apple-admin-guide.md` status | Maro, 2026-12-17 |
| A-169 | 010 Session 2026-12-18; R29; T070, T072 to T074 | TestFlight mode and the screenshot workflow — a tag `vX.Y.Z-testflight` uploads the signed iOS build with the App Store texts (`en-GB`, `ar-SA`) and screenshots, leaving out only the privacy policy URL and the App Review information; it never submits and builds no Android (`release.yml`, `fastlane/Fastfile`, `tool/check_store_metadata.dart --testflight`). `.github/workflows/store-screenshots.yml` (manual) takes the iPhone 6.9-inch and iPad 13-inch screenshots in EN and AR on GitHub's macOS runners with `integration_test` (approved by Maro, 2026-12-18), signed in to the dev server with a throwaway dev account whose credentials live only in GitHub secrets. Done when both are proven by a run and Maro has approved the screenshots; the account, its secrets and its local credential file are then deleted. Update 2026-12-19: the screenshot half is done (run 50400248127, approved, account, secrets and file deleted); the TestFlight half waits for the first `v2.0.0-testflight` run. Update 2026-12-19: the TestFlight half is proven. The first run (50471500809, commit 14e8407) uploaded build 26495 and then stopped on the metadata path (fixed in PR #21). The second run (50484515070, commit c8f0aa9, same tag moved) uploaded build 26638 and the `en-GB` and `ar-SA` texts and the 28 screenshots (7 iPhone 6.9-inch and 7 iPad 13-inch per language, all processed), checked in App Store Connect: version 2.0.0 is "Prepare for Submission", no build attached, manual release, nothing submitted. fastlane's precheck (warnings only) flagged the word "Google" in both languages' description and What's New: it is the Google sign-in, not another platform, so the texts are left for Maro's listing review (A-049). | Claude | ios | resolved | run 50484515070; TestFlight builds 26495 and 26638 | — |

### Known limitations

Accepted gaps in 1.0; each has its sentence in "Known limitations in 1.0" below.

| id | source | description | owner | platform | status | evidence | signoff |
|---|---|---|---|---|---|---|---|
| A-137 | 010 FR-007; CLAUDE.md §1 | No application status in 1.0. | Maro | both | accepted | CLAUDE.md v1.16 (2026-11-25); spec 010 FR-007 | Maro, 2026-11-25 |
| A-138 | 010 FR-007; 009 Out of Scope | No profile editing — name, email and phone cannot be changed in the app. | Maro | both | accepted | 009 spec, Out of Scope (specify, 2026-12-08); spec 010 FR-007 | Maro, 2026-12-08 |
| A-139 | 010 FR-006, FR-007 | Signed-out phone may still be known to the server for pushes — the phone cancels its own address at sign-out, but the backend's record may stay. | Maro | both | accepted | spec 010 FR-006; clarify (2026-12-15); merged backend note item 7 | Maro, 2026-12-15 |
| A-140 | 010 FR-007; 007 FR-017 | Uploads stop when the app is closed, the student signs out or the session expires. | Maro | both | accepted | 007 spec FR-017; spec 010 FR-007 | Maro, 2026-12-15 |
| A-141 | 010 FR-007; 008 specify | The push address refreshes only at the next sign-in; a session lasts up to 7 days. | Maro | both | accepted | 008 spec specify (2026-12-03); merged backend note item 8 | Maro, 2026-12-03 |
| A-142 | 010 FR-007; 008 QS 14 | Offline sign-out cannot cancel the phone's push address until the student retries. | Maro | both | accepted | 008 plan Complexity Tracking ("Accepted offline sign-out gap"); 008 quickstart QS 14 | Maro, 2026-12-03 |
| A-143 | 010 FR-007; CLAUDE.md v1.17 | Sign in with Apple is offered on iPhone only; Android uses Google or email and password. | Maro | ios | accepted | CLAUDE.md v1.17 (2026-12-08) | Maro, 2026-12-08 |
| A-144 | 010 FR-007; 002 clarify | Phones only — iPads run the iPhone layout in compatibility mode and Android tablets get the phone layout. Update 2026-12-18 (Maro): the app now runs on iPad with the phone layout (portrait only, full screen) because the live App Store app supports iPad and Apple refuses an update that supports fewer devices (A-165); tablet layouts stay out of scope, and Android tablets still get the phone layout. | Maro | both | accepted | 002 spec clarify (2026-10-24); spec 010 FR-007 | Maro, 2026-10-24 |
| A-145 | 010 FR-017; plan P2 | Android native (Java and Kotlin) crash frames stay unreadable in Sentry; Google Play's crash view covers them. | Maro | android | accepted | spec 010 FR-017; research R0 (P2) | Maro, 2026-12-15 |
| A-146 | 010 R7; plan approval | No crash-free-sessions figure — automatic session tracking is off so no install id is sent. | Maro | both | accepted | research R7; plan Complexity Tracking ("Automatic session tracking off") | Maro, 2026-12-15 |
| A-147 | 010 FR-007; 009 plan | Long waits — sign-in, account creation and the two social endpoints wait up to 60 s because the server is sometimes slow (merged backend note item 13). | Maro | both | accepted | 009 plan Complexity Tracking (60 s receive timeout) | Maro, 2026-12-12 |
| A-148 | 010 FR-007; 009 clarify | Guests cannot send the contact form — the server answers 401, so guests see the direct contacts and a sign-in card (merged backend note item 17). | Maro | both | accepted | 009 spec clarify (2026-12-08), CT.9 | Maro, 2026-12-08 |
| A-149 | 010 FR-007; 005 spec | Server data is shown as sent — names, fields, durations, fees and locations keep the catalogue's spelling and format, including typos. | Maro | both | accepted | 005 spec FR-011 ("as the catalogue spells it"); spec 010 FR-007 | Maro, 2026-12-15 |
| A-168 | 010 Session 2026-12-18; 009 | Sign in with Apple private email relay after launch — students who hide their email may not get the backend's emails until the backend's sending domain is registered with Apple; known limitation of 2.0.0, fixed after launch. | Maro | ios | accepted | Apple-first decisions, Maro, 2026-12-18 | Maro, 2026-12-18 |

## Known limitations in 1.0

One plain sentence per accepted item (FR-007), each tied to its row. Support staff can use them as
written.

- A-005: If the server's real reply to marking a notification as read differs from what the app
  expects, a notification may fail to be marked read, or look read on the phone until the list is
  refreshed.
- A-007: If the backend's real push message differs from what the app expects, a notification may
  arrive without its title or text, or tapping it may only open the notifications list.
- A-008: A notification about an application's status may not open that application when tapped; it
  opens the notifications list instead.
- A-009: A staff account that tries to sign in or register may see a general message instead of the
  server's explanation that the app is for students only.
- A-067: Sign-in uses a patched copy of Firebase's sign-in library until the app's Flutter version
  reaches 3.38.
- A-136: The release secrets sit on GitHub's free plan, where a workflow on a branch could in
  principle read them; only Maro can push, and each store key has only the rights it needs and can
  be revoked.
- A-001: If the server ever answers with an error shape the app has not seen, the student sees a general error message.
- A-080: Uploaded documents are stored by the server in Google Drive with link sharing, so anyone who obtains a document's storage id could open it; the backend will make these files private after 1.0.
- A-157: On Android, a student who force-stops the app gets no notifications until they open it again; support can tell them to open the app once.
- A-137: Applications show no status in 1.0, so students ask their counsellor how an application is
  going.
- A-138: Students cannot change their name, email or phone in the app in 1.0.
- A-139: After a student signs out, the server may still hold that phone's push address; the app
  cancels it on the phone, which stops the pushes.
- A-140: A document upload stops if the app is closed, and the student must start it again.
- A-141: The phone's push address reaches the server only when the student signs in, so a changed
  address is picked up at the next sign-in.
- A-142: If the phone is offline when a student signs out, its push address is cancelled only after
  a retry with a connection.
- A-143: Sign in with Apple is offered on iPhone only; on Android students use Google or their email
  and password.
- A-144: The app is made for phones; an iPad runs the iPhone layout in portrait, full screen, and
  tablets have no special layout.
- A-168: A student who signs in with Apple and hides their email may not receive emails from the
  server until the server's sending domain is registered with Apple; this is fixed after launch.
- A-145: Crash reports from Android do not show readable names for the Java and Kotlin parts of the
  phone's own code; Google Play's crash view shows them instead.
- A-146: Crash reports carry no crash-free-sessions figure, because session tracking is off to avoid
  sending an install id.
- A-147: Signing in or creating an account can take up to a minute when the server is slow, and the
  app waits that long before it says it is taking too long.
- A-148: Guests cannot send the contact form; they see the company's contact details and are asked
  to sign in to send a message.
- A-149: University, programme, fee and duration details appear exactly as the server sends them,
  including any typo or unusual format.

Pending Maro's decision (not accepted yet, so not signed off): A-157, if he accepts it, reads: "If a
student force-stops the app on an Android phone, notifications do not arrive until the student opens
the app again; this is how Android works, and opening the app once fixes it."

Not a limitation but still open: the backend's own answer on signing out and the push address
(A-083) stays open as a question; the four pre-accepted backend items (A-005, A-007, A-008, A-009)
move to `resolved` if a capture arrives before release.

## Store rule re-check

Each rule from research R1, plus Android developer verification from the store-rules pass of
2026-12-15. Read from the stores' own pages on 2026-12-15; **checked on** stays empty until the
submission date (T063, A-103). Items marked **unverified** were not confirmed on an official page
and must be settled on that date.

| rule | source URL | checked on | result |
|---|---|---|---|
| Apple: uploads built with Xcode 26+ and the iOS 26 SDK; deployment target iOS 15 is fine | https://developer.apple.com/news/upcoming-requirements/ |  |  |
| Apple: iPhone screenshots 1-10 per size per language, PNG or JPEG, no alpha; upload 6.9 in (1320 x 2868) and 6.1 in (1206 x 2622). **Unverified**: whether 6.9 in alone is enough. Update 2026-12-18: the iPhone and iPad app needs iPad 13-inch (2064 x 2752) too; 6.1 or 6.3-inch is optional because Apple scales the 6.9-inch set down | https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/ |  |  |
| Apple: limits name 30, subtitle 30, keywords 100 bytes (Arabic about 2 bytes per letter), promotional text 170, description 4000, what's new 4000; support and privacy URLs required | https://developer.apple.com/help/app-store-connect/reference/app-information/app-information |  |  |
| Apple: Arabic is one App Store localization (`ar-SA` in fastlane) | https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations |  |  |
| Apple: age rating tiers 4+/9+/13+/16+/18+; Shared Location and Dating and Relationships answered at submission (all apps by 2027-01-12). **Unverified**: whether the contact form counts as messaging | https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating |  |  |
| Apple: privacy manifests and required-reason APIs declared by the app and each SDK. **Unverified**: reason-code wording (third-party quotations) and whether Sentry is on Apple's SDK list | https://developer.apple.com/documentation/bundleresources/privacy-manifest-files |  |  |
| Apple: App Privacy label entered by hand; "linked" unless de-identified before collection. **Unverified**: the category for a push token (Identifiers or Diagnostics) | https://developer.apple.com/app-store/app-privacy-details/ |  |  |
| Apple guidelines: 5.1.1(v) in-app account deletion, 4.8 equivalent login next to Google (Sign in with Apple), 5.1.1(i) privacy policy in App Store Connect and in the app | https://developer.apple.com/app-store/review/guidelines/ |  |  |
| Apple: export compliance `ITSAppUsesNonExemptEncryption` = NO for HTTPS and OS encryption only. **Unverified**: whether a year-end self-classification report applies (BIS) | https://developer.apple.com/help/app-store-connect/manage-app-information/overview-of-export-compliance |  |  |
| Apple: EU Digital Services Act trader status required to be offered in the EU | https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements |  |  |
| Apple: the App Store Connect API cannot create the app record or set the App Privacy label. **Unverified**: review-notes length limit, TestFlight API details | https://developer.apple.com/tutorials/data/documentation/appstoreconnectapi/apps.md |  |  |
| Google Play: new apps and updates target API 36 or higher (since 2026-08-31). **Unverified**: the next level and its date (API 37, about August 2027) | https://developer.android.com/google/play/requirements/target-sdk |  |  |
| Google Play: 16 KB page size support for apps targeting Android 15+; verify the exact enforcement date | https://support.google.com/googleplay/android-developer/answer/11926878 |  |  |
| Google Play: personal accounts created after 2023-11-13 need a closed test of 12 testers for 14 days before production. **Unverified**: that organization accounts are exempt | https://support.google.com/googleplay/android-developer/answer/14151465 |  |  |
| Google Play: account deletion in the app plus a web link naming the app or developer as on the listing, with an easy request path | https://support.google.com/googleplay/android-developer/answer/13327111 |  |  |
| Google Play: Data safety counts SDK collection; service providers are collection but not sharing; "encrypted in transit" only if all traffic is; deletion option and URL declared | https://support.google.com/googleplay/android-developer/answer/10787469 |  |  |
| Google Play: `READ_MEDIA_IMAGES` and `READ_MEDIA_VIDEO` only when the system picker is not enough (the built app declares neither). **Unverified**: a Play page on the CAMERA permission | https://support.google.com/googleplay/android-developer/answer/14115180 |  |  |
| Google Play: listing limits title 30, short description 80, full description 4000, icon 512 x 512, feature graphic 1024 x 500, phone screenshots 2-8 at 9:16 with each side 320-3840 px. **Unverified**: the release-notes limit and the foldable-screenshot rule | https://support.google.com/googleplay/android-developer/answer/9859152 |  |  |
| Google Play: target audience 16-17 and 18+ only; IARC content rating; declarations (ads none, government, financial features, health) all "no" | https://support.google.com/googleplay/android-developer/answer/9867159 |  |  |
| Google Play: App access instructions in English with reusable credentials not blocked by 2-step verification | https://support.google.com/googleplay/android-developer/answer/15748846 |  |  |
| Google Play: the first AAB is uploaded by hand; after that the API works and a draft app only accepts `draft` releases. **Unverified**: the draft-app error text (community sources only) | https://developers.google.com/android-publisher/edits |  |  |
| Google Play: Play App Signing by default; register the app signing key's and the upload key's SHA-1 and SHA-256 with the prod Firebase project | https://support.google.com/googleplay/android-developer/answer/9842756 |  |  |
| Google Play: Android developer verification — register the app's package name in Play Console (rolling out from 2026-09-30, global in 2027) | https://support.google.com/android-developer-console/answer/16650243 |  |  |

