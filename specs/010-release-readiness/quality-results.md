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
