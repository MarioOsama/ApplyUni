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

- one notification's fields (identifier, title, text, time, read flag) and their types (captured
  2026-12-05, see below);
- `ReadNotification` on an own unread and an own read notification (reply shape);
- the time zone of the notification time (still unconfirmed, R4);
- a real push payload (the backend sends none yet).

When Maro or the backend adds notifications to #31 (read and unread, a long English and a long
Arabic text), one capture run reads the list and marks two of them read (own ids, within the ≤ 8
budget), then #31's credentials are shredded. That run replaces every PROVISIONAL fixture of the
list and mark-read.

**2026-12-05** (approved by Maro):

- 7 FCM test pushes went to the dev Firebase project `abeer-applyuni-dev`, targeted at the
  emulator's push address. The app was in five states: on Explore, on the list, in the background,
  closed, and in the background with 3 pushes. All were accepted (HTTP 200) and all behaved as the
  spec says.
- Maro's own dev account, signed in on the emulator, now lists one server notification, "Welcome
  test". It was read and showed **no text and no time**. The same day its reply was captured
  from the emulator's own traffic (Maro's approval; 2 items, ids 2 and 1, both "Welcome test"):
  each item is `{id, title, content, isRead, type, contentType, value, createdAt}`. The text is
  `content` and the time `createdAt`, not R2's guessed `body` and `createdDate`, so the empty text
  and time were that field-name mismatch, now fixed. Fixture `list_dev_200.json` (masked).
- 1 `GET GetNotifications` as #31 returned 200 with `data: []`, so #31 still has none. Raw file:
  `~/Projects/apply_uni/api-captures/2026-12-05/dev-notif/raw/list_31.json`.

**2026-12-14** (T063, approved by Maro: #31, at most 11 dev pushes with student B, a new throwaway
#37 as B):

- Requests: 5 sign-ins as #31 (4 in the app, 1 by a script with no `deviceToken` that also read the
  list once to learn the ids), 1 `Auth/create` for #37 (the app then signed it in), 2 sign-outs
  (#37, #31), 3 `ReadNotification` on own unread ids, and 11 FCM test pushes to `abeer-applyuni-dev`
  only. Within every approved count.
- `GET GetNotifications` as #31: 4 items (ids 1033, 1032, 21, 20), all "Welcome …" notifications
  from sign-ins, `type` 1 and `contentType` 6, `createdAt` without an offset. With the emulator on
  Africa/Cairo the rows read "Now" and "3m" right after a sign-in, so the server still writes Cairo
  wall-clock time (R4, decision 33).
- `ReadNotification` on an own unread id: **200** three times. The app's logger hides the body, so
  the reply's shape is still not captured (`read_provisional_200.json` stays PROVISIONAL, T059).
- `Auth/logout` with the push address as the body: **200** with `{"success":true,"message":…,
  "data":true}` twice (message hidden by the logger). It answered 302 before (R1, 2026-12-03), so
  the backend seems to have fixed the redirect. Whether it forgets the address is still unknown.
- FCM v1 answered **404** for an address the app had cancelled (after B's sign-in, and after the
  sign-out), and 200 for every live one.

## R2. The notification DTO (shape captured 2026-12-05)

**Decision**: `NotificationModel` parses one list item defensively and maps to
`AppNotification`. The item shape is from a real reply captured on 2026-12-05
(`list_dev_200.json`, see R1): `id` (int), `title`, `content` (the text), `isRead` (bool),
`createdAt` (ISO 8601 without an offset, R4), plus `type` (int, 1 seen), `contentType` (int, 6 seen)
and `value` (a GUID). Only the five named first are read, and only those names (no fallback to the
earlier guesses `body` and `createdDate`). `type`, `contentType` and `value` are **not read**: their
meanings are unknown, and CLAUDE.md §5 forbids mapping an undocumented enum until it is confirmed
(`value` may be the target of a tap; decisions-for-maro row 34). `list_provisional_200.json` stays
as the hand-made edge-case fixture, with its item keys renamed to the real ones. Parsing rules,
kept from the first plan:

- an item that isn't an object, or has no integer `id`, is skipped (logged by type only);
- a missing or blank title or text is an empty string; an item with neither is skipped (spec Edge
  Cases);
- a missing or unreadable read flag counts as **unread** (the student sees it rather than miss it);
- a missing or unreadable time leaves `sentAt` null: the row shows no time and sorts last;
- an `id` must be a positive `int` (the entity asserts it); a title or text that is not text counts
  as blank; `data` that is not a list is an error (`FormatException` → `ParseException`, so the
  student sees an error with Retry, not a false empty list).

*As built (T016)*: a hand-written parser, not `json_serializable` (generated `fromJson` throws on
the first wrong type): `NotificationModel.tryParse(item)` (null = skip) and `parseList(data)`
returning the entities and the count of skipped items (logged as a number only).

**Rationale**: the first plan built against fakes (CLAUDE.md §5) and guessed two names wrong;
the lenient rules kept the screen safe (a title with no text and no time) until the capture. They
stay because a bad item should be skipped, not fail the list.

**Alternatives**: waiting for the capture before any notifications code (blocks the whole spec on
the backend); guessing several alternative field names (a guess either way, and harder to remove).

## R3. Marking read

**Decision**: `POST Notifications/ReadNotification?id={id}` with the session. Any 2xx with
`success:true` (or an empty 2xx body) counts as done — PROVISIONAL until R1's capture. 400 (for
example "Notification not found"), 5xx, timeouts and network errors roll back the row and the badge
(FR-009); offline shows N.12's wording with Retry; 401 follows spec 003. Nothing is queued.

