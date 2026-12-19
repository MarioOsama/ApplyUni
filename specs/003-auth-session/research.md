# Research: Authentication & Session

**Spec**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md) · **Date**: 2026-10-26

Each item gives the decision, why, and what else was considered. "Captured" means a real
response saved in [api-samples-2026-10-26.json](api-samples-2026-10-26.json); "PROVISIONAL"
means not yet captured: a release blocker (CLAUDE.md §5).

---

## R1. What the server actually answers (captures, 2026-10-26)

`env/dev.json` and `env/prod.json` both point at the **production** server, so every capture is a
production request. Maro approved the four requests below (they create no data) and the plan for
the rest (2026-10-26).

| Request | Status | Body | Meaning for 003 |
|---|---|---|---|
| `POST Auth/login {}` | 400 | problem details, keys `Email`, `Password` | Empty fields: blocked on device anyway (FR-012); parsed as `ValidationFailure` |
| `POST Auth/login` made-up email | 400 | wrapper `{success:false, message:"Invalid Email or Password", data:null}` | **Wrong credentials are a 400 wrapper, not a 401.** The message doesn't say which field, so FR-013's single message matches the server |
| `POST Auth/create {}` | 400 | problem details, keys `Email`, `LastName`, `Password`, `UserName`, `FirstName` | PascalCase keys. `PhoneNumber` and `UserType` are not required by the server; the app requires the phone itself (FR-006) |
| `POST Auth/logout` no token | **302** | none; `Location: /Identity/Account/Login?ReturnUrl=…` | The endpoint is behind the website's cookie sign-in, not (only) the JWT. A logout sent with only a JWT may also redirect |

**Create success** (one account, `student+003@example.com` on the reserved `example.com` domain,
approved by Maro 2026-10-26):

| Request | Status | Body | Meaning for 003 |
|---|---|---|---|
| `POST Auth/create`, new email, `userName` = email (with `+`), E.164 phone, `userType: 2` | 200 | `{success:true, message:"", data:{id, userName, email}}` | **No session.** The app signs in right after (R3). The username = email rule works, `+` included |
| `POST Auth/login`, the new account | 200 | as below; `user.phoneNumber` is the E.164 value as sent, `role` "Client" | The server keeps the phone as sent (R8). The token's `name` claim is the username |

**Captured with the test account** (`env/capture.json`, 2026-10-26, masked in
[api-samples-2026-10-26-account.json](api-samples-2026-10-26-account.json)):

| Request | Status | Body | Meaning for 003 |
|---|---|---|---|
| `POST Auth/create`, the test email | 400 | wrapper `{success:false, message:"User with this email already exists.", data:null}` | The address **already had an account**, so nothing was created. This is the "email already used" reply. It is a wrapper like wrong credentials, so only the message tells it apart (R2) |
| `POST Auth/login`, right password | 200 | `{success:true, message:"", data:{token, expiration, user:{id, role:"Client", firstName, lastName, phoneNumber, email, referralCode:null}}}` | Session and identity come from `data` (R4). `expiration` is ISO 8601 with an offset (`+02:00`) |
| `POST Auth/login`, wrong password | 400 | the same wrapper as an unknown email, byte for byte | FR-013 and SC-009 hold on the server side too |
| `POST Auth/logout`, **with** a valid token | **302** | none, same `Location` as without a token | The JWT never reaches logout: the endpoint only knows the website's cookie sign-in. Signing out can't end the token on the server (R5) |
| 9 more wrong passwords (10 in a row), then the right one | 400 × 9, then 200 | identical to the single wrong-password reply | **No lockout and no rate limit** after 10 failures. The account still works |

The token is HS256 with the claims `aud`, `exp`, `iss`, `jti`, `role`, `name` (the username) and
`nameidentifier` (the same value as `user.id`). It lasts **7 days**: `exp` and `data.expiration`
are the same instant.

**Still not captured**:

- **Phone already used.** The second account (below) reused the first one's number and was
  accepted. But the first account stores it in national form (`01…`) and the new one in E.164,
  so this shows only that the server doesn't compare the two forms. Whether it checks
  duplicates at all is unknown. No DTO depends on it: any other 400 wrapper from create shows
  the general "couldn't create your account" message (R2). Not a release blocker; a question for
  the backend team.
