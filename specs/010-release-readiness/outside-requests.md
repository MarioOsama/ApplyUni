# Outside requests — Apply Uni 1.0 (spec 010)

Everything the release needs from people and systems outside this repo. The longest waits are here,
not in the code, so Maro sends this on day one (plan, "Order of work", step 1; tasks T002).

- **Sender**: Maro. He sends each section to its owner and keeps this file current.
- **Status**: `not asked` / `asked` / `in progress` / `done` / `declined`.
- **Dates**: `YYYY-MM-DD`. Fill "Asked" when sent and "Answered" when the owner replies.
- **Roles only**: no names, emails or phone numbers go in this file.
- **Sources**: research R1, R3, R4, R15, R19, R20, R23, R25; the merged backend note
  [docs/backend-note-2026-12-14.md](../../docs/backend-note-2026-12-14.md) (items 1 to 18) and
  [007's backend note](../007-my-applications-documents/backend-note.md) (requests 1 to 12).
- **Lead times** are typical (R20), not promises.
- **Blocks** names the tasks in [tasks.md](tasks.md) that wait on the row.

## Never send

No secret, password, key, token, private key, push address or personal data goes in this file, in a
reply pasted into the repo, or in an issue or PR. That covers `.p8` and `.p12` files, keystores,
service-account JSON, demo account passwords, the Apple CSR's private key and any real student data.
Owners hand secrets to Maro through their own secure channel. Maro puts them straight into GitHub
secrets (or Firebase and the store consoles) and never into a file in the repo.

Only the non-secret result is recorded here: "done" and the date. Public ids that the repo already
holds (the bundle id, the package name) are fine.

---

## 1. Abeer (management and legal)

| ID | Ask | Why | Lead time | Blocks | Status | Asked | Answered |
|---|---|---|---|---|---|---|---|
| OR-01 | Decide the Google Play account type: organization or personal. Reply with the type and who creates it. | A personal account needs a closed test with 12 testers for 14 days before production, then about 7 days of review (R1, FR-044). The Play half of the pipeline stays off until the account exists (FR-043). | Decision: days. Personal adds 14 + 7 days to the critical path. | OR-20 to OR-24, T039, T029 | not asked | | |
| OR-02 | Publish the privacy policy for the app, in English and Arabic, at a public URL. Cover what the app collects and why, where it is stored, for how long and how to delete it. Maro attaches `privacy-facts.md` (after T009) as the source of facts. **Update 2026-12-18 (Maro):** Abeer writes its own policy from the facts sheet. The live 1.0.0 already lists a generic TermsFeed page (2025-09-03) that does not mention crash reports, Google or Apple sign-in, documents or universities: Abeer's policy must replace that URL in App Store Connect before review (A-167). | Both listings must link it (FR-019); Apple 5.1.1(i) also wants it in the app (FR-019a). Four documents must agree: policy, deletion page, App Privacy label and Data safety (FR-022). | Depends on Abeer. Needs T009 first. | T047, T048, T049, T064, submission | not asked | | |
| OR-03 | Publish a web page where anyone can ask for their account and data to be deleted without the app. Name what is deleted and what is kept, and for how long. English and Arabic. Name the app or developer as on the Play listing. | Google Play requires a web deletion link besides in-app deletion (R1, FR-020). It cannot be written until the backend answers OR-33. | Depends on Abeer, and on OR-33. | T048, T049, T064, submission | not asked | | |
| OR-04 | Confirm in writing: the app uses only HTTPS and encryption provided by the operating system, so we set `ITSAppUsesNonExemptEncryption = NO`. Also say whether a year-end self-classification report applies to Abeer. | Export compliance answer (FR-025, P6). The report is Abeer's legal call, not a code item. | Days. | T048, T049 | not asked | | |
| OR-05 | Confirm Abeer has the rights to show the universities' names, logos and photos in the app and in store screenshots. | Apple asks about third-party content. Seed list "hand-offs to release". | Days. | T048, T049, T054, T055 | not asked | | |
| OR-06 | Create two mailboxes on a domain Abeer controls (the applyuni.com domain if Abeer agrees), for the two prod review demo accounts. Maro only needs to be able to read mail sent to them. | The accounts need a real mailbox so password recovery works for the store reviewers (R23, FR-027). | 1 day. | T046 | not asked | | |
| OR-07 | Give Maro a role-based review contact for the store reviewers: first name "App", last name "Review" (or the team name), Abeer's company phone in international format, and a role mailbox (for example a support or app-review address, not a person's). Role details like these may be committed in `fastlane/metadata/review_information/`. If Abeer can only give a person's details, they go to GitHub secrets instead and the workflow writes those files at run time, as it does for `demo_user` and `demo_password`. | Review information fields for App Store Connect (T045). Not stored in the repo except as the review files T045 describes. | 1 day. | T045 | not asked | | |
| OR-08 | Re-check the public contact points shown by the stores and the app: legal name, address, support contact, support URL, marketing URL. Confirm they are still right. | The stores show Abeer's legal name and address (spec Assumptions). Spec 009 left a re-check before release. | 1 day. | T049, T056, T064 | not asked | | |
| OR-09 | EU trader declaration (Digital Services Act). Provide a verified business phone, a verified business email and a business document. An Admin or the Account Holder enters them in App Store Connect (Business, the company, Complete Compliance Requirements); Maro's Admin role can (checked 2026-12-18). The Free Apps Agreement is active until 2027-12-16. **Done 2026-12-18:** the Account Holder filed it; App Store Connect shows the Digital Services Act status Active for 27 countries or regions (last updated 2026-12-18). | Apple shows them on the EU product page; without trader status the app cannot be offered in the EU (R1, P7). | Days (Apple verifies the phone and email with 2FA). | T048, T049, submission | done | 2026-12-18 | 2026-12-18 |

