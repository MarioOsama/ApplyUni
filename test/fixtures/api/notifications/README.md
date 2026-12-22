# Notifications API fixtures

Responses from the Abeer System API **dev server** for spec 008 (notifications): the list
(`GET /api/Notifications/GetNotifications`) and mark as read (`POST /api/Notifications/ReadNotification?id=`)
(`specs/008-notifications/contracts/notifications-api.md` §3, research R1, R2, R3). The notifications
DTO, data source, repository and store tests parse and replay them.

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the headers recorded in the capture, with lower-case names (`{}` when none).
- `body`: the captured body, unchanged. `null` means no body.

## Source

Captured on 2026-12-03 on the dev server (no host is kept here) with throwaway student #31 (Maro
approved it for spec 008's checks; its email is masked and no
credential is kept). One call went to prod, without a session (`list_prod_no_token_401.json`).
The capture log is `specs/008-notifications/api-samples-2026-12-03.json`; the raw replies stay
outside the repo in `~/Projects/apply_uni/api-captures/2026-12-03/dev-notif/raw/`.

## Redactions

The notification replies hold no personal data, so nothing in the five files captured on 2026-12-03 was changed:
they are the captured status, headers and body. Tokens, the throwaway's name, email, phone and id,
and the server's host are in no file here. (The auth fixtures captured the same day are masked as
described in `test/fixtures/api/auth/README.md`.)

## The 2026-12-05 capture

`list_dev_200.json` was captured on 2026-12-05 from the dev app's own traffic on Maro's own dev
account, with his approval (not a test account). It is masked: each item's `content` is replaced
by a 19-character placeholder, the `value` GUIDs are zero GUIDs, and the titles are kept (they are
test text, "Welcome test"). No host and no token are in it. The `createdAt` values are as sent.

## The 2026-12-22 capture (prod)

`prod_list_200.json` and `prod_read_200.json` were captured on **prod** on 2026-12-22 with the
"ApplyUni Review" demo account (spec 010, T013/T014). The raw replies stay outside the repo in
`~/Projects/apply_uni/api-captures/2026-12-22/prod/raw/`. The list is masked: the title carries
the account's first name, so it is "Welcome Test"; `value` (the account's id) is the zero GUID;
`id`, `content`, `type`, `contentType`, `isRead` and `createdAt` are as sent. The same list was read
again after the uploads and the mark-read set-up and was identical (no capture is kept for it:
neither the upload nor the saved programmes create a notification on prod).

## Files

| File | Capture name | Case |
|---|---|---|
| `list_empty_200.json` | `list_empty` | a student with no notification: 200 `{success: true, message: "", data: []}` |
| `list_dev_200.json` | (2026-12-05, see above) | a real list of two items (ids 2 and 1, both read): `{id, title, content, isRead, type, contentType, value, createdAt}`; `createdAt` has no offset and 7 or 5 fraction digits |
| `list_no_token_401.json` | `list_no_token` | dev, no session: 401, no headers, no body |
| `list_prod_no_token_401.json` | `prod_list_no_token` | prod, no session: 401, no body (the endpoint exists on prod) |
| `prod_list_200.json` | `GET /api/Notifications/GetNotifications` (prod, `A16`, 2026-12-22) | captured on prod 2026-12-22 with a new demo account after its first sign-in: one unread "Welcome" item (`type` 1, `contentType` 6) with the dev keys; masked (see below); `createdAt` has no offset and six fraction digits |
| `prod_read_200.json` | `POST /api/Notifications/ReadNotification?id=` (prod, `B12`, 2026-12-22) | captured on prod 2026-12-22: 200 `{success: true, message: "", data: true}`; replaces the hand-made `read_provisional_200.json`'s reading (`data: null`) |
| `read_not_found_400.json` | `read_nonexistent` | `ReadNotification?id=999999` with a session: 400 `{success: false, message: "Notification not found", data: null}` |
| `read_no_token_401.json` | `read_no_token` | `ReadNotification` with no session: 401, no body |

## PROVISIONAL

The item shape is no longer provisional (`list_dev_200.json`). Still open: the time zone of
`createdAt` (research R4) and the meaning of `type`, `contentType` and `value` (not read). The
successful mark-as-read reply was never captured: `read_provisional_200.json` is hand-made, follows
research R3 and carries a top-level `_provisional` key. Task T059 replaces it once an own
notification can be marked read. Never ship a DTO built only from it to the stores.

`list_provisional_200.json` is kept as the hand-made **edge-case** fixture: its item keys are the
real names (`content`, `createdAt`), but the items are invented (its `_provisional` note says so).

| File | Why | Case |
|---|---|---|
| `list_provisional_200.json` | Edge cases for the parser (hand-made) | five valid items (ids 101 to 105: 2 unread, 3 read) with a 400-character English text (101), a 400-character Arabic text (103), no `createdAt` (105), an offset `+02:00` (101 and 103) and no offset (102, 104); plus two to be skipped: id 106 with a blank title and text, and an item with no `id` |
| `read_provisional_200.json` | R3: the success reply of `ReadNotification` is assumed to be the usual envelope | 200 `{success: true, message: "", data: null}` |

All the invented wording holds no real person's data.
