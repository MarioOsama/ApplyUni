# Privacy facts — Apply Uni 1.0 (spec 010)

**Last checked:** 2026-12-15, against the code on branch `010-release-readiness` (`lib/features/*/data/`,
`lib/core/storage/`, `lib/core/auth/`, `lib/core/logging/`, `lib/app/bootstrap.dart`, the Android and iOS
manifests) and the captured server replies in `test/fixtures/api/`.

## Purpose

This sheet is the single source of facts for four things that must say the same:

1. Abeer's **privacy policy** (English and Arabic), linked from both store listings and inside the app
   (FR-019, FR-019a).
2. Abeer's **deletion-request page** (English and Arabic), linked from the Play listing (FR-020).
3. The **App Store privacy label** ("App Privacy" in App Store Connect).
4. Google Play's **Data safety** form.

All four must agree with each other and with what the app really sends (FR-022). **A change to one row
here means re-checking all four.** Rows whose "retention" says "waits on backend" cannot be turned into
page text until the backend answers OR-33 (see `outside-requests.md`); those rows block the deletion page.

## What this sheet is not

It is not legal text. It lists facts; Abeer Education writes and publishes the pages and takes the
legal decisions (for example the retention periods and the legal basis). Store answers are entered by
hand by Maro or Abeer (OR-53) from the mappings below.

**Target state after spec 010 T025; verified by T043.** Crash reports (Sentry) are described as they
must be at release: no per-install id, no location, no session pings. The code today still has
automatic session tracking on and no stripping of the install id on native crashes (research R7, audit
item). Until T025 is built and T043 has checked a real event, the "crash data" row and both store
mappings for diagnostics are a target, not a fact.

## 1. The facts table

Columns follow `data-model.md` ("Privacy facts sheet"). "Linked" is Apple's meaning: tied to the
student's identity or device. "Server" means Abeer's server (`system.abeereducation.com`). All traffic
to it is HTTPS in the prod build (the app refuses a non-HTTPS base URL for prod). The "deletion" cells
describe what the app does; what the server removes waits on OR-33.

