# Data Model: Notifications (in-app list + push)

**Spec**: [spec.md](spec.md) · **Research**: [research.md](research.md) · **Date**: 2026-12-03

Pure Dart in `features/notifications/domain/` unless noted. Nothing here is written to disk except
the three preference flags in §6. Fields marked **P** are PROVISIONAL (research R2, R11).

## 1. AppNotification (entity)

| Field | Type | Rules |
| --- | --- | --- |
| `id` | `int` | **P** name; required, positive; the key for mark-read and highlight |
| `title` | `String` | **P**; may be empty; shown as sent (FR-006) |
| `body` | `String` | **P**; may be empty; shown in full |
| `sentAt` | `DateTime?` | **P**; local time after R4's conversion; null → no time, sorts last |
| `isRead` | `bool` | **P**; unknown → `false` |

Equatable on all fields. `toString()` prints the id and read flag only (title and body are
personal content, FR-033). An item with an empty title **and** an empty body is never built (the
DTO skips it).

**Ordering** (FR-002): `unread` group then `read` group; inside each, `sentAt` descending (nulls
last), then `id` descending.

## 2. NotificationsSnapshot (store state)

| Field | Type | Meaning |
| --- | --- | --- |
| `items` | `List<AppNotification>?` | Last loaded list, server order kept; null = never loaded this session |
| `pendingReads` | `Set<int>` | Ids marked read optimistically, request in flight |
| `status` | `idle / loading / failure` | Of the last `refresh()` |
| `failure` | `Failure?` | When `status == failure` (offline → `NetworkFailure`) |
| `loadedAt` | `DateTime?` | For the 30 s throttle (R9) |

Derived: `unreadCount` = items not read and not in `pendingReads` (null when `items` is null).

**Transitions**

```text
idle(null) --refresh--> loading --ok--> idle(items) --refresh--> loading ...
                               \--error--> failure(keeps previous items, if any)
markRead(id): pendingReads += id → ok: item.isRead = true, pendingReads -= id
                                 → error: pendingReads -= id (rollback; item unchanged)
signedOut / sessionExpired: → idle(null), pendingReads = {}
```

## 3. Cubit states (presentation, `freezed`)

### NotificationsListState

| Field | Type | Notes |
| --- | --- | --- |
| `view` | `loading / content / empty / error / offline` | N.10 / N.2 / N.4 / N.11 / N.12 |
| `newItems`, `earlierItems` | `List<AppNotification>` | Grouping frozen at load (FR-011): a row read during the visit stays in `newItems` with its read look |
| `readDuringVisit` | `Set<int>` | Rows shown read in place |
| `highlightId` | `int?` | Outlined row (N.3); set only if the id is in the loaded list (FR-026a) |
| `notificationsOff` | `bool` | N.7's banner |
| `message` | `none / markReadFailed(id) / markReadOffline(id)` | N.13 snackbar with Retry; one-shot |
| `refreshing` | `bool` | Pull to refresh in progress |

**Highlight flow** (FR-025): `open(highlight: id)` → forced load → id found? outline + markRead :
forced reload once → found? outline + markRead : no outline.

### UnreadBadgeState

`int? count` — null or 0 → no badge; the formatter prints `1`–`9`, `9+` (FR-013).

### PrePromptState

`hidden / shown` — `shown` once, when every FR-018 condition holds; any answer sets the flag.

## 4. PushMessage (entity)

| Field | Type | Notes |
| --- | --- | --- |
| `notificationId` | `int?` | **P**: `data.notificationId` parsed; invalid → null |
| `title` | `String?` | From the `notification` block, for N.8 only |
| `body` | `String?` | Same |

`toString()` prints `hasId` only. Never stored, never logged.

`PushTapIntent` = `{int? notificationId}`: what a tap (system or N.8) asks the router to open.

## 5. NotificationPermission (entity)

`granted` · `notDetermined` (can ask) · `deniedCanAsk` (Android rationale) · `deniedSettingsOnly` ·
`notRequired` (Android < 13 reports granted: treated as `granted`). N.6 needs anything but
`granted`; N.7 shows for the denied/not-determined values.

## 6. Preference flags (`PreferencesService`, non-sensitive)

| Key | Type | Set | Cleared |
| --- | --- | --- | --- |
| `notifications.prePromptShown` | bool | N.6 shown (any answer) | never (per installation; reinstall resets) |
| `notifications.askedBefore` | bool | First system question asked (Android rule, R15) | never |
| `notifications.addressInUse` | bool | Address sent with a successful sign-in | Cancel succeeded (R7) |

None holds personal data (CLAUDE.md §7): the push address itself is never written by the app.

## 7. DTOs (data layer)

| DTO | Source | Status |
| --- | --- | --- |
| `NotificationModel` → `AppNotification` | `GET Notifications/GetNotifications` item | **PROVISIONAL** (R2) |
| list envelope `data: [...]` | same | captured (`list_empty_200`) |
| mark-read reply | `POST ReadNotification` | success **PROVISIONAL** (R3); 400 not-found captured |
| `PushMessage` mapping | FCM `RemoteMessage` | **PROVISIONAL** (R11) |
| `LoginRequestModel.deviceToken` | `Auth/login` | captured (field accepted) |
