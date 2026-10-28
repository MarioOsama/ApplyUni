# Data Model: Authentication & Session

**Spec**: [spec.md](spec.md) · **Research**: [research.md](research.md) · **Date**: 2026-10-26

Shapes marked **PROVISIONAL** are built from Swagger or a guess, not from a captured response.
They are release blockers until their fixture exists (CLAUDE.md §5).

---

## 1. Domain entities (`features/auth/domain/entities/`, pure Dart, Equatable)

### `Student`

The signed-in student's identity details (spec "Signed-in student").

| Field | Type | Rule |
|---|---|---|
| `firstName` | `String` | trimmed, 1–50 |
| `lastName` | `String` | trimmed, 1–50 |
| `email` | `String` | trimmed, lower-cased |

The values come from the login reply's `data.user` (captured 2026-10-26), for both sign-in and
the sign-in that follows sign-up. Existing accounts may have names longer than 50 or untrimmed,
so the rules above apply to what the app sends, not to what it reads; read names are only
trimmed. A.4 and A.11 always have the names.

### `Session`

| Field | Type | Rule |
|---|---|---|
| `token` | `String` | the JWT, never logged |
| `userId` | `String` | `data.user.id` (a GUID; same as the `nameidentifier` claim) |
| `expiresAt` | `DateTime?` | `data.expiration` (7 days); the `exp` claim as a fallback; `null` = no expiry known (FR-021) |
| `student` | `Student` | |

`bool isExpiredAt(DateTime now) => expiresAt != null && !now.isBefore(expiresAt!)`.

### Outcomes (sealed)

```text
SignInOutcome        = SignedIn(Session) | InvalidCredentials | TooManyAttempts
CreateAccountOutcome = AccountCreated(Session) | EmailAlreadyUsed | CreatedButSignInFailed(email)
LaunchState          = SignedInAtLaunch(Session) | ExpiredAtLaunch | GuestAtLaunch
                     | SignedOutAtLaunch(onboardingSeen: bool)
```

Transport problems stay core `Failure`s (`NetworkFailure`, `TimeoutFailure`, `ServerFailure`,
`ValidationFailure`, `UnknownFailure`); see R2.

### Params

- `SignInParams(email, password)`: `email` already normalised; `password` as typed.
  `deviceToken` is **not** a field yet: spec 009 adds it (FR-015). The DTO already has the
  nullable `deviceToken` and sends `null`.
- `CreateAccountParams(firstName, lastName, email, phoneE164, password)`.

### `SignInAttempts`

| Field | Type | Rule |
|---|---|---|
| `failures` | `int` | 0–4; consecutive wrong-credential replies on this device |
| `waitUntil` | `DateTime?` | set when `failures` reaches 5, then `failures` → 0 |

`Duration remaining(DateTime now)`; `bool isWaiting(now)`. Limits are constants in the domain:
`maxFailures = 5`, `wait = 30 s` (FR-044).

## 2. Contracts in `domain/repositories/`

```text
AuthRepository
  Future<Either<Failure, SignInOutcome>>        signIn(SignInParams)
  Future<Either<Failure, CreateAccountOutcome>> createAccount(CreateAccountParams)
  Future<void>                                  signOut()            // never fails (FR-024)
  Future<LaunchState>                           restoreSession()     // never fails
  Future<void>                                  expireSession()      // clears data, keeps marker
  Stream<void>                                  sessionExpired       // 001's notifier
  Future<bool>                                  isReturningStudent(Session)  // R7 marker check
  Future<Student?>                              currentStudent()     // null without a session

AuthPreferencesRepository        // device-level, no personal data
  Future<void> continueAsGuest() / Future<void> leaveGuestMode()
  Future<void> markOnboardingSeen()
  Future<SignInAttempts> readAttempts()
  Future<SignInAttempts> recordFailure(DateTime now)
  Future<void> clearAttempts()
```