| # | data | purpose | destination | linked | retention | deletion | store_mapping |
|---|---|---|---|---|---|---|---|
| 1 | First name, last name, email, phone number (typed at sign-up; email also serves as the user name; the server also keeps an internal account id; sign-up sends the account type "student") | The account; contacting the student about applications | Server. Also kept on the phone in the session (row 12) | yes | waits on backend (what deletion removes, OR-33) | In app: Profile, Delete account. Web: Abeer's deletion page | App Store: Contact Info (Name, Email Address, Phone Number), Identifiers (User ID). Play: Personal info (Name, Email address, Phone number, User IDs) |
| 2 | Password (sign-up, sign-in, change, reset, and as proof when deleting or linking an account); the one-time reset code sent by email | Sign-in and account recovery | Server only. Never stored on the phone | yes | waits on backend (what deletion removes, OR-33) | With the account | Covered by account management (App Store: not a separate type; Play: not a separate type) |
| 3 | Google or Apple sign-in: the provider's ID token (carries the provider's account id, email and, if the student allows it, name). The Firebase Authentication project also keeps a **user record** for each student who signs in this way (provider id, email, name as the provider gave them, last sign-in time) | Sign-in without a password; linking a provider to a password account | Google or Apple, then Firebase Authentication (Abeer's Firebase project, Google), then Server (which reads the token). The token itself is never stored on the phone | yes | Token: not kept by the app. Firebase user record: deleted by the app with the account when the deletion is confirmed with Google or Apple; it may remain after a deletion confirmed with the password only, or as a second record from another sign-in method (A-150, Maro, 2026-12-20). A Google or Apple sign-in that ends without an ApplyUni account (stopped at Complete your account or a link screen, or refused because the account is not a student account) also leaves a record, which nothing deletes (A-150, Maro, 2026-12-30) | In app: Delete account (the app deletes the Firebase user after a Google or Apple confirmation, signs out of Firebase and Google, and withdraws Apple's authorization for Apple accounts) | Same as row 1 (the email and name arrive here). Play: account management. Not an extra type |
| 4 | Identity and supporting documents: one passport and up to 10 attachments (JPG, PNG or PDF, up to 15 MB each), with the file's name, its type and the upload date. Photos are reduced on the phone first; only the chosen file is sent | Applications (universities need them) | Server, which stores the file in its **file storage (Google Drive**, shown by the `driveId` in captured replies). Not cached on the phone after upload | yes | waits on backend (what deletion removes, OR-33) | In app: My documents, delete a file (one at a time); account deletion. Web: Abeer's deletion page | App Store: User Content (Photos or Videos for images; Other User Content for PDFs). Play: Photos and videos (Photos), Files and docs (Files and docs) |
| 5 | Applications: full name, phone number, the student's country (a code chosen in the form, not detected), the department, and each programme with its university. The student's list of past applications is read back | Applying; Abeer's counsellors follow up | Server | yes | waits on backend (what deletion removes, OR-33) | With the account | App Store: Contact Info (Name, Phone Number), User Content (Other User Content). Play: Personal info (Name, Phone number), App activity (Other user-generated content) |
| 6 | Saved programmes (the programme ids on the student's list) | Favourites, synced across devices | Server | yes | until deletion (confirm in OR-33) | Removing a heart in the app; with the account | App Store: User Content (Other User Content). Play: App activity (Other user-generated content) |
| 7 | Contact-form messages: name, phone number, message text. The app does not send an email address with it | Support | Server | yes | waits on backend (are messages kept, for how long? OR-33) | Web: Abeer's deletion page (the app has no "delete a message") | App Store: User Content (Customer Support), Contact Info (Name, Phone Number). Play: Messages (Other in-app messages), Personal info (Name, Phone number) |
| 8 | Push address (the phone's Firebase Cloud Messaging token) and the Firebase installation id behind it. Sent to the server at sign-in or sign-up | Push notifications about the student's applications | Firebase Cloud Messaging (Google), and Server (so it can send pushes) | yes (it identifies the device) | Firebase: until the app deletes it. Server: waits on backend (known limitation: does sign-out remove it? OR-33) | On sign-out the app deletes the token at Firebase and tells the server (the logout request carries it). On account deletion it deletes the token at Firebase only (no logout request is sent; the server's side waits on OR-33). A failed delete is retried | App Store: Identifiers (Device ID). Play: Device or other IDs |
| 9 | The student's in-app notification list, and the "read" mark for one notification | Showing notifications | Server | yes | waits on backend (what deletion removes, OR-33) | With the account | Covered by rows 1 and 5 (no extra type) |
| 10 | What a student searches or browses in the catalogue (search words, filters, university or programme pages). Works without an account (guest). The request reaches the server like any web request, with the phone's network address (IP) | Showing universities and programmes | Server | no (for guests); if the server logs it per account, yes (open question 5) | waits on backend (does the server keep search words or request logs? OR-33) | Not applicable (not stored by the app) | App Store: none if not kept after the reply; else Usage Data (Search History). Play: none if not kept; else App activity (In-app search history). Confirm with the backend first |
| 11 | Crash and error reports: error type, stack trace, app version and build, device model, operating system version, a short trail of scrubbed events. **No** account id, name, email, phone, token, file name, screenshot, per-install id or location (target state, see above). Sentry's server necessarily sees the sender's network address; the project is set to not store it | Finding and fixing crashes | Sentry (US region), as Abeer's processor | **no** (target state) | Sentry's retention for the project (check the plan's setting; record it here) | Not tied to an account, so not deletable by account; ages out | App Store: Diagnostics (Crash Data; also Performance Data while app-hang reports are on, open question 6), not linked, not tracking. Play: App info and performance (Crash logs; Diagnostics while ANR reports are on) |
| 12 | On the phone, in secure storage (Android Keystore / iOS Keychain): the session token, the account id, first name, last name, email, phone number, whether the account has a password, and the token's expiry | Staying signed in | Phone only | – | Until sign-out, account deletion, or the first launch after a reinstall. On an expired session the token and details are dropped, but a one-way fingerprint of the account id is kept to recognise the same student | Sign-out clears everything, including the fingerprint. Deleting the account clears everything | Not collected (stays on the device) |
| 13 | On the phone: the record of each account's known sign-in methods (a hashed account id mapped to "google", "apple", "password"; no name, email or token) | Showing which sign-in methods an account has | Phone only (secure storage) | – | Kept at sign-out on purpose (spec 009); removed when the account is deleted | Account deletion; uninstall | Not collected (stays on the device) |
| 14 | On the phone, in preferences (not secret): language, onboarding seen, first launch done, guest mode, wrong-attempt counters and wait times for sign-in and change-password, notification pre-prompt flags, whether a push address is in use | Settings and safety limits | Phone only | – | Until uninstall (the counters reset) | Uninstall | Not collected (stays on the device) |

Notes on the table:

- Rows 12 to 14 are listed so the policy can say what is on the phone; the stores do not ask for data
  that never leaves the device.
- The app sends no email address in the contact form and no email in an application. The email in row 1
  is sent at sign-up, sign-in, password recovery and deletion.
- The app adds no app version, language setting, advertising id or device model of its own to requests
  to Abeer's server (the HTTP library's standard `User-Agent` names the Dart runtime and operating
  system). It adds none of these to Firebase beyond what the Firebase SDKs send by themselves for push and sign-in
  (installation id, app id, platform). Sentry gets the app version and device model (row 11).
- The server can see the phone's network address on every request. What it logs is the backend's
  answer (open question 5).

## 2. Not collected

The 1.0 app does **not** collect, and the stores' answers must say "no" to:

- **Location**, precise or coarse. No location permission is declared on either platform. (A country the
  student picks in the apply form is a form answer, not a location; row 5.)
- **Contacts**, calendar, microphone, audio, health, fitness, sensor data, Bluetooth.
- **Advertising id**: the Android `AD_ID` permission is not in the built app; no ad SDK, no
  `NSUserTrackingUsageDescription`.
- **Analytics**: no Firebase Analytics, no other analytics SDK. No session or usage tracking in crash
  reports (target state after T025).
- **Tracking** (Apple's meaning) and **ads**: none. Nothing is linked with third-party data and nothing
  goes to data brokers.
- **Financial or payment data**: the app has no payments.
- **Health data, biometrics:** the app never reads them, and never uses biometric sign-in. Two unused
  biometric permissions that an Android library brings in are removed in T023 (R9).
- **Camera and photo library as a whole**: after T023 the app reads the camera and photos only through the
  system's own pickers, and only the one file the student chooses is sent. No broad media permission
  (`READ_MEDIA_*`, storage, `CAMERA`) is declared on Android. iOS shows its camera and photo-library
  reasons when the student chooses either.
- **Browsing history outside the app, installed apps, clipboard, other apps' data.**

Permissions that remain on Android (merged prod release manifest, 2026-12-15): INTERNET,
ACCESS_NETWORK_STATE, WAKE_LOCK, POST_NOTIFICATIONS, VIBRATE, and Google Play services' push and
service-read permissions. On iOS the app asks for notifications, camera and photo library, each at the
moment of use.

## 3. Third parties that process data for the app

None of them receives data for its own purposes in this app. No data is sold, none is shared for
advertising, and the app does not track students.

| Who | What it does for the app | What it receives |
|---|---|---|
| **Abeer Education's server** (and its file storage for documents, Google Drive per the captured replies) | The service itself: accounts, applications, documents, saved programmes, notifications, contact messages | Rows 1 to 10 |
| **Firebase (Google)**: Cloud Messaging | Delivers push notifications | The push address (row 8), app and device identifiers the SDK sends |
| **Firebase (Google)**: Authentication, only for Google and Apple sign-in | Turns a Google or Apple sign-in into a token that Abeer's server checks. Not used for anything else | The provider's token and account details (row 3); Firebase keeps a user record |
| **Google** and **Apple** as sign-in providers | Sign the student in when they choose "Continue with Google" or "Continue with Apple" | What the student does on their sign-in screen; the app gets a token |
| **Sentry** (US region) | Crash reports so Abeer can fix bugs | Row 11 |

For Google Play's Data safety, these are service providers acting on Abeer's behalf, so their handling
is **collection** but not **sharing** (Play's service-provider exception).

## 4. App Store privacy label (draft mapping)

Entered by hand in App Store Connect (no API). Every type below: **used for tracking: no**.
"Linked" is Apple's meaning.

| Apple category | Data type | Linked to the student | Purposes | Rows |
|---|---|---|---|---|
| Contact Info | Name | yes | App Functionality | 1, 5, 7 |
| Contact Info | Email Address | yes | App Functionality | 1, 3 |
| Contact Info | Phone Number | yes | App Functionality | 1, 5, 7 |
| User Content | Photos or Videos (document and passport photos) | yes | App Functionality | 4 |
| User Content | Other User Content (PDFs, applications, saved programmes) | yes | App Functionality | 4, 5, 6 |
| User Content | Customer Support (contact form) | yes | App Functionality | 7 |
| Identifiers | User ID (account id) | yes | App Functionality | 1 |
| Identifiers | Device ID (push address, Firebase installation id) | yes | App Functionality | 8 |
| Diagnostics | Crash Data | **no** (target state) | App Functionality | 11 |
| Diagnostics | Performance Data (only while app-hang reports stay on) | **no** (target state) | App Functionality | 11 |

Notes for the person entering it:

- Apple has no "government ID" type: a passport photo goes under Photos or Videos and a passport PDF
  under Other User Content. The label does not need "Sensitive Info" (that category is for things such
  as race, religion, health). Re-check Apple's wording on the submission date.
- The unverified part (R1): Apple does not say where a push token belongs. The sheet declares it as
  Device ID because it identifies the phone.
- "Linked: no" for Diagnostics holds only when no user id, install id or location reaches Sentry
  (T025, verified by T043). If that fails, change those two rows to linked and change the policy.
- Add Usage Data (Search History) only if the backend answers that it stores search words (open
  question 5).
- Purposes: choose only "App Functionality" (and no "Analytics", "Advertising", "Personalization").
- The same answers must be repeated in `ios/Runner/PrivacyInfo.xcprivacy` (R10): no tracking, no
  tracking domains.

## 5. Play Data safety (draft mapping)

Entered by hand in Play Console. "Shared" is Google's meaning, so service providers (Firebase, Sentry)
do **not** count as sharing (collected: yes, shared: no). **Encrypted in transit: yes** for all
(HTTPS only in the prod build). **Deletion request available: yes**, in the app (Profile, Delete
account) **and** on the web link (Abeer's deletion page, section 6b).

| Play category | Type | Collected | Shared | Optional or required | Purposes | Rows |
|---|---|---|---|---|---|---|
| Personal info | Name | yes | no | required (account) | App functionality, Account management | 1, 5, 7 |
| Personal info | Email address | yes | no | required (account) | App functionality, Account management | 1, 3 |
| Personal info | Phone number | yes | no | required (account and apply form) | App functionality, Account management | 1, 5, 7 |
| Personal info | User IDs | yes | no | required | App functionality, Account management | 1 |
| Photos and videos | Photos | yes | no | optional (only when the student uploads a document) | App functionality | 4 |
| Files and docs | Files and docs | yes | no | optional (only when the student uploads a PDF) | App functionality | 4 |
| Messages | Other in-app messages (contact form) | yes | no | optional | App functionality | 7 |
| App activity | Other user-generated content (applications, saved programmes) | yes | no | optional (the student chooses to apply or save) | App functionality | 5, 6 |
| App info and performance | Crash logs | yes | no | required (cannot be turned off in 1.0) | App functionality (fixing crashes); do not choose Advertising or Personalization | 11 |
| App info and performance | Diagnostics (hang and ANR reports) | yes (only while those reports stay on) | no | required | App functionality | 11 |
| Device or other IDs | Device or other IDs (push token, Firebase installation id) | yes | no | optional (the student can refuse notifications) | App functionality | 8 |

Answer **no** for: Location, Financial info, Health and fitness, Contacts, Calendar, Audio, Web
browsing, App activity (App interactions, Installed apps), Web history, Race and ethnicity, Political
or religious beliefs, Sexual orientation, Other sensitive info. Add In-app search history only if the
backend answers question 5.

Other answers: no data collected for ads; no ads in the app; the data is **not** sold; no data is
processed only on the device and declared as such. A privacy policy link is required.

## 6. What Abeer's pages must say

### (a) Privacy policy (English and Arabic)

Published by Abeer; linked from the App Store listing, the Play listing and inside the app (Create
account and Settings, FR-019a). The in-app links today open the website's general pages
(`https://abeereducation.com/privacy-policy` and `/terms`); they change to the app's pages when Abeer
publishes them (R27). It must cover, from the table above (FR-019):

- **Account details:** name, email, phone number, password, the account type "student", and what
  sign-in methods exist (rows 1 to 3).
- **Documents:** the passport and up to 10 attachments the student uploads, JPG, PNG or PDF (row 4).
- **Applications:** name, phone, country, department, programmes and universities, and what the list of
  past applications shows (row 5). Saved programmes (row 6).
- **The push address** (the phone's push token) used for notifications, and that notifications can be
  turned off in the phone's settings (row 8).
- **Crash data** without any id or location, as Sentry's crash reports, and that it is not linked to
  the student (row 11).
- **Google and Apple sign-in:** what the provider gives (the sign-in token, account email and name) and
  that Firebase handles it (row 3).
- **Contact-form messages:** name, phone number and text (row 7).
- **Where data is stored:** Abeer's server, its file storage for documents (Google Drive), Firebase
  (Google), Sentry (US). Which country the server and the file storage are in: Abeer to state.
- **How long it is kept:** from the backend's answer (OR-33); not written here until it exists.
- **Deletion:** in the app, and by the web request page (below); what is deleted and what is kept.
- **Audience:** the app is for people **16 and over** (FR-026).
- **No tracking and no ads:** no analytics, no advertising, no sale, no sharing for ads.
- **How to contact Abeer** about privacy.
- It also says the app never reads location, contacts, or the whole photo library: it reads only the
  one file the student picks (or the photo they take).
- English and Arabic versions say the same.

### (b) Deletion-request page (English and Arabic)

Published by Abeer; linked from the Play listing and entered in Data safety (FR-020; Google's
account-deletion rule). It must:

- **Name "ApplyUni" and Abeer Education**, exactly as shown on the store listing.
- Give an **easy request path** a student can use without the app: a form, a support email address or a
  link, easy to find on the page.
- State any **steps** before deletion (for example: which email address to write from, or the
  confirmation the team asks for).
- Say **what is deleted** (the account, applications, documents, saved programmes, notifications, push
  addresses, contact messages, the Firebase sign-in record: from OR-33) and **what is kept and for how
  long** (for legal, security or fraud reasons), stated plainly. Deleting means deleting the data, not
  deactivating.
- Say how long a request takes ("a reasonable time"), and that the in-app deletion
  (Profile, Delete account) does the same instantly.
- Be available in English and Arabic.

## 7. Open questions

For the backend (through Abeer; mostly OR-33):

1. **What does `Auth/remove-account` delete and what does it keep** (applications, documents in the
   file storage, saved programmes, notifications, push addresses, contact messages), and for how long?
   Are the stored files in Google Drive deleted with the account, or do they stay? Blocks rows 1, 2, 4,
   5, 6, 7, 8, 9 and the deletion page.
2. **Are contact messages kept**, who reads them, and for how long? (Row 7.)
3. **Firebase user record:** answered 2026-12-20 (Maro, A-150): the app deletes the Firebase user
   when an account is deleted after a Google or Apple confirmation. A record can remain after a
   deletion confirmed with the password only, or when one student has two records (Google and an
   Apple "Hide My Email" address); the policy and the deletion page say so, and a later clean-up
   (backend or console) is optional. Added 2026-12-30 (Maro): a record also remains when a Google or Apple
   sign-in ends without an ApplyUni account (the student stops at Complete your account or a link screen,
   or the server refuses the account as not a student account). That person has no account to delete in
   the app; the deletion page says the record may remain.
4. **Does sign-out make the server forget the push address** (known limitation, FR-006)? What the
   policy says about row 8 depends on it.
5. **Does the server keep search words or request logs** (with IP address) for guests or accounts, and
   for how long? This decides row 10 and whether Search History and In-app search history are declared.
6. **Sentry (Maro):** the project's retention period and the US data location confirmed; "Prevent
   storing IP addresses" on and geo enrichment off; and whether app-hang (iOS) and ANR (Android) reports
   stay on, since they decide the Performance Data and Diagnostics rows (T025 and T043).
7. **Abeer's legal facts:** the country where the server and the file storage are, whether any other
   company handles the server's data, whether the student's data goes to universities (and which),
   and the legal contact for privacy. The policy has to say who receives an application. This sheet
   cannot say it: the app only sends the application to Abeer's server.
8. **Terms:** the in-app Terms link also needs Abeer's page (FR-019a).

For Maro:

9. **Apple's category choices** for the passport (Photos or Videos / Other User Content) and for the
   push token (Device ID): confirm on the submission date (R1 marks both unverified).
10. **Play account type** (personal or organization): decides the Data safety developer details, not
    the answers.
