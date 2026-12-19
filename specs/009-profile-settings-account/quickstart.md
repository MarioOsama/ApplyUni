# Quickstart: validating spec 009

## Prerequisites

- Branch `009-profile-settings-account` (from `dev` after 008's merge, PR #9). Flutter 3.35.5 via
  FVM. `env/dev.json` points at the dev server.
- **Dev Firebase (`abeer-applyuni-dev`) with Google enabled and "Link accounts that use the same
  email"** (research R8, R24; done on 2026-12-09), and its config files in place. Prod's Google
  setup is still Maro's step (R24), so the prod lines stay open.
- **Throwaway dev students only**, each approved by Maro with its budget (research R0). This means:
  - a new Gmail account on the emulator, for the provider flows;
  - a password throwaway with the same email, for linking.
  Never the main test account. Credentials stay in mode-600 files outside the repo and are shredded
  after use. Use masked UI dumps where an email shows; never take screenshots of it.
- **Every write is announced to Maro and approved before it is sent** (plan brief). That covers
  create, link, contact and delete.
- An Android emulator with Google Play services (`Medium_Phone_API_37.0`).
- iOS (Apple sign-in, the Google URL scheme, the Apple withdrawal) needs a Mac, an iPhone and the
  Apple Developer setup in R24. **It can't be done on Linux**, so the iOS lines stay open.

## Automated checks

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
fvm flutter analyze
fvm dart format --set-exit-if-changed lib test
fvm flutter test --coverage
fvm dart run tool/check_coverage.dart
fvm dart run tool/check_design_tokens.dart
fvm flutter test --tags golden        # Linux only
```

The tests cover the following.

**Parsing and repositories**

- Parsing every fixture in `contracts/account-api.md`, both captured and PROVISIONAL. An unknown
  `status` maps to `refused`. A missing `hasPassword` reads as `true`.
- Repositories: every row of the contract tables maps to its outcome or `Failure`.

**Sign-in and account cubits**

- `SocialSignInCubit`, with a fake `SocialAuthService`:
  - signed in;
  - cancelled (nothing emitted to the UI);
  - needs account / needs link (the pending sign-in is set);
  - refused, students only, or a `Failure` → error plus `signOut()`;
  - a guest who signs in keeps the `from` target and 006's apply selection;
  - offline → disabled.
- Complete account, Link account, A.23, Connect, Contact and Delete account cubits:
  - every outcome;
  - 003's wait counter on wrong passwords;
  - one request in flight at a time;
  - Contact keeps the text on failure, and a guest's 401 gives `needsAccount`.

**Rules for what shows**

- Settings visibility:
  - guest vs signed in;
  - password vs provider-only, which hides Connect and Change password;
  - Apple hidden on Android;
  - Rate hidden while the platform's store link is empty.
- Known sign-in methods record:
  - entries are added and removed as data-model.md says;
  - they are kept across sign-out and expiry;
  - a pre-009 session reads as `hasPassword: true` with no phone.

**Clean-up order**

- Sign-out, as 003/008 do, plus `signOut()` of the providers.
- Deletion:
  - no `Auth/logout` request;
  - the push address is released;
  - Apple's authorization is withdrawn (AD.5 and AD.5b);
  - the providers are signed out;
  - the record entry is removed;
  - then `Unauthenticated(accountDeleted)` → Welcome + AD.8.
- A failed deletion changes nothing.

**Privacy**

- `privacy_test.dart` gains social-login, social-link, create with a token, remove-account and
  contact. The test checks:
  - no `idToken`, password, phone, name, email or message in logs or Sentry;
  - Firebase errors are logged by code only.

**Screens**

- Widget tests for every new page: loading, success, error, offline and the guest variant, in EN
  and AR, at text scale 1.3 and 360 × 640.
- Goldens for the new frames.

## Captures (first implement task, after Maro's console step)

Run the dev-only Dev tools → "Firebase sign-in token" action (research R20). The token never
leaves a mode-600 file. Run each scenario as research R1's still-to-capture list (G1–G10), **each
write only after Maro's OK**. Save the masked fixtures, then turn each PROVISIONAL row of
`contracts/account-api.md` into **C**.

## Manual checks (Android emulator, dev flavor; iOS later)

| # | Check | Expected |
| --- | --- | --- |
| QS1 | Welcome / Sign in / Create account → Continue with Google, then close the chooser | nothing happens (FR-004) |
| QS2 | Google sign-in with a new Gmail account | A.17 with the names filled in; phone required; Continue → A.4 → Explore. Profile shows the Google chip, with no Change password and no Connect (FR-036, FR-042) |
| QS3 | Same Gmail account, sign out, sign in again | straight to Explore; the Google chip is still known (R4) |
| QS4 | Google account whose email has a password account | A.19; wrong password → A.20 with the wait; right → signed in; both methods shown |
| QS5 | A.17 with a phone that is already used | field error + "Link it instead" → A.23 → linked |
| QS6 | Guest on a programme → Apply → sign in with Google | returns to the apply step with the selection kept |
| QS7 | Airplane mode on Welcome, A.19, Contact, AD.3 | offline banner, buttons disabled, nothing sent |
| QS8 | Password account → Connected accounts → Connect Google | asks for the password; Google shows as connected (ST.6) |
| QS9 | Language EN ↔ AR | the whole app flips at once, and the choice is kept after a restart |
| QS10 | Notifications row, then turn the permission off in system settings and come back | the row updates; the button opens system settings |
| QS11 | Privacy, Terms, WhatsApp, Call, Email, Rate | each opens its target; with WhatsApp missing → CT.8 toast |
| QS12 | Contact as a student, then as a guest | the student's fields are filled in and the send works (CT.5, after Maro's OK); the guest sees CT.9, and the text is kept after sign-in |
| QS13 | Delete the password throwaway: wrong password, then the right one | AD.4, then the AD.8 toast on Welcome; signing in again fails |
| QS14 | Delete the Google throwaway | Google re-verification, then deleted; signing in with Google → A.17 again |
| QS15 | Text scale 1.3, 360 × 640, AR, long email and name on PR.1, PR.3, ST.4, AD.1 and A.17 | no overflow |
| QS16 (iOS) | Apple sign-in, Hide My Email, the second sign-in has no name; AD.5b withdrawal | works; Apple no longer lists the app |

## Results

### Phase 3 checkpoint (Android emulator, dev flavor, 2026-12-09, 21:11–21:20 UTC)

| # | Result |
| --- | --- |
| QS1 | Pass on Welcome: closing the chooser shows nothing and sends nothing ("Sign-in cancelled" logged) |
| QS7 (Welcome) | Pass: airplane mode shows "You're offline. Connect to sign in.", the Google button does nothing; back online, both clear |
| New Gmail → A.17 | Pass on the second try: the first `social-login` timed out after 30 s on the dev server (the general A.21 banner showed, the app recovered); the retry answered in 694 ms and opened the Complete account placeholder; Back returned to Welcome |
| QS3 | Pass (Sign in → Google → straight to Explore, after 008's notifications prompt). The account was created by script first (`Auth/create` + token, Maro's choice); it is kept on dev for later phases and deleted in QS14. The log held no token and no email |
| QS6 | Pass: guest → programme → 2 universities → Continue → Sign in → Google → back on the application form, "Sending to 2 universities", details filled in. Not sent |

Seen and already tracked: Profile still shows Change password for a Google-only account (Phase 6,
FR-036), and the sign-out sheet says "email and password" (`signOutSheetBody`, T085). Provider
sign-ins: 12/12 used.

### Phase 4 checkpoint (Android emulator, dev flavor, 2026-12-10, 22:15–22:20 UTC)

Setup (Maro's choice): the Phase 3 account A2 was deleted by script with a fresh Google token
(`remove-account {idToken}` → 200; `social-login` afterwards → `RegistrationRequired`).

| # | Result |
| --- | --- |
| A.17 | Pass: onboarding's "Sign up with Google" → Complete account with the names filled in, the Gmail locked ("From your Google account…"), "Link it instead" and "Not you?" lines |
| QS5 (first half) | Pass: #31's phone (nothing on #31 changed) → `Auth/create` 400 → "This number is already used by an ApplyUni account. Is it yours?" with "Link it instead" under the field. Link not tapped (Phase 5) |
| QS2 | Pass (the A.17 → Continue part): a new random phone → `Auth/create` 200 → A.4 "You're in" → Start exploring → 008's notifications prompt → Explore. The log held no token and no email. The Profile checks of QS2 wait for Phase 6 |

The account (Google only, the emulator's Gmail) is kept on dev for Phases 5–7; QS14 deletes it.
Budget: Google sign-ins 14/16, deletions 5/5, provider creations: 1 in the app.

### Phase 7 checkpoint (Android emulator, dev flavor, 2026-12-10)

Maro's choice: QS13 only (the Google account stays for Phases 5, 6 and 12's checks); the
wrong-account reply is not captured (decision P7-2, release blocker).

| # | Result |
| --- | --- |
| Setup | Password throwaway #32 created in the app (onboarding → Create account). The app's `Auth/create` timed out after 30 s, but the server had created the account (a script sign-in answered 200); the app then signed in through Sign in |
| AD.1 → AD.2 → AD.3 | Pass: Profile → Delete account → the list of what goes → Continue → the confirm sheet → "Confirm it's you" with the email shown and a password field |
| QS13 wrong password | Pass: `remove-account` 400 → AD.4 "That password isn't right. Try again." Nothing changed |
| QS13 right password | Pass: `remove-account` 200 → Welcome (onboarding page 1). No `Auth/logout` was sent; the log held no token and no email. A script sign-in with #32 afterwards → 400 "Invalid Email or Password" |
| AD.8 toast | Not seen: the screen dump came about 7 s after the reply, when the toast had gone. The flow test covers it; recheck by eye at T089 |

Budget: deletions 6 (5 + #32), Google sign-ins unchanged (14/16).

### Phase 8 checkpoint (Android emulator, dev flavor, 2026-12-10)

| # | Result |
| --- | --- |
| QS9 | Pass, as a guest (Profile → Settings → Language; no account needed, nothing sent to the server): the ST.3 sheet (option cards, English name under each, the note) → العربية → the app switched at once, right to left. After a force-stop and relaunch it opened in Arabic. Picking العربية again just closed the sheet. English → back to left to right. No Flutter errors or overflows in the log |

The signed-in Profile uses the same picker (`language_picker.dart`); covered by the widget tests
and the ST.3 goldens, rechecked on the device at T089.

### Phase 9 checkpoint (Android emulator, dev flavor, 2026-12-10)

Maro's choice: stop before signing in (no account used, nothing sent to the server).

| # | Result |
| --- | --- |
| ST.2 | Pass, as a guest: Profile shows the guest subtitle, the sign-in card (Sign in, Create an account), Preferences (Language only), Reach us (Contact us, WhatsApp, Call us, Email us), Legal (Privacy policy, Terms of use) and About (Version). No profile card, Account, Notifications, Sign out or Delete account |
| Language on ST.2 | Pass: English → العربية (right to left at once) → English |
| Sign in from ST.2 | Pass: opens Sign in ("Welcome back"); Back returns to the guest Profile. Landing on Profile after a real sign-in is covered by `guest_tabs_flow_test.dart`; recheck at T089 |

No Flutter errors or overflows in the log. The Version row shows no number yet (T071).

### Phase 10 checkpoint (Android emulator, dev flavor, 2026-12-10)

Maro's choice: guest first, then 1 real send signed in with the kept Google account.

| # | Result |
| --- | --- |
| CT.1 (guest) | Pass: ST.2 → Contact us → the empty form; Send disabled until all three fields are filled |
| CT.9 | Pass: as a guest, Send → `PostContactUs` 401 (nothing stored) → "For now, a message can only be sent from an account. Your text is kept here." with the text kept and Sign in / Create an account stacked under it. No session-expiry message |
| CT.9 → sign in | Pass: Sign in → Continue with Google (the kept account; `social-login` 200) → back on Contact us with the name, phone and message still there |
| QS12 send (CT.5) | Pass: Send → `PostContactUs` 200 → "Message sent" with the first name and the phone → Done → Profile. 1 test message stored on dev ("Test message from the ApplyUni app dev check, spec 009. Please ignore.", name "Devcheck Tester", a random +20 phone) |
| CT.2 / CT.7 | Pass: opened again offline: the offline banner, the name and phone prefilled from the profile ("We filled in your name and phone…"), Send disabled |

The log held no token, name or message. No Flutter errors or overflows. Budget: Google sign-ins 15/16;
contact sends in 009: 3 (2 at plan time + 1).

### Phase 11 checkpoint (Android emulator API 37, dev flavor, 2026-12-10)

As a guest (ST.2's Reach us rows); nothing was called, written or sent.

| # | Result |
| --- | --- |
| QS11 WhatsApp | Pass: ST.9 sheet grouped by country ("WhatsApp us", "Pick a number…") → a Saudi and a UAE number → WhatsApp isn't installed on the emulator → the sheet closes and CT.8 shows "Couldn't open WhatsApp. Is it installed?" |
| QS11 Call | Pass: ST.10 sheet with "Main office" first → the main office → the dialer opens with +971 4 585 0528 (no call placed) → Back returns to the app |
| QS11 Email | Pass: Email us opens Gmail (its first-run welcome screen, so the compose view wasn't reached) → Back returns to the app |
| Contact us | Pass: "Or reach us directly" shows WhatsApp, Call and Email (stacked); WhatsApp opens the ST.9 sheet |

No Flutter errors or overflows. Android 7–10's `wa.me` browser fallback (P11-2) isn't checked (no such emulator); the signed-in Profile uses the same actions (tests), recheck at T089.

### Phase 12 checkpoint (Android emulator API 37, dev flavor, 2026-12-10)

With throwaway #33 (a password account created in the app for this check, kept on dev) and the
emulator's Google account, which belongs to another ApplyUni account already (Maro's choice:
"linked elsewhere" with #33; one Google sign-in, 16 of 16).

| # | Result |
| --- | --- |
| Create #33 | Pass with a known gap: `Auth/create` took over 30 s, so the app showed its timeout, but the account was created (the sign-in that followed worked), as with #32 |
| ST.4 | Pass: Email and password Connected with the account's email; Google with "Sign in with your Google account" and Connect; no Apple row on Android; the note under the rows |
| ST.5 | Pass: Connect opens Google's account picker, then the password sheet ("Connect Google", the line, the field, Connect, Cancel) |
| QS8 / ST.7 | Mapping pass, sheet fail (fixed in code, device recheck pending): `social-link` **with the session's bearer** answered **400** in 1.4 s, and the app read it as "linked to another user": ST.7's bar shows ("This Google account is already used by another ApplyUni account…") and Google keeps Connect. So the real reply's message has "already linked" and "another", the words the PROVISIONAL mapping reads. Its exact wording isn't recorded: the app's log hides bodies, and seeing it would take another Google sign-in |
| Bug found | **Fixed in code, not on the device yet:** the sheet stayed open after the reply, with Connect doing nothing, until the system back. The reply arrived after a busy frame, so the sheet's `maybePop` was refused by its own `PopScope(canPop: !busy)`; the tests' fakes answered within one frame. The sheet now closes with `pop` when it is the top route; regression tests "ST.6/ST.7: a slow reply still closes the sheet" (en, ar) fail without the fix. Not rechecked on the device (it needs a 17th Google sign-in): T089 |

Maro (2026-12-10): leave the rest to T089, with one budget raise then: the device recheck of the
fix, ST.6 (a connection) and its toast with a Google account that has no ApplyUni account, and the
exact "linked to another user" body (a new password throwaway; #33's credentials are shredded). No Flutter errors or overflows; the app's data was cleared after the check.

### Phase 13 checkpoint (Android emulator API 37, dev flavor, 2026-12-10)

As a guest, then as throwaway #34 (a password account created in the app for this check, kept on
dev; Maro: "New throwaway #34"). The only server write was `Auth/create` (200 in 3 s this time).

| # | Result |
| --- | --- |
| Guest About | Pass: Version shows "1.0.0 (1)"; no Rate row (both store ids empty, FR-049); no Notifications row |
| QS11 Privacy / Terms | Pass as far as the browser: each tap sends a VIEW intent for `https://abeereducation.com/…` to Chrome, which opens on its first-run screen (Chrome was never set up on this emulator, and getting past it means accepting Chrome's terms, so the page itself wasn't loaded); Back returns to the app |
| QS10, signed in | Pass: after `pm clear` the permission isn't granted, and the row shows Off with "Turn them on in your phone's Settings". A tap opens Android's notification settings for ApplyUni Dev; turning them on and pressing Back shows On, with no hint (the resume read) |
| QS10, turned off | Pass: turning them off in the same screen revokes the permission, so Android ends the app's process (as it does for any revoked runtime permission). Back starts the app again, 008's prompt shows, and Profile shows Off with its hint |
| Signed-in About | Pass: Version "1.0.0 (1)", no Rate |

No Flutter errors or overflows. The Legal rows read "Opens outside the app" to a screen reader,
although they open in the in-app browser (Chrome Custom Tab); noted for T085. Rate with a store id
waits for spec 010's ids. The app's data was cleared after the check.

### Phase 14 checkpoint (Android emulator API 37, dev flavor, 2026-12-10)

Signed in as throwaway #31 (008's kept account, which owns application 31; Maro: "Test push with
#31"). Three FCM test pushes on the **dev** project only, shaped as R16's PROVISIONAL status
notification: a `notification` block plus `data` `{"contentType": "3", "value": "31"}`, with no
`notificationId`, so no mark-read was sent. Server writes: 2 sign-ins (the first timed out at 30 s,
the second answered in 0.8 s; both reached the server, see below) and 1 sign-out (200).

| # | Result |
| --- | --- |
| Push, app in the background | Pass: the tray notification opens AL.2 for application 31 (`GET Application/31` 200); Back shows the notifications list, which was loaded under it |
| Push, app closed (process ended, not force-stopped) | Pass: a cold start shows AL.2; Back goes to the list, then Explore |
| Push, app open (N.8 banner) | Not checked: the banner had gone (about 4 s) before the tap landed. The app stayed on Explore. Covered by `push_tap_router_test.dart` (banner); recheck at T089 |
| Signed out | Not checkable on a device: sign-out deletes the push address and clears the tray (008), so only an expired session with a waiting notification reaches it. Covered by tests (Sign in with `from=/applications/<id>`, `reason=expired` kept) |
| List row tap | Not checked: no status notification exists on the server (T089) |

Seen on the way:

- The dev server now posts a "Welcome Devcheck / Welcome to ApplyUni" notification at each
  sign-in. #31 got two, one per sign-in, so the sign-in that timed out was processed too. They
  were not opened or marked read.
- Getting the push address: Dev tools' "Copy push address" works, but this emulator's clipboard
  can't be read from the host (no shell clipboard command; the Flutter field offered no Paste).
  The token was read instead from the debug app's own Firebase prefs (`adb exec-out run-as … cat
  shared_prefs/com.google.android.gms.appid.xml`) into a mode-600 file, never printed, and shredded
  after. Dev tools isn't on the signed-in Profile; an explicit intent to the app's activity with
  `-d applyuni://app/dev` opens it.

No Flutter errors. The app's data was cleared after the check.

### Phase 15 checkpoint, T089 (Android emulator API 37, dev flavor, 2026-12-10)

Maro's budget: up to 10 Google sign-ins, 4 deletions (the kept Google account, #35, #36 and the
QS4 account), 3 new accounts (#35 "Devcheck Linker", #36 with a 21-letter first name, a 25-letter
last name and a long email, and the QS4 account created with **the emulator Gmail's address**,
read from the device into a mode-600 file and never typed visibly or printed), 1 scripted
`social-link` with a bearer, 1 test push. Each write was announced before it was sent.