- **A lockout reply.** None was seen in 10 attempts. FR-045 is handled for a 429, but there is
  no fixture.

Fixtures go to `test/fixtures/api/auth/`, in the `{status, headers, body}` shape of
`test/fixtures/api/core/README.md`, with trace ids masked, the JWT signature replaced and personal
claims in the payload replaced by fixed fake values (the token stays structurally valid so the
expiry test can decode it).

**Alternatives**: building on guessed shapes (forbidden by CLAUDE.md §5); a separate test server
(none exists in V1).

## R2. Recognising sign-in and sign-up outcomes

**Decision**: the repository turns expected business outcomes into **success-side values**, and
transport errors into the core `Failure`s:

- `signIn` → `Either<Failure, SignInOutcome>` where `SignInOutcome` is `signedIn(session)`,
  `invalidCredentials`, or `tooManyAttempts`.
  - `invalidCredentials`: a 400 wrapper from `Auth/login` (captured). The message is **not**
    compared: any non-validation 400 from login is treated as wrong credentials, because the
    server's text is English-only and may change.
  - `tooManyAttempts`: a 429. The probe (R1) found no lockout or rate limit after 10 failures, so
    this is a safety net for a limit the server may add later; it has no fixture.
  - `ValidationFailure` (empty fields) stays a `Failure`; the form never sends empty fields.
- `createAccount` → `Either<Failure, CreateAccountOutcome>`: `created(session)`,
  `emailAlreadyUsed`, or `createdButSignInFailed(email)`.
  - `emailAlreadyUsed` covers both "email" and "username" taken, since the username is the email
    (FR-004, FR-009). Captured: a 400 wrapper with the message "User with this email already
    exists." The wrapper has no code, so this is the **one place** where the app reads the
    server's text. The check is case-insensitive and looks for "already exists" together with
    "email" or "user". Any other 400 wrapper from create is a general "couldn't create the
    account" message. The text is never shown (FR-036). A username-taken reply hasn't been seen;
    if it says "already exists" too, it maps to the same outcome.
  - Server field errors stay `Failure.validation`; the page maps keys with
    `ValidationFailure.messagesFor` (case-insensitive): `FirstName`, `LastName`, `Email`,
    `UserName` → email field, `PhoneNumber` → phone field, `Password`. Other keys → one message
    above the button (edge case "server validation errors"). Server text is never shown; each
    field shows its own localized "rejected" message.

**Why**: the core `Failure` is sealed in `core/error` and must stay generic; these outcomes are
normal results the UI branches on, not errors. CLAUDE.md §4's "repositories return
`Either<Failure, T>`" holds.

**Alternatives**: adding auth variants to the core `Failure` (couples `core/` to one feature);
string-matching the server message (fragile, English-only).

## R3. Sign-up: does creating an account also sign in?

**Decision** (captured 2026-10-26): `createAccount` creates the account and **then signs in**
with the same email and password, because the create reply holds no session (only
`{id, userName, email}`).
If create succeeds and the follow-up sign-in fails, the outcome is `createdButSignInFailed`
(spec edge case): Sign in opens with the email filled in and a "your account was created" banner.

Request body (Swagger `AddUserExternalDto`): `firstName`, `lastName` (trimmed), `email` and
`userName` (both the trimmed, lower-cased email), `password` (as typed), `phoneNumber` (E.164,
R8), `userType: 2`. No `confirmPassword` (FR-007; not in the external DTO).

**Why** the username is the email: the design has no username field (FR-004), and ASP.NET
Identity's default `AllowedUserNameCharacters` accept `@ . - _ +`. Confirmed: the server
accepted `student+003@example.com` as the username.

## R4. Session lifetime and the JWT

**Decision** (captured 2026-10-26): the login reply carries everything, so the app reads the
**response**, not the token:

- `data.token`: the session token;
- `data.expiration`: the expiry. It is parsed with its offset and stored next to the token, and
  the session is expired when `now >= expiration` (FR-018). This is checked at launch only;
  during use, the server's 401 is the signal (FR-019). Sessions last 7 days;
- `data.user.id`: the user id (for the R7 marker);
- `data.user.firstName`, `lastName` and `email`: the `Student`.

