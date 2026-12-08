# Contract: Push, routing, slots and auth changes (spec 008)

See [research](../research.md) R7, R9–R17 for the reasons.

## 1. Push payload (PROVISIONAL, R11)

What the app reads from an FCM message (backend note 2026-12-01 §4):

```json
{
  "notification": { "title": "<string>", "body": "<string>" },
  "data": { "notificationId": "<int as string>" }
}
```

- `notification.*` → N.8's text (and the OS's banner in the background).
- `data.notificationId` → highlight + mark read (FR-025); missing/invalid → no highlight.
- Any other `data` key is ignored (opening other screens is out of scope).

## 2. Routes

| Path | Who | Page |
| --- | --- | --- |
| `/notifications` | guest | G.6 (spec 005; `NotificationsGuestPage`, `app/router/notifications_guest_page.dart`, renamed from the placeholder) |
| `/notifications` | signed in | `NotificationsPage` (N.2–N.4, N.7, N.10–N.13), replaces N.1 |
| `/notifications?highlight={id}` | signed in | Same, with N.3 for `id` (positive int, else ignored) |

Tap routing (R12): signed in → push on the root navigator (killed: Explore first, then push);
signed out → sign-in with `from=/notifications?highlight={id}` (plus `reason=expired` after an
expiry); guest → G.6 (no highlight; guests receive no pushes, so this only happens with a stale
notification). A tap while the list is already on top opens no second list: the app sends the id
through `PushHighlightChannel` and the open list's cubit runs the highlight flow again. The full
rows, including a new account and a different student after an expiry, are in research R12
(decisions 16–21). "On top" is `GoRouter.topLocation`, not the router's `uri`.

## 3. Slots (app layer → catalogue)

| `CatalogueSlots` member | Type | Filled by | Notes |
| --- | --- | --- | --- |
| `bellBadge` | `Widget Function(BuildContext context, Widget Function(int? count) buildHeader)` | `unreadBellBadge` in `catalogue_slot_builders.dart`: for a signed-in student a `BlocProvider<UnreadBadgeCubit>` + `BlocBuilder`; guest or signed out → `buildHeader(null)`, no cubit | Explore builds its header inside it (`CatalogueSlots.bellBadgeOf`) and `ExploreHeader` passes the count to **`AppAppBar.root`**'s `unreadCount` with `maxCount: 9`; without the slot (tests) the count is null |
| `explorePrompts` | `Widget Function(BuildContext)` | `notificationsPrePrompt` → `NotificationsPrePromptHost`, only for a signed-in student | Placed once in Explore's tree (a zero-size `Positioned` in a `Stack` around the scroll view); shows N.6 (R14) |

Explore had no slots before, so `CatalogueSlotBuilders.wrapExplore(page)` (bell and prompts only)
wraps it in `CatalogueRoutes.explorePage`.

