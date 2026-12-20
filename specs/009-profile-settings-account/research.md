# Research: Profile, settings, contact us, account deletion & Google/Apple sign-in

**Spec**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md) · **Date**: 2026-12-08

Each entry gives the **Decision**, the **Rationale** and the **Alternatives**. "Captured" means a
real reply saved under `test/fixtures/api/`. "PROVISIONAL" means not captured yet: every such item
is a release blocker (plan, PROVISIONAL table).

## R0. Inputs and approvals (Maro, 2026-12-08)

| Topic | Answer |
| --- | --- |
| Packages | `firebase_auth ^7.0.1`, `google_sign_in ^7.2.0`, `package_info_plus ^9.0.1` (direct; already transitive through `sentry_flutter`). **No `sign_in_with_apple`** (R5) |
| Firebase | Claude may enable Google and add the debug SHA fingerprints on `abeer-applyuni-dev` **only**. Prod, Apple and every other console change: Maro, from Claude's steps (R24) |
| ID token for captures | A dev-only Dev tools action signs in and **logs the fresh Firebase ID token at debug level** (dev flavor only). Claude's capture script reads it from logcat into a mode-600 file, never prints it, and shreds it after use (R20) |
| Test accounts | New dev throwaways (≤ 2 password accounts) plus one throwaway Gmail that Claude creates on the emulator. `env/capture.json` is not used (its accounts were created on prod) |
| Writes | Maro's OK **before each write**, within the budget: provider sign-ins ≤ 8, creations with a provider ≤ 2, links ≤ 5, deletions ≤ 3, password throwaways ≤ 2, password sign-ins ≤ 4, contact sends ≤ 2, sign-outs ≤ 3; #31 excluded |
| Sign out | Keeps spec 003's routing (→ Sign in once onboarding was seen). Only deletion lands on Welcome with the AD.8 toast |
| CLAUDE.md | v1.17 applied at specify. v1.18 (R22) proposed at plan, approved ("Approve all open items") and applied the same day |
| Status at the end | 009 ends 🟡 with what it waits on, not ✅ (Definition of done needs iOS, Apple and prod) |
| Provider code | `lib/core/auth/` (contract + Firebase implementation); §4 gains it in v1.18 |
| Reach us values | A committed `core/config/app_contacts.dart`, like 003's `AppLinks` (public numbers, same in both flavors) |
| Captures, Phase 2 (2026-12-08) | **G1–G10 approved as one list** (no per-write OK), within the budget, and everything created is deleted at the end. The Google account is **a spare Gmail that Maro adds to the emulator himself**; Claude only picks it in the chooser and removes it from the emulator afterwards. The Kotlin Gradle plugin at 2.3.21 is approved. Maro asked Claude to turn Google on in the console itself: that isn't possible without a browser (the IAP OAuth admin API is disabled and deprecated; Firebase creates the clients only from the console) |

## R1. Captured replies (2026-12-08)

### Read-only (no approval needed; no data created)

Dev and prod answered identically. Raw files are in
`~/Projects/apply_uni/api-captures/2026-12-08/social-ro/raw/` (outside the repo).

| Request | Status | Body | Fixture |
| --- | --- | --- | --- |
| `POST Auth/social-login` with a made-up token | 400 | wrapper `{success:false, message:"Social sign-in failed. Please try again.", data:null}` | `social/social_login_invalid_token_400.json` |
| `POST Auth/social-login {}` | 400 | problem details, key `IdToken` | `social/social_login_validation_400.json` |
| `POST Auth/social-link` with a made-up token and a password | 400 | the same "Social sign-in failed" wrapper (the token is checked before anything else) | `social/social_link_invalid_token_400.json` |
| `POST Auth/social-link {}` | 400 | problem details, keys `IdToken`, `Password` | `social/social_link_validation_400.json` |
| `POST Auth/remove-account` without a session | 401 | no body | `account/remove_account_no_session_401.json` |

### Writes with throwaway S1 (Maro approved each, 2026-12-08)

Throwaway **S1** was a dev password account (`devcheck+s009a<random>@example.com`). Its credentials
were kept in a mode-600 scratch file and shredded after the run. Raw files are in
`~/Projects/apply_uni/api-captures/2026-12-08/s1-password/raw/`.

