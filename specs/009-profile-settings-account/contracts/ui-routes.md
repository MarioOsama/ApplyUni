# Contract: routes and screens (spec 009)

Paths are go_router locations under 002's tab shell. Research: R17. "Guest" means `AuthBloc` is
`Guest`; "account" means `Authenticated`.

| Path | Access | Frames | Notes |
| --- | --- | --- | --- |
| `/profile` | account → PR.1; guest → ST.2 | PR.1, ST.1, ST.2 | Profile tab root: profile header + settings sections |
| `/profile/details` | account | PR.3 | read only, no network (FR-032) |
| `/profile/connected-accounts` | account | ST.4–ST.8, ST.9/ST.10 | Connect asks for the password (ST.5); hidden without a password (FR-042) |
| `/profile/change-password` | account with a password | 004's screens | 003/004's route, reused; hidden when `hasPassword` is false (FR-036) |
| `/profile/delete-account` | account | AD.1, AD.2 | consequences, then confirm |
| `/profile/delete-account/confirm-identity` | account | AD.3/AD.4, AD.5, AD.5b, AD.6, AD.7 | password, provider, or both |
| `/contact` | guest and account | CT.1–CT.9 | guest send → 401 → CT.9 (FR-052a) |
| `/complete-account` | in-flow only | A.17, A.18 | needs a `PendingSocialSignIn` with `needsAccount` |
| `/link-account` | in-flow only | A.19, A.20 | needs `needsLink` |
| `/link-existing` | in-flow only | A.23 | "Link it instead" after `phoneTaken` (FR-022) |

Legal links, the language sheet (ST.3), the reach-us sheets and the rate action are not routes:
they open sheets or external apps from `/profile`.

## In-flow guard

`SocialSignInSession` (an app-lifetime singleton, memory only) holds at most one
`PendingSocialSignIn {provider, idToken, hints, outcome, returnTo}`.

- The `/complete-account`, `/link-account` and `/link-existing` routes (root navigator, beside
  003's `/account-created`) redirect to `/sign-in` when it is empty or doesn't match the route.
- It is cleared on success, Cancel, back out of the flow, sign-out and app restart.
- `returnTo` is the guest's `from` (003). 006's apply selection is not touched.

## After each outcome

| Outcome | Goes to |
| --- | --- |
| signed in (any variant) | `returnTo`, else Explore (003) |
| created | A.4 (welcome aboard), then `returnTo` / Explore |
| cancelled | stays put, nothing shown |
| deleted | Welcome + AD.8 toast (`Unauthenticated(reason: accountDeleted)`) |
| signed out | Sign in (003) |
| 401 while signed in | 003's session-expired flow |
