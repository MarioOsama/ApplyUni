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
  search fixtures (contracts/apply-saved-api.md); `mine_list_PROVISIONAL.json` is flagged.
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

## Release gate

- `mine_list_PROVISIONAL.json` replaced by a real capture after the backend change (research R8,
  backend-note §1); `countryCode` answered (§2).
- Prod answers the `Wishlist` and `programs` endpoints (spec Dependencies).

## Device check results (2026-11-12, Android emulator)

**Status: PARTIAL. Scenarios 1-8 could not run: the dev server was down for the whole session.**
Build: dev flavor, profile APK, x64, built from the working tree on 2026-11-12. Emulator
`Medium_Phone_API_37.0`; the "small" setup was 360 x 640 dp (`wm size 1080x1920`, density 480) with
`font_scale` 1.3.

**Blocker.** From about 13:35 to 14:50 (EET) every request to `http://93.127.138.18:2222` (the
API, Swagger and the root) answered `503 Service Unavailable` from IIS (`Microsoft-HTTPAPI/2.0`),
while the TCP port was open: the site or its app pool was stopped, not a network problem on the
emulator. Polled about every 10 s for more than an hour; it never came back. Nothing signed in
was possible: the Create account call returned the app's "Something went wrong on our side"
banner (three taps; the server never created anything), and Explore showed its error state.
No account was created, so no credentials were kept (the throwaway credentials file was shredded
unused). Real `Application/apply` sends used: **0 of 4**. No Wishlist calls were made.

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
   Probably correct bidi, noted because it looks odd; compare with the frame.
5. Dev only: after the Review preview "programme left the catalogue" the app leaves to Explore, so
   a second Back exits the app; expected from the design, noted so nobody reads it as a crash.

No crashes, no yellow/black overflow stripes and no exceptions in logcat during any preview.

### Open

- **Scenarios 1-8 on a real session, EN and AR, and the 4 real sends** (1, 4 resend, 5 duplicate, 1
  spare): to be redone when the dev server answers again. Start with a fresh throwaway account made
  through Create account (also covers scenario 3's Create account path), keep the credentials file
  until scenario 3's Sign in path, and use `pm clear` for scenario 6's "second device". The send
  budget is still 4.
- Defect 2 live check (fee strings from the server in AR).
- **iOS: no simulator on Linux**, as for 004 and 005. Open until Maro runs it on a Mac.

### To confirm on the device when the server is back

- The Arabic wrap fixes at text scale 1.3 (only the strings are tested, not the rendered wrap).
- The Arabic fee line with real server fees.
- The Compare columns at 360 with real programme names.
- Quickstart scenarios 1-8.
- Restored after the session: screen size and density, `font_scale` 1.0, airplane mode off,
  rotation settings; the emulator was shut down; the app's data was cleared.
