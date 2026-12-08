# Provider sign-in API fixtures (spec 009)

These are replies from the Abeer System API **dev server** for `POST /api/Auth/social-login` and
`POST /api/Auth/social-link` (`specs/009-profile-settings-account/contracts/account-api.md`,
research R1, R2).

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the recorded headers, with lower-case names (`{}` when none).
- `body`: the captured body. `null` means no body.

## Source

Captured on 2026-12-08 on the dev server (no host is kept here), without a session and with a fake
ID token. These calls create nothing.

The replies that need a real Firebase ID token (signed in, registration needed, link needed, link
results) are not captured yet. They are research R1's G1–G7, captured once Google is enabled on the
dev Firebase project. Until then those DTOs are **PROVISIONAL**.

## Redactions

None needed. These replies hold no personal data, and no token is in any file.
