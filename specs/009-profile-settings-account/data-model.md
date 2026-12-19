# Data model: spec 009

Entities are pure Dart (domain). DTOs are freezed + json_serializable (data) and are parsed from
the fixtures in `contracts/account-api.md`. Items marked **P** are PROVISIONAL until captured
(research R1, G1–G10).

## Session (extended from 003)

| Field | Type | Source | Notes |
| --- | --- | --- | --- |
| `Student.id`, names, `email` | (003) | login reply `user` | unchanged |
| `Student.phoneNumber` | `String?` (E.164) | login reply `user.phoneNumber` | kept since 006; `null` → "—" |
| `Student.hasPassword` | `bool` | login reply `hasPassword` | **new**; a pre-009 session reads `true` (R3) |

Stored in 003's `session_details` (secure storage). It is written at every sign-in variant and
cleared with the session.

## KnownSignInMethods (phone record, R4)

`Map<String fingerprint, Set<SocialProvider>>` in secure storage key `known_sign_in_methods`.
- fingerprint = FNV-1a of the user id (003's `expired_student_marker` helper).
- Add: provider sign-in, create with provider, link, Connect.
- Remove (one account): deletion; own-account password reset (004); link-needed for a provider
  (that provider only).
- Kept across sign-out and expiry; excluded from `clearAll()`.

**SignInMethods** (derived for display): `{password: hasPassword, google, apple}` from the session
plus the record. Shown on PR.1/PR.3 chips and ST.4 rows.

## Provider sign-in

| Entity | Fields |
| --- | --- |
| `ProviderHints` | `firstName?`, `lastName?`, `email?` (memory only) |
| `PendingSocialSignIn` | `provider`, `idToken`, `hints`, `outcome` (needsAccount / needsLink(email)), `returnTo?`, `appleAuthorizationCode?` (memory only, `SocialSignInSession`) |
| `SocialLoginOutcome` (sealed) | `signedIn(Session)` · `needsAccount(ProviderHints)` · `needsLink(String email)` · `refused` · `studentsOnly` |
| `CompleteAccountOutcome` (sealed) | `created(Session)` · `phoneTaken` · `emailTaken` · `alreadyRegistered` |
| `LinkOutcome` (sealed) | `signedIn(Session)` · `wrongPassword` · `linkedElsewhere` · `alreadyLinked` (the server answers a repeated link with `LoggedIn`, so `alreadyLinked` comes only from a Connect reply that says so; research R2, G7) |

Failures (network, timeout, 5xx, validation) stay the core `Failure`s.

### State transitions (SocialSignInCubit)

```text
idle ──tap──▶ providerSheet ──cancelled──▶ idle (nothing shown)
                     │ failed ─────────────▶ error(A.21 / A.22) ──▶ idle
                     ▼ token
                 sending ──signedIn──▶ done(returnTo)
                     │──needsAccount──▶ pending → /complete-account
                     │──needsLink─────▶ pending → /link-account
                     └──refused/studentsOnly/Failure──▶ error + SocialAuthService.signOut()
```

Every exit from the flow (done, error, Cancel, back) calls `signOut()` and clears the pending
sign-in.

## Requests (DTOs, data layer)

| DTO | JSON | Notes |
| --- | --- | --- |
| `SocialLoginRequestModel` | `{idToken, deviceToken?}` | |
| `SocialLinkRequestModel` | `{idToken, password, email?, deviceToken?}` | `email` from A.23, and from A.19 when the account's email differs from the provider's or the provider shared none (P5-3) |
| `CreateAccountRequestModel` (003, extended) | + `idToken?`; `password` optional | password **xor** idToken |
| `RemoveAccountRequestModel` | `{password}` or `{idToken}` | exactly one key |
| `ContactRequestModel` | `{name, phone, message}` | |
| `SocialLoginResponseModel` **C** (T011) | `{status, provider, email?, firstName?, lastName?, login?}` | `status` case-insensitive; unknown → refused |
| `LoginResponseModel` (003, extended) | + `hasPassword` | **C** `auth/login_has_password_200.json` |

## Forms (FormzInput)

| Input | Rule | Used by |
| --- | --- | --- |
| `NameInput` (`features/auth/presentation/bloc/`), `PhoneInput`/`PhoneValue` (`core/utils/phone_input.dart`) | 003's | Complete your account, contact |
| `EmailInput` | 003's | A.18 (provider shared no email, FR-017), A.23 |
| `RequiredPasswordInput` | 003's login rule | Link account, Connect, AD.3, A.23 |
| `ContactName` (**new**) | trimmed 1–100 | Contact |
| `ContactMessage` (**new**) | trimmed 1–500, counter | Contact |

## Settings and contact data

| Entity | Fields | Source |
| --- | --- | --- |
| `AppContacts` (`core/config/app_contacts.dart`) | `whatsApp: List<ContactPoint>`, `phones: List<ContactPoint>`, `supportEmail`, store ids | committed config (Maro: "Committed config class"; R12) |
| `ContactPoint` | `countryCode` (ISO, name from 003's CLDR asset), `e164` | |
| `AppVersion` | `version`, `build` | package_info_plus (R14) |
| store ids (in `AppContacts`) | `appStoreId`, Play package | Rate hidden while the running platform's id is empty (FR-049, R14) |
| `NotificationStatus` | `on` / `off` | 008's permission use case (FR-046) |

## Account deletion

`DeleteAccountProof` (sealed): `password(String)` · `provider(SocialProvider, idToken, appleCode?)`
· `passwordAndApple(String password, appleCode)` (AD.5b).

`DeleteAccountOutcome`: `deleted` · `wrongPassword` · `wrongAccount` **P**. Failures are the core
`Failure`s (AD.7).

Order: see research R10.
