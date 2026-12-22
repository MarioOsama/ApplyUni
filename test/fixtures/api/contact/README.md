# Contact us API fixtures (spec 009)

These are replies for `POST /api/ContactUs/PostContactUs`
(`specs/009-profile-settings-account/contracts/account-api.md`, research R1, R11).

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the recorded headers, with lower-case names (`{}` when none).
- `body`: the captured body. `null` means no body.

## Source

Captured on 2026-12-08 on the dev server:

- **W2**: one test message from throwaway S1, with a session (`contact_success_200.json`). Maro
  approved it and warned Abeer's staff.
- **W3**: the same request with no session (`contact_no_session_401.json`). This is why a guest's
  send leads to CT.9 (FR-052a).

Captured on **prod** on 2026-12-22 (spec 010, B13) with the "ApplyUni Review" demo account: one
short test message, `prod_contact_success_200.json` (200 `{success: true, message: "Message Sent
successfully", data: true}`, the same as dev's).

## Files

| File | Request | Case |
|---|---|---|
| `contact_success_200.json` | `POST /api/ContactUs/PostContactUs` with a session (dev, W2) | 200, `data` true |
| `contact_no_session_401.json` | the same with no session (dev, W3) | 401 |
| `prod_contact_success_200.json` | the same with a session (prod, `B13`, 2026-12-22) | captured on prod 2026-12-22: 200, `data` true, the same as dev's |

## Redactions

None needed. The replies hold no personal data. The request (name, phone, message) is not kept here.
