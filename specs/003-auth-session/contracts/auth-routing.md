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
| Continue as guest; Start exploring; successful sign-in | guard (`go`) | auth screens gone from history (FR-011, FR-030) |

The Sign in page decides "root" by `GoRouter.of(context).canPop()`: false → language pill in the
top row; true → back control.

## Session API for later specs

Later features never import `features/auth/data` or `features/auth/presentation` (CLAUDE.md
§4). They get the session through:

```text
// 1. app/router (the app layer composes features, so it may read AuthBloc):
Future<bool> requireAccount(BuildContext context, {required String returnTo});
  // FR-043. Signed in → true, no navigation. Guest → push /sign-in?from=returnTo, false.
GuestTabPrompt(tab)        // see below; the router picks it for guests

// 2. features/auth/domain (a domain contract, which §4 allows):
GetSignedInStudentUseCase  // Future<Student?>: name and email from secure storage
```

If a later spec needs to react to sign-in changes inside its own bloc, it adds a domain-level
watch use case then, rather than reading `AuthBloc`.

`GuestTabPrompt(tab)` (`app/router/guest_tab_prompt.dart`) is the Saved, Applications and
Profile body for guests: `AppEmptyState` with the tab's icon, `guestPrompt{Tab}Body`, and "Sign
in" / "Create account" buttons that push with `from=<tab path>`. 005, 007 and 010 keep using it
when they replace the placeholders.

## Profile tab (until spec 010)

Signed in: `ProfileSignOutPage` (A.11, `features/auth/presentation/pages/`), with 002's
`TestErrorButton` (prod debug builds only) moved onto it. Guest: `GuestTabPrompt(profile)`.
"Sign out" → `showAppConfirmSheet` (A.12) → `true` → `signOutRequested`.

As built (T059): every tab's root is `TabRootPage` (`app/router/tab_root_page.dart`). It shows
the placeholder, except on Profile while `authenticated`. It ignores `unauthenticated`, so
during a sign-out the Profile page stays under the transition to Sign in instead of turning
into the placeholder. The placeholder no longer takes a flavor or an error reporter.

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
3. `authBloc = AuthBloc(initial: launch, …)`; `onboarding = OnboardingStatus(seen: …)`.
4. `AppRouter.create(guards: [AuthGuard(...)], refreshListenable: AuthRefresh(authBloc))`.
5. `App` provides `AuthBloc` next to `LocaleCubit` (the two global blocs).
6. `CountryCatalog` is loaded lazily on the first Create account, not at launch.
