# Contract: auth routes, guard and session API for later specs

**Research**: R6, R7 · Extends [002 app-shell.md](../../002-design-system-app-shell/contracts/app-shell.md)

## Routes added

| Name (`AppRoutes`) | Path | Access | Screen | Query |
|---|---|---|---|---|
| `welcome` | `/welcome` | public | A.1 | — |
| `howItWorks` | `/welcome/how-it-works` | public | A.2 | — |
| `signUp` | `/sign-up` | public | A.3 | `from`, `step=3` |
| `accountCreated` | `/account-created` | authenticated + `isNewAccount` | A.4 | `from` |
| `signIn` | `/sign-in` | public | A.5 / A.10 | `from`, `reason=expired` |
| `forgotPassword` | `/forgot-password` | public | placeholder (spec 004) | — |
| tab roots | `/explore`, `/saved`, `/applications`, `/profile` | guest-allowed | 002 shell | — |
| everything else | — | account-only | — | — |

All auth routes sit on the **root navigator**, outside the shell. The access class of a path is
looked up in one table, `app/router/route_access.dart`; a path not in the table is account-only,
so later specs are protected by default and only list their guest-allowed routes (e.g. 005's
Explore sub-screens).

## Guard rules (`AuthGuard.redirect`, first match wins)

| # | State | Target | Redirect |
|---|---|---|---|
| 1 | any | dev routes (dev flavor) | none |
| 2 | `authenticated(isNewAccount)` | anything but `/account-created` | `/account-created?from=…` |
| 3 | `authenticated` | public auth route or `/account-created` | `from` if valid and `returnAllowed`, else `/explore` |
| 4 | `authenticated` | other | none |
| 5 | `guest` | guest-allowed | none |
| 6 | `guest` | account-only | `/sign-in?from=<target>` |
| 7 | `unauthenticated` | public | none |
| 8 | `unauthenticated(expired)` | anything else | `/sign-in?reason=expired&from=<target>` |
| 9 | `unauthenticated`, onboarding not seen | guest-allowed (the plain launch lands on `/explore`) | `/welcome` |
| 10 | `unauthenticated` | guest-allowed | `/sign-in` |
| 11 | `unauthenticated` | account-only (link, notification) | `/sign-in?from=<target>`, even before onboarding (FR-027 wins over FR-031) |

- Rule 8 is checked **before** rule 1 (T054): an expiry on a dev route also ends on Sign in, and
  that dev route is the return location. The numbers stay as they are, so other docs keep
  pointing at the same rules.
- `from` is accepted only when it is a path in the route table (no scheme, no host, not an auth
  route); otherwise dropped.
- After an expiry, the target in rule 8 is the location the student was on when the bloc changed
  state, so FR-028 reopens it. A pushed screen doesn't change the router's location, so when
  the guard re-runs on the location already shown, it uses the screen on top
  (`routerDelegate.state`) instead.
- `returnAllowed` (rule 3) is false when an expiry marker exists and doesn't match the new
  student (R7); `from` is then dropped and Explore opens.
- Rule 2 keeps A.4 on screen until "Start exploring"; `welcomeAcknowledged` then triggers rule 3.

## Navigation verbs

| From → to | Verb | Result |
|---|---|---|
| guard redirects (launch, sign-out, expiry) | `go` | Sign in is the root: no back, language pill |
| Welcome → How it works → Create account (`step=3`) | `push` | back works, step header shown |
| Welcome "I already have an account" → Sign in | `push` | back, no pill |
| Guest prompt / FR-043 → Sign in or Create account | `push` with `from` | back returns to the tab |
| Sign in ⇄ Create account links | `pushReplacement` (keeps `from`) | back history doesn't grow |
| Sign in → Forgot password | `push` | |
| Create account → `createdButSignInFailed` | page does `pushReplacement` to `/sign-in` (keeps `from`) | Sign in reads the email prefill and the "account created" banner from `AuthState.unauthenticated(accountCreated, prefillEmail)`, never from the query (no email in URLs) |
| Start exploring; successful sign-in on the router's location | guard (`go`) | auth screens gone from history (FR-011) |
| Continue as guest; successful sign-in on a pushed auth screen | `AuthScreenExit` (`go`), see below | auth screens gone from history (FR-030, FR-041) |