| # | Result |
| --- | --- |
| QS14 | Pass: the kept Google account (Phase 4) → Delete account → AD.1 → Continue → confirm → "You signed up with Google. Sign in with Google again…" → the chooser → `remove-account` 200 in 0.9 s → Explore as a guest with the AD.8 toast "Your account has been deleted." (seen this time). The next Google sign-in opened A.17 again (below) |
| QS5 + QS15 on A.17 | Pass in Arabic at text scale 1.3 on 360 × 640 dp: A.17 with the names and the locked Gmail; #35's phone → `Auth/create` 400 → the field error and "Link it instead" → A.23 → #35's email and password → `social-link` (no bearer) 200 → signed in; Connected accounts shows Email and Google both Connected. No Flutter errors |
| QS8 / ST.7 | Pass: #36 → Connected accounts → Connect → the same Gmail (now #35's) → password → `social-link` **with the bearer** 400 in 0.9 s → ST.7's banner. The sheet closed by itself (P12-13's fix, confirmed on the device) |
| P12-1 capture | Done: the dev token action (signature checked, `aud` the dev project, 9 s old), a scripted login for #36's session (its reply shredded unread), then `social-link` with the bearer and `{idToken, password, email}` → **400 "This social account is already linked to another user."** Saved, with nothing to redact, as `test/fixtures/api/social/social_link_linked_elsewhere_400.json` |
| QS13 | Pass with the right password three times (#35, the QS4 account, #36): `remove-account` 200 in about 1 s and the AD.8 toast each time. The wrong password was checked at Phase 7 |
| QS4 | Pass: the account with the Gmail's address, signed out, then Continue with Google → `social-login` 200 → A.19 "You already have an account" with the email locked → a wrong password → `social-link` 400 → A.20 "That password isn't right. Try again or reset it.", field cleared (one wrong try starts no wait) → the right password → 200 → Explore; Connected accounts shows both. Then deleted |
| QS8 / ST.6 | Pass: #36 → Connect → the Gmail (free again) → password → `social-link` with the bearer **200** in 1.1 s → "Google is now connected to your account.", the sheet closed, both methods Connected; Profile's row shows the Google chip |
| QS15 | Pass in Arabic at 1.3 on 360 × 640 dp with #36's long name and email: PR.1, PR.3 (name on two lines), ST.4 and AD.1 ("Keep my account" tapped). `adb logcat` had no overflow or other Flutter error |
| Push, app open (N.8 banner) | Pass: the test push (dev project, `{"contentType": "3", "value": "31"}`), tapped 1.5 s after it was sent, opened AL.2. Application 31 is #31's, so `GET Application/31` answered 404 and AL.2 showed "We can't find this application" with "Go to Applications" (FR-059's other-account case); Back → the notifications list |

Seen on the way:

- Every `Auth/*` call answered in 0.8–2.1 s this time (no timeout).
- Scrolling PR.1 at text scale 1.3, one tap landed on the Privacy row and opened Chrome's first-run
  screen. Nothing was accepted; Back returned to the app.
- #36 had 4 "Welcome" notifications by the end (dev posts one per sign-in).
- Creating the QS4 account may have sent a welcome email to the emulator Gmail's inbox.

Budget used: Google sign-ins 7 of 10, deletions 4 of 4, new accounts 3, scripted calls 2 (a login
and the `social-link`), test pushes 1. Left on dev from this run: nothing, and no account linked
to Google. The display was reset (text scale 1.0, 1080 × 2400, density 420), the app's data and the
log cleared, the emulator closed, and every credential, token and push-address file shredded.

Not run at T089: QS16 (iOS, T090). QS1, QS3, QS6, QS9–QS12 and QS2's sign-up part passed at the
Phase 3, 4 and 8–14 checkpoints above. Not seen on a device, covered by widget tests only: QS2's
Profile part for a Google-only account (the Google chip, no Change password, no Connect; the kept
account was deleted from AD.1 without recording PR.1) and QS7 on A.19 and AD.3 (Contact offline
passed at Phase 10).

### Close-out check (Android emulator API 37, dev flavor, 2026-12-12)

Maro's budget: 1 new Google-only account (A.17), up to 6 Google sign-ins, 1 scripted
`social-login`, 1 scripted `remove-account` with a second Gmail's token, 1 in-app try with the wrong
Gmail and 1 in-app deletion. Maro added the second Gmail to the emulator himself, and approved its
"Allow Google to sign you in to ApplyUni Dev" consent. The APK had the 2026-12-12 strings and the 60 s
timeout.

| # | Result |
| --- | --- |
| QS2 (Profile part) | Pass: Continue with Google → A.17 → a random phone → `Auth/create` 200 in 2 s → Explore. PR.1 shows the Google chip and no Change password row; ST.4 lists Google Connected, no Connect, and the note "…this account doesn't have one. Contact us if you need help."; Privacy policy and Terms read "Opens in a browser" |
| P7-2 capture | Done: a scripted `social-login` with the account's Google token (`LoggedIn`, reply shredded unread), a Google token of the second Gmail (signature checked, a different Firebase user), then `remove-account {idToken}` with the session → **400 "Please sign in again to confirm the deletion."**, nothing deleted. Saved as `test/fixtures/api/account/remove_account_wrong_account_400.json` |
| QS7 on AD.3 | Pass: airplane mode on "Confirm it's you" → "You're offline. Connect to delete your account.", Continue with Google not tappable, nothing sent; back online, it clears |
| Wrong account in the app (US4 5a) | Pass: Continue with Google → the second Gmail → `remove-account` 400 → "That isn't the Google account you use here. Nothing was deleted. Sign in with the right one." |
| QS14 again | Pass: Continue with Google → the right Gmail → `remove-account` 200 → the AD.8 toast |

Budget used: Google sign-ins 5 of 6, new accounts 1, scripted calls 2, deletions 1. Left on dev:
nothing from this check. The second Gmail stays signed in on the emulator (Maro's to remove), and
Firebase's dev project now has a user record for it. The app's data and the log were cleared, the
emulator closed, and every token and credential file shredded.