`AppAppBar.root` / `AppBarRoot` gain `unreadCount` and `maxCount` (default 99, as Maro set on
2026-10-26; Explore passes 9 for N.5's "9+"); a count above 0 wins over the `hasUnread` dot.
`AppBarLarge` also has `maxCount`, and both bars use `NavBellButton.counted`. The bell's
screen-reader label reads "{n} unread notifications" (FR-035).

## 4. Shared components (core/widgets)

| Component | Status | Frame |
| --- | --- | --- |
| `AppNotificationRow` | existing (002); gains `highlighted` (a 2 pt Raspberry ring drawn inside the row, `AppStrokes.highlightRing`; no extra height); icon fixed to `AppIcons.bell`, tone plain; title and text in `ContentText` (their own direction, FR-006) | N.2, N.3 |
| `AppPushBanner` | **new**: title (1 line), body (2 lines, left out when empty), app mark, `Dismissible` up, full-width tap; the "now" time is not drawn (decision 2); new tokens `pushBannerSurface`, `AppShadows.pushBanner` (decision 1), `AppRadii.pushBanner`, `AppSizes.pushBannerMark` | N.8 |
| N.7 card | **not `AppBanner`** (decision 24): `NotificationsOffBanner`, feature-private, from `AppBanner.info`'s tokens, `AppIcons.bellOff` and `AppTextLink` "Turn on" (48 tap target); title and text read as one item | N.7 |
| `AppSnackbar` | existing; N.13 with Retry; `showAppSnackbar` now returns its controller so the page can close the note when it leaves | N.13 |
| N.6 sheet | `PrePromptSheet` / `showPrePromptSheet`, built from A.12's sheet parts (handle, blush bubble, header title, body, three lines, primary and text buttons); 72 bubble with a 36 `bellRing` glyph (decision 25); root navigator; pops true/false, null for any other way out | N.6 |
| `AppIcons` | gains `bellOff`, `bellRing`, `fileUp` (Lucide font, no new asset) | N.6, N.7 |
| Empty / error / offline / shimmer | existing | N.4, N.10–N.12 |

## 5. Auth changes (spec 003 contract)

| Where | Change |
| --- | --- |
| `AuthRepositoryImpl.signIn` (also used after create) | `_signInAndSave` gets the address through `PushAddressSource.addressForSignIn(timeout: 3 s)` (domain contract owned by auth, implemented in notifications' data layer; a second `.timeout` guards a misbehaving source); sends `deviceToken` (omitted when null); on 200 with an address → `markAddressInUse()` right after the 200, before the session is saved. The source is optional (`PushAddressSource?`): `auth_dependencies.dart` resolves it if registered, so auth's own tests need none |
| `AuthRepositoryImpl.signOut` | Reads the token, then `PushAddressSource.currentAddress()` **before** clearing (a throwing source reads as none); `clearEverything`; `UserDataCleaner.signedOut()` runs the notifications `UserDataScope` (registered by the app layer): `feed.clear()`, `releaseAddress()` started and not awaited, then the notification area is cleared; then `logout(token, address)` (unawaited, failure logged by type). No token: nothing is sent, the cleaner still runs |
| `AuthRemoteDataSource.logout` | `(String token, String? pushAddress)`; body `jsonEncode(pushAddress ?? '')`; `extra[RequestExtras.logBody] = false` |
| Session expiry | Notifications scope clears the store only (FR-031) |

`PushAddressSource` (auth domain):

```text
Future<String?> addressForSignIn({required Duration timeout})  // R7 sign-in row
Future<void>    markAddressInUse()
String?         currentAddress()                              // memory only
Future<void>    releaseAddress()   // writes "cancel owed", then cancels; never throws, need not be awaited
```

## 6. Native channels

Existing `MainActivity` / `AppDelegate` channel pattern (spec 007's screen privacy).

| Channel method | Platform | Returns |
| --- | --- | --- |
| `canAskAgain` | Android | `shouldShowRequestPermissionRationale(POST_NOTIFICATIONS)` (API 33+; `false` below) |
| `openSettings` | Android | Opens `ACTION_APP_NOTIFICATION_SETTINGS` (+ `EXTRA_APP_PACKAGE`) for this package; falls back to the app's details page, replies an error only if both fail |

As built, these are methods on a second `MethodChannel`, `applyuni/notifications` (007's is
`apply_uni/screen_privacy`), not the names `notifications.canAskAgain` / `notifications.openSettings`
this contract first listed. `AppSettingsOpener` calls them through `canAskNotificationsAgain()` and
`openNotificationSettings()` (failures logged by exception type). iOS uses `app-settings:` through
`AppSettingsOpener` (007) and never asks Kotlin.

## 7. Platform files

| File | Change |
| --- | --- |
| `android/app/src/{dev,prod}/google-services.json` | added (from `~/Projects/apply_uni/firebase-config/`) |
| `android/settings.gradle.kts`, `android/app/build.gradle.kts` | Google services plugin; core-library desugaring |
| `android/app/src/main/AndroidManifest.xml` | default channel id, small icon, colour meta-data |
| `android/app/src/main/res/drawable*/ic_notification.xml` | white vector from the mark |
| `ios/config/{dev,prod}/GoogleService-Info.plist` + Run Script phase | per-configuration copy |
| `ios/Runner/RunnerDebug.entitlements`, `RunnerRelease.entitlements`, `Info.plist` | `aps-environment` (`development` / `production`, set per configuration through `CODE_SIGN_ENTITLEMENTS`); `UIBackgroundModes: remote-notification`. `AppDelegate.swift` untouched |