| # | Request | Status | Body | Fixture |
| --- | --- | --- | --- | --- |
| 1 | `Auth/create` (password, phone, `userType: 2`) | 200 | `{id, userName, email}` (as in 003) | (003's `auth/create_success_200.json` covers it) |
| 2 | `Auth/login` | 200 | 003's shape **plus `data.hasPassword: true`** (next to `token`, `expiration` and `user`, not inside `user`). **No list of sign-in methods** | `auth/login_has_password_200.json` |
| 3 | `ContactUs/PostContactUs` with a session | 200 | `{success:true, message:"Message Sent successfully", data:true}` | `contact/contact_success_200.json` |
| 4 | `ContactUs/PostContactUs` **without** a session | **401** | no body (nothing stored) | `contact/contact_no_session_401.json` |
| 5 | `Auth/remove-account {password: wrong}` | 400 | `{success:false, message:"Incorrect password.", data:null}` | `account/remove_account_wrong_password_400.json` |
| 6 | `Auth/remove-account {password}` | 200 | `{success:true, message:"Account removed successfully", data:true}` | `account/remove_account_success_200.json` |
| 7 | `Auth/login` with S1's old credentials | 400 | "Invalid Email or Password" (the account is gone) | `account/login_after_remove_400.json` |

**What this settles:**

- Guests can't send the contact form today, so FR-052a's CT.9 applies (R11).
- Deletion with a password works and is final.
- The sign-in reply tells whether the account has a password, but not which providers it has, so
  FR-038's on-phone record is needed.

**Budget used**: password throwaways 1/2, password sign-ins 2/4, contact sends 2/2 (one stored),
deletions 2/3. Created and removed: S1 (deleted by write 6). Left on dev: one test contact message.

### Still to capture: needs a real Google sign-in (first implement task)

Google isn't enabled in `abeer-applyuni-dev`. Its Firebase config has no OAuth client, and the
Identity Toolkit API refuses to enable Google without a web OAuth client ("client_id cannot be
empty"), which Firebase creates only when Google is turned on in the console. The debug SHA-1 and
SHA-256 were added to the dev Android app on 2026-12-08 (Firebase CLI, within Maro's dev-only OK).
Done on 2026-12-08: Claude turned Google on in the dev console (Maro's request, through Claude in
Chrome) and set "Create multiple accounts for each identity provider"; the new dev config files
(an Android client with the debug SHA-1, and a web client) are in the repo.

**2026-12-09, first real token (blocked)**: the dev-only action signed in with the emulator's Gmail
(Maro agreed to Google's consent screen), and the Firebase ID token was valid: RS256, `aud` and
`iss` = `abeer-applyuni-dev`, provider `google.com`, 30 s old. Google sign-in on Android works
without a `serverClientId` (R6, checked on the device). G1 (`social-login`) with it got **400
"Social sign-in failed. Please try again."**, the same reply as a made-up token. So the dev server
doesn't accept tokens from `abeer-applyuni-dev`: it most likely checks them against another Firebase
project. Stopped there, per plan; the token was shredded. Budget used: provider sign-ins 1/8. Maro
approved the plan for the rest (G1 → G4 → G2 → G3 → G10 → G9, then S2 → G5–G8 → delete S2; deletions
raised to 4; G7's "linked to another user" stays PROVISIONAL) on 2026-12-09.
Retried at Maro's request at 15:30:46 UTC the same day with a new token (same claims, 19 s old):
same 400 and same message. Token shredded; provider sign-ins 2/8. Retried again at 16:19:03 UTC: same
400; provider sign-ins 3/8. Again at 16:50:40 UTC: same 400; provider sign-ins 4/8.
Again at 17:53:28 UTC, while the backend team was testing: same 400; provider sign-ins 5/8.
Again at 18:31:54 UTC with the same token (still valid): same 400.

**Cause, found with the backend team (2026-12-09)**: the server was right. Our capture tool cut the
token. T010's action wrote it as one log line, and Android's logcat cuts a Flutter line at about
1 KB, so every token read back was 996 characters with a truncated signature (the header and claims
were whole, which is why they looked valid). The real token is 1,046–1,174 characters. Fixed: the
action now writes numbered pieces of at most 400 characters (`DevTokenLog.writeToken`), and the
capture script joins them, checks the length and verifies the RS256 signature against Google's
public keys before anything is sent.

**Second finding: the token had no `email` claim.** With "Create multiple accounts for each identity
provider" (R8), Firebase leaves the email out of a federated user's ID token, so G1 answered
`RegistrationRequired` with `email: null`. Maro chose to switch dev to **"Link accounts that use the
same email"**; Claude changed it in the console and deleted the one dev Firebase user so it was
recreated with the email (2026-12-09). The next token carried `email` and `email_verified: true`.
R8 is revised accordingly. Provider sign-ins raised to 12 (Maro); 7 used.

### Captured with a real Google token (2026-12-09, 19:17–19:19 UTC)

Maro approved the plan (G4 used throwaway #31's phone, his choice; nothing on #31 changed). Raw
replies are in `~/Projects/apply_uni/api-captures/2026-12-09/raw/`; masked fixtures in
`test/fixtures/api/{social,account,auth}/` (their READMEs list each file).

| # | Request | Reply | Notes |
| --- | --- | --- | --- |
| G1 | `social-login`, new Google user | 200 `{status:"RegistrationRequired", provider:"google.com", login:null, email, firstName, lastName}` | nothing created; `email` is the token's |
| G4 | `create` + `idToken` + a used phone | 400 "User with this phone number already exists." | as R2 |
| G2 | `create` + `idToken` (no password) | 200 `{status:"LoggedIn", provider, login:{token, expiration, user, hasPassword:false}, email:null, firstName:null, lastName:null}` | account A |
| G3 | `social-login`, returning | 200 `LoggedIn`, same shape | |
| G10 | `logout` with A's session, body `""` | **200** `{success:true, message:"Logout successfully", data:true}` | no longer 302 (008's fixtures); the app doesn't wait for it, so nothing breaks |
| G9 | `remove-account {idToken}` with A's session (token 60 s old) | 200 "Account removed successfully", `data:true` | then `social-login` → `RegistrationRequired`: the link goes with the account |
| S2 | password `create` with the same Gmail address | 200 `{id, userName, email}` | |
| G5 | `social-login` | 200 `{status:"LinkRequired", provider, login:null, email, firstName, lastName}` | |
| G6 | `social-link` wrong / right password | 400 "Invalid Email or Password" / 200 `LoggedIn` with `hasPassword:true` | |
| G7 | `social-link` again (already linked to S2) | **200 `LoggedIn`** | no error: FR-043's "already linked" is just a sign-in |
| G8 | `social-link` with another `email` (no account has it) | 400 "Invalid Email or Password" | the server signs in with that email and password; no "must match" message |
| — | `social-login` after linking | 200 `LoggedIn` (`hasPassword:true`) | |
| S2 deleted | `remove-account {password}` | 200 "Account removed successfully" | then `social-login` → `RegistrationRequired` |

Still PROVISIONAL: "already registered", "students
only", and every Apple reply. Budget used: provider sign-ins 7/12, creations with a provider 1,
links 3, deletions 4/4, password throwaways 2/2. Left on dev: nothing from these captures.
"Linked to another user" (G7's other half) was captured with a bearer on 2026-12-10 (T089): 400
"This social account is already linked to another user." (`social_link_linked_elsewhere_400.json`).

The first implement task (tasks.md, "capture fixtures") then runs these. Each needs Maro's OK
before it is sent:

| Scenario | Request | Records |
| --- | --- | --- |
| G1 new Google user | `social-login` | the registration-needed reply: `status` text or number, and how `email`, `firstName`, `lastName` and `provider` look; whether anything is created |
| G2 complete the account | `create` with `idToken` + phone | the logged-in reply (`status`, `login`, `hasPassword:false`) |
| G3 returning | `social-login` | the logged-in reply for a provider-only account |
| G4 phone used | `create` with an existing phone | "User with this phone number already exists." shape |
| G5 email exists | `social-login` with a Gmail that a password throwaway (S2) also uses | the link-needed reply |
| G6 link, wrong then right | `social-link` | "Invalid Email or Password" shape; the logged-in reply |
| G7 already linked elsewhere / to this account | `social-link` | the two messages (FR-023, FR-043) |
| G8 link with another email (A.23) | `social-link` with `email` | the reply when the emails differ |
| G9 delete with a Google token | `remove-account {idToken}` | success; then `social-login` again (does the account come back as new?) |
| G10 sign-out | `logout` | whether it still 302s (spec 008) |

**Not capturable**:

- the "students only" refusal (no staff Gmail); it stays PROVISIONAL, from the backend guide's
  text
- every Apple reply (no Apple Developer account, no iPhone)

## R2. Provider sign-in outcomes and the server's messages

**Decision**: `SocialAuthRepository` turns each reply into a success-side outcome, as 003's R2 does
for password sign-in:

| Reply | Outcome |
| --- | --- |
| 200, `status` "LoggedIn" with `login` (captured) | `signedIn(session)` |
| 200, "RegistrationRequired" (+ `email`, `firstName`, `lastName`) (captured) | `needsAccount(hints)` |
| 200, "LinkRequired" (+ `email`, `firstName`, `lastName`) (captured) | `needsLink(email)` |
| 400 "Social sign-in failed. Please try again." (captured) | `refused` |
| 400 "… only available for client accounts." | `studentsOnly` |

`status` is matched case-insensitively. An unknown status maps to `refused` and is logged at
warning level, without the body. The three status texts and shapes were captured on 2026-12-09 (R1):
every reply has `status`, `provider`, `login`, `email`, `firstName` and `lastName`, with `login` or
the three hints `null`.

Create and link refusals are told apart by their message, the one place where server text is
read. 003 already does this for "already exists". The checks are case-insensitive substrings, and
the text is never shown:

| Message (backend guide; captured ones marked) | Outcome |
| --- | --- |
| "User with this phone number already exists." (captured for `create` + `idToken`) | `phoneTaken` (FR-013) |
| "User with this email already exists." | `emailTaken` → Link account |
| "Invalid Email or Password" (captured for `login` and `social-link`, also when A.23's `email` has no account) | `wrongPassword` (FR-020) |
| "This social account is already linked to another user." | `linkedElsewhere` (FR-023, FR-041) |
| "This social account is already registered." | → run `social-login` again (`alreadyRegistered`) |
| "Email must match your social account." (not seen: G8 with an unknown email got "Invalid Email or Password") | `general` (the app never edits that email) |
| anything else, 5xx, timeout | `general` / the core `Failure`s |

Field errors stay `ValidationFailure`, mapped with 003's `messagesFor`.

**Linking twice (G7, captured)**: `social-link` for a provider already linked to the same account
answers 200 `LoggedIn`, like a first link, so the sign-in variants map it to `signedIn`. FR-043's
`alreadyLinked` stays only for Connect (ST.5, with a session), which is not captured; if Connect also
answers `LoggedIn`, the app treats it as connected.

**Rationale**: the outcomes are normal branches, not errors, and the core `Failure` stays generic.

**Alternatives**: a numeric code from the server (none exists); showing the server's English text
(FR-061).

## R3. What the phone keeps for the profile (FR-032)

**Decision**: `session_details` (secure storage, 003's R12) already keeps `phoneNumber` (since spec
006, from the login reply's `user.phoneNumber`). It gains `hasPassword`, written at every sign-in
variant and cleared with the session.

- A session written before 009 has no `hasPassword`: it reads as `true` (Maro, specify). One saved
  without a phone shows "—".
- The `Student` entity (`firstName, lastName, email, phoneNumber?, userId`) gains `hasPassword`.
  Nothing else from Google or Apple is kept, and the provider's own name and email are never stored.

**Rationale**: the login reply carries `hasPassword` (R1 #2), and there is no profile endpoint.

**Alternatives**: a profile endpoint (none exists; Maro chose "saved at sign-in").

## R4. Known sign-in methods (FR-038, clarify)

**Decision**: a secure-storage entry `known_sign_in_methods` holds a JSON map from an FNV-1a
fingerprint of the user id to the provider ids seen, for example
`{"a91c…": ["google.com"]}`. It uses the same fingerprint as 003's `expired_student_marker`.

- **Written** after a provider sign-in, a creation with a provider, a link, and a Connect.
- **Read** by Profile, Connected accounts and deletion (AD.5b).
- **Removed for that account** on deletion and after an own-account password reset that signs in
  (004; a reset whose sign-in failed forgets nothing: P5-9). A link-needed reply changes nothing
  (as built: it names no account, so there is no key; P3-1).
- **Not removed** by sign-out or expiry. It is excluded from `clearAll()`.
- As built (P6-3, P6-5): the chips and the Change password row read the record's `methods.password`
  (a pre-009 session counts as password), so they cannot disagree; `hasPassword` (R3) feeds it.
- A provider's email is shown only while the session that saw it lasts: it is kept in memory, never
  in storage.

**Rationale**: Maro chose per-account memory across sign-outs, with no name, email or token. The
fingerprint identifies nothing outside this phone.

**Alternatives**: forgetting at sign-out (rejected in clarify); a server field (none; Maro chose
the phone record).

## R5. Packages

| Package | Version | Why | Maintenance |
| --- | --- | --- | --- |
| `firebase_auth` | ^7.0.1 (7.1.0 needs Flutter 3.44) | Turns a Google or Apple sign-in into the Firebase ID token the server checks; Apple's native sheet on iOS; withdrawing Apple's authorization | firebase.google.com, 160/160, about 2.4M downloads in 30 days, monthly releases |
| `google_sign_in` | ^7.2.0 | firebase_auth's own Google flow is web-only on phones; the native account chooser (Credential Manager on Android, GIDSignIn on iOS) and its ID token come from this plugin | flutter.dev, 150/160, about 2.8M downloads in 30 days; the app-facing package was last released 2025-09-17, and its platform packages are still updated (android 7.2.11 resolved) |
| `package_info_plus` | ^9.0.1 (10.x needs Flutter 3.38) | "version (build)" (FR-048) | fluttercommunity.dev, 150/160; already in the lock through `sentry_flutter`, so no new code |

A dry run (2026-12-08) resolves cleanly and adds 9 packages: firebase_auth plus its
platform_interface and web packages, google_sign_in plus its android, ios, platform_interface and
web packages, and google_identity_services_web.

**`sign_in_with_apple` is not needed.** firebase_auth 7.0.1's iOS code
(`FLTFirebaseAuthPlugin.swift`) runs `ASAuthorizationController`, asks for the `fullName` and
`email` scopes, passes `fullName` to `OAuthProvider.appleCredential`, and returns Apple's
`authorizationCode` in `AdditionalUserInfo`. That code is what `revokeTokenWithAuthorizationCode`
takes.

**Alternatives**:

- `sign_in_with_apple` 7.0.1: duplicates the above; 8.x needs Dart 3.11+.
- `flutter_web_auth`-style flows: a browser instead of the native sheets.

## R6. Google sign-in (Android and iOS)

**Decision**: `FirebaseSocialAuthService.signInWithGoogle()` does the following:

1. `GoogleSignIn.instance.initialize(...)`, once per app run.
2. `authenticate()`, which shows the account chooser.
3. Build `GoogleAuthProvider.credential(idToken: account.authentication.idToken)`.
4. `FirebaseAuth.signInWithCredential`.
5. `user.getIdToken(true)`, giving a fresh Firebase ID token.
6. Return `SocialSignInResult.signedIn(idToken, hints)`. The hints are the display name split into
   first and last name, and the email.

Error handling:

- A `GoogleSignInException` with code `canceled` → `cancelled`. Nothing is shown (FR-004).
- Any other error → `failed`.

**Ending the flow**: after the server has answered (any outcome), the app signs out of Firebase and
Google (`signOut`, not `disconnect`).

- Nothing stays signed in to Firebase between flows.
- "Use another account" (FR-015) and the next sign-in show the chooser again.
- The flow that leads to Complete your account or Link account keeps the ID token in memory until
  those screens finish. The token lasts an hour (spec edge case "Waiting too long"); an expired one
  is refused, so the app asks again.

**Web client id**:

- Android needs the project's web OAuth client id (`serverClientId`) to get an ID token.
- The Google services Gradle plugin generates the `default_web_client_id` resource from
  `google-services.json`.
- `google_sign_in_android` 7.2.11 reads it by itself (`getGoogleServicesJsonServerClientId`, used
  when `initialize` gets no `serverClientId`), so the app passes none (checked in the plugin's code
  during Phase 2; the device check is T011). It is **never** hard-coded.
- iOS reads `CLIENT_ID` from each flavor's `GoogleService-Info.plist`. The URL scheme
  (`REVERSED_CLIENT_ID`) goes in `Info.plist` through a per-configuration build setting, so dev and
  prod each get their own.

**Alternatives**: firebase_auth's `signInWithProvider(GoogleAuthProvider())` (a web flow on
phones).

## R7. Apple sign-in (iPhone only) and withdrawing the authorization

**Decision**: `signInWithApple()` works as follows.

- It calls
  `FirebaseAuth.signInWithProvider(AppleAuthProvider()..addScope('email')..addScope('name'))`.
- The hints come from `user.displayName` (set from Apple's `fullName` on the first sign-in; empty
  later) and `user.email` (a relay address is fine).
- It returns the ID token as R6 does. It also returns `additionalUserInfo.authorizationCode`, kept
  in memory for the deletion flow only.
- Cancel: Apple's canceled error code → `cancelled`.
- On Android the method is never offered (`SocialProviders.available` lists Google only).

**Withdrawing** (FR-030):

- After a successful deletion, the app calls
  `FirebaseAuth.revokeTokenWithAuthorizationCode(code)` with the code from the Apple sign-in made
  for that deletion. That is AD.5 for Apple-only accounts, and AD.5b for password accounts that
  this phone knows are linked to Apple.
- Firebase needs the Apple provider configured with the Services ID, Team ID, Key ID and private
  key (R24, Maro).
- A failed withdrawal doesn't undo the deletion. It is logged as a warning (no PII), and listed for
  the backend to do server-side (backend note).

**AD.5b order**:

1. The password is entered.
2. Continue with Apple (gets the code).
3. `remove-account {password}`.
4. On success, revoke.
5. Cleanup.

A wrong password at step 3 shows AD.4. The Apple code is discarded and the app signs out of
Firebase.

**Alternatives**: revoking before deleting (deletion could then fail with Apple already gone); no
withdrawal (Apple guideline 5.1.1(v)).

**Not verifiable on Linux**: all of R7 is PROVISIONAL until an iPhone run with the Apple Developer
account.

## R8. Same email with Google and Apple in Firebase

**Decision (revised 2026-12-09, Maro)**: both projects use "User account linking" → **"Link
accounts that use the same email"** (one Firebase account per email). Dev was switched on
2026-12-09; prod is Maro's console step (R24). The app keeps mapping
`account-exists-with-different-credential` to an outcome that names the method used before, when this
phone offers it (spec edge case). As built (P3-2): nobody is signed in, so the per-account record cannot be read; on iPhone the message names the other provider, on Android it is the general text.

**Rationale**: with "Create multiple accounts for each identity provider" (the first decision),
Firebase leaves `email` out of a Google or Apple user's ID token. The backend reads the email from
the token: G1 answered `RegistrationRequired` with `email: null`, and it could neither fill the
create form nor find the password account to link (R1, 2026-12-09). With one account per email the
token carries `email` and `email_verified`.

**Trade-off**: a student who used Google and later tries Apple with the same (non-relay) email gets
Firebase's `account-exists-with-different-credential` on the phone, before the backend is asked.
The app shows the "use the method you used before" message. Apple's private relay addresses never
collide.

**Alternatives**: keeping multiple accounts per provider and sending the email in the request body
(the backend can't trust an email that isn't in the signed token); linking the two Firebase users on
the phone (`linkWithCredential`, more flows for no gain).

## R9. Push address on every sign-in variant

**Decision**: `social-login`, `social-link` and `create` with a token carry `deviceToken` through
008's `PushAddressSource`: the same 3-second limit, the same cancel-first rule, and the "address in
use" flag after a 200 that signs in (008 R7). A link-needed or registration-needed reply sets
nothing, because nobody is signed in yet.

## R10. Account deletion: order of steps

**Decision**:

1. Re-verify (password, AD.5, or password + AD.5b).
2. `remove-account`. The screen locks, and only one request is in flight (FR-028).
3. On 200, run the same local cleanup as a sign-out, with two differences: **no `Auth/logout`
   request** (the account no longer exists), and the push address is **released** with 008's retry
   rule. As built (P7-1) the repository does not read the address first: `UserDataCleaner.signedOut()`
   releases it.
4. Withdraw Apple's authorization (R7).
5. Delete the Firebase user the deletion signed in as (`SocialAuthService.deleteSignedInUser`).
   Only for a provider proof and for password + Apple (AD.5b): they opened a Firebase session in
   this flow. A refusal or failure is logged by code and never undoes the deletion.
6. Sign out of Firebase and Google.
7. Remove the account's entry from R4's record (done by the repository as `forgetAll(userId)`).
8. `AuthBloc` → `Unauthenticated(reason: accountDeleted)` → Welcome with the AD.8 toast.

**Update 2026-12-20 (A-150, Maro)**: step 5 is new: the app deletes the Firebase user record
(provider id, email, name) that Google or Apple sign-in created, once the server answered 200. It
runs before the Firebase sign-out, because afterwards there is no current user. Known limits:

- A password-only deletion (AD.3) opens no Firebase session, so there is no current user to
  delete, and a record left by an earlier Google or Apple sign-in on this phone stays in the
  Firebase project.
- Firebase may ask for a recent sign-in (`requires-recent-login`); the fresh proof of this
  deletion makes that unlikely, and a failure only leaves the record.
- An Apple relay address can be a separate Firebase user from a Google one, so one student can
  have two records; only the one signed in during this deletion is deleted.

**On failure**:

- A 400 "Incorrect password." → AD.4, with 003's wait counter (clarify).
- A token of another account (captured 2026-12-12, P7-2): 400 "Please sign in again to confirm the
  deletion.", nothing deleted. Any 400 to a token proof → AD.5's "That isn't the {provider} account
  you use here" (`wrongAccount`).
- 5xx, timeout or a lost reply → AD.7. Everything is kept, and the student stays signed in.
- 401 → 003's session-expired flow.

## R11. Contact us

**Decision**:

- The request body is `{name, phone, message}`. The phone is sent in E.164 (003's R8 parser).
- The name is trimmed, 1–100 characters. The message is trimmed, 1–500 characters (CT design).
  These are limits the app sets for itself; the server shows none.
- A 200 with `success:true` → CT.5.
- **A guest's send**:
  - It is sent without a token. A 401 with no session maps to `ContactOutcome.needsAccount` and CT.9
    (FR-052a), not to 003's session-expired flow. A guest has no session to expire.
  - CT.9's Sign in returns to the form, with the typed text held in memory by `ContactDraftStore`, an app singleton (signing in replaces the router's stack, so the route's cubit does not survive; P10-4). It drops it after 10 minutes or when the student comes back without a session.
  - When the backend opens the endpoint to guests, the same code just succeeds.
- The body is never logged (`logBody: false`, 008's R8).

**Alternatives**: hiding the guest form now (Maro chose the fallback in clarify).

## R12. Reach us

**Decision**:

- `AppContacts` (committed, `core/config/app_contacts.dart`) lists the WhatsApp and call points as
  `ContactPoint(countryCode, e164)`, plus `supportEmail` and the store ids (empty). Values come
  from applyuni.com/contact (read 2026-12-08). Malaysia's call number is the visible
  "+60 11-2800 8596", because the page's `tel:` link drops digits.
- **WhatsApp**: `https://wa.me/<digits>` with `LaunchMode.externalNonBrowserApplication`. It opens
  only when WhatsApp (or another non-browser app) handles the link, otherwise `launchUrl` returns
  false → the CT.8 toast. This keeps Maro's `wa.me` and still honours CT.8, because the link never
  falls back to a web page.
- **Call**: `tel:<e164>`, external. **Email**: `mailto:contact@applyuni.com`.
- A `false` result or an exception → CT.8's toast, naming the target.
- Android 11+ `<queries>` gain `VIEW https` (present since 003), `DIAL tel` and `SENDTO mailto`.
- Country names come from 003's CLDR asset in the active language. Numbers are shown left to
  right.

**Alternatives**: `whatsapp://send?phone=` (not documented by WhatsApp; needs its own query entry);
plain `wa.me` (opens a web page when WhatsApp is missing, contrary to CT.8).

## R13. Notifications row

**Decision**: reuse 008's `GetNotificationPermissionUseCase` (On when `granted`, Off otherwise) for the value. The tap always opens the phone's settings (FR-046), as below.

- The row shows On or Off. A tap opens the phone's settings through a settings use case over 008's
  `PushRepository.openSettings()` (P13-2), which wraps `AppSettingsOpener.openNotificationSettings()`: Android uses its Kotlin channel, iOS uses
  `app-settings:`.
- The value is re-read on resume (`AppLifecycleListener`).

This replaces the brief's "iOS app-settings via url_launcher", because 008 already does it.

## R14. Version and Rate

**Decision**: `PackageInfo.fromPlatform()` → `"${version} (${buildNumber})"`, read once by the
settings cubit. Rate ApplyUni is hidden while the store id of the running platform is empty
(FR-049). When set (spec 010), it opens:

- iOS: `https://apps.apple.com/app/id<appStoreId>?action=write-review`
- Android: `https://play.google.com/store/apps/details?id=<package>`

Both open externally, and a failure shows the toast.

## R15. Language

**Decision**: ST.3 reuses the guest Profile's existing language row: `showAppPickerSheet` →
`LocaleCubit.setLanguage(AppLanguage)`. It is the same persisted choice as Welcome's pill, so no new
sheet is needed. If ST.3's frame differs from the picker sheet, the sheet is changed in
`core/widgets/` for both screens.

## R16. Application-status notifications (FR-059, PROVISIONAL)

**Decision**: 008's `NotificationModel` gains `contentType` (int?) and `value` (String?).

- `AppNotification` gains a `target`: `applicationStatus(id)` when `contentType == 3` and `value`
  parses as an int, `none` otherwise.
- The list's row tap (after 008's mark-read) pushes `/applications/<id>` (007's AL.2).
- A push tap does the same when the payload carries `contentType` and `value` (008 R11's
  PROVISIONAL payload gains them). The route under it is the list, so back leads there.
- The meanings come from the backend guide only. Dev showed `contentType 6` with a GUID, which is
  left alone. **PROVISIONAL** until a real status notification is captured (spec Dependencies).

## R17. Routing

**Decision**: new routes:

| Path | Access | Screen |
| --- | --- | --- |
| `/profile` (tab root) | signed in: PR.1; guest: ST.2 | profile and settings |
| `/profile/details` | account only | PR.3 |
| `/profile/connected-accounts` | account only | ST.4 |
| `/profile/delete-account` (+ `/confirm-identity`) | account only | AD.1 → AD.3/AD.5/AD.5b |
| `/contact` | guest-allowed | CT.1–CT.9 |
| `/complete-account`, `/link-account`, `/link-existing` (root navigator, like `/account-created`) | public, **in-flow only** | A.17/A.18, A.19/A.20, A.23 |

The in-flow screens read a `PendingSocialSignIn` held in memory by the app-lifetime
`SocialSignInSession`. It holds the ID token, the hints, the provider and the return target. With
none, the guard sends the student to Sign in, as 004's own-account reset does with its in-memory
step. The return target is the guest's `from`, as for 003's sign-in; the apply selection lives in
006's store and is untouched.

## R18. Sign-out additions

**Decision**: 003/008's sign-out order is unchanged. One step is added: `SocialAuthService.signOut()`
(Firebase + Google), after the session is cleared and before the logout request. It is
fire-and-forget, and an error is logged (no PII). R4's record is kept.

## R19. Privacy and logging

**Decision**:

- `Redactor` already masks keys containing `token`, `password`, `email`, `phone` and `name`. That
  covers `idToken`, `password` and `phone`. **`message` isn't covered**, so it is added to the exact
  keys, as the brief asks.
  - Side effect: the envelope's server `message` is masked in debug logs too.
  - The repositories still read it, because masking applies to logging only.
- Contact, social-login, social-link, create and remove-account requests are sent with
  `logBody: false` (008's R8 flag), so `message` and the provider email never reach the log, even
  where a key isn't covered.
- Firebase and Google exceptions are reported by **code only**. Their messages can contain the
  email (for example `account-exists-with-different-credential`), so `SocialAuthService` never
  passes `e.message` to `AppLogger` or Sentry.
- The privacy test (008's T053 style) gains these requests.

## R20. Dev-only ID-token action (captures)

**Decision**: Dev tools (`lib/app/dev/`, compiled only into `main_dev.dart`) gets "Firebase sign-in
token": a Google button (and an Apple one on iOS).

- It runs `SocialAuthService` and logs the token **once at debug level**, as
  `DEV_FIREBASE_ID_TOKEN <token>`. Prod never compiles the action.
- The line does **not** go through `AppLogger`: its `Redactor` masks anything JWT-shaped, and an ID
  token is a JWT (found in Phase 2). A dev-only writer, `lib/app/dev/dev_token_log.dart`, writes that
  one line unredacted, at debug level, in debug builds only (`DevelopmentFilter`). Maro chose this on
  2026-12-09 ("Dev-only raw line"); the Redactor and `AppLogger` are unchanged.
- Then it signs out of Firebase and Google.
- Claude's capture script runs `adb logcat -d` through a filter into a mode-600 file outside the
  repo. It never prints the token, and shreds the file after the run.

**Rationale**: Maro chose the debug log (plan question). The token gives an hour of dev-server
sign-in only.

## R21. Frames to draw before their tasks

A.23, ST.9, ST.10, AD.5b and CT.9 are drawn by Claude in Claude Design's format from the tokens
(`Auth Social.dc.html`, `Settings screens.dc.html`, `Account deletion screens.dc.html`,
`Contact screens.dc.html`), with EN and AR PNG exports. Maro reviews them with the rest (CLAUDE.md §8,
v1.12). The account-deletion README is corrected (re-verification goes with the delete request).

## R22. CLAUDE.md v1.18 (approved by Maro on 2026-12-08 and applied; constitution 1.18.0)

- **§3**: "`firebase_auth`, `google_sign_in` and `sign_in_with_apple` come with spec 009" →
  "`firebase_auth` and `google_sign_in` come with spec 009 (Apple through `firebase_auth`; no
  `sign_in_with_apple`), and `package_info_plus` is a direct dependency for the app version."
- **§4**: `core/` gains `auth/  # Google/Apple sign-in contract + Firebase implementation (spec 009)`.
- **§5**, new bullet: "Google/Apple sign-in sends the Firebase ID token to `Auth/social-login`,
  `Auth/social-link`, `Auth/create` (`idToken`) or `Auth/remove-account`. Ask the provider for a
  fresh token right before each request (deletion: under 5 minutes). The token is never stored, and
  never logged except by the dev-only Dev tools action at debug level."
- **§7**, new bullet: "Firebase Auth is used only to obtain provider ID tokens: the app signs out of
  Firebase and Google after each flow, at sign-out and at deletion, and withdraws Apple's
  authorization when an Apple-linked account is deleted. Provider names and emails are never
  stored. Each flavor uses its own Firebase project."
- **§7**, the logout bullet: "Logout clears secure storage, in-memory session, and per-user caches"
  → "… per-user caches, except the record of each account's known sign-in methods (a hashed user id
  → provider ids, no name, email or token; spec 009), which deletion removes". This is needed because
  Maro chose "Remember per account" in clarify (R4); without it, R4 breaks §7 as written.
- **Changelog**: "2026-12-08 — v1.18: … Approved by Maro during spec 009's plan." The constitution is
  regenerated (1.18.0).

## R23. Backend note (sent by Maro)

1. What `remove-account` deletes (applications, documents on Drive, saved items, notifications,
   contact messages), and what happens to applications already sent (AD.1's text).
2. Please withdraw Apple's authorization server-side for deleted accounts linked to Apple, when the
   phone couldn't.
3. Open `ContactUs/PostContactUs` to guests (401 today), or confirm it stays account-only.
4. Confirm the `social-login` status values and the registration-needed fields.
5. Notification `contentType` values and `value` meanings (3 = application status?), and whether
   pushes carry them.
6. Prod: verify tokens from `abeer-applyuni` only (2026-12-07 note).
7. `Auth/logout` still 302s (008).

## R24. Firebase and Apple console steps (Maro)

**Dev (`abeer-applyuni-dev`), now** (done 2026-12-08, by Claude at Maro's request):

1. Authentication → Sign-in method → **Google** → Enable. Pick the project support email and save.
   This creates the web OAuth client.
2. (R8, revised 2026-12-09) Authentication → Settings → User account linking → **"Link accounts
   that use the same email"** (the default). Not "Create multiple accounts …": that drops `email`
   from the ID token. Dev was switched on 2026-12-09.
3. Tell Claude. Claude downloads the new dev `google-services.json` and `GoogleService-Info.plist`
   with the Firebase CLI and commits them. The SHA-1/SHA-256 are already added.

**Prod (`abeer-applyuni`), before release**: the same steps 1–2, plus:

- the Play App Signing SHA-1/SHA-256 and the upload key's fingerprints on the Android app
- new prod config files

**Apple (needs the Apple Developer account)**:

- Sign in with Apple on both app ids
- Authentication → Apple → Enable, with the Services ID, Team ID, Key ID and the `.p8` private key
  (needed for withdrawal)
- the Xcode capability on both schemes (Claude adds the entitlement in code)
- the APNs authentication key (`.p8`) uploaded in both Firebase projects (Project settings → Cloud
  Messaging → Apple app configuration), which spec 008's iOS push needs (008 T064)

**Order (Maro started it on 2026-12-14)**: prod Firebase steps 1–2 and the Android fingerprints;
then the Apple items; then tell Claude, who downloads the prod config files with the Firebase CLI,
adds the Apple entitlement, and captures on prod with Maro's OK before each write (T088).
