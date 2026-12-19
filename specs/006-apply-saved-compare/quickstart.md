# Quickstart: validating spec 006

## Prerequisites

- FVM Flutter 3.35.5; `env/dev.json` pointing at the dev server (005).
- The Android emulator (`Medium_Phone_API_37.0`), `--flavor dev`. No iOS simulator on Linux.
- A dev student account for signed-in checks: ask Maro first (his credentials or a throwaway),
  typed by a script that doesn't print them; masked UI dumps where the email or phone shows.

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
fvm flutter analyze
fvm flutter test --coverage
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

## Automated checks

- DTO parsing against every fixture in `test/fixtures/api/saved/`, `apply/` and the new catalogue
  search fixtures (contracts/apply-saved-api.md); the apply and `mine` fixtures are the
  2026-11-21 captures (the earlier ones are retired), plus `countries_200` and
  `apply_country_code_200` from 2026-11-22.
- Repositories: each success and failure mapping, including the named 400 messages.
- Stores and cubits (`bloc_test`): selection limits and switching, optimistic save / remove /
  undo / rollback, comparison limits, the form draft's owner rule, the user-data cleaner.
- Router tests listed in contracts/routing-and-slots.md §1.
- Widget tests: every frame's state (AP.1–AP.13, F.1–F.9, C.1–C.6) in EN and AR at text scale
  1.3 and 360 × 640; the gallery entries for the new components.
- Privacy: the apply body and a `mine` reply through `Redactor` show no name or phone.

## Manual scenarios (dev build)

1. **Pick and send** (US1, US2, US4): signed in, open "Diploma in Accounting" at APU → Apply →
   AP.3 lists the universities whose Diploma has that name (13 in the catalogue), APU "Your pick".
   Pick 3 → the bar shows "3 of 5" on Explore, U.7, P.1. Review → Continue → AP.7 pre-filled →
   Review → Send → AP.13; the bar is gone. The server reply is 200.
