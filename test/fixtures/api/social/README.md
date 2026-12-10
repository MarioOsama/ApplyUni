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

### With a real Google token (2026-12-09, T011)

Captured on 2026-12-09 from 19:17 to 19:19 UTC on the dev server, with a real Firebase ID token from
the dev project's Google sign-in (T010's action, checked against Google's keys before sending). The
dev project's account linking was "one account per email" (research R8), so the token carried the
email. Throwaway account A (G2) and password throwaway S2 were deleted at the end (G9, and S2 with
its password).

| File | Research R1 | Request | Reply |
| --- | --- | --- | --- |
| `social_login_registration_required_200.json` | G1 | `social-login`, new Google user | 200, `status: "RegistrationRequired"`, `provider`, `email`, `firstName`, `lastName`; `login: null`. Nothing created |
| `create_with_token_phone_taken_400.json` | G4 | `create` with `idToken` and a phone another account uses | 400 "User with this phone number already exists." |
| `create_with_token_logged_in_200.json` | G2 | `create` with `idToken`, no password | 200, `status: "LoggedIn"`, `login` as 003's login reply with `hasPassword: false`; top-level `email`, `firstName`, `lastName` are `null` |
| `social_login_logged_in_200.json` | G3 | `social-login`, returning user | 200, `status: "LoggedIn"` (same shape as G2) |
| `social_login_after_remove_200.json` | G9 | `social-login` after the account was deleted with a token | 200 `RegistrationRequired` again: the deletion removed the provider link too |
| `social_login_link_required_200.json` | G5 | `social-login` when a password account has the token's email | 200, `status: "LinkRequired"`, `email`, `firstName`, `lastName`; `login: null` |
| `social_link_wrong_password_400.json` | G6 | `social-link`, wrong password | 400 "Invalid Email or Password" |
| `social_link_logged_in_200.json` | G6 | `social-link`, right password | 200 `LoggedIn`, `hasPassword: true` |
| `social_link_already_linked_200.json` | G7 | `social-link` again, already linked to this account | 200 `LoggedIn` (no error: linking again just signs in) |
| `social_link_other_email_400.json` | G8 | `social-link` with an `email` that differs from the token's (no account has it) | 400 "Invalid Email or Password" |

Connect (Connected accounts, ST.5) sends the same request **with the session's bearer token**.
That variant is **PROVISIONAL (spec 009 R2, Connect with a session)**: no reply with a bearer is
captured, and the app reads it with the mapping of the files above. Its tests pin that mapping, not
a fixture (`social_auth_repository_impl_test.dart`, group `connect`).

Seen on the device but not saved (2026-12-10, with a bearer): "linked to another user" is a 400
whose message has "already linked" and "another" (the app read it as ST.7; quickstart Phase 12
checkpoint). Not captured: its exact body (stays PROVISIONAL), the
"students only" refusal and every Apple reply (research R1).

## Redactions

The 2026-12-08 replies hold no personal data. In the 2026-12-09 ones every personal value is
replaced, keeping the shape: `email` and `userName` → `student@example.com`, `firstName` → `Test`,
`lastName` → `Student`, `phoneNumber` → `+201000000000`, `user.id` → a zero UUID, and the session
`token` → 003's fake JWT (`auth/login_has_password_200.json`). Status values, messages, nulls and
`expiration` are as captured. No Firebase ID token is in any file.