## 2. Abeer's Apple Account Holder or Admin

| ID | Ask | Why | Lead time | Blocks | Status | Asked | Answered |
|---|---|---|---|---|---|---|---|
| OR-10 | **Updated 2026-12-17:** the account is active; Abeer's admin creates the CI keys and gives Maro App Manager. Confirm Abeer Education's organization Apple Developer account is active (enrollment needs a D-U-N-S number; if not enrolled, enroll now). Give the release owner access as Admin (or at least App Manager plus access to certificates and keys). **Done:** account active; Maro's admin access is used (done by Claude with Maro's admin access, 2026-12-17). | The app is published under Abeer's organization account (clarify). Unlocks every Apple row below. | Enrollment: days to 2 weeks. Access: 1 day. | T032, T040, T042 | done | 2026-12-17 | 2026-12-17 |
| OR-11 | Send Maro the Team ID (a 10-character public id, shown under Membership). **Done:** Team ID in the `APPLE_TEAM_ID` variable (done by Claude with Maro's admin access, 2026-12-17). | Goes in `ios/Flutter/Release-prod.xcconfig`, `ios/ExportOptions.plist` and the `APPLE_TEAM_ID` variable (R3). It is not a secret. | Minutes, once OR-10 is done. | T032, T040 | done | 2026-12-17 | 2026-12-17 |
| OR-12 | App ID `com.abeerEducation`: register it if missing, then enable Push Notifications and Sign in with Apple. **Done** for `com.abeerEducation` (Abeer's existing App ID for the live app; Push and Sign in with Apple enabled; done by Claude with Maro's admin access, 2026-12-17). | The build needs `aps-environment` and `com.apple.developer.applesignin`; the signing check fails without them (R3, FR-021). | 1 day once enrolled. | T040, T042 | done | 2026-12-17 | 2026-12-17 |
| OR-13 | Create the App Store Connect app record: name "ApplyUni" (add a descriptor if the name is taken), bundle id `com.abeerEducation`, a SKU (Maro proposes one; it cannot be changed later), primary language English, category Education, free, no in-app purchases. Tell Maro the numeric Apple id of the app. **Done:** the record already exists: "Applyuni", Apple ID 6757854719, bundle id `com.abeerEducation`, primary language English (U.K.). The iOS app ships as version 2.0.0, an update of it, not a new app (A-164). Apple ID is in `AppContacts` (done by Claude with Maro's admin access, 2026-12-17). | The pipeline uploads to this record; the API cannot create it (R1). The numeric id feeds "Rate ApplyUni" (R12, FR-018). | 1 day. | T031, T042, T049, T056 | done | 2026-12-17 | 2026-12-17 |
| OR-14 | Create an Apple Distribution certificate from the CSR file Claude makes with OpenSSL (Maro hands over the CSR only, never the private key). Download the `.cer` and give it to Maro. **Done:** Apple Distribution certificate, expires 2027-12-17 (done by Claude with Maro's admin access, 2026-12-17). | Manual iOS signing for Release-prod (R3, P4). Valid one year; the run warns 14 days before expiry. | 1 day once enrolled. | T040, T042 | done | 2026-12-17 | 2026-12-17 |
| OR-15 | Create an App Store provisioning profile named exactly "ApplyUni AppStore" for the App ID above and the certificate from OR-14. Download it and give it to Maro. **Done:** profile "ApplyUni AppStore" for `com.abeerEducation` (done by Claude with Maro's admin access, 2026-12-17). | The profile name is committed in `ios/Flutter/Release-prod.xcconfig` and `ios/ExportOptions.plist` (R3). It must include the push and Apple sign-in capabilities. | 1 day, after OR-12 and OR-14. | T032, T040 | done | 2026-12-17 | 2026-12-17 |
| OR-16 | Create an App Store Connect API key with the App Manager role (no higher). Hand Maro the Key ID, the Issuer ID and the `.p8` file through a secure channel. The `.p8` can be downloaded only once. **Done:** key "ApplyUni CI" (App Manager), id UM7RY75V62 (done by Claude with Maro's admin access, 2026-12-17). | Fastlane uploads builds, listings and screenshots with it (R2, R19). Least privilege: a key that cannot create certificates. | 1 day once enrolled. | T040, T042 | done | 2026-12-17 | 2026-12-17 |
| OR-17 | Create an APNs authentication key (`.p8`) for push notifications. Give Maro the Key ID and the file; the Team ID is OR-11. **Done:** APNs key id CF9NCV2Q82, Sandbox & Production (done by Claude with Maro's admin access, 2026-12-17). The upload to Firebase is OR-30. | Maro uploads it to both Firebase projects (OR-30); iOS push (spec 008 T064) needs it. | 1 day. | 008 T064, T060 | done | 2026-12-17 | 2026-12-17 |
| OR-18 | For Sign in with Apple in Firebase: create a Services ID and a key with Sign in with Apple enabled. Give Maro the Services ID, Key ID and the `.p8` file. **Done:** Services ID `com.abeerEducation.signin` (domain abeer-applyuni.firebaseapp.com), Sign in with Apple key id 2G9JV8W5JT (done by Claude with Maro's admin access, 2026-12-17). | Firebase's Apple provider needs them; the `.p8` is also needed to withdraw Apple's authorization on account deletion (009 R24, R7, FR-021). | 1 day. | OR-31, T028, 009 T090, T060 | done | 2026-12-17 | 2026-12-17 |
| OR-19 | **The iPhone tester is an Abeer colleague (Maro, 2026-12-18).** Add the iOS tester to App Store Connect (Users and Access) so they can receive the build through TestFlight internal testing. Maro sends the tester's Apple ID privately. | Quality pass on a real iPhone (FR-049). Whether internal testers must be team members is not in our sources: confirm in App Store Connect. The colleague also checks the iPad (simulator at least, a real iPad if they have one). | 1 day. | T060 | not asked | | |

## 3. Google Play (Abeer decides, Maro or Abeer creates)

| ID | Ask | Why | Lead time | Blocks | Status | Asked | Answered |
|---|---|---|---|---|---|---|---|
| OR-20 | Create the Play Console developer account of the type chosen in OR-01 (an organization account needs a D-U-N-S number). Give Maro admin or release-manager access. | No Play upload or app record is possible without it (FR-043). | 1 to 2 days. Personal adds 14 + 7 days. | OR-21 to OR-24, T039 | not asked | | |
| OR-21 | Create the app record: package `com.abeereducation.applyuni`, default language English, free app, app (not game), category Education, phone only. Keep Play App Signing on. | The first AAB is uploaded by hand, after the record exists (R4, R25 step 3). | 1 day. | T039, T029 | not asked | | |
| OR-22 | Create a Play API service account limited to this app, with release manager rights only. Give Maro its JSON key through a secure channel. | The pipeline uploads builds and listings with it (R19, FR-042). Least privilege, revocable. API uploads work only after the first manual upload. | 1 day, after OR-21. | T042, T056 | not asked | | |
| OR-23 | If the account is personal: run a closed test with at least 12 testers opted in for 14 days, then apply for production. Maro provides the Google account emails of 12 colleagues to Abeer privately. | Google's rule for personal accounts created after 2023-11-13 (R1, FR-044). Start it as early as possible. | 14 days of testing + about 7 days of review. | submission | not asked | | |
| OR-24 | Fill in the Play Console declarations by hand: target audience 16-17 and 18+, content rating, ads (none), government, financial and health (all no), Data safety, App access (demo account, English), deletion URL. | Store compliance (FR-026, FR-022, R1). Maro enters them from `store-answers.md`. | 1 day, after OR-02, OR-03 and T044. | T049, submission | not asked | | |

## 4. Firebase (Maro), prod in R25's order

Projects: `abeer-applyuni-dev` and `abeer-applyuni` (prod). Claude does the config commits after Maro
downloads the files. See "Order that matters" below for the sequence.

| ID | Ask | Why | Lead time | Blocks | Status | Asked | Answered |
|---|---|---|---|---|---|---|---|
| OR-25 | R25 step 1, on `abeer-applyuni`: enable Google sign-in; set account linking to "Link accounts that use the same email" (as on dev); add the upload key's SHA-1 and SHA-256 to the Android app (from the keystore of OR-45). | The Android Google client needs the fingerprints (R25, 009 R24). "Create multiple accounts" would drop the email claim. | 1 day. Needs OR-45. | T028 | not asked | | |
| OR-26 | R25 step 2: download both prod config files (`google-services.json`, `GoogleService-Info.plist`) and hand them to Claude, who replaces the placeholders and commits. Send the prod Google client values too (server client id, iOS URL scheme). | FR-013: the store build uses the prod Firebase project. Clears the PROVISIONAL marks (CLAUDE.md §15, 009's prod blocker). | 1 day. | T028, T014 | not asked | | |
| OR-27 | R25 step 3: take the signed AAB from the pipeline's dry run (never a local or debug-signed build) and upload it by hand to Internal testing in Play Console. | The first upload fixes which key is the upload key (R4). It also creates the app signing key whose fingerprint step 4 needs. | 1 day. Needs OR-21 and T038. | T039, OR-28 | not asked | | |
| OR-28 | R25 step 4: copy the app signing key's SHA-1 and SHA-256 from Play Console (App integrity) into the prod Android app in Firebase. Download `google-services.json` again and hand it to Claude (its `oauth_client` list changes). | Google sign-in on a Play-installed build only works with the app signing key registered (R25, FR-018). | 1 day, after OR-27. | T029, T014 | not asked | | |
| OR-29 | R25 step 5: with a Play-installed internal build, check Google sign-in on prod (during the prod captures, with Maro's OK before each write). | Proves the prod Google setup end to end (R25 step 5). | 1 day, after OR-28 and the demo accounts. | T014 | not asked | | |
| OR-30 | Upload the APNs key from OR-17 to both Firebase projects (Project settings, Cloud Messaging, Apple app configuration). **Prod done (Maro, 2026-12-18):** APNs key CF9NCV2Q82 is uploaded to the prod Firebase iOS app `com.abeerEducation` as both the development and the production key (checked in the console). Dev Firebase is not done: the dev iOS app `com.abeereducation.applyuni.dev` has no Apple App ID yet. | iOS push for dev and prod (008 T064, 009 R24). | 1 day, after OR-17. | 008 T064, T060 | in progress (prod done 2026-12-18) | 2026-12-17 | |
| OR-31 | Enable Apple as a sign-in provider (Services ID, Team ID, Key ID and `.p8` from OR-18). Do it on prod; on dev as well if the iOS run uses the dev flavor. Then tell Claude so the Apple entitlement and prod captures can follow. **Prod done (done by Claude with Maro's admin access, 2026-12-17):** Apple provider enabled in prod Firebase Auth (Services ID `com.abeerEducation.signin`, bundle id `com.abeerEducation`, code flow, key 2G9JV8W5JT). Dev is not done; prod captures (T088) can follow. | Apple sign-in must work next to Google on iPhone (FR-021, spec 009 T088, T090). | 1 day, after OR-18. | T028, 009 T090, T060 | in progress | 2026-12-17 | |

## 5. Backend team

Send this section together with [the merged note of 2026-12-14](../../docs/backend-note-2026-12-14.md),
[007's note](../007-my-applications-documents/backend-note.md) and the new note of 2026-12-16
([docs/backend-note-2026-12-16.md](../../docs/backend-note-2026-12-16.md), T016; it asks OR-32 to OR-37 and OR-54 and carries OR-34's dev result). Numbers below point into those notes. Items the app accepts
on its current reading if late (FR-002a) are marked "pre-accepted". The rest must be answered.

| ID | Ask | Why | Lead time | Blocks | Status | Asked | Answered |
|---|---|---|---|---|---|---|---|
| OR-32 | **Superseded 2026-12-17:** no backend flag exists; Abeer staff ignore applications from students whose first name is "ApplyUni" (outside-messages.md, message 2, item 11). Originally: flag the two prod demo student accounts as test accounts. Maro tells the backend the account names privately once they exist (they are created in the prod budget). See docs/backend-note-2026-12-16.md, item 1. | Store reviewers must not touch real data; the accounts hold specimen data (FR-027, R23). | Depends. | T046, T013, T014, T054 | not asked | | |
| OR-33 | Merged note item 14: what `Auth/remove-account` deletes or keeps (applications, documents, saved items, notifications, push addresses), for how long, and that an Apple-linked account needs nothing else from the app. See docs/backend-note-2026-12-16.md, item 2. | Non-blocking in the merged note, but it blocks here: the deletion page and the privacy facts cannot be written without it (spec Dependencies, R15). | Depends. | OR-02, OR-03, T009, T049, T064 | not asked | | |
| OR-34 | **Decided 2026-12-17:** accepted for 1.0 (A-080); the backend is asked for a fix after 1.0 (outside-messages.md, message 3). 007 requests 6 and 7: can a stored document be opened by its storage id (`driveId`) without the student's session, and is a replaced passport's old file deleted from storage? Maro first checks it on dev with a throwaway's own file (T012) and decides if it blocks. The dev result (2026-12-16: the Drive file is readable by anyone with the id) is in docs/backend-note-2026-12-16.md, item 3. | Passports are sensitive (FR-008a). Maro decides blocking after the dev check. | Depends. | T009, submission (after Maro's decision in T012) | not asked | | |
| OR-35 | Merged note item 2: the time zone of `createdAt` in notifications, and whether it can carry an offset or `Z`. | Never accepted late (FR-002a): a phone outside Egypt shows a wrong "3h ago" until answered. See docs/backend-note-2026-12-16.md, item 6. | Depends. | T015, submission | not asked | | |
| OR-36 | Merged note item 12: confirm prod behaves as dev for `Notifications/*`, `Auth/login` (`deviceToken`), `Auth/social-login`, `Auth/social-link`, `Auth/create` (`idToken`), `Auth/remove-account` and `ContactUs/PostContactUs`. Confirm prod accepts ID tokens from the prod Firebase project for Google and Apple. Give a prod test account or a date to capture. See docs/backend-note-2026-12-16.md, item 4. | FR-004: prod replies must be captured; no switch hides a feature. Never accepted late. | Depends. | T013, T014, T015 | not asked | | |
| OR-37 | 007 request 3: when will `Documents/upload`, `Documents/mine`, `DELETE Documents/{id}` and `GET Documents/file/{id}` be on prod? Does prod refuse an application until a passport and an attachment are uploaded (as dev does)? See docs/backend-note-2026-12-16.md, item 5. | The documents endpoints were captured on dev only; My documents always shows (spec 007, clarify). The release waits for prod (FR-004). | Depends. | T013, T014, T046 | not asked | | |
| OR-38 | Merged note item 5: the real push payload (field names, language of title and body, the `notificationId` in `data`), and when dev can send a test push. Pre-accepted if late. See docs/backend-note-2026-12-16.md, item 4. | Push is built on our own guess (FR-002a). A real payload replaces it. | Depends. | T015, T060 | not asked | | |
| OR-39 | Merged note item 6: the application-status notification (list item and push), with `contentType` 3 and `value` = the application id. Pre-accepted if late. See docs/backend-note-2026-12-16.md, item 4. | The tap target is built from the backend guide (FR-002a). | Depends. | T015, T060 | not asked | | |
| OR-40 | Merged note item 1: the real success reply of `Notifications/ReadNotification` for an own unread and an own read notification. Pre-accepted if late. See docs/backend-note-2026-12-16.md, item 4. | The app treats any 2xx as success until it sees the real reply (FR-002a). | Depends. | T015 | not asked | | |
| OR-41 | Merged note item 11: the real reply (status and body) of `Auth/login`, `Auth/social-login` and `Auth/create` for a non-student account. Pre-accepted if late. See docs/backend-note-2026-12-16.md, item 4. | The "students only" refusal text is guessed (FR-002a). | Depends. | T015 | not asked | | |
| OR-54 | Can the backend delete the Firebase Authentication user that Google and Apple sign-in create when `Auth/remove-account` succeeds? If not, confirm that leaving the record is acceptable and say who can clean it up. See docs/backend-note-2026-12-16.md, item 7. | The record (provider, email, name) stays in the Firebase project after deletion; the privacy policy and the deletion page must say so or the backend removes it (audit A-150). | Depends. | T009, T049, T064, submission | not asked | | |

## 6. Testers (colleagues at Abeer)

| ID | Ask | Why | Lead time | Blocks | Status | Asked | Answered |
|---|---|---|---|---|---|---|---|
| OR-42 | iOS tester: an Abeer colleague with an iPhone (a Mac is not needed; Maro, 2026-12-18) runs `quality-checklist.md` on the TestFlight build, in English and Arabic, from written steps. Agree two dates: one for the first run and one for the re-run after fixes. Dates: to fill. | No spec has run on an iPhone; every iOS line from specs 001 to 009 is open (US4, FR-048, FR-049). | 1 to 2 days per run. Needs OR-10 to OR-19 first. | T060, T061 | not asked | | |
| OR-43 | Android tester: a colleague with an Android phone runs the same checklist on the Play internal build, in English and Arabic. Maro sends their Google account email privately for the Internal testing list. Agree two dates as above. Dates: to fill. | Real-phone and TalkBack lines never run (seed list, FR-049). | 1 to 2 days per run. Needs OR-21 and OR-27. | T059, T061 | not asked | | |

## 7. Maro (this repo)

Only Maro does these. Every secret below goes straight into GitHub secrets (Settings, Secrets and
variables, Actions). Nothing here is written into a file in the repo.

| ID | Ask | Why | Lead time | Blocks | Status | Asked | Answered |
|---|---|---|---|---|---|---|---|
| OR-44 | Check Settings, Billing, Actions: remaining macOS minutes this month. Record the figure here. After the first dry run, record the minutes it really used. Minutes left: **not needed any more**: Maro made the repository public on 2026-12-18, so GitHub-hosted runners cost no minutes (the billing block that stopped CI on 2026-12-17/18 is gone). Dry run used (2026-12-16, release run 49751688826 + its CI run 49751688822, runner time per job, rounded up): **macOS 12 min** (CI iOS build 7, release iOS archive 5; GitHub counts macOS at 10× on a private repo, about 120 included minutes); **Linux 128 min** (CI checks 56, release `prepare` 56 — it waits for the branch's CI to go green, which a tag on a green `main` won't need, Android 16, report 1). The billing API reported 0 ms for every job, so these are wall-clock figures. Dry run 2 (2026-12-16, release run 49764805707 with one Android-only re-run, CI run 49764806159): **macOS 7 min** (CI iOS build; the release iOS job was skipped, no `[release-ios]`); **Linux 135 min** (CI checks 50, `prepare` 51, Android 16 + re-run 16, report 1 + 1). | Free plan: macOS minutes are a small monthly quota (R19, T005). If tight, the PR iOS build runs only when `ios/` or `pubspec.*` change. | Minutes. Before the first dry run. | T005, T036 | done | 2026-12-18 | 2026-12-18 |
| OR-45 | Create the Android upload keystore with `keytool` (RSA 2048, validity 10 000 days). Back it up outside the repo. Add secrets `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` and variable `UPLOAD_CERT_SHA256` (the public SHA-256). Then run a dry run (QS4.2). | A prod release build with no keystore fails; Play App Signing holds the app signing key (R4, FR-018). Losing the upload key means a Play reset. | 1 day. | T038, OR-25, OR-27 | not asked | | |
| OR-46 | Add secrets `PROD_ENV_JSON` (the real `env/prod.json`) and `SENTRY_AUTH_TOKEN` (scoped to the project: `project:releases` and `project:write`), and variables `SENTRY_ORG` and `SENTRY_PROJECT`. In the Sentry project, turn off geo enrichment and keep "Prevent storing IP addresses" on. Record the Sentry settings in the audit. | Prod build, crash symbols and FR-016 (no location in crash reports) (R6, R7, R19, T025). | 1 day. | T025, T038, T043 | not asked | | |
| OR-47 | When Abeer's Apple items arrive, add secrets `IOS_DIST_CERT_P12` (base64) with `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE` (base64), `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`, and variable `APPLE_TEAM_ID`. Make the `.p12` from the certificate (OR-14) and the CSR's private key, then shred the key file. **Done:** `IOS_DIST_CERT_P12`, `IOS_DIST_CERT_PASSWORD`, `IOS_PROFILE`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8` and variable `APPLE_TEAM_ID` are set (done by Claude with Maro's admin access, 2026-12-17). | Signed iOS dry run and uploads (R3, T040). | 1 day, after OR-14 to OR-16. | T040, T042 | done | 2026-12-17 | 2026-12-17 |
| OR-48 | Add secret `PLAY_JSON_KEY` (the service-account JSON from OR-22). | Play upload and listing delivery (R19). | Minutes, after OR-22 and OR-27. | T042, T056 | not asked | | |
| OR-49 | Create the two prod demo accounts (names "ApplyUni Review" and "ApplyUni Review Two", on the mailboxes of OR-06), seed the main one (specimen passport, one attachment, one application, two saved programmes). Add secrets `REVIEW_DEMO_USER` and `REVIEW_DEMO_PASSWORD`; keep passwords in a password manager only. Ask the backend to flag both (OR-32). | Review notes and screenshots need a working, flagged account (FR-027, FR-035, R23). | 1 day, after OR-06 and approval of the write budget (OR-50). | T046, T054, T055, T040 | not asked | | |
| OR-50 | Approve in writing, before each run: the dev budget (T010, T012: Google sign-ins, up to 3 test pushes, 1 upload, 1 deletion, one new throwaway) and the prod capture plan and write budget (about 3 uploads, 1 delete, 1 application send, 1 account created and deleted). | Every prod request needs Maro's approval first (FR-005, FR-045a, R17). | Minutes. Needed before T011. | T010, T011, T012, T013, T014 | not asked | | |
| OR-51 | In the GitHub repo settings, turn on "require actions pinned to a full-length SHA". Keep Maro as the only writer. | Free-plan mitigation: a workflow on a branch could read secrets in principle (R19, FR-042). | Minutes. | T036 | not asked | | |
| OR-52 | Send this file by section to each owner, with attachments: the merged backend note, 007's note, the T016 note, and `privacy-facts.md` (after T009). Record "Asked" dates here. | Day-one plan step (plan, order of work 1). | Day 1. | T002, T009, T016 | not asked | | |
| OR-53 | Enter the store answers by hand from `store-answers.md`: App Privacy label, age rating (incl. Shared Location and Dating), Data safety, target audience, content rating, declarations, App access, deletion URL, availability, price. Record date and who in `store-answers.md`. | The stores' APIs cannot set these (R1, FR-022, FR-026, FR-028). | 1 day, after OR-02, OR-03 and the store records. | T049, submission | not asked | | |

---

## Order that matters

**Start first (longest or least predictable):** OR-10 (Apple access), OR-01 (Play account type),
OR-32 and OR-35 to OR-37 (backend), OR-02 and OR-03 (Abeer's pages); OR-09 (EU trader) is done (2026-12-18).

**Prod Firebase and the first Play upload (R25).** The Android Google client needs fingerprints, and
the app signing key's fingerprint exists only after the first manual upload. So:

1. Maro enables Google on `abeer-applyuni`, sets account linking as on dev, adds the upload key's
   SHA-1 and SHA-256 to the Android app, and finishes the Apple sign-in setup when Apple access
   exists (OR-25, OR-31).
2. Maro downloads both prod config files; Claude replaces the placeholders and commits (OR-26).
3. A dry run builds a signed AAB; Maro uploads it by hand to Internal testing (OR-27).
4. Maro adds the app signing key's SHA-1 and SHA-256 from Play Console, downloads
   `google-services.json` again, and Claude commits it (OR-28).
5. Prod Google sign-in is checked on a Play-installed internal build, during the prod captures
   (OR-29).

**Apple unlocks iOS.** OR-10 to OR-16 (access, Team ID, capabilities, app record, certificate,
profile, API key) unlock the signed iOS dry run (T040) and then TestFlight through the first tag
(T042). OR-17, OR-18, OR-30 and OR-31 (push key and Apple sign-in in Firebase) unlock iOS push and
Apple sign-in checks. The iOS tester (OR-42) can start only after TestFlight has a build.

**Apple first (Maro, 2026-12-18).** The iPhone and iPad app is published before Android. Two messages
cover it: one to Abeer (OR-02 the policy, OR-06, OR-07, OR-19, OR-04, OR-05) and one to the backend team
(OR-33, OR-35 and the prod checks); see `outside-messages.md`, "Apple-first messages (2026-12-18)". The
Play items (OR-01, OR-20 to OR-24, OR-27 to OR-29, OR-43) wait for the Android launch; OR-25 and OR-26 (prod
Firebase with Google sign-in) stay, because the iPhone app uses Google too.
A `-testflight` tag needs none of OR-02, OR-06, OR-07; Apple's review does. The Sign in with Apple private
email relay is after launch.

**A personal Play account adds time.** Production access needs a closed test with 12 testers for 14
days, then about 7 days of review (OR-23). That is about 21 extra days on the critical path. Start
the closed test as soon as the first AAB is in (OR-27).

**Other dependencies.** OR-33 (what deletion removes) gates the deletion page (OR-03), the privacy
policy (OR-02) and the store answers (OR-53). OR-06 and OR-32 gate the demo accounts (OR-49), which
gate the prod captures and the store screenshots. OR-09 (EU trader) is done (2026-12-18).