`dart:convert` reads the token's `exp` claim only as a fallback when a stored expiry is missing
(e.g. a malformed write). If neither can be read, no expiry is assumed and the session lasts
until sign-out or a 401 (FR-021). An unreadable **stored** value is still "no session" (US3 #4).
There is no inactivity timer (FR-021).

`role` ("Client"), `phoneNumber` and `referralCode` (agent-only, V2) are not kept: 003 doesn't
need them, and the phone is personal data.

**Alternatives**: a JWT package (`dart_jsonwebtoken`, `jwt_decoder`): unnecessary for reading
two claims, and verifying the signature on the device is pointless.

## R5. The session-expired signal: three fixes to spec 001's network layer

001's `ErrorInterceptor` calls `SessionExpiredNotifier.notifyExpired()` on **any** 401 from a
non-public path. That is wrong in three cases 003 introduces:

1. **Guests.** A guest's request (e.g. `GET Universities`, which answers 401 without a session —
   captured 2026-10-26) would trip the latch although there is no session.
2. **Late 401s.** A request sent with the old token can fail after the student has signed in
   again, and would sign the new session out.
3. **Explicit sign-out.** A logout sent with a dead token could show the "expired" banner, which
   FR-024 forbids.

**Decision**: `ErrorInterceptor` notifies only when the failed request **carried a bearer token
and that token is the one stored now**. It reads the `Authorization` header of the failed
request's options (in memory, never logged) and compares it with
`SecureStorageService.readToken()`. The interceptor becomes async in `onError` (dio supports it).

On top of that, `AuthBloc` acts on the signal only while `authenticated` (defence in depth).

**Logout on the server** (captured): `POST Auth/logout` answers 302 to the website's login page
even with a valid token. The endpoint is behind cookie authentication, so the app's call never
reaches it, and the token stays valid on the server until it expires (7 days). The app still
sends it, fire-and-forget: FR-024 says "when it can", the call costs nothing, and it starts
working if the backend fixes the endpoint. **For Maro / the backend team:** signing out on the
phone can't revoke the token today. A token copied off a device stays usable for up to 7 days.

**Sign-out sequence** (FR-024): read the token → clear the device session (storage, bloc state)
→ send `Auth/logout` with that token as an explicit header, fire-and-forget. Because storage is
already empty, `AuthInterceptor` keeps the caller's header, and the comparison in (3) can't
match, so no signal. The response (2xx, 302 or anything) is ignored; the call never blocks the
UI. `ApiClient.post` gains an optional `headers` parameter for this (contract change to 001,
[contracts/network-changes.md](contracts/network-changes.md)).

`SessionExpiredNotifier.reset()` is called when a new session is saved (as 001 planned).

**Alternatives**: a session "epoch" counter in `RequestOptions.extra` (more moving parts, same
effect); ignoring 401s in the bloc only (still leaves the latch set by a guest, so the next real
expiry would be swallowed).

## R6. Global state: `AuthBloc` with a guest state

**Decision**: one global `AuthBloc` (CLAUDE.md §4 allows exactly `AuthBloc` and `LocaleCubit`),
a **Bloc** because the session is event-driven. Its freezed sealed state:

- `unauthenticated(reason)`: `reason` is `none`, `signedOut`, `expired`, or `accountCreated` (the
  "account created but sign-in failed" path);
- `guest`;
- `authenticated(student, {isNewAccount, returnAllowed})`.

There is no `unknown` state on screen: the launch state is computed **before `runApp`** by
`RestoreSessionUseCase` and passed to the bloc's constructor, the same way `LocaleCubit.init`
runs before `runApp` today. So the router's first redirect already knows the answer and no wrong
screen flashes (FR-017, SC-002). The native splash stays up until the first frame.

Events: `signedIn(session)`, `accountCreated(session)`, `welcomeAcknowledged`,
`guestRequested`, `signOutRequested`, and an internal `sessionExpired` from
`WatchSessionExpiryUseCase`. Sign-out and expiry are idempotent: a second one while already
`unauthenticated` does nothing (edge case "two sign-outs at once").

Guest mode is a state of this bloc, not another global bloc. The sign-in cooldown (R11) is local
to the Sign in page's cubit.

## R7. Routing: one guard, three route classes

