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

## Redactions

None needed. The replies hold no personal data. The request (name, phone, message) is not kept here.
