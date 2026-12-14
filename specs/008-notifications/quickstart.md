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
fvm dart run tool/check_coverage.dart
fvm dart run tool/check_design_tokens.dart
fvm flutter test --tags golden        # Linux only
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
- Permission decisions (R15) for every plugin status × platform × "can ask again" (iOS never asks
  Kotlin); the "asked before" flag written before the question; pre-prompt conditions (FR-018),
  recorded on open, never again; `TurnOnNotificationsUseCase`.
- Cancel owed (R7): written before the delete, kept when the delete fails, cleared by any success,
  never by an expiry, and across a restart (`push_cancel_owed_restart_test.dart`).
- Tap routing (R12): signed in (open / background / launch), signed out → sign-in with `from`,
  guest; invalid `highlight`.
- Logging: login `deviceToken` redacted; logout body `<hidden>`; list reply `<n items>`, also when the
  reply arrives as text (R8). `privacy_test.dart` (22 tests, sentinel values) covers every
  `toString`, the real stack's log lines, the Sentry scrubber and a scan for `print(` (R18).
- Widget tests: N.2, N.3, N.4, N.7, N.10–N.13, N.6, N.8 (`AppPushBanner`, `PushBannerHost`), the
  Explore badge (on the root app bar), in EN and AR, at text scale 1.3 and 360 × 640; goldens for
  `AppNotificationRow` (highlighted) and `AppPushBanner`, and 48 screen goldens in
  `test/goldens/notifications/goldens/` (12 frames × EN/AR × 402 × 874 @ 1.0 and 360 × 640 @ 1.3;
  the two extremes, not the full matrix).
- App layer: the lifecycle binding (every trigger, signed-out and guest cases), the push tap router
  on a router with the real `AuthGuard`, the banner wiring, the dev tools (the clipboard gets the
  address, no log or widget text holds it).

## Device checks (dev build, Android emulator; iOS lines open)

Run: `fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json`.

| QS | Check | Spec |
| --- | --- | --- |
| 1 | Fresh install → no permission question on launch, onboarding or as a guest; guest bell → G.6, no badge | FR-017, FR-032, US7-4 |
| 2 | Fresh install, sign in as #31: the sign-in carries `deviceToken` (Dev tools shows "address sent: yes", never the value) → N.6 on Explore; "Not now" → no system question; open the bell → N.7; sign out/in → no N.6 again | US4-1..5 |
| 3 | Dev tools "Show N.6 again" (the sheet returns at the next sign-in or app start, decision 30) → "Turn on notifications" → allow → N.7 gone. Repeat with deny twice → N.7 "Turn on" opens the app's notification settings | US4-3, US4-6 |
| 4 | API 32 image with notifications on: sign in → no N.6, no N.7 (with them switched off in Settings it gets N.6 and, at "Turn on", Settings: decision 22) | US4-8 |
| 5 | Guest signs in from the apply form → no N.6 over the form or Sent; N.6 on the next Explore | US4-2a |
| 6 | Bell → N.10 then N.2: unread under "New", read under "Earlier", newest first, times per R4; pull to refresh; long AR text in EN app and the reverse | US1 |
| 7 | Tap an unread row → read look + badge −1 at once; reopen → still read | US2-1, US2-5 |
| 8 | Airplane mode → list N.12; tap unread (from a loaded list, then offline) → rollback + offline message, Retry | US1-5, US2-3 |
| 9 | Badge on Explore with N unread; 12 unread → "9+"; resume after a push → count updated | US3 |
| 10 | (also listen to what TalkBack says for N.8, decision 14) gcloud push with the app **closed**, **in background**, **open on Explore** (N.8 for ~4 s, badge +1), **open on the list** (row appears, no banner) | US5 |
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

### Automated checks (2026-12-04, T056 and T057)

Run on branch `008-notifications` after T001–T057.

