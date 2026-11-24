# Contract: catalogue routing, guest access and the account prompt (spec 005)

This contract covers:

- the catalogue's routes and the navigator each one uses;
- the access rules guests meet;
- the reworked `requireAccount`, which changes spec 003's FR-043 and its `requireAccount`
  contract;
- the guest tab pages and the notifications route;
- the router tests that pin the guest Apply return path (SC-005).

Research R12–R14.

> **Changed 2026-11-12 (spec 006).** P.6 and its route were removed, so everything below about
> them is history. Specifically:
>
> - The `apply` route (`…/programme/:programmeId/apply`), `AppRoutes.applyLocation`, the
>   `ApplyRequest` hand-off and the placeholder pages are gone. P.1's Apply starts the apply flow
>   (`/explore/pick-universities`, then `/apply`, `/apply/review`, `/apply/sent`;
>   `specs/006-apply-saved-compare/contracts/routing-and-slots.md` §1). `?university=` is no
>   longer used.
> - `accessOf` (§2): the rule that made a path under `/explore/` ending in `apply`
>   account-only is deleted, and the rules after it moved up one: auth public → `/`, tab roots and
>   `/notifications` guest-allowed → any `/explore/` path guest-allowed → anything else
>   account-only (which covers `/apply`). §4's tests 1–3 now start from the selection sheet's
>   Continue and end at `/apply`, not P.6 (`test/app/router/guest_apply_flow_test.dart`); test 4's
>   apply path and test 5 no longer apply.
> - `requireAccount` (§3) is unchanged in behaviour. `AccountPrompt` gained optional `icon`,
>   `emphasis` and `stayLabel`; spec 006's callers are Continue on the selection sheet (returns to
>   `/apply`) and the heart on P.1 (F.9, returns to P.1 with `?save=1`).
> - New catalogue routes: `/explore/pick-universities` (AP.3/AP.4) and `/explore/compare` (C.1–C.3,
>   C.6), both on the root navigator and open to guests.
> - **Slots the app layer now fills** (`lib/features/catalogue/presentation/catalogue_slots.dart`,
>   built in `lib/app/router/catalogue_slot_builders.dart` and provided around U.4, U.7, P.2 and
>   P.1 by `lib/app/router/catalogue_routes.dart`):
>
>   | Slot | Where | Filled with |
>   |---|---|---|
>   | `onApply` | P.1's Apply | AP.1 (start or switch the selection, then AP.3) |
>   | `programmeBarLeading` | P.1's action bar | the heart, F.7–F.9 (a guest's tap asks for an account) |
>   | `programmeHeroAction` | P.1's hero | the compare button, C.4/C.5 |
>   | `universityCard` | U.7 | "In your application" (AP.5) |
>   | `bottomOverlay` | U.4, U.7, P.2, P.1 | the selection bar (AP.5), only while a selection exists |
>   | `onProgrammeOpened` | P.1 | carries out a pending save (`?save=1`) |
>
>   With no `CatalogueSlots` above a page the screens behave as 005 built them, except that P.1's
>   Apply does nothing.

## 1. Routes

Names and paths are added to `app/router/app_routes.dart`, with helpers that build locations
(`AppRoutes.programmeLocation(id)`, `applyLocation(programmeId, universityId)`, …). Navigation
never spells a path inline.

| Name | Path | Navigator | Access | Page |
|---|---|---|---|---|
| `explore` (exists) | `/explore` | branch 0 | guest | U.1 `ExplorePage` (replaces the placeholder) |
| `exploreField` | `/explore/field/:fieldId` `?level=` | branch 0 | guest | U.2 / U.3 / U.12 / U.13 |
| `exploreFields` (added 2026-11-09) | `/explore/fields` `?level=` | branch 0 | guest | U.17 All fields |
| `universities` | `/explore/universities` `?focus=1&level=` | root | guest | U.4 / U.5 / U.6 / U.11 |
| `university` | `/explore/university/:universityId` `?level=` | root | guest | U.7 / U.10 / U.14–U.16 |
| `universityProgrammes` | `…/university/:universityId/programmes` `?level=` (child of `university`) | root | guest | P.2 / P.3 / P.7–P.9 |
| `programme` | `/explore/programme/:programmeId` `?level=` | root | guest | P.1 / P.10 / P.5 / not found |
| `apply` | `…/programme/:programmeId/apply` `?university=` (child of `programme`) | root | **account** | P.6 |
| `notifications` | `/notifications` | root | guest | G.6 (guest) / N.1 (signed in) |

