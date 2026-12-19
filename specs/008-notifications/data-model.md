# Data Model: Notifications (in-app list + push)

**Spec**: [spec.md](spec.md) · **Research**: [research.md](research.md) · **Date**: 2026-12-03

Pure Dart in `features/notifications/domain/` unless noted. Nothing here is written to disk except
the preference flags in §6. Fields marked **P** are PROVISIONAL (research R2, R11).

## 1. AppNotification (entity)

| Field | Type | Rules |
| --- | --- | --- |
| `id` | `int` | **P** name; required, positive; the key for mark-read and highlight |
| `title` | `String` | **P**; may be empty; shown as sent (FR-006) |
| `body` | `String` | **P**; may be empty; shown in full |
| `sentAt` | `DateTime?` | **P**; local time after R4's conversion; null → no time, sorts last |
| `isRead` | `bool` | **P**; unknown → `false` |

Equatable on all fields; the const constructor asserts `id > 0`; `copyWith(isRead:)`. `toString()`
prints the id and read flag only (title and body are personal content, FR-033). An item with an empty title **and** an empty body is never built (the
DTO skips it).

**Ordering** (FR-002): `unread` group then `read` group; inside each, `sentAt` descending (nulls
last), then `id` descending (`notification_order.dart`: `unreadFirst`, and `newestFirst` for a
group kept in place, FR-011).

## 2. NotificationsSnapshot (store state)

| Field | Type | Meaning |
| --- | --- | --- |
| `items` | `List<AppNotification>?` | Last loaded list, server order kept; null = never loaded this session |
| `pendingReads` | `Set<int>` | Ids marked read optimistically, request in flight |
| `status` | `idle / loading / failure` | Of the last `refresh()` |
| `failure` | `Failure?` | When `status == failure` (offline → `NetworkFailure`) |
| `loadedAt` | `DateTime?` | For the 30 s throttle (R9) |

Derived: `unreadCount` = items not read and not in `pendingReads` (null when `items` is null).

As built: `status` is `NotificationsLoadStatus {idle, loading, failure}`; the store implements the
domain contract `NotificationsFeed` (`current`, `changes`, `refresh`, the three read methods,
`clear`), so use cases never import the data layer. A failed refresh keeps `items` and `loadedAt`
and sets `failure`; the next refresh clears it. A refresh keeps `pendingReads`. `toString()` prints
counts and the failure's type only.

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
| `readDuringVisit` | `Set<int>` | Rows shown read in place (a tap counts at once, before the server answers) |
| `highlightId` | `int?` | Outlined row (N.3); set only if the id is in the loaded list (FR-026a); survives a pull or a push regroup while the row is in the list |
| `notificationsOff` | `bool` | N.7's banner; read from the phone, not the server, so it belongs to no view and survives every reload |
| `message` | `none / markReadFailed(id) / markReadOffline(id)` | N.13 snackbar with Retry; one-shot (`messageShown()` clears it) |
| `refreshing` | `bool` | Pull to refresh in progress |
| `failure` | `Failure?` | Why the view is `error` or `offline` |

`toString()` prints the view and counts only. The cubit also listens to the store: a snapshot with a
new `loadedAt` (a push, a resume) regroups, keeping rows read this visit in "New" (decision 8); a
pull or an open regroups everything. A failed pull keeps the rows and shows no message (decision 7).

**Highlight flow** (FR-025): `open(highlight: id)` → forced load → id found? outline + markRead :
forced reload once → found? outline + markRead : no outline.

### UnreadBadgeState

`int? count` — null or 0 → no badge; the formatter prints `1`–`9`, `9+` (FR-013).

### PrePromptState

`idle / open / asking` — `open` once, when every FR-018 condition holds; the flag is set when the
sheet **opens**, so any way of closing it counts (decision 26). `asking` is "Turn on notifications"
running (the system question or Settings). `check()` only answers whether it is due.

## 4. PushMessage (entity)

| Field | Type | Notes |
| --- | --- | --- |
| `notificationId` | `int?` | **P**: `data.notificationId` parsed (trimmed ASCII digits, > 0); invalid → null |
| `title` | `String?` | From the `notification` block, for N.8 only |
| `body` | `String?` | Same |

A `hasId` getter; `toString()` prints it only. Never stored, never logged.

`PushTapIntent` = `{int? notificationId}`: what a tap (system or N.8) asks the router to open.

## 5. NotificationPermission (entity)

`granted` · `notDetermined` (can ask) · `deniedCanAsk` (Android: the system will still show its
question) · `deniedSettingsOnly`. There is no `notRequired`: an Android before 13 with notifications
on reports authorized, so it is `granted`. N.6 needs anything but `granted`; N.7 shows for the
other three. The mapping from the plugin's statuses is research R15 (decision 22); a status that
cannot be read is `granted`.

## 6. Preference flags (`PreferencesService`, non-sensitive)

| Key | Type | Set | Cleared |
| --- | --- | --- | --- |
| `notifications.prePromptShown` | bool | N.6 **opens** (decision 26). An unreadable flag counts as shown | never in prod (per installation; reinstall resets); Dev tools' "Show N.6 again" clears it |
| `notifications.askedBefore` | bool | System question about to be asked. **Written, but decides nothing** (R15, decision 22) | never |
| `notifications.addressInUse` | bool | Address sent with a successful sign-in | Cancel succeeded (R7) |
| `notifications.cancelOwed` | bool | A sign-out starts its cancel (before the delete); a sign-in with nothing in use clears a stale one. Never by session expiry | Any successful cancel (R7). *Added during implement, lead's decision* |

All four have key constants in `PreferencesServiceImpl` and read as `false` when a value of the wrong
type is found; writes throw `CacheException` like the other flags. None holds personal data
(CLAUDE.md §7): the push address itself is never written by the app.

## 7. DTOs (data layer)

| DTO | Source | Status |
| --- | --- | --- |
| `NotificationModel` → `AppNotification` | `GET Notifications/GetNotifications` item | **PROVISIONAL** (R2); hand-written parser (`tryParse`, `parseList`), no codegen |
| list envelope `data: [...]` | same | captured (`list_empty_200`) |
| mark-read reply | `POST ReadNotification` | success **PROVISIONAL** (R3); 400 not-found captured |
| `PushMessage` mapping | FCM `RemoteMessage` | **PROVISIONAL** (R11); `pushMessageFromMap`, never throws |
| `LoginRequestModel.deviceToken` | `Auth/login` | captured (field accepted); omitted from the JSON when null (`includeIfNull: false`) |
