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
