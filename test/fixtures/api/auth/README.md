# Auth API fixtures

Real responses from the Abeer System API for spec 003 (sign-in, create account, sign-out),
used by the auth DTO, data source and repository tests (contracts/auth-api.md).

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the headers recorded in the capture, with lower-case names.
- `body`: the captured body, unchanged (one exception below). `null` means no body.

None is provisional: every file is a capture.

## Sources

Both captures are in `specs/003-auth-session/` and were approved by Maro on 2026-10-26.

- `api-samples-2026-10-26.json`, captured 2026-10-26T18:21:00+03:00 with no account and no
  data created.
- `api-samples-2026-10-26-account.json`, captured 2026-10-26T18:49:43+03:00 with the test
  account. Step C1 is the one account created (`student+003@example.com`).
- `api-samples-2026-10-27-password.json`, captured 2026-10-27 to find the server's password
  rules, approved by Maro the same day. Every recorded request was rejected; no password is
  recorded.

| File | Source capture | Request | Case |
|---|---|---|---|
| `login_validation_400.json` | `api-samples-2026-10-26.json` | `POST /api/Auth/login`, body `{}` | 400 problem details, keys `Email`, `Password` |
| `login_invalid_credentials_400.json` | `api-samples-2026-10-26.json` | `POST /api/Auth/login`, unknown email | 400 wrapper "Invalid Email or Password" |
| `create_validation_400.json` | `api-samples-2026-10-26.json` | `POST /api/Auth/create`, body `{}` | 400 problem details, 5 keys |
| `logout_no_token_302.json` | `api-samples-2026-10-26.json` | `POST /api/Auth/logout`, no token | 302 to the website login, no body |
| `login_success_200.json` | `api-samples-2026-10-26-account.json`, step 3 | `POST /api/Auth/login`, test account | 200 wrapper with `token`, `expiration`, `user` |
| `login_wrong_password_400.json` | `api-samples-2026-10-26-account.json`, step 4 | `POST /api/Auth/login`, wrong password | 400 wrapper, the same as an unknown email (SC-009) |
| `logout_with_token_302.json` | `api-samples-2026-10-26-account.json`, step 5 | `POST /api/Auth/logout`, with the step 3 token | 302, the same as without a token |
| `create_email_taken_400.json` | `api-samples-2026-10-26-account.json`, step "1 (= 2)" | `POST /api/Auth/create`, existing email | 400 wrapper "User with this email already exists." |
| `create_success_200.json` | `api-samples-2026-10-26-account.json`, step C1 | `POST /api/Auth/create`, new email | 200 wrapper with `id`, `userName`, `email`, no session |
| `create_password_no_symbol_400.json` | `api-samples-2026-10-27-password.json`, step P-no_symbol | `POST /api/Auth/create`, password with no symbol | 400 wrapper "Passwords must have at least one non alphanumeric character." |
| `create_password_no_digit_400.json` | `api-samples-2026-10-27-password.json`, step P-no_digit | `POST /api/Auth/create`, password with no digit | 400 wrapper "Passwords must have at least one digit ('0'-'9')." |
| `create_password_no_upper_400.json` | `api-samples-2026-10-27-password.json`, step P-no_upper | `POST /api/Auth/create`, password with no upper-case letter | 400 wrapper "Passwords must have at least one uppercase ('A'-'Z')." |
| `create_password_no_lower_400.json` | `api-samples-2026-10-27-password.json`, step P-no_lower | `POST /api/Auth/create`, password with no lower-case letter | 400 wrapper "Passwords must have at least one lowercase ('a'-'z')." |

There is no 429 fixture: ten wrong passwords in a row changed nothing (step 6), so the
"too many attempts" path is tested with a synthetic response.

## Masking

Values were masked at capture time, before the samples were saved:

- The token keeps its real header and claim **names**. Its claim values are fakes: the fixed
  GUID `00000000-0000-0000-0000-000000000001` for the ids, `student` for the name, and a fake
  future `exp` of 4102531200 (2100-01-02T00:00:00Z). The signature is the text `<sig>`.
- Personal fields are fixed fakes: `Test`, `Student`, `student@example.com`, `01000000000`.
- Trace ids are `00-<32 hex>-<16 hex>-00`.

The one change made for the fixtures: in `login_success_200.json`, `data.expiration` is
`2100-01-02T00:00:00Z`, the same instant as the token's `exp` (research R4 found the two match).
The tests then don't depend on the capture date, and the `exp` fallback test reads a real value.
