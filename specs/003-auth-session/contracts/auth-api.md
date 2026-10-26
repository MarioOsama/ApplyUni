# Contract: Auth API use and fixtures

**Research**: R1–R5 · Base URL from `Env` (both flavors point at **production**).

## Endpoints used by 003

| Endpoint | Auth | Request (Swagger) | Used for |
|---|---|---|---|
| `POST /api/Auth/login` | public | `LoginRequest {email, password, deviceToken?}` | Sign in; the follow-up sign-in after create (R3) |
| `POST /api/Auth/create` | public | `AddUserExternalDto {email, userName, firstName, lastName, password, phoneNumber?, userType}`, no extra keys | Create account, `userType: 2` |
| `POST /api/Auth/logout` | bearer (explicit) | JSON string; `""` in 003 (spec 009 decides if it is the device token) | Sign out, fire-and-forget |

No other endpoint. `GET Universities` was called once without a session to check guest access
(401, recorded in CLAUDE.md §15); 003 doesn't call it.

## Responses and how the app reads them

| Scenario | Reply | Status | App result |
|---|---|---|---|
| Login, empty body | 400 problem details `Email`, `Password` | ✅ captured | `ValidationFailure` (not reachable from the form) |
| Login, unknown email | 400 `{success:false, message:"Invalid Email or Password", data:null}` | ✅ captured | `InvalidCredentials` |
| Login, wrong password (real account) | identical to the row above | ✅ captured | `InvalidCredentials` (SC-009 holds) |
| Login, success | 200 `{success:true, message:"", data:{token, expiration, user:{id, role, firstName, lastName, phoneNumber, email, referralCode}}}` | ✅ captured | `SignedIn(session)`; token lasts 7 days |
| Login, after repeated failures | nothing changes: 10 identical 400s, then the right password works | ✅ probed | `TooManyAttempts` only for a 429 (no fixture) |
| Create, empty body | 400 problem details (5 keys) | ✅ captured | `ValidationFailure` mapped to fields |
| Create, success | 200 `{success:true, message:"", data:{id, userName, email}}`, no session | ✅ captured | `AccountCreated` after the follow-up sign-in (R3) |
| Create, email already used | 400 `{success:false, message:"User with this email already exists.", data:null}` | ✅ captured | `EmailAlreadyUsed` (message check, R2) |
| Create, phone already used | not seen: the same number in another form was accepted | ❔ unknown | any other 400 wrapper → general create error (R2); no fixture |
| Logout, no token | 302 to `/Identity/Account/Login…` | ✅ captured | ignored |
| Logout, with token | 302 to the website login, same as without a token | ✅ captured | ignored; the token is not revoked on the server (R5) |
| Any non-public, expired token | 401, empty body, `WWW-Authenticate: Bearer` | ✅ (`Universities`, no token) | session expired (network-changes §1) |

✅ captured · ❔ not seen on the server.

## Capture procedure (first data-layer task)

**Run 2026-10-26.** Step 1 found that the supplied email already had an account (nothing was
created), which made it the step 2 capture. Steps 3–6 ran as written: 10 wrong passwords in all,
no lockout, and the account still signs in. Masked results:
[api-samples-2026-10-26-account.json](../api-samples-2026-10-26-account.json). Step 1 then
ran with `student+003@example.com`, the one account created (approved 2026-10-26). Nothing is
left to capture.

Preconditions: Maro has created `env/capture.json` (gitignored, never committed, never printed):

```json
{ "baseUrl": "https://system.abeereducation.com",
  "email": "<test address Maro owns>", "password": "<6–100 chars>",
  "firstName": "Test", "lastName": "Student", "phone": "+20…" }
```

Order (stops at the first unexpected reply and reports it to Maro):

1. `create` with the test data → the **only** request that creates data (approved 2026-10-26).
2. `create` again with the same email → "email already used".
3. `login` with the test account → success (token).
4. `login` with the right email and a wrong password → wrong credentials.
5. `logout` with the token from 3 → logout reply.
6. Lockout probe: up to 10 wrong passwords on the test account, one every 2 s, stopping at the
   first reply that differs from 4 (approved 2026-10-26, test account only). Then one correct
   sign-in to check the account still works; if it's locked, report and wait.

Every captured body is masked before saving: token signature → `"<sig>"`, personal claims and
fields → fixed fakes (`Test`, `Student`, `student@example.com`, `+201000000000`), ids → a fixed
GUID, trace ids → `00-<32 hex>-<16 hex>-00`. The token keeps its real header and claim **names**
and a fake future `exp` so the decode test is realistic.

## Fixtures (`test/fixtures/api/auth/`, `{status, headers, body}`)

| File | Source |
|---|---|
| `login_validation_400.json` | captured 2026-10-26 |
| `login_invalid_credentials_400.json` | captured 2026-10-26 |
| `create_validation_400.json` | captured 2026-10-26 |
| `logout_no_token_302.json` | captured 2026-10-26 |
| `login_success_200.json` | captured 2026-10-26 (token values faked, signature removed) |
| `login_wrong_password_400.json` | captured 2026-10-26 |
| `login_too_many_attempts_429.json` | not created: no lockout exists. The 429 path is tested with a synthetic response, not a fixture |
| `create_success_200.json` | captured 2026-10-26 |
| `create_email_taken_400.json` | captured 2026-10-26 |
| `logout_with_token_302.json` | captured 2026-10-26 |

Each provisional fixture has `"_provisional": "TODO(003): replace with a capture"` at the top
level, and its DTO a matching `// PROVISIONAL` TODO. The PR lists every file that still has it
as a release blocker; spec 011 checks none remain.
