# Account deletion API fixtures (spec 009)

These are replies for `POST /api/Auth/remove-account`, plus the sign-in attempt made after a deletion
(`specs/009-profile-settings-account/contracts/account-api.md`, research R1, R10).

Each file has the shape of `test/fixtures/api/core/`:

```json
{ "status": 200, "headers": { "content-type": "application/json; charset=utf-8" }, "body": { } }
```

- `status`: the HTTP status as captured.
- `headers`: only the recorded headers, with lower-case names (`{}` when none).
- `body`: the captured body. `null` means no body.

## Source

Captured on 2026-12-08 on the dev server with throwaway student S1. Maro approved each write: W1
(creating S1 and signing in) and W4 (deleting S1, first with a wrong password, then the right one).
After that, `Auth/login` with S1's credentials answered 400 (`login_after_remove_400.json`).
S1's credentials were shredded after the run. The raw replies stay outside the repo in
`~/Projects/apply_uni/api-captures/2026-12-08/`.

Deletion with a provider token (`{idToken}`) was captured later (below).

## With a Google token (2026-12-09, T011, research R1 G9)

| File | Request | Reply |
| --- | --- | --- |
| `remove_account_with_token_200.json` | `remove-account {idToken}` with the account's session and a 60-second-old Google token | 200 "Account removed successfully", `data: true`, the same as with a password. Google sign-in afterwards answers `RegistrationRequired` (`social/social_login_after_remove_200.json`) |

## With another account's Google token (2026-12-12, research R10, P7-2)

Captured on 2026-12-12 on the dev server by a scripted `remove-account {idToken}` sent with the
session of a Google-only throwaway (the emulator's Gmail, created in the app through A.17) and a fresh
Google token of a second Gmail that has no ApplyUni account (checked against Google's keys, a
different Firebase user). Nothing was deleted. The app's own attempt with the second Gmail then got
the same 400 and showed AD.5's "That isn't the Google account you use here". The throwaway was
deleted in the app afterwards with its own Google token (200).

| File | Request | Reply |
| --- | --- | --- |
| `remove_account_wrong_account_400.json` | `remove-account {idToken}` with a token of another account than the signed-in student's | 400 "Please sign in again to confirm the deletion." |

## Redactions

None needed. These replies carry no personal data (`data: true` / `null`), and no token is in
any file.
