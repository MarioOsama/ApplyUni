# Contract: account, provider sign-in and contact requests (spec 009)

Base URL from `Env` (dev server for captures). Every reply uses the envelope of
`core/network/` (`{success, message, data}`) or ASP.NET problem details for field errors. Fixtures
are in `test/fixtures/api/{social,account,contact,auth}/`. **C** = captured 2026-12-08 or 2026-12-09 (real Google token, research R1),
**P** = PROVISIONAL (backend guide only; a release blocker until captured, research R1).

Every request below is sent with `logBody: false` (research R19).

`Auth/create`, `Auth/login`, `Auth/social-login` and `Auth/social-link` wait 60 s for the reply instead of 30 s (Maro, 2026-12-12; plan, Complexity Tracking). The other requests here keep 30 s.

## `POST Auth/social-login` (public)

Request: `{ "idToken": "<fresh Firebase ID token>", "deviceToken": "<push address>|null" }`

| Reply | Status | Body | Outcome | Source |
| --- | --- | --- | --- | --- |
| signed in | 200 | `data: {status:"LoggedIn", provider, login:{token, expiration, user:{…}, hasPassword}, email:null, firstName:null, lastName:null}` | `signedIn` | **C** `social/social_login_logged_in_200.json` (G3) |
| new user | 200 | `data: {status:"RegistrationRequired", provider, login:null, email, firstName, lastName}` (missing → null; `email` needs the token's `email` claim, research R8) | `needsAccount` | **C** `social/social_login_registration_required_200.json` (G1; also after a deletion: `social_login_after_remove_200.json`) |
| email exists | 200 | `data: {status:"LinkRequired", provider, login:null, email, firstName, lastName}` | `needsLink` | **C** `social/social_login_link_required_200.json` (G5) |
| token refused | 400 | wrapper "Social sign-in failed. Please try again." | `refused` | **C** `social/social_login_invalid_token_400.json` |
| not a student | 400 | wrapper "Social sign-in is only available for client accounts." | `studentsOnly` | P (not capturable) |
| empty body | 400 | problem details `IdToken` | `ValidationFailure` | **C** `social/social_login_validation_400.json` |

`login` is read with 003's login parser plus `hasPassword` (research R3).

## `POST Auth/social-link` (public)

Request: `{ idToken, password, email?, deviceToken }` — `email` from A.23, and from A.19 when the
account's email differs from the provider's or the provider shared none (P5-3), only when it differs
from the provider's (backend guide).

| Reply | Status | Outcome | Source |
| --- | --- | --- | --- |
| linked, signed in | 200 `data:{status:"LoggedIn", provider, login:{…, hasPassword:true}, …}` | `signedIn` | **C** `social/social_link_logged_in_200.json` (G6) |
| wrong password | 400 "Invalid Email or Password" | `wrongPassword` | **C** `social/social_link_wrong_password_400.json` (G6) |
| linked to another user | 400 "This social account is already linked to another user." | `linkedElsewhere` | **C** `social/social_link_linked_elsewhere_400.json` (2026-12-10, with a bearer) |
| already linked to this user | **200 `LoggedIn`**, the same as a first link | `signedIn` (FR-043: Connect then shows Connected) | **C** `social/social_link_already_linked_200.json` (G7) |
| `email` (A.23) that no account has | 400 "Invalid Email or Password" | `wrongPassword` | **C** `social/social_link_other_email_400.json` (G8) |
| token refused | 400 "Social sign-in failed. Please try again." | `refused` | **C** `social/social_link_invalid_token_400.json` |
| empty body | 400 problem details `IdToken`, `Password` | `ValidationFailure` | **C** `social/social_link_validation_400.json` |

Connect (ST.5) is sent **with** the session's bearer token; the sign-in variants without.

**Connect with a session (spec 009 R2), partly PROVISIONAL:** the app reads Connect's replies with
the same mapping as the no-bearer variant (rows above), and adds: the body's `email` is the
account's own when it differs from the provider's or none was shared; no `deviceToken` is sent
(this session registered its address at sign-in); a 200 `LoggedIn` for another user id, or a 200
with no `login`, is never saved. Captured on 2026-12-10 (T089, quickstart Phase 15 checkpoint): with
a bearer, a provider account linked to another user gets **400 "This social account is already
linked to another user."** (the fixture above). A 200 with a bearer (ST.6) was seen on the device
(1.1 s, the app showed ST.6) but its body was not saved. Still PROVISIONAL: the 200's body with a
bearer, and how the server answers a provider already linked to **this** account when a bearer is
sent (without one it is a 200 `LoggedIn`, G7).

## `POST Auth/create` with a provider (public)

Request (003's `AddUserExternalDto`): `{ email (provider's, lower-cased), userName (= email),
firstName, lastName, phoneNumber (E.164), userType: 2, idToken, deviceToken }`; **no `password`**.

| Reply | Status | Outcome | Source |
| --- | --- | --- | --- |
| created, signed in | 200 `data:{status:"LoggedIn", provider, login:{…, hasPassword:false}, email:null, firstName:null, lastName:null}` | `created(session)` → A.4 | **C** `social/create_with_token_logged_in_200.json` (G2) |
| phone used | 400 "User with this phone number already exists." | `phoneTaken` | **C** `social/create_with_token_phone_taken_400.json` (G4) |
| email used | 400 "User with this email already exists." | `emailTaken` → Link account | **C** for the password variant (003 `auth/create_email_taken_400.json`) |
| already registered | 400 "This social account is already registered." | `alreadyRegistered` → social-login again | P |
| field errors | 400 problem details | `ValidationFailure` (003's key mapping) | **C** (003) |

## `POST Auth/login` (003, reply extended)

`data.hasPassword` (bool) sits next to `token`, `expiration` and `user` — **C**
`auth/login_has_password_200.json`. No list of sign-in methods.

## `POST Auth/remove-account` (bearer token)

Request: `{ "password": "<…>" }` or `{ "idToken": "<fresh token, < 5 min>" }`.

| Reply | Status | Outcome | Source |
| --- | --- | --- | --- |
| deleted | 200 `{success:true, message:"Account removed successfully", data:true}` | `deleted` | **C** `account/remove_account_success_200.json` |
| wrong password | 400 "Incorrect password." | `wrongPassword` (AD.4) | **C** `account/remove_account_wrong_password_400.json` |
| deleted with a token | 200 `{success:true, message:"Account removed successfully", data:true}` | `deleted` | **C** `account/remove_account_with_token_200.json` (G9); the provider link goes too |
| token of another Google account | 400 "Please sign in again to confirm the deletion." | `wrongAccount` (US4 5a); any 400 to a token proof reads so (`_wrongAccountOfTokenProof`): the text reads like a stale-token refusal, so it isn't matched | **C** `account/remove_account_wrong_account_400.json` (2026-12-12, P7-2) |
| no session | 401, no body | 003's session-expired flow | **C** `account/remove_account_no_session_401.json` |
| afterwards | `login` with the old credentials → 400 "Invalid Email or Password" | — | **C** `account/login_after_remove_400.json` |

## `POST ContactUs/PostContactUs` (bearer token required today)

Request: `{ "name": "<1–100>", "phone": "<E.164>", "message": "<1–500>" }`

| Reply | Status | Outcome | Source |
| --- | --- | --- | --- |
| sent | 200 `{success:true, message:"Message Sent successfully", data:true}` | `sent` (CT.5) | **C** `contact/contact_success_200.json` |
| guest (no token) | **401**, no body | `needsAccount` (CT.9, FR-052a) — never 003's expiry flow | **C** `contact/contact_no_session_401.json` |
| signed-in 401 | 401 | 003's session-expired flow | (core) |
| other | 4xx/5xx/timeout | `failed` (CT.6), text kept | (core) |

## `POST Auth/logout` (008)

Unchanged; after deletion it is **not** sent (research R10). Dev now answers **200** `{success:true, message:"Logout successfully", data:true}` instead of 302 (**C** `auth/logout_success_200.json`, 2026-12-09); the app doesn't wait for the reply.