Rules:

- **Tab bar**: U.1–U.3 and U.17 keep it; every other route covers it (`parentNavigatorKey:
  rootNavigatorKey`), as the frames draw.
- **Push in the app, go for links.** Lists, cards and buttons `push`, so back restores the screen
  below with its bloc (FR-034). A link or the guard uses `go`, which builds the parents:
  `/explore/university/7/programmes` → Explore › U.7 › P.2; `/explore/programme/42/apply` →
  Explore › P.1 › P.6.
- **Back from a link** returns to the parent route, and to Explore at the top (spec Edge Cases).
  Not found's "Back to Explore" uses `go(explorePath)`; "Browse universities" uses
  `go(universitiesPath)`.
- **Ids**: a `:universityId` or `:programmeId` that isn't a positive integer shows that screen's
  not-found state. A `:fieldId` that isn't a known field replaces U.2 with Explore (fields aren't
  link targets).
- **`?level=`** is a degree id, and it is **passed along** so U.7 and P.2 can start on
  Explore's level wherever they are opened from (FR-016, FR-019, US4 #4):
  - Explore → U.2, U.4, U.7, U.17 pass Explore's level;
  - U.17 → U.2 passes U.17's level;
  - U.2 → U.7 / P.1 pass U.2's level;
  - U.4 → U.7 passes the level U.4 received;
  - U.7 → P.2 / P.1 pass the section's level;
  - P.1 → P.2 passes the level P.1 received;
  - P.2 → P.1 passes P.2's level.

  An unknown or hidden one reads as no level. U.2 returns its level
  to Explore on every way out: back, the app bar and "Keep {level}, change field"
  (`context.pop<int?>(level)` behind a `PopScope`). Explore applies the result (FR-014).
  **Added 2026-11-09:** U.2 opened from U.17 returns its level to U.17 the same way, and U.17
  returns its level to Explore on back and the app bar's back.
- **`?focus=1`** on U.4 focuses the search field once, when opened from Explore's entry.
- **`?university=`** on Apply carries the university id for spec 007 (FR-022). P.6 checks it
  against the loaded programme; if they differ, the programme's own university wins.
- **Duplicate taps**: a page-level `pushOnce` ignores a second push while one is opening.
  **Amended 2026-11-08 (T045):** the lock is released when the pushed screen pops, or when the
  route returns to where the push started after leaving it, because a `go` (a tab re-tap, U.6's
  "Browse by field", an unknown field) drops the screen without completing its push. Before this,
  Explore stayed locked after U.6's "Browse by field" (found in Phase 5; there is now a test for
  it). `pushOnceForResult` hands Explore U.2's pop result. A `go` that drops U.2 returns nothing,
  so Explore keeps its level.
- **No outside links in 005** (Maro, 2026-11-07): no link scheme or app links are configured.
  Locations are opened with `go` from inside the app: the guest return path, spec 010's
  notifications later, and in dev builds an "Open location" field on Dev tools
  (`app/dev/dev_tools_page.dart`) for checking cold starts. Prod never compiles it.

## 2. Access rules (`app/router/route_access.dart`)

`accessOf(path)` changes from an exact-path set to rules, checked in order:

1. auth paths → `public` (unchanged);
2. `/`, the four tab roots and `/notifications` → `guestAllowed`;
3. a path under `/explore/` whose last segment is `apply` → `accountOnly`;
4. any other path under `/explore/` → `guestAllowed`;
5. anything else → `accountOnly` (default unchanged, so later specs stay protected).

`isValidReturnPath` is unchanged in logic. It must accept the Apply location: an app path with a
route, not an auth path, Account created or the own-account reset.

A guest opening the Apply location directly (for example a link) meets 003's guard rule for
account-only paths: Sign in with `from` = that location. That is the same ending as G.3's "Sign
in".

## 3. `requireAccount` (changes 003 FR-043 and its contract)

Before (003): a guest is pushed straight to Sign in with `from`.

After (005 FR-026): a guest sees the account sheet first.

```dart
/// Asks for an account at the moment of an action that needs one
/// (005 FR-026, replacing 003 FR-043's direct push to Sign in).
///
/// Signed in: returns true and does nothing else.
/// Guest: shows the account sheet with [prompt] and returns false.
///  - "Sign in" pushes Sign in, and "Create an account" pushes Create account,
///    both with [returnTo] as `from`;
///  - "Stay as a guest", a swipe down or a tap outside closes the sheet.
///
/// [returnTo] is the location of the action's result, not necessarily the
/// current one. For Apply it is the Apply location, so signing in lands on
/// P.6 with P.1 under it (005 FR-027).
Future<bool> requireAccount(
  BuildContext context, {
  required String returnTo,
  required AccountPrompt prompt,
});
```

