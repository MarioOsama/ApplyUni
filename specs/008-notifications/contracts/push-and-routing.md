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
| `/notifications` | guest | G.6 (spec 005, unchanged) |
| `/notifications` | signed in | `NotificationsPage` (N.2–N.4, N.7, N.10–N.13), replaces N.1 |
| `/notifications?highlight={id}` | signed in | Same, with N.3 for `id` (positive int, else ignored) |

Tap routing (R12): signed in → push on the root navigator (killed: Explore first, then push);
signed out → sign-in with `from=/notifications?highlight={id}`; guest → G.6 (no highlight; guests
receive no pushes, so this only happens with a stale notification).

## 3. Slots (app layer → catalogue)

| `CatalogueSlots` member | Type | Filled by | Notes |
| --- | --- | --- | --- |
| `bellBadge` | `Widget Function(BuildContext context, Widget Function(int? count) buildHeader)` | `catalogue_slot_builders.dart`, a `BlocBuilder<UnreadBadgeCubit>` | Explore builds its header inside it and passes the count to `AppBarLarge.unreadCount` with `maxCount: 9`; without the slot (tests) the count is null |
| `explorePrompts` | `Widget Function(BuildContext)` | `NotificationsPrePromptHost` | Placed once in Explore's tree; shows N.6 (R14) |

`AppBarLarge` gains `maxCount` (default 99, as Maro set on 2026-10-26; Explore passes 9 for N.5's
"9+"). The bell's screen-reader label reads "{n} unread notifications" (FR-035).

## 4. Shared components (core/widgets)

| Component | Status | Frame |
| --- | --- | --- |
| `AppNotificationRow` | existing (002); gains `highlighted` (2 pt Raspberry ring, N.3); icon fixed to `AppIcons.bell`, tone info | N.2, N.3 |
| `AppPushBanner` | **new**: title, body (2 lines), app mark, swipe up to dismiss, tap callback | N.8 |
| `AppBanner` | existing; N.7 uses it (icon bell-off, "Turn on" link) | N.7 |
| `AppSnackbar` | existing; N.13 with Retry | N.13 |
| N.6 sheet | built from `AppConfirmSheet`/sheet parts with the icon list (as A.12) | N.6 |
| Empty / error / offline / shimmer | existing | N.4, N.10–N.12 |

## 5. Auth changes (spec 003 contract)

| Where | Change |
| --- | --- |
| `AuthRepositoryImpl.signIn` (also used after create) | Gets the address through `PushAddressSource.addressForSignIn(timeout: 3 s)` (domain contract owned by auth, implemented in notifications' data layer); sends `deviceToken`; on 200 with an address → `markAddressInUse()` |
| `AuthRepositoryImpl.signOut` | Reads `PushAddressSource.currentAddress()` **before** clearing; the notifications `UserDataScope` (registered by the app layer) clears the notification area, the store, and starts `cancelAddress()`; `logout(token, address)` sends the address as body |
| `AuthRemoteDataSource.logout` | `(String token, String? pushAddress)`; body `jsonEncode(pushAddress ?? '')`; `extra['logBody'] = false` |
| Session expiry | Notifications scope clears store only (FR-031) |

`PushAddressSource` (auth domain):

```text
Future<String?> addressForSignIn({required Duration timeout})  // R7 sign-in row
Future<void>    markAddressInUse()
String?         currentAddress()                              // memory only
```

## 6. Native channels

Existing `MainActivity` / `AppDelegate` channel pattern (spec 007's screen privacy).

| Channel method | Platform | Returns |
| --- | --- | --- |
| `notifications.canAskAgain` | Android | `shouldShowRequestPermissionRationale(POST_NOTIFICATIONS)` (API 33+; `false` below) |
| `notifications.openSettings` | Android | Opens `ACTION_APP_NOTIFICATION_SETTINGS` for this package |

iOS uses `app-settings:` through `AppSettingsOpener` (007).

## 7. Platform files

| File | Change |
| --- | --- |
| `android/app/src/{dev,prod}/google-services.json` | added (from `~/Projects/apply_uni/firebase-config/`) |
| `android/settings.gradle.kts`, `android/app/build.gradle.kts` | Google services plugin; core-library desugaring |
| `android/app/src/main/AndroidManifest.xml` | default channel id, small icon, colour meta-data |
| `android/app/src/main/res/drawable*/ic_notification.xml` | white vector from the mark |
| `ios/config/{dev,prod}/GoogleService-Info.plist` + Run Script phase | per-configuration copy |
| `ios/Runner/Runner*.entitlements`, `Info.plist` | `aps-environment`; `UIBackgroundModes: remote-notification` |