The Sign in page decides "root" by `GoRouter.of(context).canPop()`: false → language pill in the
top row; true → back control.

### Leaving an auth screen the guard can't leave (T062–T065, as built)

The guard re-runs on the **router's location** when the session changes, and a redirect to the
location already shown changes nothing, so it can't remove a pushed screen (checked with
go_router 17.2.3, 2026-10-27). Two flows need more than the guard:

1. **A guest signs in from a prompt.** The prompt pushed `/sign-in?from=/saved` over `/saved`, so
   the guard sees `/saved` (rule 4) and Sign in would stay on top.
2. **Continue as guest.** Rule 5 must let a guest open Sign in and Create account (a prompt, a
   link), so a guest on `/sign-in` is not redirected, and the unauthenticated → guest change would
   leave the student there.

`AuthScreenExit` (`app/router/auth_screen_exit.dart`) wraps Sign in and Create account. It listens
to `AuthBloc`:

- becoming **guest** → `go(/explore)`. Not from the tap: the state changes after the preference is
  written, and `/explore` while still unauthenticated would hit rule 10;
- becoming **authenticated** (not a new account) → `go` to the screen's own location, so the guard
  applies rule 3 to it (`from` when valid and allowed, else Explore) and the stack is replaced. On
  a root Sign in the guard has already done it, and the `go` changes nothing;
- a **new account** is left to rule 2, which moves to `/account-created?from=…`, a different
  location, so the guard replaces the stack itself. Since spec 005 T060 rule 2 reads `from` from
  the screen on top (the pushed Create account), not the router's location below it.

"Continue as guest" tapped by someone who is **already a guest** (a Sign in opened from a prompt
or a link) can't change the state, so the route opens Explore directly (FR-030).

Spec 004 adds `SignInNoticeRefresh` (`app/router/sign_in_notice_refresh.dart`) around Sign in:
when a reset flow pushed over Sign in ends on it with a new notice, the page is kept (go_router
keys pages by path), so the wrapper makes the form again to read the email and the note. See
004's `contracts/recovery-routing.md` §3.

### Onboarding (T067–T070, as built)

- **Rule 9** is the guard's `Unauthenticated` → guest-allowed branch. When onboarding wasn't seen
  it goes to `/welcome`, otherwise to `/sign-in` (rule 10).
  - Rules 8 and 11 come first, so an expiry or an account-only link still ends on Sign in.
  - The public routes stay public, so the onboarding screens, and Sign in pushed from Welcome,
    open.
- **Where the marking happens.** `EndsOnboarding` (`app/router/ends_onboarding.dart`) wraps the
  Sign in and Create account routes, like `AuthScreenExit`. When either screen is first shown,
  it calls `OnboardingStatus.markSeen()`, which also stores the flag (`save`, wired by
  bootstrap).
  - This covers every way there: the onboarding path, "I already have an account", a guard
    redirect and a guest prompt.
  - A student who quits on Welcome or How it works sees Welcome again.
- Welcome's two buttons `push` (How it works; Sign in).
- How it works' "Continue" `push`es `/sign-up?step=3`. Its back control pops, or opens Welcome
  when How it works was opened from a link with nothing below it.

## Session API for later specs

Later features never import `features/auth/data` or `features/auth/presentation` (CLAUDE.md
§4). They get the session through:

```text
// 1. app/router (the app layer composes features, so it may read AuthBloc):
Future<bool> requireAccount(BuildContext context, {required String returnTo});
  // FR-043. Signed in → true, no navigation. Guest → push /sign-in?from=returnTo, false.
  // Changed by spec 005 FR-026 (see "As built" below).
GuestTabPrompt(tab)        // see below; the router picks it for guests

// 2. features/auth/domain (a domain contract, which §4 allows):
GetSignedInStudentUseCase  // Future<Student?>: name and email from secure storage
```

