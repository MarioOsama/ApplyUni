# Quickstart: validating spec 008

## Prerequisites

- Branch `008-notifications`; Flutter 3.35.5 via FVM; `env/dev.json` (dev server); the dev
  Firebase config files in place (contracts/push-and-routing.md §7).
- The dev server answering (`GET /api/Universities`).
- **A test account Maro approves**, with a budget agreed first. Throwaway #31 (kept for this,
  research R0) once Maro or the backend has added notifications to it: read and unread, one long
  English and one long Arabic text. Masked UI dumps where the email shows; never screenshot it.
- **Test pushes** (research R21): sent by Claude with gcloud to project `abeer-applyuni-dev` only,
  during a device run Maro approved; never prod. The push address comes from Dev tools → "Copy push
  address" and is pasted into a mode-600 scratchpad file, never printed or logged; the file is
  shredded after the run.
- Android emulator with Google Play services (API 33+ for the permission question; an API 32 image
  for "no question"). iOS: needs a Mac and a real iPhone (APNs key uploaded by Maro) — not available
  on Linux; the iOS lines stay open.

## Automated checks

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
fvm flutter analyze
fvm dart format --set-exit-if-changed lib test
fvm flutter test --coverage
```

They cover:

- Parsing every fixture in contracts/notifications-api.md §3 (captured and PROVISIONAL), incl.
  skipped items (no id, no title and no text), unknown read flag → unread, missing time.
- `formatNotificationTime`: 30 s, 5 min, 3 h, 23 h 59, 30 h, 3 weeks, last year, future, in EN and
  AR, Western digits (R4).
- Repository: list ok/empty/401/network/timeout; mark-read ok/400/5xx/network → failures.
- `NotificationsStore`: throttle, shared refresh, optimistic read + rollback, unread count, cleared
  on sign-out/expiry.
- `NotificationsListCubit`: grouping frozen at load (FR-011), highlight found / found after reload
  / never found (no mark-read, FR-026a), N.13 messages, Retry, double tap ignored.
- `UnreadBadgeCubit`: counts, "9+", null on failure keeps the last count.
- Push address (R7): sign-in with flag unset / set (cancel then get), cancel failure → no address,
  3 s timeout → login without address, flag set after 200; sign-out reads before clearing, body =
  address, cancel retried on start/resume/connectivity until success; expiry leaves the address.
- Permission decisions (R15) for every `NotificationPermission` × platform; pre-prompt conditions
  (FR-018), shown once.
- Tap routing (R12): signed in (open / background / launch), signed out → sign-in with `from`,
  guest; invalid `highlight`.
- Logging: login `deviceToken` redacted; logout body `<hidden>`; list reply `<n items>` (R8).
- Widget tests: N.2, N.3, N.4, N.7, N.10–N.13, N.6, N.8 (`AppPushBanner`), the Explore badge,
  in EN and AR, at text scale 1.3 and 360 × 640; goldens for `AppNotificationRow` (highlighted) and
  `AppPushBanner`.

## Device checks (dev build, Android emulator; iOS lines open)

Run: `fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.

| QS | Check | Spec |
| --- | --- | --- |
| 1 | Fresh install → no permission question on launch, onboarding or as a guest; guest bell → G.6, no badge | FR-017, FR-032, US7-4 |
| 2 | Fresh install, sign in as #31: the sign-in carries `deviceToken` (Dev tools shows "address sent: yes", never the value) → N.6 on Explore; "Not now" → no system question; open the bell → N.7; sign out/in → no N.6 again | US4-1..5 |
| 3 | Dev tools "Show N.6 again" → "Turn on notifications" → allow → N.7 gone. Repeat with deny twice → N.7 "Turn on" opens the app's notification settings | US4-3, US4-6 |
| 4 | API 32 image: sign in → no N.6, no N.7 | US4-8 |
| 5 | Guest signs in from the apply form → no N.6 over the form or Sent; N.6 on the next Explore | US4-2a |
| 6 | Bell → N.10 then N.2: unread under "New", read under "Earlier", newest first, times per R4; pull to refresh; long AR text in EN app and the reverse | US1 |
| 7 | Tap an unread row → read look + badge −1 at once; reopen → still read | US2-1, US2-5 |
| 8 | Airplane mode → list N.12; tap unread (from a loaded list, then offline) → rollback + offline message, Retry | US1-5, US2-3 |
| 9 | Badge on Explore with N unread; 12 unread → "9+"; resume after a push → count updated | US3 |
| 10 | gcloud push with the app **closed**, **in background**, **open on Explore** (N.8 for ~4 s, badge +1), **open on the list** (row appears, no banner) | US5 |
| 11 | Tap each kind of push → list with the row outlined and read; a push whose `notificationId` isn't in the list → reload, outline; unknown id → nothing outlined, nothing marked | US6 |
| 12 | Three pushes in the tray → open the list → tray empty, rows still unread | FR-007a |
| 13 | Sign out → tray cleared; gcloud push to the old address → nothing shows (app closed and open) | US7-1, US7-2, SC-005 |
| 14 | Offline sign-out → back online, open the app → push to the old address → nothing shows | FR-028 (accepted gap) |
| 15 | Student B signs in after A (session expired, not signed out) → push to A's old address → nothing; push to B → arrives | FR-030, US7-3 |
| 16 | Session expiry (Dev tools' session-expired signal) while on the list → A.10 → sign-in → list | US7-5 |
| 17 | Sign-in with the phone offline from the push service (block `fcm.googleapis.com`) → sign-in within 3 s extra | SC-006 |
| 18 | EN + AR, text scale 1.3, 360 × 640 emulator: N.2, N.3, N.6, N.7, N.8, N.13, badge "9+" | FR-035, SC-007 |
| 19 | Logcat (debug) while doing QS 6–13: no address, title or text printed | FR-033, SC-008 |
| iOS | QS 1–18 on a real iPhone (APNs) | release blocker |

## Test pushes (gcloud, dev project only)

```bash
# Address pasted from Dev tools into a mode-600 file; never echo it.
ADDR_FILE=<scratchpad>/push_address.txt
ACCESS=$(/home/mario-osama/google-cloud-sdk/bin/gcloud auth print-access-token)
python3 -I - "$ADDR_FILE" <<'EOF' | curl -s -o /dev/null -w '%{http_code}\n' \
  -H "Authorization: Bearer $ACCESS" -H 'x-goog-user-project: abeer-applyuni-dev' \
  -H 'Content-Type: application/json' -d @- \
  https://fcm.googleapis.com/v1/projects/abeer-applyuni-dev/messages:send
import json, sys
addr = open(sys.argv[1]).read().strip()
print(json.dumps({"message": {"token": addr,
  "notification": {"title": "Test", "body": "A test notification"},
  "data": {"notificationId": "<id from the list>"},
  "android": {"priority": "high"}}}))
EOF
```

Only the HTTP status is printed. The project id is the dev one in every command.

## Results

| QS | Android | iOS |
| --- | --- | --- |
| 1–19 | to run | open (no Mac / iPhone) |