2. **Limit and switch** (US1 #3, US3): pick 5 → AP.4. Open "Diploma in Business…" → Apply → AP.2
   lists kept / removed → Switch → notice with the count.
3. **Guest → sign in** (US6): as a guest build a selection → Continue → G.3 → Sign in → AP.7 with
   the same universities. Repeat with Create account.
4. **Failures** (US4 #7, #8): airplane mode → Send → AP.12, nothing lost. Back online → Send.
5. **Duplicate** (US5): send again for the same programme and a university already sent → Review
   marks it "Already applied" (on today's dev server the one record is replaced; the warning still
   shows from that record).
6. **Saved** (US7): heart on P.1 → F.7; Saved lists it; remove from Saved → Undo → back. Offline
   heart → offline message, no change. As a guest: heart → F.9 → Sign in → P.1, saved, F.7.
   Sign in on a second emulator / after clearing data → same list.
7. **Compare** (US8): as a guest add 3 from P.1s (C.4, C.5 at the 4th) → View → C.1 → only
   differences → remove two → C.6. In Arabic: columns right to left, labels at the start; at
   360 × 640 it scrolls sideways.
8. **Sign-out**: with a selection and saved programmes, sign out → no bar; Saved shows G.4; the
   comparison remains.
9. **Country field** (Phase 13, tasks T113; the account is asked of Maro first, at most 2 sends):
   - AP.7 shows "Country" after the phone, on the phone's country (an Egyptian account: Egypt).
   - Change the phone's country with the Country field untouched: the field moves with it. Pick a
     country in the field, then change the phone's country: the field stays where it was put.
   - Open the field: a sheet of country names in the shown language (EN and AR), searchable, no
     dialling codes, no "Netherlands Antilles" or "Serbia and Montenegro".
   - Airplane mode, open the field: the sheet shows the offline state and Try again; Review and
     Send still work with the phone's (or the picked) country.
   - A phone from a country the server doesn't list (+381, Serbia): the field starts empty; Review
     shows "Choose your country" until one is picked.
   - Review: the "Country" row shows the name. **Send: the application is accepted (200) and carries
     `countryCode`** (no 400 "Unknown country code"). The app can't show what the server stored;
     the check is the 200 and a clean logcat.
   - EN and AR (RTL) at text scale 1.3 and 360 × 640: no overflow; the row is at least 48 × 48;
     masked UI dumps where the name or phone shows; no country in logcat.

## Release gate

**Blocks the store release (as of 2026-11-22):**

1. **Capture the new application contract on prod** (`Application/apply` with `departmentId`, items
   and `countryCode`; `Application/mine` as a list; `Dropdowns/Countries` with an account). It is
   live and captured on dev only (2026-11-21 and 2026-11-22, research R16, R17).
2. **Prod's `Wishlist` is untested with an account.** Checked 2026-11-13 (read-only): `Wishlist`
   answers 401 without a session, so it exists; `programs` and the catalogue answer.
3. **The iOS run (T084)**: no simulator on Linux; Maro runs it on a Mac.
4. **Maro's review (T085)** of the Claude-drawn and token-drawn frames, the Country field and the
   strings.

**No longer blocks:**
- `countryCode` (2026-11-22, research R17): dev accepts it and `Dropdowns/Countries` lists 239
  countries; the form's Country field sends the alpha-2 code. Open questions to the backend, not
  blocking: the code form to send, what it still rejects, that it is stored once per student, the
  countries missing from its list and the 13 odd `iso` values (backend-note, 2026-11-22).
- The department rule (AP.3 lists only universities in the subject's department) is **final for
  V1** (Maro, 2026-11-22). The question to the backend stays as a nice-to-have.

## Maro's decisions

1. **The department rule is final for V1** (Maro, 2026-11-22: "Keep it as the final rule"). It no
   longer blocks release; a later spec may lift it.
2. **The form gets a required Country field**, starting on the phone's country, listing the server's
   countries with the app's names, drawn from the tokens and reusing the phone's country sheet
   (Maro, 2026-11-22: "Token frame, reuse phone sheet"); `countryCode` is always sent. He reviews the
   field with T085.

## Device check results (2026-11-12, Android emulator)

> **2026-11-21**: the application contract changed (research R16, tasks Phase 12). Scenarios 1, 4
> and 5 below ran against the old contract; they were rerun after Phase 12 (see "Recheck after
> Phase 12 (2026-11-21)" at the end), with
> a new throwaway and about 3 sends (T094). The other scenarios are unaffected.

**Status: DONE on Android (EN and AR). Scenarios 1-8 PASS on the real dev server; no functional
defects; five cosmetic observations (see "Rerun" below). iOS is still open (no simulator on Linux).**
Two runs on 2026-11-12: the first (about 13:35 to 14:50 EET) was blocked by the server, the rerun
(from about 15:30, after the server answered `200` again at 15:25) ran everything. The earlier
record is kept below as history.

### Rerun (2026-11-12, server back)

Build: dev flavor, profile APK, x64, built from commit `0c76fbf` (clean tree) on 2026-11-12, installed
with `adb install -r` (Success). Emulator `Medium_Phone_API_37.0`. The full flow ran once in EN at the
default size (1080 x 2400, 1.0), then the key screens were revisited in AR at 360 x 640
(`wm size 1080x1920`, density 480) with `font_scale` 1.3. EN was also checked at 360 x 640 @ 1.3 for
Compare, P.1, AP.13 and the guest steps. Account: one new throwaway student made through the app's
Create account flow (the credentials file was shredded at the end; nothing about the account is
recorded here). Navigation used masked `uiautomator` dumps; screenshots were taken only on screens
that cannot show the email, phone or name.

**Real `Application/apply` sends: 3 of 4** (the spare was not needed). Offline attempts never reached
the server and are not counted. Wishlist add/remove calls were made (allowed).
1. Scenario 1: INTI, UCSI, APU, "Diploma in Accounting", 200, AP.13.
2. Scenario 4 resend: INTI, UCSI, Taylor's, MMU (INTI and UCSI already applied), 200.
3. Scenario 5: INTI, UCSI, Taylor's, all three already applied ("send anyway"), 200.

| Scenario | EN (1080x2400, 1.0) | AR @1.3 360x640 | Result | Notes |
| --- | --- | --- | --- | --- |
| 1 Pick and send | done | AP.3, AP.6, AP.9 (Review) seen, no send | PASS | Guest picked 3 for "Diploma in Accounting" (13 universities offer it in the dev catalogue, as in this file) from INTI; AP.3 "Your pick"; bar "3 of 5" on P.1 and Explore; AP.6 sheet, Continue, AP.7 pre-filled, Review, Send, AP.13 "Sent to 3 universities"; bar gone on Explore. The Applications tab is still the "Coming soon" placeholder (spec 007). |
| 2 Limit and switch | done | AP.2, AP.3 notice in AR | PASS | 5 picked: "That's 5, the most for one application. Remove one to pick another." AP.4 and the rest greyed out. Switch from Accounting to "Diploma in Digital Business" (offered only by MMU): all 5 removed, notice "Programme switched. 5 universities were removed.", AP.3 "No other university offers it". Switch back to Accounting: MMU "Kept", AP.2 "All of them offer ... so they all stay". AR: Accounting to "Diploma in Aquaculture with Entrepreneurship": 2 removed, UCSI "kept" (AP.2 shows both lists). |
| 3 Guest to sign in | Create account and Sign in done | Sign in path done (AR) | PASS | Create account: G.3 -> Create an account -> form (validation checklist all done) -> success screen -> Start exploring -> AP.7 with the same 3 universities. Sign in: after clearing the data and as a guest again (EN, 360 @1.3), G.3 -> Sign in -> AP.7 with the same 3; in AR the same path ends on AP.7 with 2 universities. |
| 4 Failures | done | AP.12 offline in AR | PASS | Airplane mode -> Send: banner "You're offline. Connect to send; your application is kept.", button "Try again", the form and selection intact (AR: "أنت غير متصل. اتصل بالإنترنت للإرسال؛ طلبك محفوظ."). Back online -> Try again -> 200 (send 2). |
| 5 Duplicate | done | AP.9 marks in AR | PASS | Review shows "You already applied to ..., ... for this programme. Remove them, or send anyway." and "Already applied" on each such row (AR: "قدّمت عليها سابقاً"). After the sends, a fresh Review (and after clear-data + sign-in) marks every university already sent: the server's `mine` list keeps them. A pure duplicate send (all 3 already applied) is accepted (200). |
| 6 Saved | heart, Saved, remove, Undo, offline remove, clear-data | guest heart + F.9 + sign-in; Saved cards | PASS | Heart on P.1 -> "Saved to your programmes" (F.7); Saved lists it; remove -> "Removed from Saved" -> Undo restores it (Undo must be tapped within the snackbar's few seconds; a slow tap that missed it is not a defect). Offline: removing from Saved shows the "You're offline" banner and changes nothing (the heart on P.1 offline was not separately tried). Guest heart (AR) -> F.9 "سجّل الدخول للحفظ" -> Sign in -> back on P.1 with the programme saved. `pm clear` then sign in: Saved shows the same 2 programmes. |
| 7 Compare | guest: 3 added, C.5 at the 4th, View, C.1, remove two, C.6 | C.4, C.1, C.6 in AR at 360 | PASS | C.4 "Added to compare . 1 of 3", C.5 "You can compare 3 at a time. Remove one first.". C.1 scrolls sideways at 360; AR columns run right to left with labels at the start (right) side. |
| 8 Sign-out | sign-out done; bar and Saved not re-inspected | done (AR) | PASS | Signed in with a selection and 2 saved, then signed out in AR: no selection bar on Explore, Saved shows G.4 ("سجّل الدخول لحفظ قائمتك" with Sign in and Create account), and the comparison list is still there (P.1 shows it as added). |

Not testable on the real server: **the notice that names the university removed at the send** (a
university leaving the catalogue between Review and Send); not triggered, noted only. Also noted:
**Review now looks the programme up when it opens**: nothing visibly changes when the programme
still exists (no flash, no extra spinner, same content), in EN and AR.

Confirm list (all three ticked in "To confirm on the device" below):
- Arabic wrap fixes at 1.3: **C.4's snackbar** wraps as "أُضيف إلى" / "المقارنة . 1 من 3" and "... 2 من 3"
  (number kept with its "من" and total; no lone number). **The programme card's "field . level"
  line:** on Review the line breaks are not visible in a masked dump and the screen can't be
  screenshotted (name and phone). The same row component on the AP.6 sheet, with a long field
  ("Architecture & built environment") wraps as "Architecture & built" / "environment . دبلومه",
  the separator stays mid-line, never first. Review's card bounds are consistent with the same wrap.
- The Arabic fee line with real server fees: values are bare numbers or strings such as `USD8,967`
  and read in the right order, "Malaysia . 2622 / سنة" and "Malaysia . USD8,967 / سنة", in AP.3, AP.6,
  Review and Saved. See observation 6 for the wrap.
- Compare columns at 360 with real programme names ("Bachelor of Accountancy (Honours)", "Bachelor of
  Accounting & Finance (Honours)", "Bachelor of Science (Hons) in Accounting and Finance"), EN and
  AR @1.3: no word is split mid-word; the columns widen for the longest word, "Programme" in the
  label column stays whole, and the table scrolls sideways. A column that looks cut at the right edge
  while scrolling (e.g. "Accountin") is only the scroll viewport.

#### Rerun observations (most important first; none blocks 006)

6. **Cosmetic, AR @1.3 360 x 640: the "university . fee / year" line wraps awkwardly.** Order is
   right, but on Saved cards the separator is left at the end of line 1 ("TAYLOR'S جامعة تايلورز .")
   and the fee goes to line 2; on AP.3's INTI row "سنة" sits alone on the last line; on SUNWAY the "."
   ends line 1. A trailing separator, not the leading one the fix targeted. Steps: AR, 360 x 640,
   1.3, sign in, Saved, or Apply on "Diploma in Accounting" -> AP.3.
   **Fixed 2026-11-12 (the " / " part):** the spaces around "/" in "{fee} / year" are no-break
   spaces now, so "سنة" no longer sits alone. The trailing "." at a line end is accepted: only a
   leading "." was a defect.
7. **Cosmetic, AR @1.3 360 x 640: Compare's label "الرسوم / سنة"** wraps as "الرسوم" / "/ سنة",
   so the "/" starts line 2.
   **Fixed 2026-11-12:** the spaces around "/" in `compareRowFee` are no-break spaces now (in Arabic
   only the one before the "/": with both, the label is one word and the column needs 7 pt more,
   so three columns no longer fit at 402).
8. **Observation: the comparison list is in memory only.** It survived sign-out and sign-in, but is
   gone after the app is killed and relaunched (P.1 showed "Add to compare" again). Matches "the
   comparison remains" on sign-out; noted in case persistence across launches was expected.
   **Maro, 2026-11-12: keep it for the session only**, as the spec says. No change.
9. **Observation (spec 003, not 006): at 360 x 640 with 1.3 the welcome page needs a scroll** to
   reach "Start exploring" / "I already have an account"; it scrolls, so nothing is lost.
   **Maro, 2026-11-12: fine as is.** No change to spec 003.
10. **Observation: P.1 is not marked "already applied"** and AP.3 doesn't mark them either; only
    Review does, as the spec says.
    **Maro, 2026-11-12: Review only**, as the spec says. No change.
11. Logcat: no `FATAL EXCEPTION`, no "RenderFlex overflowed", no unhandled exceptions during the
    rerun. No overflow stripes seen on any screen.

Restored afterwards: `wm size` and density reset (1080x2400, 420), `font_scale` 1.0, airplane mode
off, `accelerometer_rotation` 1, `user_rotation` 0, the app's data cleared, the emulator shut down
(`emu kill`), the Gradle daemon stopped, the credentials file shredded.

### Earlier attempt (2026-11-12, blocked by the server): kept as history

**Blocker.** From about 13:35 to 14:50 (EET) every request to `http://93.127.138.18:2222` (the
API, Swagger and the root) answered `503 Service Unavailable` from IIS (`Microsoft-HTTPAPI/2.0`),
while the TCP port was open: the site or its app pool was stopped, not a network problem on the
emulator. Polled about every 10 s for more than an hour; it never came back. Nothing signed in
was possible: the Create account call returned the app's "Something went wrong on our side"
banner (three taps; the server never created anything), and Explore showed its error state.
No account was created, so no credentials were kept (the throwaway credentials file was shredded
unused). Real `Application/apply` sends used: **0 of 4**. No Wishlist calls were made.

**All rows below are from the earlier, blocked attempt; the Rerun above replaced the BLOCKED results (scenarios 1-8 all PASS).**

### What was checked without the server

| Scenario | EN | AR @1.3 360x640 | Result | Notes |
| --- | --- | --- | --- | --- |
| 1 Pick and send | not run | not run | BLOCKED | needs the catalogue and a session. Screens AP.1-AP.13 were seen through the dev previews only. |
| 2 Limit and switch | not run | not run | BLOCKED | AP.2 (some kept, none kept, search fails) and AP.4 (limit) seen as previews: OK. |
| 3 Guest to sign in / Create account | not run | not run | BLOCKED | Create account form: filled by script, validation checklist OK, submit answered by the generic server-failure banner (503). Sign in not run. |
| 4 Failures (offline, resend) | not run | not run | BLOCKED | AP.11 and AP.12 seen as previews: OK. Airplane mode flow not run. |
| 5 Duplicate | not run | not run | BLOCKED | AP.9 "already applied" and "duplicate check failed" previews: OK. |
| 6 Saved | not run | not run | BLOCKED | F.1-F.9 previews: OK. Clear-data sign-in not run. |
| 7 Compare | not run | not run | BLOCKED | C.1-C.6, P.1 compare button, C.4, C.5 previews: see defects 2 and 3. Scrolls sideways at 360 pt (checked in EN). |
| 8 Sign-out | not run | not run | BLOCKED | needs a session. |
| Dev tools, "Apply screens" | not run (EN list only) | all entries opened | PASS | about 30 AP.* entries opened; not opened in AR: the base AP.9 Review (3 universities) and AP.3 with one picked (AP.3 was seen in EN); no crash, no overflow stripes, nothing in logcat. |
| Dev tools, "Saved screens" | not run | all entries opened | PASS | F.1-F.9 and the pick-to-compare states opened; RTL mirrored, tab bar order right to left. |
| Dev tools, "Compare screens" | C.1 only | all entries opened | PASS with defects 2, 3 | |
| P.1 caption | PASS (default size, 1080x2400) | PASS | "Next: pick up to 5 universities that offer it" shows under the Apply button, and its Arabic reads "التالي: اختر حتى 5 جامعات تقدّمه". | |
| Explore error state (guest, server down) | PASS (360x640, 1.3) | not run | "We couldn't load programmes" with Try again; the page scrolls so the button clears the tab bar. | |

Everything above in the AR column was seen as a screenshot of a dev preview (sample data, no
account data) at text scale 1.3 and 360 x 640.

### Defects and observations (most important first)

1. **Compare table breaks words in the label column at 360 pt (EN, and at 1.0 text scale too).
   Fixed 2026-11-12: each column now widens for its longest word (Maro: "fit the longest word";
   `compare_column_widths.dart`). The label column is 95 at scale 1.0, because the frame's 86
   couldn't hold "Programme".**
   Steps: Dev tools, Compare screens, "C.1 Compare 3 programmes", language English, 360 x 640.
   The row label "Programme" wraps as "Programm / e" at 1.0 and "Progra / mme" at 1.3, and programme
   names in the 88 dp columns wrap mid-word ("Softw / are Engi / neering", "specialis / m in", "Cloud
   En / gineerin / g") at 1.3. Expected: whole words kept together (wider label column, smaller
   minimum, or ellipsis), as the frame C.1 shows. The same cut-off words show in Arabic for the
   English programme names. The table does scroll sideways, as intended. Probably needs a decision
   from Maro on the column widths at 360 pt.
2. **Fee line garbles in Arabic when the fee is a mixed-direction string (possible, needs a live
   check). Fixed 2026-11-12: it came from the preview sample data; the previews now use the
   server's formats (`7000$`, `6000 $`, `5800`).** In AP.3 (pick universities), AP.6 (your application) and Saved cards, the dev sample
   fee "RM 21,000 per year" is followed by the app's own "/ year" ("RM 21,000 per year / year" in
   EN) and, in AR, the line reads "RM · Malaysia / 21,000 per year / سنة" (the pieces out of order
   across the wrap). The sample data in `lib/app/dev/apply/apply_preview_samples.dart` carries "per
   year" itself, so the repeated "/ year" is probably only a sample-data artefact; the server sends
   a bare number such as "7000" (see the `fee` note in the ARB). To confirm with live data once the
   server is back: the order of the university name, fee and "/ year" in AR.
3. **Minor, AR @1.3 360 x 640: Review (AP.9) programme card line "Computing & information
   technology . Bachelor" wraps as "· Computing & information technology" on the first line and
   "بكالوريوس" on the second**, so a stray separator dot starts the line. The "added to compare"
   snackbar ("أضيف إلى المقارنة . 2 من 3") also wraps with "3" alone on the second line. Cosmetic.
   Fixed 2026-11-12: both now use no-break spaces (`app_list_row.dart`, the apply/compare ARB
   values; `test/l10n/no_break_separator_test.dart`).
4. **Observation: in AR the step indicator reads "2 / 1" and "2 / 2" at the start side** (on screen
   left-to-right it is "step / total" reversed), which in RTL reads as "1 of 2" right to left.
   Probably correct bidi, noted because it looks odd; compare with the frame. (It was not: fixed by T115, 2026-11-22.)
5. Dev only: after the Review preview "programme left the catalogue" the app leaves to Explore, so
   a second Back exits the app; expected from the design, noted so nobody reads it as a crash.

No crashes, no yellow/black overflow stripes and no exceptions in logcat during any preview.

### Open

- ~~Scenarios 1-8 on a real session, EN and AR, and the real sends~~ Done in the rerun (3 of 4 sends).
- ~~Defect 2 live check (fee strings from the server in AR)~~ Done in the rerun.
- **iOS: no simulator on Linux**, as for 004 and 005. Open until Maro runs it on a Mac.

### To confirm on the device when the server is back

- [x] The Arabic wrap fixes at text scale 1.3 (C.4 checked on the device; the Review card's wrap
  inferred from the same row on AP.6, see the rerun).
- [x] The Arabic fee line with real server fees (order right; cosmetic wrap, observation 6).
- [x] The Compare columns at 360 with real programme names (no mid-word split).
- [x] Quickstart scenarios 1-8 (rerun above).
- Restored after the session: screen size and density, `font_scale` 1.0, airplane mode off,
  rotation settings; the emulator was shut down; the app's data was cleared (both runs).

### Recheck after Phase 12 (2026-11-21, Android emulator)

Task T094. Build: dev flavor, profile APK, x64, built on 2026-11-21 from branch
`006-apply-saved-compare` with the uncommitted Phase 12 changes (the new apply contract and the
"same department" offering rule), installed with `adb install -r` (Success). Emulator
`Medium_Phone_API_37.0`. EN ran at the default size (1080 x 2400, density 420, font scale 1.0); AR
ran at 360 x 640 (`wm size 1080x1920`, density 480) with `font_scale` 1.3. The dev server answered
`GET Universities` with 200 before and after. One new throwaway student, made through the app's
Create account flow (the three-step welcome flow ended on its "Create your account" form; the
success screen then "Start exploring"). Navigation used masked `uiautomator` dumps; screenshots were
saved only of the AP.3 lists (no name, email or phone), and deleted afterwards without being needed; overflow was judged from logcat only.

**Real `Application/apply` sends: 3 of 3.** Offline attempts never reach the server and are not
counted. No Wishlist calls were made.
1. Scenario 1 (EN): "Diploma in Accounting" from INTI, plus Taylor's and UCSI; 200, AP.13 "Sent to
   3 universities".
2. Scenario 4 (AR): INTI, UCSI, MMU; the first Send was made offline (not counted), then back
   online "Try again" reached the server: 200, AP.13 "أُرسل إلى 3 جامعات".
3. Scenario 5 (AR): INTI, Taylor's, MMU, all three already applied ("send anyway"): 200, AP.13.

| Scenario | EN (1080x2400, 1.0) | AR @1.3 360x640 | Result | Notes |
| --- | --- | --- | --- | --- |
| 1 Pick and send | done, send 1 | AP.3 seen | PASS | Signed in, Explore, Accounting field, Diploma, INTI "Diploma in Accounting", Apply: AP.3 "13 universities offer it", INTI "Your pick". Picked 3, bar "3 of 5", AP.5 list, Continue, AP.7 pre-filled (name, phone), Review shows no "Already applied" on a fresh account, Send, AP.13 "Sent to 3 universities". The server reply was 200: no `ServerException` or "Apply failed" in logcat. |
| Department rule (AP.3) | "Diploma in Accounting": 13 | "Diploma in Accounting": 13 (same list); BSc (Honours) Computer Science from APU: "offered by 1 university" | PASS | Diploma in Accounting: **13, the same count as on 2026-11-12**. A read-only `GET programs` check confirms why: every one of the 13 records (and the ODL and UTM variants, which have other names) is filed under department 1, so the rule removes nothing here. BSc (Honours) in Computer Science: APU is department 6; university 19 (record 1784) and university 32 (record 2662) are department 30. AP.3 listed only APU ("اختيارك") with "لا تقدّمه جامعة أخرى ما زال بإمكانك التقديم إلى جامعة APU وحدها", i.e. 1 instead of the 3 an unfiltered list would show. No send. |
| 4 Failures | not run | PASS | PASS | Review with INTI, UCSI, MMU. Airplane mode on, Send: banner "أنت غير متصل. اتصل بالإنترنت للإرسال؛ طلبك محفوظ.", button became "حاول مجدداً", the form, selection and the "already applied" warning intact. Airplane mode off (ping to the server 0 % loss, API 200), "حاول مجدداً": 200, AP.13 (send 2). |
| 5 Duplicate | not run | PASS | PASS | Before send 2, Review showed the warning "سبق أن قدّمت على هذا البرنامج في INTI International University، UCSI University. احذفها، أو أرسل على أي حال." and "قدّمت عليها سابقاً" on exactly INTI and UCSI (sent in send 1), none on MMU. After send 2, a fresh Review for INTI, Taylor's, MMU marked **all three**, including MMU, which only send 2 had covered: the new record is in `mine`. "Send anyway" (send 3, all three already applied): accepted, 200, AP.13. Whether send 3 made a fourth record can't be seen in the app (the Applications tab is still the placeholder); R16 says every send does. |

#### Recheck observations (most important first; none blocks 006)

1. **No 400 and no rejected body.** All three real sends were accepted (200) with the new body
   (`departmentId` and one `items` entry per university). Nothing in logcat for `Apply failed` or
   `ServerException`.
2. **The department rule could not be seen to filter on "Diploma in Accounting"**: all 13 records
   share department 1 on the dev catalogue, so the count stays 13. It did filter on BSc (Honours) in
   Computer Science (1 listed, not 3). The rule stays PROVISIONAL as the Release gate says.
3. **Duplicate marks come from the new records.** Review marks a university only after a send that
   included it, per university (MMU unmarked before send 2, marked after).
4. The "universities" count and the same 13-name list were identical in EN and AR (the list order is
   the same: INTI, Taylor's, UCSI, Newcastle, APU, then the 8 behind "Show 8 more").
5. Not rechecked here: EN scenarios 4 and 5 (ran in AR only), AR scenario 1's send, iOS (no
   simulator on Linux).

Logcat (cleared just before send 1, read after send 3): no `FATAL EXCEPTION`, no "RenderFlex
overflowed", no `ServerException`, no "Apply failed", no unhandled exception from the app.

Restored afterwards: `wm size` and density reset (1080x2400, 420), `font_scale` 1.0, airplane mode
off, `accelerometer_rotation` 1, `user_rotation` 0, the app's data cleared (the app language went
with it), `/sdcard/u.xml` removed from the device, the emulator shut down (`emu kill`), the Gradle
daemon stopped. The credentials file was shredded (mode 600 file, `shred -u`); nothing about the
account is recorded here.

### Recheck after Phase 13 (2026-11-22, Android emulator)

Task T113. Build: dev flavor, profile APK, x64, built on 2026-11-22 from branch
`006-apply-saved-compare` with the uncommitted Phase 13 changes (the Country field), installed with
`adb install -r` (Success). Emulator `Medium_Phone_API_37.0`. EN ran at the default size (1080 x 2400,
density 420, font scale 1.0); AR ran at 360 x 640 (`wm size 1080x1920`, density 480) with
`font_scale` 1.3. One new throwaway student (Maro approved one account and at most 3 sends today),
made by `POST Auth/create` from a script and signed in through the app's own form; the credentials
lived in a mode-600 file, shredded at the end. Navigation used masked `uiautomator` dumps; the only
screenshots were of the country sheet, the offline sheet and the Gboard setup (no name, email or
phone). The same session (logged in from a script) read `GET Application/mine` after each send.

**Real `Application/apply` sends: 2 of 3** (send 3 not needed). Offline attempts never reach the
server and none was made (the offline checks stopped before Send).
1. EN: "Diploma in Accounting" from INTI and Taylor's, Country picked Saudi Arabia; 200, AP.13
   "Sent to 2 universities".
2. AR (360 x 640, 1.3): INTI and UCSI, Country left on the phone's country (Egypt); 200, AP.13
   "أُرسل إلى جامعتين".

`GET Application/mine` after send 1: **`data.countryCode` "SA"**, 1 application. After send 2:
**"EG"**, 2 applications. So the server keeps the country once per student and the latest send
overwrites it (backend-note: this matches the open question "stored once per student").

| # | Check | Language | Result | Notes |
| --- | --- | --- | --- | --- |
| 1 | Form starts on the phone's country and shows its name | EN, AR | PASS | +20: "Country: Egypt" in EN and "الدولة: مصر" in AR, after the phone, before the helper text. Not run: a country the server doesn't list (+381). |
| 2 | Country sheet: names only, selected first, search, Serbia | EN, AR | PASS | EN: title "Choose your country", search, "Selected" with Egypt (check mark), then "All countries" from Afghanistan; no dial codes. Search "sau" lists Guinea-Bissau and Saudi Arabia; "ser" lists only Montserrat (no Serbia, no "Serbia and Montenegro"). AR: title "اختر دولتك", "المحدّدة" with مصر first, then "كل الدول" from إثيوبيا; search "السع" lists "المملكة العربية السعودية" (typed with Gboard's Arabic layout; `adb input text` can't type Arabic). The phone's own code sheet still shows names with codes. |
| 3 | Country no longer follows the phone | EN | PASS | Picked Saudi Arabia; changed the phone's country to Afghanistan (+93): the Country field stayed "Saudi Arabia". Phone set back to Egypt (+20): still Saudi Arabia. Not run: the opposite case (field untouched, phone changed: it moves with the phone). |
| 4 | Review shows a Country row with the name | EN, AR | PASS | EN "Country / Saudi Arabia"; AR "الدولة / مصر". The AR row is 193 px high at density 480 (about 64 dp, above 48). |
| 5 | Send 1 succeeds; `mine` has "SA" | EN | PASS | AP.13 "Sent to 2 universities"; `mine` `countryCode` "SA". |
| 6 | AR form, sheet and Review at 360 x 640, 1.3 | AR | PASS | All bounds inside 54..1026 of 1080 on the form, the sheet and Review; the field (144 px = 48 dp) and the sheet's rows are at least 48 dp high; the sheet screenshot shows no clipping. Logcat: no "RenderFlex overflowed". Send 2 (Country untouched) accepted, AP.13 shown; `mine` `countryCode` "EG". |
| 8 | Offline | AR | PASS | (a) Airplane mode on with the form open in the same session: the sheet still opens with the full list (it was loaded online), Review and its Country row work. (b) Cold start offline: Explore shows its offline state, so the form can't be reached; instead the app was restarted online, a selection built (no form opened yet), then airplane on and the form opened: the Country field shows the phone's country (مصر), the sheet shows the offline state ("أنت غير متصل بالإنترنت", "لا يوجد اتصال بالإنترنت. تحقّق من اتصالك وحاول مرة أخرى.", "حاول مجدداً"); Review opens with the Country row (مصر) and Send is offered (not pressed). Back online, "حاول مجدداً" loads the list. |

#### Recheck observations (none blocks 006)

1. **No 400 and no rejected body**: both sends were accepted with `countryCode` (alpha-2, upper case). Nothing for `Apply failed` or `ServerException` in logcat after send 1 (cleared just before it) and in the offline session.
2. **`mine.countryCode` is one value per student**: send 2's "EG" replaced send 1's "SA" (the app has no screen that shows it yet; spec 007).
3. **The server's country list loads when the form opens, not when the sheet opens** (the cubit's `loadCountries`): an offline sheet needs a form opened offline. Offline from a cold start can't reach the form at all (Explore needs the network), so check 8(b) used the sequence above.
4. **Fixed by T115 (2026-11-22)** (not caused by Phase 13): in AR the form's step indicator reads "1 / 2" in the accessibility tree but is drawn "2 / 1" (bidi: the spaced slash resolves to the right-to-left order). EN draws "1 / 2". It is the same thing the 2026-11-12 run noted as "2 / 1" and thought might be correct bidi (observation 4 there); the accessibility tree shows it is not.
5. **Emulator**: the AVD process died once while airplane mode was on (between check 8's first run and its restart; cause unknown, memory was 12 of 15 GB used). Settings persisted on relaunch. Logcat before that point was lost, so the overflow check for the AR form and send 2 rests on the dump bounds and a logcat read made just after send 1 and the AR form (0 hits).
6. Not rechecked here: the +381 (Serbia) case, "the field follows the phone while untouched", EN at 360 x 640, iOS (no simulator on Linux).

Restored afterwards: `wm size` and density reset (1080x2400, 420), `font_scale` 1.0, airplane mode off,
`accelerometer_rotation` 1, `user_rotation` 0; the app signed out and its data cleared; Gboard's data
cleared (an Arabic keyboard had been added to type the search); `/sdcard/u.xml` removed; the
credentials file shredded; nothing about the account is recorded here.

#### Still open after Phase 13

- The release gate above (prod capture of the new contract, prod `Wishlist` with an account, the
  iOS run T084, Maro's review T085).
- The Arabic step indicator drawn "2 / 1" (observation 4): fixed by T115 (2026-11-22); recheck it
  on the emulator at T085.
- Not run in T113: the +381 (Serbia) case, the Country field following the phone while untouched,
  EN at 360 x 640, iOS.
