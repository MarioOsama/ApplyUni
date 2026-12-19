# Contract: Notifications API (spec 008)

Server: the Abeer System API (`Env.apiBaseUrl`). Envelope `{success, message, data}` is unwrapped in
`core/network/` as for every other endpoint. Captures: [research R1](../research.md),
[api-samples-2026-12-03.json](../api-samples-2026-12-03.json). Fixtures go to
`test/fixtures/api/notifications/` in `test/fixtures/api/core/`'s shape
(`{status, headers, body}`).

## 1. Endpoints

| Constant (`ApiEndpoints`) | Request | Auth | Used for |
| --- | --- | --- | --- |
| `notificationsList` = `/api/Notifications/GetNotifications` | `GET`, no params | bearer | List, badge (FR-001–FR-016) |
| `notificationsRead` = `/api/Notifications/ReadNotification` | `POST ?id={int}`, no body | bearer | Mark one read (FR-008) |
| `authLogin` (existing) | body gains `deviceToken` (string, omitted when null) | public | Push address at sign-in (FR-027) |
| `authLogout` (existing) | body = JSON string: the push address, or `""` | bearer (explicit) | Server may forget the address (FR-029) |

All in CLAUDE.md §15 row 008 (status-only edit, 2026-12-03). No other endpoint is used.

## 2. Replies and mapping

| Case | Reply | Status | App behaviour |
| --- | --- | --- | --- |
| List, none | 200 `data: []` | ✅ captured | N.4; badge none |
| List, items | 200 `data: [ {id, title, content, isRead, type, contentType, value, createdAt} ]` | ✅ captured 2026-12-05 (`list_dev_200`; R2). `createdAt` has no offset (zone: PROVISIONAL, R4); `type`, `contentType`, `value` not read | N.2 |
| List / read, no or dead session | 401, no body | ✅ captured (dev, prod list) | spec 003's expiry flow |
| Read, nonexistent id | 400 `{success:false, message:"Notification not found", data:null}` | ✅ captured | Roll back + N.13 (FR-009); message text not shown |
| Read, own unread | 2xx | ⏳ **PROVISIONAL** (R3) | Row stays read. As built: an empty body or `{success: true}` is done; any other 2xx (`success:false`, a non-envelope) is a `ServerException(200)` and rolls the row back |
| Read, own already read | ? | ⏳ **PROVISIONAL** | Never sent by the app (FR-010) |
| Read, server error / timeout | 5xx / timeout | general rule (001) | Roll back + N.13 |
| Read, offline | — | general rule | Roll back + offline message (FR-009) |
| Login with `deviceToken` | 200, same as without | ✅ captured | — |
| Logout with address body | 302 to website login | ✅ captured | Ignored (fire-and-forget) |

## 3. Fixtures

| File | Source |
| --- | --- |
| `list_empty_200.json` | captured 2026-12-03 |
| `list_no_token_401.json` | captured 2026-12-03 |
| `list_prod_no_token_401.json` | captured 2026-12-03 (prod, read-only) |
| `read_not_found_400.json` | captured 2026-12-03 |
| `read_no_token_401.json` | captured 2026-12-03 |
| `list_provisional_200.json` | **PROVISIONAL** — read + unread, long EN and AR texts, one without time |
| `read_provisional_200.json` | **PROVISIONAL** |
| `../auth/login_device_token_200.json` | captured 2026-12-03 (user fields masked) |
| `../auth/logout_device_token_body_302.json` | captured 2026-12-03 (host replaced) |
| `push_provisional.json` (under `test/fixtures/push/`) | **PROVISIONAL** — FCM `RemoteMessage` map (R11) |

Each PROVISIONAL file has a `"_provisional": "spec 008 R2/R3/R11 — replace with a capture"` key
that the parsing tests ignore, so a search finds them before release.

## 4. Logging (R8, FR-033)

- `Auth/logout` request body: `<hidden>` (bare string; `extra['logBody'] = false`).
- `Auth/login` `deviceToken`: redacted by key (test pinned).
- `GetNotifications` reply: `<n items>`; `ReadNotification` reply: status only. Both requests set
  `RequestExtras.logResponse = 'count'` (`core/network/request_extras.dart`), which prints a count
  for a list (a bare list or the envelope's `data`, also when the reply arrives as text) and nothing
  for anything else (decision 31). The data source passes the flags through the optional `extra`
  argument that `ApiClient.get` and `post` gained.