| Check | Result |
| --- | --- |
| `fvm flutter analyze` (fatal infos and warnings) | clean |
| `fvm dart format` | 0 files changed |
| `fvm dart run tool/check_design_tokens.dart` | 0 violations |
| `fvm flutter test` (T056/T057's runs) | 10323 tests pass |
| `fvm flutter test --tags golden` | 70 pass (includes this spec's goldens) |
| `print(` / `debugPrint(` in `lib/` | none |
| `grep -rn PROVISIONAL lib test` | the notifications marks match plan.md's PROVISIONAL table (unchanged) |

Coverage (`fvm flutter test --coverage`, then `tool/check_coverage.dart`): app-wide domain + data
96.8 % (3975/4104), blocs 99.7 % (2135/2141), **PASS** against the 80 % targets.
`features/notifications/` domain + data together with the changed auth data files: 92.6 % (773/835).
Under 80 % are only `firebase_push_messaging_data_source.dart` (0 %: the plugin wrapper, no platform
in tests) and two three-line use cases (`ensure_notification_channel`, `prefetch_push_address`,
33 %). The three cubits are at 100 %.

The privacy audit (T053) found no leak and one gap, fixed (decision 31).

### Device checks

**Android, 2026-12-14 (T063)**: Medium_Phone_API_37.0 emulator, dev debug build of branch
`closeout-008-009`, account #31 and a new throwaway #37 as student B, 11 gcloud test pushes to the
dev project. Requests and replies are logged in research.md R1. Masked UI dumps; screenshots only of
screens with no personal data. Emulator restored and closed afterwards. iOS (T064) waits for a
Mac, an iPhone and the APNs key.

| QS | Android (2026-12-14) | iOS |
| --- | --- | --- |
| 1 | Pass: no question on launch, onboarding or as a guest; guest bell → G.6, no badge | open (T064) |
| 2 | Pass: sign-in carried the address (Dev tools "Yes"); N.6 on Explore; "Not now" → no system question; N.7 on the list; after a new sign-in N.6 didn't come back | open |
| 3 | Pass: "Show N.6 again" + app restart → N.6 → allow → N.7 gone. Fresh install: refused from N.6, refused again from N.7, the third "Turn on" opened the app's notification settings | open |
| 4 | Not run: no API 32 image (Maro: skip, the permission states are unit-tested, decision 22) | open |
| 5 | Not run on the device (guest → apply form → sign-in); widget-tested | open |
| 6 | Pass: unread under "New", read under "Earlier", newest first, "Now"/"3m"/"10 Dec"; pull to refresh. No long English or Arabic text exists on dev to check | open |
| 7 | Pass: tap → read look and badge −1 at once (200); reopened → still read, under "Earlier" | open |
| 8 | Pass: offline → N.12; tap on a loaded unread row offline → rollback + "You're offline…" with Retry; back online, Try again loads | open |
| 9 | Partly: badge counts unread (3, 2, 1, 4). "9+" not reachable (4 items; unit and golden tests cover it). A test push adds no server item, so "after a push" can't change the count | open |
| 10 | Pass: closed and background → tray; on Explore → N.8 with the label "New notification: {title}", gone in under 7 s; on the list → no banner, the list reloaded at once. TalkBack's speech can't be captured; the label was checked in the dump (decision 14) | open |
| 11 | Pass: a tap with a listed unread id (cold start and background) → list, row outlined (screenshot) and marked read (200); an unknown id (banner tap) → list, nothing outlined, nothing marked. The "id not in the list yet" case is unit-tested only | open |
| 12 | Pass: 3 pushes in the tray → list opened from the bell → tray empty, rows still unread. Returning to the app with the list already on top leaves the tray (not an "open" in FR-007a's sense) | open |
| 13 | Pass: sign-out cleared the tray; a push to the old address → FCM 404, nothing shown (app open). Logout body logged as `<hidden>` | open |
| 14 | Not run (an accepted gap, FR-028) | open |
| 15 | Pass: #31's session expired, #37 created and signed in → push to #31's old address: FCM 404, nothing; push to #37's address: arrived | open |
| 16 | Partly: Dev tools' expiry → sign-in with "Your session has expired…" → back to where it expired (Dev tools; the tool can't fire from the list). Return to the list is widget-tested | open |
| 17 | Not run: blocking `fcm.googleapis.com` needs a rooted image; the 3 s limit is unit-tested | open |
| 18 | Pass: Arabic, text scale 1.3, 360 × 640: N.2, N.6, N.7, N.13 and the badge; no overflow in the log. N.8 at 1.3 not seen (no pushes left; golden-tested) | open |
| 19 | Pass: the debug log of the whole run holds no push address, push title or text, notification title, email or token from the app (the only hits were `adbd` echoing the typing commands) | open |

QS lines that the notes already say need a person's eye: QS 10 and 11 also check what TalkBack
announces for N.8 (decision 14); QS 3 with "Show N.6 again" only shows the sheet again after the
next sign-in or app start (decision 30); QS 4 on API 32 is the phone with no question (decision 22:
such a phone with notifications switched off gets N.6, so use one with them on).
