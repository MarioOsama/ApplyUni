# Quality results: Apply Uni 1.0

Results of `quality-checklist.md`, one row per line per platform (format in its §2). Every run is
kept: a re-run after a fix adds rows; it never edits old ones.

## Run 1: Claude's emulator sweep (T058), 2026-12-16

- **Build**: dev flavor, **release** mode, x64 APK from commit `7d222fa` (version 1.0.0 (1)), fresh
  install (the old app was uninstalled first). A dev build because the approved budget allows writes
  on dev only; the prod build's look (icon, launch screen) is the same artwork with the prod name.
- **Device**: Android emulator `Medium_Phone_API_37.0` (API 37, Play Store image), 1080 × 2400 at
  420 dpi; "small" = `wm size 720x1280` at 320 dpi (360 × 640 dp); "large" = `1440x3120` at 480 dpi
  (480 × 1040 dp). Slow network = emulator GPRS speed with UMTS delay, Wi-Fi off.
- **Dev writes** (within Maro's T058 budget): 1 throwaway account (#41, Google sign-up), Wishlist
  add + remove, 2 uploads (specimen passport photo, specimen PDF) and 1 delete, 1 application, 1
  contact message, account deletion of #41 in the app (so its remaining passport went with it). No
  test pushes were sent (budget unused). T012's throwaways #39/#40 stay on dev (no deletion in that
  budget; their credentials are shredded, so they can't be signed into again).
- **Not covered here**: everything on a real phone or iPhone, prod lines, pushes, TalkBack, the
  camera, Rate, and the lines marked "(emulator: no)". Those stay with T059/T060.
- The emulator's settings were restored (size, density, text scale, network, Wi-Fi), the app's data
  cleared, specimen files removed, and the emulator closed.

| line | platform | result | device | OS | build | server | language | tester | date | note |
|---|---|---|---|---|---|---|---|---|---|---|
| Q-INSTALL-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Fresh install: white launch screen with the colour feather, no dark flash, then Welcome. |
| Q-INSTALL-03 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | none | EN | Claude | 2026-12-16 | Launcher icon: navy round icon with the colour feather, name "ApplyUni Dev". Themed-icon view not checked (emulator launcher). |
| Q-AUTH-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | none | EN | Claude | 2026-12-16 | Welcome (1 of 3) shows "2,500+ programmes in Malaysia…" and "28 universities…"; How it works (2 of 3); Create account (3 of 3). |
| Q-SOC-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Google sign-up from Create account with the biometric permissions removed (A-084): chooser opened, "Signed in with Google", Complete account, then "You're in". Name and email shown, match the account. |
| Q-NOTIF-03 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Turn-on sheet, then the system prompt; Allow; back on Explore with the bell's "1 unread notification" (dev's welcome notification). |
| Q-EXPLORE-02 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | A field, then a programme page. |
| Q-SAVED-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Save → "Saved to your programmes", then Remove; the button label follows. |
| Q-SAVED-03 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Guest on the Saved tab: "Sign in to keep a shortlist" with Sign in and Create an account (the heart sheet itself not tried). |
| Q-APPLY-07 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | No documents: Review shows "Upload your passport and an attachment first" with "Go to My documents"; Send disabled. After uploading both, back on Review, Send enabled. |
| Q-APPLY-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Dev, not prod. One university; form pre-filled; "Sent to 1 university"; Applications shows "1 sent" with the card. |
| Q-DOCS-04 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Passport from the photo picker (specimen image); listed as "Passport 1 of 1", JPG. |
| Q-DOCS-05 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Specimen PDF from Files as an Attachment; opens in the preview ("1 / 2" pages). |
| Q-DOCS-11 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Delete of the PDF attachment in Arabic: confirmation text read, Delete; the attachment group disappears. |
| Q-CONTACT-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Dev, not prod. Name and phone pre-filled; one test message sent; thank-you card names the phone. |
| Q-DELETE-03 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Google-only throwaway: what goes, Continue, confirm, "Continue with Google" with the same account; back on Welcome. The wrong-account branch was not tried. |
| Q-NET-02 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Airplane mode on Applications: "You're offline" banner, the loaded card stays. |
| Q-NET-04 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | GPRS + UMTS delay as a guest: Explore within about 8 s, the 28-university list about 2 s later. Field result and programme on slow network not timed. |
| Q-GUEST-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | "Continue as guest" from Sign in reaches Explore. Kill-and-reopen not tried. |
| Q-GUEST-02 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN | Claude | 2026-12-16 | Saved only (see Q-SAVED-03); Applications and Profile not opened as a guest. |
| Q-A11Y-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | none | AR | Claude | 2026-12-16 | Text 1.3 on 360 × 640, Arabic Welcome: nothing cut; the buttons sit below the fold and scroll into view. |
| Q-A11Y-02 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Text 1.3 on 360 × 640, Arabic Explore: header, search, level chips (scroll sideways), field cards; no overflow seen. Other Explore screens not checked at 1.3. |
| Q-A11Y-04 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Text 1.3, Arabic: Applications card and My documents, delete sheet; nothing cut. |
| Q-A11Y-05 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Text 1.3, Arabic: Profile rows, Contact us, Delete account screens; nothing cut. |
| Q-DEVICE-01 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | 360 × 640 dp (with text 1.3): Welcome, Explore, Applications, Profile, My documents, Contact us, Delete account. |
| Q-DEVICE-02 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | EN+AR | Claude | 2026-12-16 | 480 × 1040 dp: Arabic Welcome, English How it works, Create account, Sign in, Explore, Universities, Saved; layouts fill the width, nothing stretched. |
| Q-L10N-02 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | none | EN+AR | Claude | 2026-12-16 | Explore's language pill switched EN → AR; Welcome's pill AR → EN after the deletion. Persisted across sign-out to Welcome (Arabic kept). |
| Q-L10N-05 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Explore in Arabic; field names from the server stay English (as on dev's data). |
| Q-L10N-07 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Applications and My documents in Arabic; dates "16 ديسمبر 2026"; file names stay left-to-right. |
| Q-L10N-09 | Android | pass | emulator | API 37 | 1.0.0 (1) dev release | dev | AR | Claude | 2026-12-16 | Profile, Contact us, Delete account and its Google step in Arabic. |

**Seen in passing, for the audit (not fails of a line):** the "You're in" screen after sign-up still
says "Track every application / We'll tell you when anything changes", and the notifications sheet
promises news "when a university replies". Both are covered by A-153 (status copy, Maro's call).

## Run 2: Claude's emulator sweep on the 2.0.0 code (A-043), 2026-12-30

- **Why a second run**: Run 1 used a 1.0.0 build. Since then the app shell (the centred column for wide
  screens), the scaling tokens, the deletion with Google (the Firebase record, A-150) and several strings
  changed, so the layout, string and deletion lines are re-run on the 2.0.0 code.
- **Build**: dev flavor, **release** mode, x64 APK built from `v2.0.0-play` (main `92c87e6`, the code of
  Play build 2.0.0 (41632)), version 2.0.0 (1), fresh install. The store build itself was tried first: its
  signed universal APK, downloaded from Play Console with Maro's OK, refuses to run when sideloaded ("Get
  this app from Play", Play's automatic protection), so it was removed. Maro's install of 41632 from the
  internal track is the store-build check (A-128).
- **Device**: Android emulator `Medium_Phone_API_37.0` (API 37, Play Store image). Small = 1080 x 1920 at
  480 dpi (360 x 640 dp); large = 1440 x 3120 at 480 dpi (480 x 1040 dp); wide = 1600 x 2560 at 320 dpi
  (800 x 1280 dp). Slow network = GPRS speed with UMTS delay, Wi-Fi off.
- **Dev writes** (Maro's OK, 2026-12-30: one throwaway): one student created with Google (the spare test
  Google account on the emulator, a made-up phone) and deleted with Google in the app. No application sent,
  no upload, no contact message. Dev Firebase's user count, read before and after: 2, then 1 after the
  deletion. A later Google sign-in that stopped at Complete account (the A-171 checks, no account created) put the account's Firebase record back: 2, as before the run.
- **Not covered here**: Forgot password and the code screen at text 1.3, Saved and Compare, My documents,
  Contact us, pushes, TalkBack, the camera, prod lines, and everything on a real phone. Strings changed since
  Run 1 that were not seen: Account created and the notifications sheet in Arabic, the empty notifications
  list and the Applications placeholder in both languages.
- The emulator's settings were restored (size, density, text scale, rotation, network, Wi-Fi), the app's
  data cleared, and the emulator closed.

| line | platform | result | device | OS | build | server | language | tester | date | note |
|---|---|---|---|---|---|---|---|---|---|---|
| Q-INSTALL-01 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | EN | Claude | 2026-12-30 | Fresh install: white launch screen with the colour feather, then Welcome. The store APK of 41632 can't be sideloaded (see above). |
| Q-INSTALL-09 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | none | EN | Claude | 2026-12-30 | Forced landscape at 360 x 640 dp: the app stays in portrait. At 800 x 1280 dp (tablet size) it turns to landscape: Android 16 ignores the portrait lock on large screens for apps targeting SDK 36 (A-172). The content stays in the centred column; Explore and Sign in with the keyboard open are usable. Dark mode not re-checked. |
| Q-AUTH-01 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | none | EN | Claude | 2026-12-30 | Welcome (1 of 3), How it works (2 of 3) with the reworded footnote ("see each university in Applications", whole after a scroll at 360 x 640), Create account (3 of 3). |
| Q-GUEST-02 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | EN+AR | Claude | 2026-12-30 | Guest Applications, the bell and the guest Profile card show the reworded strings in both languages ("See every application you sent…", "We’ll tell you when Abeer has news for you…"). Saved not reopened (Run 1). |
| Q-A11Y-01 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | none | AR | Claude | 2026-12-30 | Text 1.3 on 360 x 640 dp: Welcome, How it works (footnote whole after a scroll), Create account and Sign in with the keyboard open: the focused field stays above the keyboard; nothing cut. Forgot password and the code screen not checked. |
| Q-SOC-01 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | EN | Claude | 2026-12-30 | Google sign-up from Create account: Complete account with the names filled in and the Google email locked; made-up phone; "You're in" with the reworded "See every application you sent / We'll notify you when Abeer has news for you". No biometric or permission error. |
| Q-NOTIF-02 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | EN | Claude | 2026-12-30 | Dev throwaway, not the prod demo account. The turn-on sheet lists "News about your applications", "Documents you need to send", "News from your counsellor"; Not now closes it. |
| Q-EXPLORE-02 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | A field (24 universities), a programme, back. |
| Q-EXPLORE-04 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | A university page with its programme list and level selector (selector not changed). |
| Q-APPLY-07 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | No documents: Review shows "ارفع جواز سفرك ومرفقاً أولاً" with "Go to My documents"; Send disabled. Nothing sent. |
| Q-A11Y-02 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Text 1.3 on 360 x 640 dp: Explore, a field result, a programme (fee card, duration, intake months), Universities with the keyboard open, a university; nothing cut. |
| Q-A11Y-03 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Text 1.3: choose universities, the "Your application" sheet, the form (name and phone shown, match the account), Review; nothing cut. Long names wrap; the selection bar ends its programme name with "…". Saved and Compare not checked. |
| Q-A11Y-05 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Text 1.3: guest Profile, signed-in Profile rows, Delete account (what goes, the confirmation sheet, "Confirm it's you" with Google); nothing cut. |
| Q-DEVICE-01 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | 360 x 640 dp with text 1.3: the screens in the A11Y rows above. |
| Q-DEVICE-02 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | EN | Claude | 2026-12-30 | 480 x 1040 dp: Explore and a field result; layouts fill the width, nothing stretched. At 800 x 1280 dp Explore sits in the centred column with the background on both sides. |
| Q-NET-02 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Airplane mode, a field not loaded before: "أنت غير متصل بالإنترنت" banner and "Connect to the internet to see this" with Try again. |
| Q-NET-03 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Back online, Try again loads the field (a tap before Wi-Fi had reconnected showed the offline state again). |
| Q-NET-04 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | GPRS + UMTS delay, Wi-Fi off: a field result about 4 s, a programme about 2 s (its photo still loading). University on slow network not timed. |
| Q-DELETE-03 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Google-only throwaway: what goes, Continue, confirm, "Continue with Google" with the same account; back on Welcome; its Firebase record removed (A-150). The wrong-account branch not tried. |
| Q-L10N-05 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Explore, a field, a programme and a university in Arabic; names from the server stay as stored (on dev some university names are Arabic, also in the English app). |
| Q-L10N-06 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | The apply steps in Arabic, right to left. |
| Q-L10N-09 | Android | pass | emulator | API 37 | 2.0.0 (1) dev release | dev | AR | Claude | 2026-12-30 | Profile and Delete account with its Google step in Arabic. |

**Seen in passing, for the audit (not fails of a line):**

- **A-171, a stuck screen.** Google sign-up on Create account opens Complete account; tapping "Link it
  instead" then Back on "Link your existing account" leaves Create account faded. Its Back, the phone's
  Back and the Google button do nothing until the app is closed and reopened. The same on Welcome, where Start exploring does nothing either. A plain Back from Complete account recovers (checked on Welcome). Seen three times; no account was created; after a restart the app works.
- The Arabic How it works footnote says «طلباتي» while the tab is called "الطلبات"; for the native
  reader's check (009).

## Run 3: the A-171 and A-174 fixes on the emulator, 2026-12-30

- **Build**: 2.0.1 code, the same as commit `c976013` (both fixes), dev flavor release build, x64.
- **Device**: emulator, Medium Phone API 37, 1080 x 2400 at density 420 (checked with `wm size` and
  `wm density` before the run), English, text 1.0. Server: dev. Account: the spare Google test account,
  which stops at Complete your account (no ApplyUni account created).
- **Tests**: `fvm flutter analyze` clean; `fvm flutter test -j 1` passed (12,729 tests), with 8 new router
  tests for A-171 and 7 new page tests (EN and AR) for A-174, each failing before its fix.
- An earlier pass of the same checks ran by mistake at 1600 x 2560 (a tablet-size override from Run 2
  came back with the emulator's snapshot), partly on a build without the A-174 fix. It passed too, but
  the rows below are from the phone-size run only.

| Check | Result | Notes |
|---|---|---|
| A-171, Welcome | pass | Google, Complete your account, "Link it instead", Back: Welcome not faded, Continue with Google enabled. |
| A-171, Welcome via Forgot password | pass | Google, Complete your account, "Link it instead", "Forgot password?", Back: Start exploring opens How it works. |
| A-171, Create account | pass | Google, Complete your account, "Link it instead", Back: Create account usable, no field messages. |
| A-171, control | pass | Complete your account, plain Back: no field messages; a second Google tap opens the account chooser. |
| A-171, Sign in | pass | The same from Sign in: no field messages; Back leads to Welcome. |
| A-174, Create account | pass | Google tapped, chooser cancelled: no field messages (before the fix all five fields showed one). Complete your account showed no phone message. |
| A-174, Sign in | pass | Google tapped, chooser cancelled: no field messages. |

Not covered on the emulator (widget tests only): the link screen's "Complete your account" path and
server-driven linking (they need an existing account with the Google email), and the A-174 change on Link
your existing account after Cancel, Delete account's password step, the Connected accounts password sheet
and the own-account password reset. Not covered at all: Arabic on the emulator, and the Play build.

## Run 4: the Play build 2.0.1 (44041) on Maro's phone, 2027-01-01 and 2027-01-02

- **Build**: 2.0.1 (44041), release run 52977749156 from tag `v2.0.1-play` on `main` `0223a2f`, installed
  from the Play internal test ("test" list; published to testers on 2027-01-01).
- **Device**: Maro's Android phone. Server: prod.
- **Build checks**: the release run's 16 KB check passed (the 6 arm64-v8a and 6 x86_64 `.so` aligned,
  armeabi-v7a skipped by rule); Play's bundle explorer reports "Memory page size: Supports 16 KB" for 44041.

| Check | Result | Notes |
|---|---|---|
| Install and version | pass | Installed from the internal test; the app shows 2.0.1. (Play first answered "App not available" for a short time after the release.) |
| A-128, password sign-in | pass | Maro, 2027-01-02. |
| A-171, control (plain Back) | pass | Google, Complete your account, plain Back, from Welcome, Sign in and Create account: the page stays usable. This path worked before the fix too, so it is a control, not the A-171 check. |
| A-171, "Link it instead" paths | not run yet | The first script sent to Maro asked for the plain Back only (Claude's mistake). Corrected script sent on 2027-01-02: "Link it instead", Back, from Create account, Welcome (then Start exploring) and Sign in; and the link screen's "Forgot password?", Back. |
| A-174, chooser cancelled | not run yet | In the corrected script: Google tapped, chooser cancelled, on Create account and Sign in; no field messages. |

## Run 5: Claude on the Play build 2.0.1 (44041), emulator, prod, 2027-01-02

- **Build**: 2.0.1 (44041), installed from the Play Store as an internal tester (installer
  `com.android.vending`). The emulator's Play account was added to the "test" list and opted in on
  2027-01-02 (Maro's OK). A sideloaded copy of Google's signed universal APK is refused by Play's
  integrity protection ("Get this app from Play"), so the store install is the only way to run it.
- **Device**: emulator, Medium Phone API 37, 1080 x 2400 at density 420 (reset and checked after boot),
  English, text 1.0. Server: prod. Account: the spare Google test account, which has no ApplyUni account
  and stops at Complete your account (a prod Firebase sign-in record is left; Maro removes it).

| Check | Result | Notes |
|---|---|---|
| A-171, Welcome | pass | Google, Complete your account, "Link it instead", Back: Welcome responds; Start exploring opens How it works. |
| A-171, link screen's Forgot password | pass | Google, Complete your account, "Link it instead", "Forgot password?" (Reset your password), Back: Welcome responds; Start exploring opens How it works. |
| A-171, Sign in | pass | The same from Sign in: not faded, no field messages; its Back responds. |
| A-171, Create account | pass | The same from Create account ("Sign up with Google"): not faded, no field messages; its Back responds. |
| A-174, Sign in | pass | Google tapped, chooser cancelled: no field messages. |
| A-174, Create account | pass | Google tapped, chooser cancelled: no field messages. |
| A-174, Complete your account | pass | Opened from Google: no phone message before the field is left. |
| A-156, release log scan | pass | Whole device log of the session (about 27,500 lines, 188 from the app's process): no email, name, phone, JWT, id token, push address or Authorization header. The app logs nothing of its own except Flutter's start-up line. Firebase Auth's Android library logs the Firebase user id at debug level on each sign-in event (third-party, pseudonymous, readable only through the device's shell). The log was deleted after the scan. |
| Guest browsing | pass | Explore, a field, a programme: loads on prod. |

Not covered: a push to the store build (A-162; the store build never shows its push address, and the
backend's only notification trigger needs a signed-in student), and Arabic on the Play build.
