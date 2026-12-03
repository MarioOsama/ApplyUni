# Research: Notifications (in-app list + push)

**Spec**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md) · **Date**: 2026-12-03

Each entry: **Decision**, **Rationale**, **Alternatives**. "PROVISIONAL" marks anything built
before a real reply exists (CLAUDE.md §5); every one of them is a release blocker (plan,
PROVISIONAL table).

## R0. Inputs and approvals (Maro, 2026-12-03)

| Topic | Answer |
| --- | --- |
| Packages | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` (all three, CLAUDE.md §3's list) |
| Badge and push state | An app-lifetime store read by route-scoped cubits (like 007's upload store); still two global blocs |
| Captures | New throwaway #31 + 2 uploads + 1 application send (to see whether a send creates a notification); ≤ 3 sign-ins, 2 sign-outs, ≤ 8 mark-read on own ids + 1 nonexistent; 1 read-only prod call without a session |
| Native setup | Per-flavor config files committed; iOS Push Notifications + Background Modes (remote notifications); Android small icon + default channel; own Kotlin for notification settings (no permission package) |
| Offline sign-out | Retry the cancel; the gap until the phone is back online and the app runs once is accepted (spec FR-028, SC-005 amended) |
| #31's credentials | Kept in a mode-600 file outside the repo (`~/Projects/apply_uni/test-accounts/`) until notifications exist on it; shredded after that capture |
| CLAUDE.md §15 row 008 | Gains `Auth/logout` (body: the push address); status-only edit, applied 2026-12-03 (constitution 1.16.5) |
| Test pushes | Claude sends FCM v1 test messages with gcloud to the **dev** project only, to the dev app's push address, during approved device checks |

## R1. Captured replies (dev, 2026-12-03)

Throwaway #31, created by a capture script (`Auth/create`); redacted log:
[api-samples-2026-12-03.json](api-samples-2026-12-03.json). Raw files stay outside the repo in
`~/Projects/apply_uni/api-captures/2026-12-03/dev-notif/raw/`.

| Request | Status | Body | Meaning |
| --- | --- | --- | --- |
| `GET Notifications/GetNotifications`, no session (dev and prod) | 401 | none | Same as every other 401 (001's `UnauthorizedException`); prod has the endpoint |
| `POST Notifications/ReadNotification?id=999999`, no session | 401 | none | Same |
| `GET GetNotifications`, new student | 200 | `{success:true, message:"", data:[]}` | Envelope as elsewhere (core's unwrapping); `data` is a **list** (not paged) |
| Same, after 2 uploads and 1 accepted `Application/apply` (0 s, 30 s, 2 min later) | 200 | `data: []` | **A send creates no notification.** Notifications come from somewhere else (back office) |
| `POST ReadNotification?id=999999`, signed in | **400** | `{success:false, message:"Notification not found", data:null}` | Not a 404: core maps it to `ServerFailure(400, …)`. The message is English only and not shown (FR-034) |
| `POST Auth/login` with `deviceToken` (dummy) | 200 | same shape as without | The field is accepted; whether it is stored is the backend's answer |
| `POST Auth/logout`, body `""` and body `"<address>"` | **302** to the website login | none | Unchanged since spec 003 (R5): the request never reaches the API session, so the server can't forget the address yet |

**Not captured (PROVISIONAL)**, because no notification exists for any test student:

- one notification's fields (identifier, title, text, time, read flag) and their types;
- `ReadNotification` on an own unread and an own read notification (reply shape);
- the time zone of the notification time;
- a real push payload (the backend sends none yet).

When Maro or the backend adds notifications to #31 (read and unread, a long English and a long
Arabic text), one capture run reads the list and marks two of them read (own ids, within the ≤ 8
budget), then #31's credentials are shredded. That run replaces every PROVISIONAL fixture of the
list and mark-read.

## R2. The notification DTO (PROVISIONAL)

**Decision**: `NotificationModel` parses one list item defensively and maps to
`AppNotification`. Until the capture, the fixture `list_provisional_200.json` uses field names that
are **this plan's guess** (no note or reply has named them; backend-note.md asks for them): `id`
(int), `title`, `body`, `isRead` (bool), `createdDate` (ISO 8601). The DTO and fixture carry `// PROVISIONAL (spec 008 R2)`. Parsing rules that hold whatever
the names turn out to be:

- an item that isn't an object, or has no integer `id`, is skipped (logged by type only);
- a missing or blank title or text is an empty string; an item with neither is skipped (spec Edge
  Cases);
- a missing or unreadable read flag counts as **unread** (the student sees it rather than miss it);
- a missing or unreadable time leaves `sentAt` null: the row shows no time and sorts last.

**Rationale**: CLAUDE.md §5 allows building against fakes when no real reply exists, marked
PROVISIONAL and listed as a release blocker; the rules keep the screen safe if the real shape
differs slightly.

**Alternatives**: waiting for the capture before any notifications code (blocks the whole spec on
the backend); guessing several alternative field names (a guess either way, and harder to remove).

## R3. Marking read

**Decision**: `POST Notifications/ReadNotification?id={id}` with the session. Any 2xx with
`success:true` (or an empty 2xx body) counts as done — PROVISIONAL until R1's capture. 400 (for
example "Notification not found"), 5xx, timeouts and network errors roll back the row and the badge
(FR-009); offline shows N.12's wording with Retry; 401 follows spec 003. Nothing is queued.

The cubit sends at most one request per notification at a time; a second tap on a row that is
already being marked does nothing.

**Alternatives**: treating 400 "not found" as read (the row would look read but come back unread on
the next load).

## R4. Times

**Decision**: parse the time with `DateTime.parse`. A value with an offset (`+02:00`, `Z`) is
converted to the phone's time. A value without one is PROVISIONAL: read as the wall-clock time it
names, with no conversion — the rule 007 uses for its offset-less `createdDate` (007 research,
"Dates"). This server sends both forms (uploads with `+02:00`, `Documents/mine` and
`Application/mine` without), so only the capture tells which the notifications use; a fixed offset
would also be wrong when the server's zone observes summer time. FR-004's wording comes from one pure function
`formatNotificationTime(sentAt, now, locale)`:

| Age (now − sentAt) | EN | AR (strings review) |
| --- | --- | --- |
| < 1 min, or in the future | `Now` | `الآن` |
| < 60 min | `5m` | `5 د` |
| < 24 h | `3h` | `3 س` |
| ≥ 24 h, this year | `12 Oct` (`d MMM`) | `12 أكتوبر` |
| other years | `12 Oct 2025` | `12 أكتوبر 2025` |

Digits are Western in both languages (the existing `digits` util); the Arabic abbreviations are for
Maro's strings review. The list re-renders times when it loads and when the app returns from the
background (no ticking timer).

**Alternatives**: `intl`'s compact relative formats (none for "5m" in Arabic with Western digits);
a per-minute timer (cost with no gain on a screen visited briefly).

## R5. Packages and build changes

**Decision** (Maro, 2026-12-03): `firebase_core ^5.1.0`, `firebase_messaging ^17.0.1`,
`flutter_local_notifications ^20.1.0` — the newest versions whose SDK constraints accept Dart 3.9.2
/ Flutter 3.35.5 on 2026-12-03 (`firebase_core 5.2.0`, `firebase_messaging 17.1.0` and
`flutter_local_notifications 23.x` need Dart 3.12 / Flutter 3.44). The first task resolves them with
`fvm flutter pub add` and records what the lock file actually takes; if a transitive package needs
a newer SDK, it stops and asks.

Build changes that come with them:

- Android: the Google services Gradle plugin (reads each flavor's `google-services.json`);
  core-library desugaring, which `flutter_local_notifications` requires
  (`isCoreLibraryDesugaringEnabled` + the `desugar_jdk_libs` dependency); `minSdk` 24 stays.
- iOS: the Firebase pods; deployment target 15.0 stays (Firebase needs ≥ 13).

**Rationale**: all three are on CLAUDE.md §3's list; `flutter_local_notifications` gives the
Android channel and clears delivered notifications on both platforms (FR-007a, FR-028), which
`firebase_messaging` can't.

## R6. Firebase per flavor

**Decision**:

- Android: `android/app/src/dev/google-services.json` and `android/app/src/prod/google-services.json`
  (from `~/Projects/apply_uni/firebase-config/`); the Gradle plugin picks the flavor's file.
- iOS: `ios/config/dev/GoogleService-Info.plist` and `ios/config/prod/…`, copied into the app
  bundle by a Run Script build phase that reads `$CONFIGURATION` (`Debug-dev`, `Release-dev` →
  dev; `*-prod` → prod) and fails the build when the file is missing.
- `Firebase.initializeApp()` (no Dart options) runs in `bootstrap.dart` after Sentry and before DI's
  push wiring. If it throws, the app starts without push: the badge and list still work, the
  push address is null, and a warning is logged by type (FR-021's spirit).

**Rationale**: CLAUDE.md §7 asks for per-flavor config files; decided as committed on 2026-12-01
(public client ids, API keys restricted). A dev build can only reach `abeer-applyuni-dev`.

**Alternatives**: `flutterfire configure` Dart options per flavor (a second source of truth beside
the files §7 names).

## R7. The push address lifecycle (FR-027–FR-032)

**Decision**: one **"address in use"** flag in `PreferencesService` (a bool; no personal data): the
current address has been sent with a session and not cancelled since. The address itself is never
written by the app; the push SDK keeps it, and the app holds it in memory only.

| Moment | What happens |
| --- | --- |
| **Early fetch** | The address is fetched (not sent) when the app starts, on resume, when Explore shows, and right after a successful cancel, so it is usually cached in memory before a sign-in: the first `getToken` after an install needs a network round trip (and, on iOS, the APNs token), which a 3 s sign-in cap would often miss, and a missed address waits for the next sign-in (no update endpoint). Fetching sends nothing, so it is safe for guests |
| **Sign-in** (and the sign-in after account creation) | Within **3 s** in total (SC-006): if the flag is set, cancel the current address first (it may belong to an earlier session: an expiry, a failed cancel, a reinstall restore), then get the address. Login carries `deviceToken` when an address came back in time; otherwise it goes without (FR-027). After a 200 with an address, set the flag. If the cancel fails, send **no** address rather than the old one (FR-030) |
| **Sign-out** | Before the session is cleared: read the address from memory (or the SDK's cached value). Then: clear the app's notifications from the notification area, clear the store, start the cancel (not awaited), send `Auth/logout` with the address as its body (fire-and-forget, R8). The flag is cleared only when the cancel succeeds |
| **Cancel pending** (flag set, nobody signed in) | Retried when the app starts, returns from the background, and when connectivity comes back, until it succeeds (FR-028, accepted gap) |
| **Session expiry** | Nothing about the address (FR-031); badge and list cleared |
| **Address refreshed by the SDK while signed in** | Nothing can send it today (no endpoint, FR-027); the flag stays set, so the next sign-in swaps it. When the backend adds an update endpoint, this is where it's called |
| **Foreground push with nobody signed in** | Dropped (FR-028) |
| **Guest** | The address is never sent (FR-032) |

**Rationale**: a successful cancel is the only thing that stops the OS from drawing background
pushes for a signed-out student, and it needs a connection. The flag lets the app retry it and lets
most sign-ins skip a network cancel (SC-006), without remembering who was signed in.

**Alternatives**: always cancel at sign-in (a network round trip on every sign-in, worse SC-006);
block an offline sign-out (Maro rejected: spec 003's sign-out always works).

## R8. Sign-out request and redaction

**Decision**: `AuthRemoteDataSource.logout(token, pushAddress)` sends `jsonEncode(pushAddress ?? '')`
as the body (FR-029). The reply stays ignored (still a 302, R1). Because the body is a bare JSON
string with no key, `Redactor`'s key rules can't catch it, so:

- the request is sent with `RequestOptions.extra['logBody'] = false`, and `LoggingInterceptor`
  prints `<hidden>` for any request body so marked;
- `deviceToken` in the login body is already redacted (its key contains `token`) — a test pins it;
- `GetNotifications` and `ReadNotification` replies are logged as `<n items>` / status only
  (titles and texts are personal content, FR-033), with the same `extra` flag on the response side.

**Alternatives**: a Redactor rule for "long opaque strings" (would also mask useful ids).

## R9. Notifications state across screens (Maro: app-lifetime store)

**Decision**: `NotificationsStore` (`features/notifications/data/notifications_store.dart`), an
app-lifetime lazy singleton with a broadcast stream of `NotificationsSnapshot` (the last list, the
unread count, loading and failure flags). It:

- `refresh()` loads the list through the repository; concurrent calls share one request; a call
  within **30 s** of the last success is skipped unless forced (pull to refresh, push received,
  list opened);
- applies optimistic read marks and their rollbacks, so the badge and the list stay in step;
- is cleared through `UserDataCleaner` on sign-out and expiry (badge gone at once, FR-016).

Route-scoped cubits read it through use cases: `UnreadBadgeCubit` (Explore's bell) and
`NotificationsListCubit` (the list, highlight, mark-read). Still exactly two global blocs.

**Rationale**: the same shape Maro approved for 007's uploads; the badge and the list must agree
(SC-001) and react to pushes on any screen.

## R10. Push handling service

**Decision**: `PushMessagingDataSource` wraps `FirebaseMessaging` and `FlutterLocalNotificationsPlugin`
behind an interface (so tests never touch Firebase): permission status/request, get/delete address,
foreground messages, opened messages, the launch message, clear delivered, create the Android
channel. `PushRepository` (domain contract) exposes `PushMessage` entities (`notificationId?`,
`title?`, `body?`) — payload fields are PROVISIONAL (R11).

No background message handler is registered: the backend's pushes carry a `notification` block, so
the OS draws them while the app is in the background or closed, and the badge refreshes on resume
(FR-014). iOS foreground presentation is set to none, so an open app shows only N.8 (FR-023).

## R11. The push payload (PROVISIONAL)

**Decision**: read `notificationId` from the message's `data` map (string → int), as proposed in the
2026-12-01 backend note; title and text from the `notification` block. A missing or non-integer id
means "not identified" (FR-025: the list opens with nothing outlined). Fixture
`push_provisional.json` is marked PROVISIONAL until a backend push is captured on a device (debug
build, in memory, then written by hand with fake values — never logged).

## R12. Routing and taps (FR-024–FR-026a)

**Decision**:

- The list is `/notifications` with an optional `?highlight={id}` (positive int; anything else is
  ignored). The route stays guest-allowed (G.6 for guests).
- **Tap with a session**: app open or in the background → `push('/notifications?highlight=…')` on
  the root navigator (back returns to where the student was); launched by the tap → the app starts
  on Explore and pushes the list on top after the first frame (back → Explore).
- **Tap without a session** (expired, FR-026): go to sign-in with `from=/notifications?highlight=…`
  (003's return path), so the list opens after signing in.
- **Highlight**: the list cubit loads (forced), looks for the id; if missing, reloads once more; if
  found, outlines it (N.3) and marks it read; if still missing, nothing is outlined and nothing is
  marked (FR-026a — another student's leftover push never changes anything).
- Taps arriving before the router is ready are held as a pending intent in the push handler.

## R13. N.8, the in-app banner

**Decision**: `PushBannerHost`, an app-layer widget in `MaterialApp.router`'s `builder` (above every
route, below no dialogs), listens to foreground messages while signed in. It shows the newest
message for **4 s**, replacing any banner on screen; swipe up dismisses; a tap opens the list as in
R12. On `/notifications` it shows nothing: the list refreshes instead (FR-023). It reads the
current route from the router. Banner widget: a new shared component `AppPushBanner`
(contracts/push-and-routing.md §4), drawn from N.8.

## R14. Explore's bell and the pre-prompt (slots)

**Decision**: Explore belongs to the catalogue feature, which must not import notifications'
presentation. Two new `CatalogueSlots` entries, filled in `app/router/catalogue_slot_builders.dart`:

- `bellBadge` → the unread count for `AppBarLarge.unreadCount` (existing), with a new
  `maxCount: 9` (the component's default stays 99, as set on 2026-10-26; N.5 says "9+");
- `explorePrompts` → `NotificationsPrePromptHost`, which opens N.6 once (FR-018) when Explore shows
  with a signed-in student, the "pre-prompt shown" flag unset, and permission not granted. It opens
  only on Explore (never over another route, spec clarification).

## R15. Permission and Settings (FR-017–FR-021)

**Decision**: `firebase_messaging`'s `getNotificationSettings()` / `requestPermission()` on both
platforms (Android 13+ asks for `POST_NOTIFICATIONS`; below 13 it reports authorized, so N.6 is
skipped). "Can the system still ask?":

- iOS: `notDetermined` → ask; `denied` → open `app-settings:` (007's `AppSettingsOpener`).
- Android: never asked (a `notificationsAskedBefore` pref flag) → ask; asked and
  `shouldShowRequestPermissionRationale` true → ask; otherwise → open the app's notification
  settings (`Settings.ACTION_APP_NOTIFICATION_SETTINGS`). Both through own Kotlin on the existing
  `MainActivity` channel pattern (Maro, 2026-12-03); `AppSettingsOpener` gains
  `openNotificationSettings()` and `canAskNotificationsAgain()`.

N.7's banner re-reads the status each time the list shows and on resume.

## R16. Android channel, icon and notification area

**Decision**: one channel `notifications` ("Notifications" / "الإشعارات", importance high), created
at start with the current language's name, and set as FCM's default in the manifest
(`com.google.firebase.messaging.default_notification_channel_id`). Small icon `ic_notification`, a
white vector drawn from the ApplyUni mark; accent colour Raspberry (from the tokens' value, as a
color resource). Clearing the notification area (FR-007a on opening the list, FR-028 at sign-out)
uses `flutter_local_notifications`' `cancelAll()`, which removes the app's delivered notifications
on Android and iOS.

## R17. iOS capabilities

**Decision** (Maro, 2026-12-03): `Runner.entitlements` per configuration (`aps-environment`
development for Debug-*, production for Release-*), Background Modes → Remote notifications in
`Info.plist`. Signing profiles must include push; the APNs key upload to both Firebase projects
stays with Maro. Nothing iOS can be run on Linux: QS lines for iOS stay open (release blocker, as in
001–007).

## R18. Privacy and logging (FR-033)

- Never logged: the push address, titles, texts, payloads, the highlight id beside a title.
  Logged: counts, failure types, status codes, "address present: yes/no".
- Sentry: `beforeSend` already scrubs with `Redactor`; breadcrumbs from navigation carry
  `/notifications?highlight=12` (a number, no content) — allowed.
- Nothing about notifications is stored on the phone: the store is memory only; prefs hold three
  booleans (pre-prompt shown, asked before, address in use).

## R19. Refresh triggers (FR-014)

The early address fetch of R7 runs on app start, resume and Explore. List refreshes: app start
with a session, sign-in (AuthBloc → authenticated), `AppLifecycleState.resumed`
(throttled, R9), connectivity regained, a foreground push (forced), opening the list (forced), a
successful mark-read (local only). An app-layer `NotificationsLifecycleBinding` (in `app/`) wires
them; it also runs R7's pending-cancel retry when nobody is signed in.

## R20. Dev tools

Dev flavor only (`lib/app/dev/`): "Address sent: yes/no" for the last sign-in, and "Copy push address" (to the clipboard, never logged) for gcloud
test pushes (quickstart), "Show N.6 again" (clears the flag), and the N states in "Catalogue
screens" (N.2–N.13 with fakes). Prod never compiles them.

## R21. Test pushes for device checks

`gcloud` (Maro's signed-in account) sends FCM v1 messages to project `abeer-applyuni-dev` only, to
the dev build's address pasted into a mode-600 scratchpad file, with a payload shaped like R11
(quickstart §Test pushes). Never prod. This tests the app's side; the backend's real payload still
replaces R11's fixture before release.