`signOut` and `restoreSession` return plain values: nothing the UI does depends on them failing.
They still never throw (storage errors are caught, logged as types only, and treated as "no
session").

## 3. Use cases (`domain/usecases/`, one public `call`)

| Use case | Wraps |
|---|---|
| `SignInUseCase` | `signIn`; on `SignedIn` also `leaveGuestMode` and `clearAttempts`; on `InvalidCredentials` `recordFailure` |
| `CreateAccountUseCase` | `createAccount`; on `AccountCreated` also `leaveGuestMode` |
| `SignOutUseCase` | `signOut` |
| `RestoreSessionUseCase` | `restoreSession` |
| `WatchSessionExpiryUseCase` (`StreamUseCase`) | `sessionExpired` |
| `ExpireSessionUseCase` | `expireSession` |
| `CheckReturningStudentUseCase` | `isReturningStudent` |
| `ContinueAsGuestUseCase` | `continueAsGuest` |
| `MarkOnboardingSeenUseCase` | `markOnboardingSeen` |
| `GetSignInAttemptsUseCase` | `readAttempts` |
| `GetSignedInStudentUseCase` | `currentStudent` (for later specs, auth-routing contract) |

Keeping the attempt bookkeeping inside `SignInUseCase` means the cubit can't forget it.

## 4. Data layer (`features/auth/data/`)

### Request DTOs (from Swagger; field names are certain)

`LoginRequestModel` (`LoginRequest`): `email`, `password`, `deviceToken` (nullable, `null` in 003).

`CreateAccountRequestModel` (`AddUserExternalDto`, `additionalProperties: false`, so no extra
keys may be sent): `email`, `userName`, `firstName`, `lastName`, `password`, `phoneNumber`,
`userType` (`2`).

Both `toJson` only (`createFactory: false`). Their JSON is checked against the Swagger schemas by
a test, and run through the redactor (R14).

### Response DTOs

- `LoginResponseModel` (**captured** 2026-10-26), parsed from the envelope's `data` by 001's
  `ApiResponseParser`:
  - `token` (String) and `expiration` (ISO 8601 with offset → `DateTime`);
  - `user`: `LoginUserModel {id, role, firstName, lastName, phoneNumber?, email, referralCode?}`.
    `role`, `phoneNumber` and `referralCode` are parsed (so the shape is checked) but don't reach
    the entity.
- `CreateAccountResponseModel` (**captured** 2026-10-26): `data` is `{id, userName, email}`, with
  no session. It is parsed to check the reply; the session comes from the follow-up sign-in
  (R3).
- Logout: no model; the reply is ignored (R5). It is a 302 with or without a token.

Each has `toEntity()`, a fixture in `test/fixtures/api/auth/` and a parsing test.

### Datasources

`AuthRemoteDataSource` (throws 001's typed exceptions):

```text
Future<LoginResponseModel>         login(LoginRequestModel)
Future<CreateAccountResponseModel> create(CreateAccountRequestModel)
Future<void>                       logout(String token)    // explicit header, body ""
```

`AuthLocalDataSource` wraps `SecureStorageService` and `PreferencesService` (§5).

Helpers, also in `datasources/` (no new folder): `jwt_claims.dart` (base64url decode of `exp`
and the user id, R4) and `student_marker.dart` (FNV-1a-64, R7).

### Server field keys → form fields

| Server key (case-insensitive) | Field |
|---|---|
| `FirstName` | first name |
| `LastName` | last name |
| `Email`, `UserName` | email |
| `PhoneNumber` | phone |
| `Password` | password |
| anything else | one message above the button |

## 5. Device storage

| Store | Key | Type | Written | Removed |
|---|---|---|---|---|
| secure | `auth_token` (001) | String | sign-in, sign-up | sign-out, expiry, unreadable |
| secure | `user_id` (001) | String | sign-in, sign-up | sign-out, expiry |
| secure | `session_details` | JSON `{firstName, lastName, email, expiresAt}` | sign-in, sign-up | sign-out, expiry |
| secure | `expired_student_marker` | 16-hex FNV-1a-64 of `userId` | expiry | explicit sign-out, any sign-in |
| prefs | `onboarding_seen` | bool | reaching Sign in or Create account | never |
| prefs | `guest_mode` | bool | Continue as guest | sign-in, sign-up |
| prefs | `sign_in_failures` | int | wrong credentials | sign-in success |
| prefs | `sign_in_wait_until` | int (epoch ms) | 5th failure | when the wait ends or sign-in succeeds |

`SecureStorageService` gains `readSessionDetails`/`writeSessionDetails`,
`readExpiredMarker`/`writeExpiredMarker`/`deleteExpiredMarker`. `clear()` removes the session
keys (the first three rows); `clearAll()` also removes the marker. `PreferencesService` gains the
four prefs. Untouched: `app_language`, `first_launch_done`.

## 6. Launch decision (FR-017, before `runApp`)

```text
first launch of the install  → clear the secure store (clearAll), then read it (FR-018a)
token unreadable or missing ─┬─ guest_mode            → GuestAtLaunch
                             ├─ marker present          → SignedOutAtLaunch(onboardingSeen: true)
                             └─ otherwise               → SignedOutAtLaunch(onboardingSeen)
token present, expired (exp) → clear session, write marker → ExpiredAtLaunch
token present, valid         → SignedInAtLaunch(session)
```

A stored profile that can't be decoded with a readable token is still a session (the screens
show the email only); a token that can't be read is no session (US3 #4).

## 7. `AuthBloc` (global, `features/auth/presentation/bloc/`)

### State (freezed, sealed)

```text
AuthState.unauthenticated({UnauthReason reason = none,     // none | signedOut | expired | accountCreated
                           String? prefillEmail})          // only with accountCreated; memory only
AuthState.guest()
AuthState.authenticated({required Student student,
                         bool isNewAccount = false,
                         bool returnAllowed = true})
```

### Events and transitions

| From | Event | To | Side effect |
|---|---|---|---|
| any non-auth | `signedIn(session)` | `authenticated(returnAllowed: marker matches or no marker)` | marker deleted (the repository already reset the expiry latch when it saved the session) |
| any non-auth | `accountCreated(session)` | `authenticated(isNewAccount: true, returnAllowed: no marker)` | marker deleted. A new account never matches a marker, so after an expiry it never returns to the expired student's screen (FR-028). Changed in phase 7, for Maro's review |
| any non-auth | `createdButSignInFailed(email)` | `unauthenticated(accountCreated, email)` | — |
| `authenticated(isNewAccount: true)` | `welcomeAcknowledged` | `authenticated(isNewAccount: false)` | — |
| `unauthenticated` | `guestRequested` | `guest` | `guest_mode` = true |
| `authenticated` | `signOutRequested` | `unauthenticated(signedOut)` | `SignOutUseCase` (clear, then fire logout) |
| `authenticated` | `sessionExpired` (internal) | `unauthenticated(expired)` | `ExpireSessionUseCase` first, then the emit, so no request leaves on the dead token after the redirect |
| `unauthenticated`, `guest` | `sessionExpired` | unchanged | ignored |
| `unauthenticated` | `signOutRequested` | unchanged | ignored (idempotent) |
| `unauthenticated(expired \| accountCreated)` | `signInNoticeShown` | `unauthenticated()` | — |

`signInNoticeShown` is sent by the Sign in route once it has handed the banner (and the
prefill) to a new `SignInCubit`. It makes each banner show once: a later Sign in, such as one
reached through Create account, opens without it (spec edge cases, T037). The
`reason=expired` query still shows the expired banner on the Sign in it opens.

Sign-out on a guest can't be requested (no control, FR-042). Every handler checks the current
state first, so repeats are no-ops, and the sign-out handler clears storage and emits before it
starts the fire-and-forget logout. Since phase 7 some handlers wait (the returning-student check,
the expiry clear), and bloc runs an event type's handlers concurrently by default, so a repeat
could pass the check during the first one's wait. Each handler therefore uses a sequential
transformer, a private one-liner in `auth_bloc.dart` (`events.asyncExpand(mapper)`, what
`bloc_concurrency`'s `sequential()` does; that package isn't approved).

A sign-out and an expiry are different event types, so their transformers don't order them
against each other ("two sign-outs at once"). Both end the session through one helper that a
flag keeps to one at a time: the first one to start clears and emits, and the other is
ignored. So an expiry during a sign-out leaves `signedOut`, and a sign-out during an expiry
leaves `expired` (with its marker). Added in phase 8.

The bloc's initial state is computed from `LaunchState` (`SignedInAtLaunch` → `authenticated`,
`ExpiredAtLaunch` → `unauthenticated(expired)`, `GuestAtLaunch` → `guest`,
`SignedOutAtLaunch` → `unauthenticated(none)`); `onboardingSeen` goes to the guard's
`OnboardingStatus` (§9). The other three launches count as onboarding seen (T048,
`SessionAtLaunch` in `app/`).

