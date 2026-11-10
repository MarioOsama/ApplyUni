# Quickstart: validating spec 005

How to prove the feature works. The contracts and data model hold the details; this file only
lists the runs and what each must show.

## 1. Prerequisites

- Flutter 3.35.5 (`.fvmrc`), on branch `005-university-discovery` (stacked on
  `004-password-recovery`, PR #5).
- `env/dev.json` pointing at the dev server (it is the only server with the catalogue: CLAUDE.md
  §15). It is http, so use test accounts only.
- A signed-in test account that exists **on the dev server** (`env/capture.json`'s accounts were
  made on prod; ask Maro before relying on them on dev).
- An Android emulator (`Medium_Phone_API_37.0`, `--flavor dev`) and, for iOS, a macOS machine
  with a simulator. Close the emulator after the checks.

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

## 2. Automated checks

```bash
fvm flutter analyze                     # zero issues
fvm flutter test --coverage             # all green
fvm dart run tool/check_coverage.dart   # domain + data ≥ 80 %, blocs ≥ 80 %
fvm dart run tool/check_design_tokens.dart
```

They must cover:

| Area | What the tests show |
|---|---|
| Fixtures | each of the 21 files in `test/fixtures/api/catalogue/` parses to its DTO, or maps to not found (catalogue-api §2–3) |
| Image URLs | null / blank → null; `https://…` as sent; `programs_images/x.jpg` and `/programs_images/x.jpg` → `https://abeereducation.com/storage/programs_images/x.jpg` (R15) |
| Domain helpers | `FieldGrouping` on the real departments fixture → 40 fields, catalogue order, display names ("Accounting, banking, finance", "Law", "Buissness administration"); `LevelOrdering` (study order, unknown last, "International Schools" hidden at total 0); `ProgrammeDurationParser` ("3", "1.5", "١", "5200" → null, "Full time: 1 year…" → text); `UniversitySearch` (case, spaces, أ/إ/آ/ا, ة/ه, ى/ي, both scripts) |
| Repository | the overview's requests and per-level totals; field results read every page of every id through at most 4 at once (a fake data source records concurrency), group in list order with unlisted universities last, fail as a whole on one failed page; cache hit, shared in-flight future, refresh replaces, a failure isn't cached; `programs/{id}` 400 → `ProgrammeNotFound`; each failure mapping (catalogue-api §3) |
| Use cases | U.7's start-level fallback (empty level → every level) |
| Blocs | `ExploreCubit` (level select and clear, count per level, offline, failure, refresh keeps content); `UniversitiesBloc` (debounce, latest-wins, matches then others, clear, `toString` hides the text); `FieldResultsCubit` (level change, expand kept, empty → U.3, failure, offline); `UniversityDetailsCubit` (not found, section level change, none at level); `UniversityProgrammesBloc` (pages to `lastPage`, empty page ends, next page dropped while busy, next-page failure keeps items); `ProgrammeDetailsCubit` (found, not found, unlisted university, description expand) |
| Routing | contracts/catalogue-routing.md §4, every case, incl. both guest Apply endings landing on P.6 over P.1 (SC-005) |
| Interceptor | a guest's 401 from `departments` / `programs` never signals expiry; a signed-in student's does |
| Components | `AppSearchField` (entry and live modes, clear), `AppPickerSheet` (selects and closes, dismiss returns null), `AppAccountPromptSheet` (three choices); the country sheet's tests still pass |
| Pages | each screen at 360 × 640 × 1.3, EN and AR: loading (placeholders), success, empty, error with "Try again", offline (no "Open Saved"), not found (U.10 and the programme copy); P.1 with every optional part (P.10) and with none (P.1); fee card with scholarship text; the Apply bar never covers the last item |

## 3. Device checks (EN and AR, Android, then iOS)

```bash
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

Nothing below creates or changes server data. Every request is a GET, plus 003's sign-in.

1. **Guest browse (US1, US9, SC-004)**: fresh install → Sign in → "Continue as guest". U.8 shows,
   then Explore with real universities, levels and the first 6 fields, with "See all 40" (or
   today's count) at the end of "Browse by field" and no programme count (Phase 14). Count the
   taps from launch to a university's details: pass at 5 or fewer. Time Explore from launch: universities appear within 3 s, placeholders within
   0.5 s (SC-001; note the network).
2. **Fields and levels (US3, SC-003)**: pick Diploma, tap "Accounting, banking, finance". U.2
   shows "{n} universities offer a Diploma in this field" with 2 programmes per card and "+ {n}
   more". Expand one, open a programme, come back: still expanded, same scroll. Switch to a level
   with none: U.3. "Show all…" works. Back: Explore keeps the level. Count taps from Explore to a
   programme: pass at 4 or fewer (a field past the first 6 takes 4: level, "See all", field,
   programme). Open "Engineering" with no level and time it (expect about
   3–3.5 s on dev, R6).
   **All fields (U.17, Phase 14)**: pick Diploma, tap "See all": U.17 opens at once (no
   placeholders: Explore cached the catalogue), Diploma chosen, "40 fields · 386 programmes" (or
   today's counts) in Western digits in AR too, every field in two columns, the tab bar under it.
   Change the level: the count follows. Open a field past the first 6: U.2 on U.17's level.
   Change the level on U.2, go back: U.17 shows it. Change it again, go back: Explore shows it.
   TalkBack (or the UI dump): the two links read "See all 40 fields" and "See all 28
   universities".
3. **Search (US2, SC-002)**: tap Explore's search: U.4 opens with the keyboard up. Type "apu": one
   match, then "Other universities". Type "oxford": U.6, "Clear search". Type "جامعة" in the EN
   app: Arabic-named universities match. Open one, come back: text, results and scroll kept.
4. **University (US4)**: open APU from the list. The header shows at once, then its programmes
   load in place. The level selector opens the sheet; pick a level with none: the "none at this
   level" line. "See every programme" opens P.2 on that level. Scroll P.2 to the end: more pages
   load with no button. A level with none: P.3.
5. **Programme (US5)**: open programme 264: the scholarship line in the fee card, and the full fee
   as the figure. Open 1902: its own image from storage. Open one of university 37's programmes
   (search the crawl ids, for example from Engineering's results): name-only header, no chevron.
   Scroll: the Apply bar stays fixed.
6. **Apply (US5, US7, SC-005)**:
   - signed in → P.6 names the programme and university; "Back to programme" returns.
   - As a guest → G.3 names both. "Stay as a guest" closes it.
   - Apply → Sign in → sign in: P.6 for the same programme, and back shows its P.1.
   - Repeat through Create account (Maro's OK first: it creates an account on the dev server):
     the same ending.
   - Apply → Sign in → back: P.1 as a guest.
7. **Opening by identifier (US6)**: as a guest (a signed-out user is sent to Sign in), go to
   Dev tools (from Sign in) → "Open location". Explore has loaded by then, so for a cold
   catalogue cache stop the app and launch it at the location instead:
   `adb shell am start -n com.abeereducation.applyuni.dev/com.abeereducation.applyuni.MainActivity --es route /explore/university/7`.
   - `/explore/university/7` opens U.14, then U.7, and back goes to Explore.
   - `/explore/university/999999` shows U.10. `/explore/programme/999999` shows the programme
     not-found state.
   - With airplane mode on, any of these shows the offline state, not "not found".
   - There is no outside link in 005 (spec Out of Scope): the `adb` command is a dev check
     only, Flutter's own launch route, not a link scheme the app registers.
8. **Guest tabs (US8)**: Saved, Applications and Profile show G.4, G.5 and G.7 with the tab
   highlighted. In G.7, Language → G.8 → العربية switches at once. The bell → G.6. Sign in from
   Applications lands on Applications. Signed in, the bell shows N.1 with no dot.
9. **Language (US10)**: the U.1 pill switches EN ↔ AR and keeps the chosen level.
10. **Offline**: airplane mode on U.1, U.2, U.7, P.2, P.1 shows the matching offline state, with
    no "Open Saved" and no mention of saved items. Loaded content stays under the banner.
11. **Layout (SC-006)**: every screen at text scale 1.3 on a 360 × 640 emulator, EN and AR. Long
    names wrap. Fees, durations, intakes and programme names stay LTR in AR.
12. **Logs (FR-040)**: run the flows with logging on and search the output: no search text. Only
    paths with catalogue ids appear.

Screens that show the signed-in student's email (Profile) are checked with a masked UI dump, not
screenshots (as in 003–004).

## 4. Reviews before release

- Maro reviews every Claude-drawn frame and the token-drawn level sheet on the emulator, EN and
  AR (plan Complexity Tracking), and the reworded offline copy, the programme not-found copy and
  the other undesigned strings (`strings-for-review.md`, written at implement).
- `backend-note.md` is sent by Maro. Prod must serve the catalogue publicly before 005 can ship
  (CLAUDE.md §15).