The cubit sends at most one request per notification at a time; a second tap on a row that is
already being marked does nothing.

*As built (T017, T030)*: the request is sent with `unwrap: false`, because the shared reply parser
throws on an empty 2xx body: an empty body or `{success: true}` is done; any other 2xx (including
`success:false` or a non-envelope reply) throws `ServerException(200)`, so the row rolls back. The
optimistic read, the request and the confirm or rollback are one use case,
`MarkNotificationReadUseCase`, over the `NotificationsFeed` (R9), not the store calling the
repository.

**Alternatives**: treating 400 "not found" as read (the row would look read but come back unread on
the next load).

## R4. Times

**Decision**: parse the time with `DateTime.parse`. A value with an offset (`+02:00`, `Z`) is
converted to the phone's time. A value without one is read as the wall-clock time it
names, with no conversion — the rule 007 uses for its offset-less `createdDate` (007 research,
"Dates").

*Captured 2026-12-05*: `createdAt` has **no offset** and up to 7 fraction digits
(`2026-12-05T20:08:57.3674251`, `2026-12-05T17:11:10.45353`); Dart's `DateTime.parse` reads them
(microseconds kept). The first was written at 20:08 and captured at 20:39 Cairo (+02:00), so the
server's wall-clock time matched +02:00 that day. **Still PROVISIONAL**: whether it is always
Cairo time, and whether a phone in another zone should convert, is a decision for Maro
(decisions-for-maro row 33). A fixed offset would also be wrong when the server's zone observes
summer time. FR-004's wording comes from one pure function
`formatNotificationTime(sentAt, now, locale)`:

| Age (now − sentAt) | EN | AR (strings review) |
| --- | --- | --- |
| < 1 min, or in the future | `Now` | `الآن` |
| < 60 min | `5m` | `5 د` |
| < 24 h | `3h` | `3 س` |
| ≥ 24 h, this year | `12 Oct` (`d MMM`) | `12 أكتوبر` |
| other years | `12 Oct 2025` | `12 أكتوبر 2025` |

Digits are Western in both languages (the existing `digits` util); the Arabic abbreviations are for
Maro's strings review (decision 9: the frames draw the long form, "منذ 3 ساعات"). The list works
the times out on each build with an injected clock; there is no ticking timer.

*As built (T014, T027)*: the table is split in two. `domain/notification_age.dart` (pure Dart) has
the sealed `NotificationAge` (`AgeNow`, `AgeMinutes`, `AgeHours`, `AgeDate(withYear)`) and `ageOf`,
which uses the elapsed duration (a day ago across New Year gets the year, because the flag compares
calendar years). `presentation/notification_time_text.dart` has `formatNotificationTime`, which
turns an age into the ARB strings (`notificationsTimeNow/Minutes/Hours`) and `intl` dates through
`westernDigits`. An offset-less time is parsed after a `writtenDay` check, because `DateTime.parse`
rolls month 13 over.