If a later spec needs to react to sign-in changes inside its own bloc, it adds a domain-level
watch use case then, rather than reading `AuthBloc`.

As built (T064): `requireAccount` treats anyone not signed in like a guest. `returnTo` is the
screen's location, query included; once signed in, `AuthScreenExit` sends the pushed Sign in
through rule 3, so a `returnTo` the guard won't accept (no route, an auth route) opens Explore.

Changed by spec 005 FR-026: a guest sees the account sheet first; see
specs/005-university-discovery/contracts/catalogue-routing.md §3. The signature gains
`required AccountPrompt prompt`.

Changed by spec 005 T060 (FR-027): rule 2 takes the return location from the screen on top when
the router's location is the one shown, as rule 8 does, so a Create account pushed over another
screen keeps its own `from` (Apply's, not the P.1 below it).

`GuestTabPrompt(tab)` (`app/router/guest_tab_prompt.dart`) is the Saved, Applications and
Profile body for guests: `AppEmptyState` with the tab's icon, `guestPrompt{Tab}Body`, and "Sign
in" / "Create account" buttons that push with `from=<tab path>`. 005, 007 and 010 keep using it
when they replace the placeholders.

Changed by spec 005 T062 (US8): `GuestTabPrompt` is rebuilt to G.4 (Saved) and G.5 (Applications),
with each tab's own title and body and "Create an account" (`accountPromptCreateAccount`); the
`guestPrompt{Tab}Body` keys and `guestPromptCreateAccount` are gone. A guest's Profile is
`GuestProfilePage` (G.7), with the same two buttons and the Language row. The `from` handling is
unchanged.

## Profile tab (until spec 010)

Signed in: `ProfileSignOutPage` (A.11, `features/auth/presentation/pages/`), with 002's
`TestErrorButton` (prod debug builds only) moved onto it. Guest: `GuestTabPrompt(profile)`
(`GuestProfilePage`, G.7, since spec 005 T062).
"Sign out" → `showAppConfirmSheet` (A.12) → `true` → `signOutRequested`.

As built (T059, T063): every tab's root is `TabRootPage` (`app/router/tab_root_page.dart`).
Explore is always the placeholder. Saved, Applications and Profile show `GuestTabPrompt` for a
guest; Profile shows `ProfileSignOutPage` while `authenticated`; anything else is the
placeholder. It ignores `unauthenticated`, so during a sign-out the Profile page stays under the
transition to Sign in instead of turning into the placeholder. The placeholder no longer takes a
flavor or an error reporter. The placeholder and the prompt share one layout,
`TabMessagePage` (the tab's large nav bar, the offline banner, a centred message that scrolls
at large text scales).

## Dev routes get their services from bootstrap (analyze C2)

`main_dev.dart` passes a builder, `bootstrap(…, dev: createDevRoutes)`, where
`createDevRoutes(DevServices services)` returns `DevRoutes`. `bootstrap` calls it after DI with
`DevServices(simulateSessionExpiry: getIt<SessionExpiredNotifier>().notifyExpired)`.
`DevServices` is a plain value type in `app/router/dev_routes.dart`, which never imports
`app/dev/`. `DevToolsPage` receives the callback as a constructor argument, so no widget
calls `getIt`.

## Bootstrap order (changes to 002's `bootstrap.dart`)

1. Existing steps through DI and `localeCubit.init`.
2. `launch = await RestoreSessionUseCase()` (before `runApp`, FR-017).
3. `authBloc = AuthBloc(initial: launch, …)`; `onboarding = OnboardingStatus(seen: …, save:
   MarkOnboardingSeenUseCase)`.
4. `AppRouter.create(guards: [AuthGuard(...)], refreshListenable: AuthRefresh(authBloc),
   onboarding: onboarding)`.
5. `App` provides `AuthBloc` next to `LocaleCubit` (the two global blocs).
6. `CountryCatalog` is loaded lazily on the first Create account, not at launch.
