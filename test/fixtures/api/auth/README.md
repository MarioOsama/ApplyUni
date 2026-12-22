# Auth API fixtures

Real responses from the Abeer System API for spec 003 (sign-in, create account, sign-out),
used by the auth DTO, data source and repository tests (contracts/auth-api.md), and for spec 004
(password recovery and change password), below.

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

## Password recovery and change password (spec 004)

Captured on 2026-10-28 with the recovery account Maro created for spec 004 (`RecoveryEmail` in
`env/capture.json`). Every request that created the account, sent an email or changed a password
was approved by him, except one change to the same password (`change_same_as_current`), which
changed nothing and has no fixture. Source: `specs/004-password-recovery/api-samples-2026-10-28.json`, masked
the same way as above, with no code, password or token in it. None is provisional
(`specs/004-password-recovery/contracts/recovery-api.md`).

| File | Source step | Request | Case |
|---|---|---|---|
| `forgot_success_200.json` | `forgot_success_first` | `POST /api/Auth/forgot-password`, registered email | 200 wrapper, `data: true`, neutral message |
| `forgot_unknown_email_200.json` | `forgot_unknown_email` | the same, email with no account | the same 200 reply |
| `forgot_too_soon_400.json` | `forgot_repeat_immediate` | the same email again at once | 400 wrapper "Please wait 60 seconds before requesting a new code." |
| `forgot_validation_400.json` | `forgot_validation` | body `{}` | 400 problem details, `Email` |
| `verify_success_200.json` | `verify_success` | `POST /api/Auth/verify-otp`, the emailed code | 200 wrapper "Code verified" |
| `verify_invalid_code_400.json` | `verify_wrong_code` | a wrong code | 400 wrapper "Invalid or expired code" |
| `verify_expired_code_400.json` | `verify_after_reset` | a code already used by a reset | 400 wrapper "Code has expired. Please request a new code." |
| `verify_too_many_attempts_400.json` | `verify_wrong_4_of_5` | the check after five or six wrong codes | 400 wrapper "Too many attempts. Please request a new code." |
| `verify_validation_400.json` | `verify_validation` | body `{}` | 400 problem details, `Email`, `Otp` |
| `reset_success_200.json` | `reset_success` | `POST /api/Auth/reset-password`, the code just checked | 200 wrapper "Password has been reset successfully" |
| `reset_invalid_code_400.json` | `reset_unknown_email` | email with no account | 400 wrapper "Invalid or expired code" |
| `reset_expired_code_400.json` | `reset_second_success` | a code killed by the lockout | 400 wrapper "Code has expired…" |
| `reset_weak_password_400.json` | `reset_weak_password` | new password "abc" | 400 wrapper, Identity rule messages joined with ` \| ` |
| `reset_validation_400.json` | `reset_validation` | body `{}` | 400 problem details, 4 keys |
| `change_success_200.json` | `change_success` | `POST /api/Auth/change-password` | 200 wrapper "Password changed successfully" |
| `change_wrong_current_400.json` | `change_wrong_current` | wrong current password | 400 wrapper "Incorrect password." (not a 401) |
| `change_weak_password_400.json` | `change_weak_password` | new password "abc" | 400 wrapper, joined rule messages |
| `change_confirm_mismatch_400.json` | `change_confirm_mismatch` | confirmation differs | 400 problem details, `ConfirmPassword` |
| `change_validation_400.json` | `change_validation` | body `{}` with a token | 400 problem details, 3 keys |
| `change_no_token_401.json` | `change_no_token` | body `{}` without a token | 401, no body |

Every file above is parsed by `test/features/auth/data/datasources/auth_remote_data_source_test.dart`
and mapped by `auth_repository_recovery_test.dart` or `auth_repository_change_test.dart` (checked
2026-10-29). The pages, the flow tests and the log check read them too, through
`AuthApiHarness`.

Not captured, so not here (plan, "replies not captured"): reset-password after too many wrong
codes, and a code past its 10 minutes. The repository reads both by their text, and anything it
doesn't recognise as the wrong-code message.

## Sign-in with a device token, and sign-out with a body (spec 008)

Captured on 2026-12-03 on the dev server with throwaway student #31
(`specs/008-notifications/api-samples-2026-12-03.json`; spec 008 research R1 and the contract's §3).
Masked like the files above: `login_device_token_200.json` has the same fake token, the same
`expiration` (`2100-01-02T00:00:00Z`) and the same fake user as `login_success_200.json`, and the
sign-out's `location` host is `https://dev.example`. None is provisional.

| File | Source step | Request | Case |
|---|---|---|---|
| `login_device_token_200.json` | `login_device_token` | `POST /api/Auth/login` with `deviceToken` `devcheck-dummy-device-token-008` (a dummy, not a real push address) | 200, the same envelope as without the field: the server accepts `deviceToken` and answers nothing about it |
| `logout_device_token_body_302.json` | `logout_device_token_body` | `POST /api/Auth/logout` with a session; the body was the JSON string `"devcheck-dummy-device-token-008"` | 302 to the website login, no body: the same as sign-out without a body, so a body does not change the answer |

## Sign-in reply with `hasPassword` (spec 009)

Captured on 2026-12-08 on the dev server with throwaway student S1, a password account (W1, approved
by Maro; S1 was deleted afterwards in W4). See `specs/009-profile-settings-account/research.md`, R1
and R3. It is masked like the files above:

- a fake token whose `exp` claim matches the captured `expiration`;
- user id `00000000-0000-0000-0000-000000000009`;
- `student@example.com`;
- `+201000000000`.

| File | Request | Case |
|---|---|---|
| `login_has_password_200.json` | `POST /api/Auth/login` with `deviceToken` | 200, the 003 envelope plus `data.hasPassword: true` next to `token`, `expiration` and `user` |

## Sign-out answers 200 now (spec 009, research R1 G10)

Captured on 2026-12-09 at 19:18 UTC on the dev server, with Google throwaway A's session and the
body `""` (no push address), without following redirects.

| File | Request | Case |
|---|---|---|
| `logout_success_200.json` | `POST /api/Auth/logout` with a session, body `""` | **200** `{success:true, message:"Logout successfully", data:true}`, no `location`. Dev no longer answers 302 (the `*_302.json` files above are older replies). |

## Captured on prod (spec 010, T013/T014)

Captured on **prod** on 2026-12-22 with the "ApplyUni Review" demo account (raw replies outside the
repo in `~/Projects/apply_uni/api-captures/2026-12-22/prod/raw/`; the demo password and token are
not kept). Masked like the files above: `student@example.com`, the zero GUID
`00000000-0000-0000-0000-000000000000` for the user id, "Test" "Student", `+201000000000`, and a fake
token whose `exp` claim matches the captured `expiration`.

| File | Request | Case |
|---|---|---|
| `prod_create_success_200.json` | `POST /api/Auth/create` (prod, `B1`) | 200 wrapper with `id`, `userName`, `email`, no session; the same shape as dev's `create_success_200.json` |
| `prod_login_success_200.json` | `POST /api/Auth/login` (prod, `B2`, no `deviceToken`) | 200: `token`, `expiration` (`+02:00`, seven days later), `user` (`id`, `role` "Client", `firstName`, `lastName`, `phoneNumber`, `email`, `referralCode` null) and `hasPassword` true; the same shape as dev's `login_has_password_200.json` |
| `prod_logout_200.json` | `POST /api/Auth/logout` (prod, `B16`, a placeholder body) | 200 `{success:true, message:"Logout successfully", data:true}`, the same as dev's `logout_success_200.json` |