**Alternatives**: `intl`'s compact relative formats (none for "5m" in Arabic with Western digits);
a per-minute timer (cost with no gain on a screen visited briefly).

## R5. Packages and build changes

**Decision** (Maro, 2026-12-03): `firebase_core ^5.1.0`, `firebase_messaging ^17.0.1`,
`flutter_local_notifications ^20.1.0` — the newest versions whose SDK constraints accept Dart 3.9.2
/ Flutter 3.35.5 on 2026-12-03 (`firebase_core 5.2.0`, `firebase_messaging 17.1.0` and
`flutter_local_notifications 23.x` need Dart 3.12 / Flutter 3.44). The first task resolved them with
`fvm flutter pub add` (T001, 2026-12-03): `firebase_core` 5.1.0, `firebase_messaging` 17.0.1,
`flutter_local_notifications` 20.1.0, plus eight transitives and `timezone` 0.10.1 (plan, Technical
Context). `firebase_messaging` 17 deprecates `getToken`, `deleteToken` and `onTokenRefresh` for
Installation-ID calls (`register`); the app keeps the token calls because the backend sends to FCM
tokens, with `ignore: deprecated_member_use` (decision 10).

Build changes that come with them:

- Android: the Google services Gradle plugin 4.4.4 (reads each flavor's `google-services.json`);
  core-library desugaring, which `flutter_local_notifications` requires
  (`isCoreLibraryDesugaringEnabled` + `desugar_jdk_libs` 2.1.5); `minSdk` 24 stays.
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
- `Firebase.initializeApp()` (no Dart options) runs in `bootstrap.dart` after Sentry and before DI
  (`_initPush`), and hands the push data source to `configureDependencies(env, {pushDataSource})`.
  If it throws, the app starts with `UnavailablePushMessagingDataSource`: the badge and list still
  work, there is no push address, no N.6 or N.7 shows (it reports "granted"), and a warning is
  logged by type (FR-021's spirit). Tests always pass the unavailable source or a fake, so none
  loads a plugin.
- iOS: the build phase exits 1 when the configuration is neither `*-dev` nor `*-prod` or the file is
  missing. The legacy plain `Debug`/`Release`/`Profile` Runner configurations were left alone and so
  fail on purpose: every documented command and CI pass `--flavor` (decision 12).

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
| **Early fetch** | The address is fetched (not sent) when the app starts, on resume, when the top of the router's stack becomes `/explore` (R14), and right after a successful cancel, so it is usually cached in memory before a sign-in: the first `getToken` after an install needs a network round trip (and, on iOS, the APNs token), which a 3 s sign-in cap would often miss, and a missed address waits for the next sign-in (no update endpoint). Fetching sends nothing, so it is safe for guests |
| **Sign-in** (and the sign-in after account creation) | Within **3 s** in total (SC-006): if the flag is set, cancel the current address first (it may belong to an earlier session: an expiry, a failed cancel, a reinstall restore), then get the address. Login carries `deviceToken` when an address came back in time; otherwise it goes without (FR-027). After a 200 with an address, set the flag (right after the 200, before the session is saved: the server holds the address either way); a 400/429/500 sets nothing. If the cancel fails, send **no** address rather than the old one (FR-030). A cancel already running (a sign-out's) is shared, not repeated, and one `.timeout` covers cancel plus fetch |
| **Sign-out** | Before the session is cleared: read the token, then the address from memory (a throwing source reads as none). Then, in this order: clear the saved session, run the notifications `UserDataScope` (`feed.clear()` so the badge goes at once; `releaseAddress()` started and **not** awaited; then clear the notification area), then send `Auth/logout` with the address as its body (fire-and-forget, R8). `releaseAddress()` writes "cancel owed" before it deletes the address, and both flags clear only when the cancel succeeds. No token: nothing is sent, the cleaner still runs |
| **Cancel pending** ("cancel owed" set, nobody signed in) | Retried when the app starts, returns from the background, and when connectivity comes back, until it succeeds (FR-028, accepted gap). *Added during implement, lead's decision:* a fourth flag, `notifications.cancelOwed`, set by a sign-out before its delete and cleared by any successful cancel (a sign-in with nothing in use also clears it; session expiry never sets it), so the retry is not confused with an expired session's "address in use" (FR-031), even after a restart |
| **Session expiry** | Nothing about the address, and nothing owed (FR-031); badge and list cleared |
| **Address refreshed by the SDK while signed in** | Nothing can send it today (no endpoint, FR-027); the flag stays set, so the next sign-in swaps it. When the backend adds an update endpoint, this is where it's called |
| **Foreground push with nobody signed in** | Dropped (FR-028) |
| **Guest** | The address is never sent (FR-032) |

A cancel bumps a generation number, so a fetch that began earlier cannot refill the memory cache
with the address just cancelled. `PushRepository.prepare()` (once, before the first frame) reads
the flags so the synchronous `hasPendingCancel` is right, and keeps the cache current when the SDK
issues a new address (the flag stays as it is).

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

*As built (T008, T017, T052+)*: the flags are constants in `core/network/request_extras.dart`
(`logBody`, `logResponse`, `logResponseCount`), and `ApiClient.get`/`post` take an optional `extra`
map for them. `GetNotifications` and `ReadNotification` both ask for `logResponse: count`, which
prints nothing for a non-list reply, so mark-read logs the status only. The privacy audit (T053)
found that the real client asks for plain text, so the reply reached the interceptor as a string
and the `<n items>` line never printed (safe, but less than this section said); `_countOf` now
decodes a text reply (decision 31).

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

*As built (T024, T026)*: the use cases reach the store through the domain contract
`NotificationsFeed` (`current`, `changes`, `refresh`, `markReadOptimistic`/`confirmRead`/
`rollbackRead`, `clear`), which `NotificationsStore` implements; DI registers the same instance
under both types (lead's decision, CLAUDE.md §4). A failed refresh keeps the items and `loadedAt`
and puts the failure in the snapshot, so the cubits read N.11 or N.12 from it (a `NetworkFailure` is
offline). `clear()` bumps a generation so a load still in flight is ignored when it ends. A forced
refresh during one in flight shares it. `LoadNotificationsUseCase` returns `Left` when the snapshot
says failure, even with stale items. `WatchUnreadCountUseCase` has a synchronous `current` so the
badge cubit's first frame already shows the count.

**Rationale**: the same shape Maro approved for 007's uploads; the badge and the list must agree
(SC-001) and react to pushes on any screen.

## R10. Push handling service

**Decision**: `PushMessagingDataSource` wraps `FirebaseMessaging` and `FlutterLocalNotificationsPlugin`
behind an interface (so tests never touch Firebase): permission status/request, get/delete address,
foreground messages, opened messages, the launch message, clear delivered, create the Android
channel. `PushRepository` (domain contract) exposes `PushMessage` entities (`notificationId?`,
`title?`, `body?`) — payload fields are PROVISIONAL (R11).

*As built (T020, T036)*: the interface has a Firebase implementation and an unavailable one (R6).
`PushRepository` gained `prepare()`, `openSettings()`, `isPrePromptShown()`, `markPrePromptShown()`,
`prefetchAddress()`, `cancelPendingAddress()` and `hasPendingCancel`, so use cases never touch
`AppSettingsOpener` or preferences; `PushRepositoryImpl` takes an `AppSettingsOpener` (injected,
defaults to a real one) and implements auth's `PushAddressSource` (the same object under three
names). The unavailable source reports `authorized`, so no pre-prompt or off-banner appears. A
failed `status()` reads as granted (no nagging); a failed `request()` falls back to `status()`. The
token calls stay on the deprecated API (R5, decision 10).

No background message handler is registered: the backend's pushes carry a `notification` block, so
the OS draws them while the app is in the background or closed, and the badge refreshes on resume
(FR-014). iOS foreground presentation is set to none, so an open app shows only N.8 (FR-023).

## R11. The push payload (PROVISIONAL)

**Decision**: read `notificationId` from the message's `data` map (string → int), as proposed in the
2026-12-01 backend note; title and text from the `notification` block. A missing or non-integer id
means "not identified" (FR-025: the list opens with nothing outlined). As built, the id is the
trimmed ASCII digits, greater than 0; a blank title or text is null; a message that cannot be read
becomes a `PushMessage` with no id and no text, never an error (`push_message_mapper.dart`). Fixture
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

*As built (T047, T048; decisions 16–21)*: `PushTapRouter` (`lib/app/push_tap_router.dart`),
started by `bootstrap` before `runApp` so a broadcast tap is never dropped; after the first frame it
asks the launch tap once. Taps before the first frame are held (the latest only; the launch tap
goes first). Rows: signed in → close sheets and dialogs on the root navigator, then `push` the list
(launched by the tap: `go(explore)` then `push`); the list already on top → no second list, the app
sends the request through `PushHighlightChannel` and the open list's cubit runs the highlight flow
again (the last tap wins; the tray clears again); a new account still on "Account created" →
`go(list)` so the guard carries it as `from`; signed out → `go(/sign-in?from=<list>)`, plus
`reason=expired` for an expired session, without Welcome (the guard would not add `from`: the list
is guest-allowed); a different student after an expiry goes to Explore (003's rule, decision 16);
guest → push `/notifications` with no highlight. "The list is open" and "Explore is showing" read
`GoRouter.topLocation` (`app/router/router_location.dart`): `push` leaves the router's `uri` at the
screen below. The cubit takes the highlight in `open(highlight:)`, scrolls the row to the top edge
only when it is not fully on screen (decision 19), and `tryAgain()` reapplies the last highlight
(decision 20).

## R13. N.8, the in-app banner

**Decision**: `PushBannerHost`, an app-layer widget in `MaterialApp.router`'s `builder` (above every
route, below no dialogs), listens to foreground messages while signed in. It shows the newest
message for **4 s**, replacing any banner on screen; swipe up dismisses; a tap opens the list as in
R12. On `/notifications` it shows nothing: the list refreshes instead (FR-023). It reads the
current route from the router. Banner widget: a new shared component `AppPushBanner`
(contracts/push-and-routing.md §4), drawn from N.8.

*As built (T045, T046; decisions 13, 14)*: `PushBannerHost` lives in
`features/notifications/presentation/widgets/` and knows no router or auth: `App` builds it through
a `PushBannerHostBuilder` passed by `bootstrap`, inside a `BlocSelector<AuthBloc, bool>` for
`signedIn`, with `isListOpen` (from `topLocation`) and `onTap`. A push while nobody is signed in
(a guest too) is dropped whole. Signed in: a forced load first, then no banner when the list is
open. A push with text but no title shows the text as the title; with neither it only refreshes.
Swipe up or a tap removes the banner; signing out removes it. The announcement is
`SemanticsService.announce` where the platform supports it, not a live region (needs a TalkBack
check at T063). Under the status bar; reduce-motion honoured.

## R14. Explore's bell and the pre-prompt (slots)

**Decision**: Explore belongs to the catalogue feature, which must not import notifications'
presentation. Two new `CatalogueSlots` entries, filled in `app/router/catalogue_slot_builders.dart`:

- `bellBadge` → the unread count for the bell, with `maxCount: 9` (the components' default stays
  99, as set on 2026-10-26; N.5 says "9+"). *As built (T033)*: Explore's header is
  `AppAppBar.root`, not the large bar, so the count goes to `AppBarRoot` (new `unreadCount` and
  `maxCount`); `NavBellButton.counted` holds the count and "9+" logic for both bars. The slot is
  `CatalogueSlots.bellBadge` (`bellBadgeOf(context, buildHeader)`; no slot → `buildHeader(null)`);
  the app layer's `unreadBellBadge` builds a cubit only for a signed-in student;
- `explorePrompts` → `NotificationsPrePromptHost`, which opens N.6 once (FR-018) when Explore shows
  with a signed-in student, the "pre-prompt shown" flag unset, and permission not granted. It opens
  only on Explore (never over another route, spec clarification).

*As built (T049, T050; decisions 17, 24–28)*: the slot is `CatalogueSlots.explorePrompts`, a
zero-size `Positioned` in a `Stack` around Explore's scroll view (so scrolling never drops it),
filled by `notificationsPrePrompt` only for a signed-in student. Explore must be exactly
`GoRouter.topLocation.path == /explore` (not `/explore/field/…`, nor anything pushed over it), checked
again after the slow permission read. The host tries after the first frame and at every location
change, one try at a time. **The flag is written when the sheet opens**, so back, swipe down, the
barrier, a banner tap that closes root sheets and a kill all count as shown (decision 26). The sheet
is built from A.12's sheet parts, uses the root navigator, and "Turn on notifications" runs
`TurnOnNotificationsUseCase` (decision 23). N.7 is a feature-private card (decision 24), fixed above
the rows and the empty state, hidden while loading, on the error view and offline (decision 28).

## R15. Permission and Settings (FR-017–FR-021)

**Decision**: `firebase_messaging`'s `getNotificationSettings()` / `requestPermission()` on both
platforms (Android 13+ asks for `POST_NOTIFICATIONS`). The data source's statuses map to
`NotificationPermission` in `PushRepositoryImpl`:

| Plugin status | Result |
| --- | --- |
| `authorized`, `provisional` | `granted` (an Android before 13 with notifications on reports authorized) |
| `notDetermined` | `notDetermined`: ask |
| `denied`, iOS | `deniedSettingsOnly`: open `app-settings:` (007's `AppSettingsOpener`) |
| `denied`, Android | `deniedCanAsk` while Kotlin's `canAskAgain` is true (false below 13), else `deniedSettingsOnly` |
| `deniedPermanently` | `deniedSettingsOnly` |

**Changed during implement (T049, decision 22)**: the first draft decided "never asked" on Android
with our own `notificationsAskedBefore` flag, and "asked, no rationale" meant Settings. The plugin
already tells "never asked" from "refused, can ask again" and "refused for good" from its own record
on Android 13+, and below 13 it reports `denied` when notifications are switched off in Settings (a
question that phone cannot show). With our flag, such a phone would get a silent question. So the
flag is **still written** when the app asks (before the question shows) but decides nothing. A pre-13
phone with the switch off gets N.6 and, at "Turn on", Settings; this departs from spec.md's
Assumptions (older Android: N.6 skipped), which assumed those phones always have notifications on.
A failed status read counts as granted (no nagging).

`TurnOnNotificationsUseCase` serves both N.6's "Turn on notifications" and N.7's "Turn on" (decision
23): granted → nothing; `notDetermined` or `deniedCanAsk` → `request()`; `deniedSettingsOnly` →
`openSettings()`. The Kotlin side is a second `MethodChannel`, `applyuni/notifications`, on
`MainActivity` with `canAskAgain` (API 33+ `shouldShowRequestPermissionRationale(POST_NOTIFICATIONS)`;
`false` below) and `openSettings` (`ACTION_APP_NOTIFICATION_SETTINGS`, falling back to the app's
details page). `AppSettingsOpener` gained `openNotificationSettings()` and
`canAskNotificationsAgain()`.

N.7's banner re-reads the status when the list opens and on resume (`refreshPermission()`,
`AppLifecycleListener`).

## R16. Android channel, icon and notification area

**Decision**: one channel `notifications` ("Notifications" / "الإشعارات", importance high), created
at start with the current language's name (renamed when the app language changes, decision 11),
and set as FCM's default in the manifest
(`com.google.firebase.messaging.default_notification_channel_id`). Small icon `ic_notification`, a
white vector drawn from the ApplyUni mark; accent colour Raspberry (from the tokens' value, as a
color resource). Clearing the notification area (FR-007a on opening the list, FR-028 at sign-out)
uses `flutter_local_notifications`' `cancelAll()`, which removes the app's delivered notifications
on Android and iOS and needs no `initialize` (on iOS that would take over the notification
delegate). Opening the list clears the tray without waiting (a hanging or failing clear never delays
the load); Try again clears again, a pull or a list loaded elsewhere does not. As built,
`ic_notification.xml` is a hand-drawn 24 dp white vector of the mark's quill, and the colour
resource is `notification_accent` (#DF416A).

## R17. iOS capabilities

**Decision** (Maro, 2026-12-03): entitlements per configuration (as built: `RunnerDebug.entitlements`
with `aps-environment` `development` for Debug-dev/prod, `RunnerRelease.entitlements` with
`production` for Release and Profile), Background Modes → Remote notifications in `Info.plist`.
`AppDelegate.swift` is untouched; iOS foreground presentation is set from Dart (R10). Not built or
run: no Xcode on Linux (T064). Signing profiles must include push; the APNs key upload to both Firebase projects
stays with Maro. Nothing iOS can be run on Linux: QS lines for iOS stay open (release blocker, as in
001–007).

## R18. Privacy and logging (FR-033)

- Never logged: the push address, titles, texts, payloads, the highlight id beside a title.
  Logged: counts, failure types, status codes, "address present: yes/no".
- Sentry: `beforeSend` already scrubs with `Redactor`; breadcrumbs from navigation carry
  `/notifications?highlight=12` (a number, no content) — allowed.
- Nothing about notifications is stored on the phone: the store is memory only; prefs hold four
  booleans (pre-prompt shown, asked before, address in use, cancel owed).
- Checked at T053 (`test/features/notifications/privacy_test.dart`, 22 tests, sentinel values that
  match no redactor pattern): `toString` of every entity, snapshot, model, state and push type; the
  real network stack's log lines for a list reply, a mark-read reply, a login with `deviceToken` and
  a logout; the Sentry scrubber on the same; and a scan of `lib/` for `print(`/`debugPrint(`. No leak
  found; one gap fixed (R8, decision 31).

## R19. Refresh triggers (FR-014)

The early address fetch of R7 runs on app start, resume and Explore. List refreshes: app start
with a session, sign-in (AuthBloc → authenticated), `AppLifecycleState.resumed`
(throttled, R9), connectivity regained, a foreground push (forced), opening the list (forced), a
successful mark-read (local only). An app-layer `NotificationsLifecycleBinding` (in `app/`) wires
them; it also runs R7's pending-cancel retry when nobody is signed in.

*As built (T035, T038, T042; decision 15)*: the binding wraps `App`'s child (`App.lifecycleBinding`,
built by `bootstrap`), not `MaterialApp.router`'s `builder`, which N.8 uses. One handler per
trigger, each checking the session inside it: `_onStart` (post-frame, signed in, not forced),
`_onResume` (not forced), `_onSignedIn` (a `BlocListener` on signed-out → signed-in only, **forced**;
a restored session at launch and `isNewAccount` flips do not fire it), `_onConnectivity` (only
offline → online counts; the first stream value is not a recovery; not forced). The address
prefetch runs on start and resume (any session state) and when the router's top location steps onto
`/explore`; the cancel retry runs on start (before the prefetch, so a fetch waits for it), resume and
regained connectivity, only while nobody is signed in, and stops when the debt clears. A
`BlocListener<LocaleCubit>` renames the Android channel on a language change. A push while nobody is
signed in is dropped by `PushBannerHost` (R13), not here.

## R20. Dev tools

Dev flavor only (`lib/app/dev/`): "Address sent: yes/no" for the last sign-in, and "Copy push address" (to the clipboard, never logged) for gcloud
test pushes (quickstart), "Show N.6 again" (clears the flag), and the N states in "Catalogue
screens" (N.2–N.13 with fakes). Prod never compiles them.

*As built (T029, T052; decisions 29, 30, 32)*: the N states are their own route,
`/dev/notifications` ("Notifications screens" in Dev tools' list, not a section of "Catalogue
screens"): the real page, cubit, use cases and a private store over stub repositories, with a copy
of the edge-case list (a test pins it equal to the fixture file), and a "Sheet and banner" section
for N.6 and N.8. Dev tools gets a "Notifications" section. `bootstrap`'s `DevServices` is compiled
into prod (only `main_dev.dart` passes `dev`), so it cannot hold a dev-folder type: it gains
`push: DevPushServices` (three callbacks, a no-op default), built only inside `dev?.call(...)`, and
every label and the clipboard code live in `lib/app/dev/`. "Address sent" reads the existing
"address in use" flag (decision 29: after a sign-out that cancelled it, it reads No; after an expiry
it still reads Yes). "Show N.6 again" clears the stored flag through the new
`PreferencesService.clearNotificationsPrePromptShown`, but the pre-prompt cubit remembers in memory
that it showed the sheet, so it comes back at the next sign-in or app start (decision 30).

## R21. Test pushes for device checks

`gcloud` (Maro's signed-in account) sends FCM v1 messages to project `abeer-applyuni-dev` only, to
the dev build's address pasted into a mode-600 scratchpad file, with a payload shaped like R11
(quickstart §Test pushes). Never prod. This tests the app's side; the backend's real payload still
replaces R11's fixture before release.