- `AccountPrompt(title, message)` is built by the caller with its own copy. Apply:
  `l10n.applyPromptTitle` ("Sign in to apply") and `l10n.applyPromptMessage(programme,
  university)`, with the names isolated (R16).
- The sheet is `AppAccountPromptSheet` (contracts/shared-components.md), shown on the root
  navigator over P.1.
- Nothing is stored: closing the app forgets the pending Apply (spec Edge Cases).
- Spec 006's save and later callers pass their own `AccountPrompt`. The 003 doc example and
  003's contracts/auth-routing.md get a note pointing here.

## 4. Router tests (pin SC-005 and the access rules)

In `test/app/router/`, with a real `GoRouter`, a fake `AuthBloc` stream and stub pages:

1. Guest on P.1 → Apply → G.3 → Sign in → (state: signed in) → the location is the Apply path,
   the top page is P.6 and the page under it is P.1 for the same programme.
2. The same through Create account → Account created (`from` kept) → Continue → P.6 over P.1.
   `from` is kept because guard rule 2 reads it from the screen on top, the pushed Create
   account, rather than the router's location (P.1); changed in T060, see 003's
   contracts/auth-routing.md.
3. Guest on P.1 → Apply → Sign in → back → P.1, still a guest, no P.6.
4. `accessOf`: `/explore/university/7`, `/explore/university/7/programmes`,
   `/explore/programme/42`, `/explore/field/3`, `/explore/universities` and `/notifications` are
   guest-allowed. `/explore/programme/42/apply` is account-only. An unknown `/foo` stays
   account-only.
5. `isValidReturnPath('/explore/programme/42/apply?university=7')` is true.
6. A cold start with a guest session opens Explore. No pending Apply survives.
7. `go('/explore/university/7')` builds Explore › U.7, and back returns to Explore.
8. `go('/explore/university/7/programmes')` builds Explore › U.7 › P.2.
9. Pushing P.2 from P.1 (root) shows P.2 on top (the go_router branch-under-root trap).
10. U.2 closing by back returns its level to Explore.
11. The level reaches P.2 and U.7 on every path: Explore (Diploma) → U.4 → U.7 starts on
    Diploma; Explore (Diploma) → U.2 → P.1 → "See every programme" → P.2 starts on Diploma; a
    university without Diploma starts on every level.

## 5. Guest tab pages and notifications (US8)

- **`GuestTabPrompt`** (`app/router/guest_tab_prompt.dart`) is rebuilt to G.4 (Saved), G.5
  (Applications) and G.7 (Profile). The tab bar stays and the active tab stays highlighted. Sign
  in (primary) and Create an account (outline) push with `from` = the tab path, as in 003.
- **G.7** adds "You're browsing as a guest", the "Sign in or create an account" card, and the
  Language row. The row shows the current language and opens `AppPickerSheet` (G.8); tapping a
  language calls `LocaleCubit.setLanguage` and closes it.
- **`/notifications`** (`app/router/notifications_placeholder_page.dart`) shows G.6 to a guest,
  with Sign in and Create an account and `from=/notifications`. It shows N.1 to a signed-in
  student. Spec 010 replaces it. The bell on U.1 pushes it and shows no unread dot (FR-031).
- **Language pill on U.1**: `AuthLanguageSwitch` moves from `features/auth/presentation/widgets/`
  to `core/l10n/language_switch.dart`, so the catalogue can use it without importing auth.
  003's imports are updated.
- Signed-in Profile keeps 003/004's page; 005 doesn't change it.
- **Dev tools entry**: the dev build's entry sat on Explore's placeholder. `ExplorePage` takes the
  same optional `devEntry` builder (`DevRoutes.entry`), shown at the end of Explore's scroll for
  guests and signed-in students alike, and prod passes null. The entries on Sign in, Create
  account and the remaining placeholders stay.

## 6. What doesn't change

- The guard's rules, `AuthScreenExit`, the `from` handling in Sign in, Create account and Account
  created (003, 004).
- Guests never see A.10 (003 `ErrorInterceptor`; a test is added for the catalogue endpoints).
- Sign-out leaves the catalogue cache alone. It's public (R3).