**Decision**: an `AuthGuard` (001's `RouteGuard` extension point) registered in `bootstrap`, with
`refreshListenable` fed by the bloc's stream. Every route belongs to exactly one class, listed in
one table in `app/router/` ([contracts/auth-routing.md](contracts/auth-routing.md)):

- **public**: welcome, how it works, sign up, sign in, forgot password (placeholder);
- **guest-allowed**: the four tab roots and everything under Explore. Saved, Applications and
  Profile roots render the guest prompt in place (FR-041) instead of redirecting;
- **account-only**: everything else, including later specs' sub-screens; and Account created,
  which needs `authenticated(isNewAccount: true)`.

The remembered destination (FR-027) is the `from` query parameter on `/sign-in` and `/sign-up`,
validated against the route table (only in-app paths; anything else is dropped). After session
expiry the guard adds `reason=expired`.

**Account created** (A.4) is reached by the guard, not by the page: on
`authenticated(isNewAccount: true)` the guard sends `/sign-up` to `/account-created` (keeping
`from`), and "Start exploring" dispatches `welcomeAcknowledged`, after which the guard sends the
student on. This avoids the race where the page navigates while the guard bounces it.

**Same student after expiry** (FR-028): on expiry the device keeps a **non-reversible marker** of
the user id: a 64-bit FNV-1a hash, written in secure storage, deleted on explicit sign-out and
after the next sign-in. On sign-in the bloc compares it with the new session's user id and sets
`returnAllowed`; the guard drops `from` when it is false. FNV-1a is a few lines of pure Dart; the
marker is not a secret, only a "same or different" check, so a cryptographic hash (which would
need a package) adds nothing.

**Navigation verbs** decide the back control vs language pill (FR-032):

- cold start or after sign-out or expiry: `go` to Sign in, so it is the root (no back, language
  pill);
- Welcome → Sign in or How it works → Create account, and a guest prompt → Sign in or Create
  account: `push`, so back works;
- Create account ⇄ Sign in: `pushReplacement` (edge case "switching repeatedly").

The page decides with `GoRouter.of(context).canPop()`. Create account shows "3 / 3" only when
opened from How it works (`step=3` query parameter).

**Alternatives**: redirecting guests away from tab roots (contradicts FR-041); a separate guest
guard (two guards would have to agree on the same state).

## R8. Phone numbers and the country list

**Decision**: `phone_numbers_parser` 9.0.28 for validation and formatting, and a bundled CLDR
asset for country names.

- Validation: `PhoneNumber.parse(input, destinationCountry: iso).isValid()` (any type, not only
  mobile: some students may have only a landline). It accepts Eastern Arabic digits, spaces,
  dashes and brackets, strips the national trunk prefix (Egypt's leading 0), and recognises a
  pasted `+20 …` (edge cases).
  - Changed by T039, approved by Maro on 2026-10-27: parsed with `callerCountry: iso`, then the parsed country code must equal
    the selected one. `destinationCountry` read a pasted `+971 …` as an Egyptian number. Input
    with letters is invalid rather than having them dropped (data-model §10).
- Sent value: `"+" + countryCode + nsn` (E.164), e.g. `+201012345678` (FR-006). Confirmed: the
  server stores and returns it as sent.
- Dialling codes come from the parser's metadata, so they can't drift from the validation rules.
- Country names: `assets/data/countries.json`, generated once by `tool/generate_countries.dart`
  from CLDR 48 `territories.json` (en and ar), only for the ISO codes the parser knows. CLDR is
  under the Unicode-3.0 licence: `assets/licenses/cldr-unicode-3.0.txt`, registered like the font
  licences.
- Sorting and search: by name in the active language. Arabic sorting ignores a leading "ال" and
  folds hamza forms (أ إ آ → ا); search matches the name with the same folding, the ISO code, or
  the dialling code digits. Egypt (+20) is the default and is shown first as "Selected" (A.13).

**Maintenance**: `phone_numbers_parser` (MIT, 160/160 pub points, about 440k downloads a month,
published 2026-10-04, pure Dart, depends only on `meta`) updates Google's libphonenumber metadata
regularly. Approved by Maro, 2026-10-26.

**Alternatives**: `phone_form_field` and `flutter_country_selector` (UI packages that need
Flutter 3.47+ in their latest versions, and bring flags and their own picker, while A.13 is our
own component); `dlibphonenumber` (protobuf dependency, heavier); `country_picker` (UI only, no
validation); hand-written length tables (would go stale).

## R9. Opening Terms and Privacy

**Decision**: `url_launcher` 6.3.2 (flutter.dev, Flutter Favorite) with
`LaunchMode.inAppBrowserView`: SFSafariViewController on iOS, Custom Tabs on Android. The two
addresses live in one place, `core/config/app_links.dart` (FR-010: changeable without touching
screens). If launching fails (no browser), the app shows a localized "couldn't open the page"
message; the form keeps its values either way, because the page isn't left.

Android 11+ package visibility: add the `<queries>` entries url_launcher documents for `https`
views and Custom Tabs to `AndroidManifest.xml`. No iOS `Info.plist` change for `https`.

`url_launcher` 6.3.3 needs Flutter 3.41, so 6.3.2 is the newest usable. Approved by Maro,
2026-10-26.

**Alternatives**: `flutter_custom_tabs` (Android-focused, newest versions need Dart 3.12); a
WebView (a heavier dependency, and the page would live inside our app's chrome).

## R10. Forms

**Decision**: `formz` 0.8.0 (approved stack; 0.8.1 needs Dart 3.12). Inputs in
`features/auth/presentation/bloc/`, next to the two cubits that use them. Maro left the choice to
Claude Code (2026-10-26). This needs no new folder and no CLAUDE.md change; spec 004's forms
are in the same feature and reuse them: `NameInput` (first and last name, max 50 after trim),
`EmailInput` (trim and lower-case, simple RFC-like check, max 254), `PhoneInput` (holds the
country ISO code and the typed number; valid per R8), `NewPasswordInput` (6–100, never trimmed),
`SignInPasswordInput` (required only).

**Password rules (2026-10-27, phase 4)**: in the device check the server rejected the app's password with "Passwords
must have at least one non alphanumeric character." Maro approved probing the rules: one probe
per rule, each password missing just that rule, then one meeting all of them at 6 characters
(`api-samples-2026-10-27-password.json`, which holds no passwords). The server enforces ASP.NET
Identity's defaults: length ≥ 6, an ASCII digit, an ASCII upper-case and lower-case letter, and a
non-alphanumeric character, each failure a 400 `{success:false, message:"Passwords must have at
least one …", data:null}` (fixtures `create_password_no_{symbol,digit,upper,lower}_400`).
`NewPasswordInput` adds `weak` for a missing rule; `PasswordRule` reads ASCII as Identity does.
The repository maps a 400 whose message names the password to `ValidationFailure` on
`Password`, so the field is marked and the server's English text is never shown. Maro asked
for the rules to show as checkpoints while the password is typed: `AppChecklist` (A.14).
**Alternative rejected**: keeping 6–100 and showing the general error, which left students
unable to tell why their account wasn't created.

FR-008's timing: each input tracks "touched" (left once, or a submit attempt). Messages show only
for touched inputs and then update live. The cubits keep a single freezed state with a
`FormzSubmissionStatus` (CLAUDE.md §4).

## R11. Sign-in attempts and the 30-second wait

**Decision**: a device-level counter and an end time in preferences (FR-044):
`sign_in_failures` (int) and `sign_in_wait_until` (epoch ms). They are non-sensitive and hold no
email.

- `invalidCredentials` increments the counter. At 5 the end time is set to now + 30 s and the
  counter resets to 0.
- `signedIn` clears both. Offline, timeout and server errors change nothing.
- `SignInCubit` reads the end time when it opens, so the wait survives closing and reopening the
  app (SC-012). A one-second ticker drives the countdown, announced through a live region.
- Time comes from an injected `DateTime Function() now` (no clock package), so tests control it.

A `tooManyAttempts` reply from the server shows its own message (FR-045) and doesn't start the
local wait.

## R12. Storage layout

| Store | Key | Holds | Cleared by |
|---|---|---|---|
| secure (existing) | `auth_token` | the JWT | sign-out, expiry, unreadable |
| secure (existing) | `user_id` | `data.user.id` | sign-out, expiry |
| secure (new) | `session_details` | JSON `{firstName, lastName, email, expiresAt}` | sign-out, expiry |
| secure (new) | `expired_student_marker` | FNV-1a hash of the user id (R7) | sign-out, next sign-in |
| prefs (new) | `onboarding_seen` | bool (FR-033) | never (device-level) |
| prefs (new) | `guest_mode` | bool (FR-039) | sign-in, account created |
| prefs (new) | `sign_in_failures`, `sign_in_wait_until` | int, epoch ms (R11) | successful sign-in |

`SecureStorageServiceImpl.clear()` deletes every key in this table except the marker, and a new
`clearAll()` also deletes the marker (explicit sign-out). The language and `first_launch_done`
stay untouched.

`onboarding_seen` is a **new** flag: 001's `first_launch_done` is set after the first frame, so a
student who quit on Welcome would never see it again, which breaks FR-033.

## R13. Shared components 003 adds to `core/widgets/`

Designed by A.3, A.5 and A.10–A.13 ([contracts/shared-components.md](contracts/shared-components.md)):

- `AppPasswordField`: `FieldFrame` gains `obscureText` and an end `suffix` slot; the eye toggle
  is a 48 × 48 `InteractiveSurface` with "Show password" / "Hide password" labels.
- `AppLanguagePill`: Welcome's pill (globe icon, lineStrong border, bold label), used on Welcome
  and the root Sign in. 002's root nav bar keeps its own toggle, which is styled differently.
- `AppConfirmSheet` and `showAppConfirmSheet(...)` (A.12): a bottom sheet with an icon bubble,
  title, body, a primary and an outline action. Returns `true` / `false` / `null`.
- `AppCountryCodeSheet` (A.13): a tall sheet with search, the "Selected" row and the full list.
  It takes a list of display items, so it doesn't know about the parser.
- `AppStepHeader`: the back button plus "n / m" counter and progress line of A.2 and A.3.

The guest prompt (FR-041) is not a new component: it is `AppEmptyState` with two actions,
composed by `app/router/guest_tab_prompt.dart`, so specs 005, 007 and 010 can reuse it without
importing the auth feature's presentation.

## R14. Logging and crash reports

The existing `Redactor` already hides keys containing `name`, `phone`, `email`, `password` and
`token`, plus emails, JWTs and long digit runs in text, so the sign-up and sign-in bodies are
redacted by the debug logging interceptor and by Sentry's scrubber. The device check found the
login reply's `user.id` (a GUID) in the debug log, so 003 also hides GUIDs in text and the
`userId` / `user_id` keys (CLAUDE.md §7); integer ids, `traceId` and `sheetId` stay readable. 003 adds tests that run the
real sign-up and sign-in request bodies through the redactor (SC-008). `AuthBloc` logs state
**types** only. No Sentry user is set.

## R15. Packages (approved by Maro, 2026-10-26)

| Package | Version | Kind | Why it's needed |
|---|---|---|---|
| `formz` | ^0.8.0 | stack, first used here | form inputs (CLAUDE.md §4) |
| `json_annotation` | ^4.9.0 | stack, first used here | DTOs |
| `json_serializable` | ^6.11.2 (dev) | stack, first used here | DTO codegen |
| `phone_numbers_parser` | ^9.0.28 | new | R8 |
| `url_launcher` | ^6.3.2 | new | R9 |

These are the newest versions `flutter pub add --dry-run` resolves with the current lockfile on
Flutter 3.35.5 / Dart 3.9.2 (2026-10-26). `json_serializable` 6.14+ needs analyzer 10, which
`flutter_test` and `bloc_test` can't take yet; pub resolves 6.11.2 and `json_annotation` 4.9.0
(down from the transitive 4.12.0).

## R16. Temporary Profile and the test-error button

The Profile tab, when signed in, shows A.11: the student's name and email and a "Sign out" row
(FR-022). It lives in `features/auth/presentation/pages/profile_sign_out_page.dart` and is wired
by the router. 002's `TestErrorButton` (prod debug builds only) moves onto it, so that tool stays
reachable.

## R17. Terms used

- **Session**: token + identity saved on the device (spec Key Entities).
- **Guest**: no session, `guest_mode` set.
- **Root Sign in**: Sign in with nothing to go back to (shows the language pill).
- **Wrong credentials**: the server's 400 wrapper on sign-in (R2), never a 401.