## 8. Form state (route-scoped cubits)

### Inputs (`presentation/bloc/`, next to the cubits; `FormzInput<String, E>`)

| Input | Pure value | Errors (enum) |
|---|---|---|
| `NameInput` | `''` | `empty`, `tooLong` (> 50 after trim) |
| `EmailInput` | `''` | `empty`, `invalid`, `tooLong` (> 254) |
| `PhoneInput` (value `PhoneValue(iso, digits)`) | `EG`, `''` | `empty`, `invalid` (R8), `tooLong` (> 15 with code) |
| `NewPasswordInput` | `''` | `tooShort` (< 6), `tooLong` (> 100), `weak` (a `PasswordRule` not met), checked in that order |
| `RequiredPasswordInput` | `''` | `empty` |

`EmailInput.normalized` = trimmed + lower-cased. Passwords are never trimmed.

`PasswordRule` (`length`, `upperCase`, `lowerCase`, `digit`, `symbol`) holds the server's rules,
captured 2026-10-27 (ASP.NET Identity's defaults): `isMetBy(password)` reads ASCII only, so an
Arabic letter, an Eastern Arabic digit or a space counts as a symbol, as on the server.
`NewPasswordInput.meets(rule)` feeds the checklist under the password field (A.14). Added in
phase 4's follow-up, approved by Maro on 2026-10-27.

### `SignUpState` (freezed)

`firstName`, `lastName`, `email`, `phone`, `password`, `touched: Set<SignUpField>`,
`status: FormzSubmissionStatus`, `serverFieldErrors: Set<SignUpField>`,
`generalError: SignUpError?` (`offline`, `timeout`, `server`, `unknown`, `rejected`),
`emailTaken: bool`, `country: CountryOption`, `catalog: CountryCatalog?` (from
`LoadCountriesUseCase`), and the outcome fields the page reads, memory only:
`session: Session?` (on `AccountCreated`) and `createdEmail: String?` (on
`CreatedButSignInFailed`). `toString` prints only `status`, `generalError` and `emailTaken`
(FR-037).

Dependencies: `CreateAccountUseCase`, `GetConnectivityStatusUseCase`, `LoadCountriesUseCase`
(use cases only, CLAUDE.md §4).

Submit: mark all fields touched → if invalid, stop → if offline (connectivity), set
`offline` and send nothing → else `inProgress` (ignores further submits) → map the outcome.
Editing a field clears its server error and `emailTaken` for the email.

Changed by T043, approved by Maro on 2026-10-27:

- No `passwordVisible`: as on Sign in, `AppPasswordField` owns the visibility.
- `serverFieldErrors` is a set. A rejected field shows the app's own `errorFieldRejected`,
  never the server's text, so there is nothing to keep per field.
- `CreatedButSignInFailed` has no status of its own: it is `success` with `createdEmail` set
  (and no `session`). The page tells the two successes apart by which field is set.
- Editing also clears `generalError`, and turns a `failure` status back to `initial`. Edits
  made while a request runs are kept in the state, but don't change what was sent.

### `SignInState` (freezed)

`email`, `password`, `touched: Set<SignInField>`, `status`, `error: SignInError?`
(`invalidCredentials`, `tooManyAttempts`, `offline`, `timeout`, `server`, `unknown`),
`waitRemaining: Duration?` (null = not waiting), `banner: SignInBanner?` (`expired`,
`accountCreated`), and `session: Session?` (set on success, memory only, read by the page).
`toString` prints only `status`, `error` and `waitRemaining` (FR-037).

Dependencies: `SignInUseCase`, `GetSignInAttemptsUseCase`, `GetConnectivityStatusUseCase`,
`DateTime Function() now`.

The password's visibility is not in the state: `AppPasswordField` owns it. `fieldLeft(field)`
marks a field touched when it loses focus, so its message appears then, or on submit (FR-008).

On `invalidCredentials` the password is cleared (FR-013). While `waitRemaining` is not null the
button is disabled and shows the countdown; a `Timer.periodic(1 s)` updates it and is cancelled
in `close()`.

## 9. Router model (`app/router/`)

```text
enum RouteAccess { public, guestAllowed, accountOnly }

AuthGuard(authState: () => AuthState, onboarding: OnboardingStatus)
  redirect(context, state) → String?        // see contracts/auth-routing.md
```

`OnboardingStatus` is a tiny in-memory holder seeded from `onboarding_seen` at launch, so the
guard never reads storage.

As built (T067): `OnboardingStatus(seen:, save:)`. Bootstrap passes `MarkOnboardingSeenUseCase`
as `save`. `markSeen()` sets the flag and, the first time only, calls `save` without awaiting it.
`EndsOnboarding`, which wraps the Sign in and Create account routes, calls `markSeen()` when
the screen is first shown. The status reaches those routes through `AppRouter.create(onboarding:)`.

`AuthRefresh` (`ChangeNotifier`) listens to `AuthBloc.stream` and notifies on **every** new
state, passed as `refreshListenable`. Bloc already drops equal states (freezed equality), so
nothing repeats; notifying only on type changes would miss `welcomeAcknowledged`, which stays
`authenticated` and must re-run the guard.

## 10. Country options (`core/utils/`, flat files)

```text
CountryOption(iso: 'EG', dialCode: '20', nameEn: 'Egypt', nameAr: 'مصر')
CountryCatalog.load()            // reads assets/data/countries.json once
  all(Locale) → List<CountryOption>   // sorted per R8
  search(query, Locale)          // name (folded), ISO code, or dial-code digits
  byIso(String) / defaultCountry (EG)
PhoneRules.isValid(iso, input) / toE164(iso, input)   // wraps phone_numbers_parser
  / digitCountWithCode(iso, input)
foldArabic(text) / sortKeyArabic(name)   // arabic_folding.dart
LoadCountriesUseCase                     // loads the catalog once; an error retries next call
```

Changed by T039, approved by Maro on 2026-10-27: `PhoneRules` parses with `callerCountry`, not `destinationCountry`, and then
requires the parsed country code to equal the selected one. With `destinationCountry` a pasted
"+971 …" was silently read as an Egyptian number. Letters make the input invalid instead of
being dropped. `sortKeyArabic` drops a leading bare «ال» before folding, so «ألبانيا» sorts
under أ. English names sort and search with Latin accents folded (Å → a).

`assets/data/countries.json`: `[{"iso":"EG","en":"Egypt","ar":"مصر"}, …]`; the dial code is not
stored (it comes from the parser). Entries the parser doesn't know are dropped by the generator.

## 11. Design tokens added by 003 (`core/theme/`)

| Token | Value | Used by |
|---|---|---|
| `AppTextRole.authTitle` | 30 / 800 / line height 1.3, boosted in Arabic (+0.15) | The auth screens' title (A.2, A.3, A.5) |
| `AppSizes.stepProgress` | 4 (scaled `.w`) | `AppStepHeader`'s progress line |
| `AppSizes.sheetHandleWidth` / `sheetHandleHeight` | 36 × 5 (scaled `.w`) | The country sheet's grabber (A.13) |
| `AppSizes.successBubble` | 72 (scaled `.w`) | Account created's check bubble (A.4) |
| `AppIcons.listChecks` | Lucide `list-checks`, U+E1CF | Account created's "Track every application" row (A.4) |
| `AppIcons.circle` / `circleCheck` | Lucide `circle`, U+E07A / `circle-check`, U+E225 | The password checklist's open and met points (A.14) |

Spec 002's tests that list every token and every line-height role include these. The check in
A.4's bubble is 36, the size of `AppIconSizes.empty`, so it reuses that token.
