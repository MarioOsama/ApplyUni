# Contract: routes, access and catalogue slots (spec 006)

## 1. Routes (research R11)

| Screen | Path | Navigator | `accessOf` | Notes |
|---|---|---|---|---|
| AP.3 / AP.4 Pick universities | `/explore/pick-universities` | root | guest (rule 3) | reads the selection from the store; opened only with one |
| Compare (C.1–C.3, C.6) | `/explore/compare` | root | guest (rule 3) | |
| AP.7 / AP.8 Form | `/apply` | root | account (rule 4) | guest `returnTo` for Continue |
| AP.9–AP.12 Review | `/apply/review` | root | account | |
| AP.13 Sent | `/apply/sent` | root | account | opened with `go`, replacing form and Review |
| P.1 + pending save | `/explore/programme/:id?save=1` | root | guest | F.9's `returnTo`; the flag is consumed once |
| Saved (F.1–F.6) | `/saved` | branch | guest → G.4 | content replaces the tab placeholder for signed-in students |

Removed: `/explore/programme/:id/apply` (P.6), `ApplyRequest`, the apply-segment rule (the old
rule 3) of `accessOf`; the rules after it moved up one. `isValidReturnPath` accepts `/apply` (a
route, not auth).

Opening `/apply`, `/apply/review` or `/explore/pick-universities` with **no selection** (a cold
link, or after it was cleared) goes to Explore.

**Router tests** pin: guest Continue → sign in → `/apply` with the selection; guest Continue →
create account → Account created → `/apply`; F.9 → sign in → P.1 with the programme saved and the
flag gone; Sent → back exits to Explore, not Review; `accessOf` for each new path.

**Note, 2026-11-26 (spec 007):** AP.13's "Go to Applications" (`context.go(AppRoutes.applicationsPath)`)
now opens **MA.1**, the real Applications list, which replaced the tab placeholder; the list
reloads after a send and shows the new application at the top (spec 007's
`contracts/routing-and-slots.md` §3). Review (AP.9) also gains a **documents step**: while a
document is missing it shows a notice with "Go to My documents", which **pushes** `/documents`
(D.1) over `/apply/review`; coming back, Review checks the documents again from the server. The
selection and the draft live in the apply stores, so the push leaves them untouched (spec 007
§4; `test/app/router/spec007_routing_test.dart`). The rows and the paths above are unchanged.

## 2. Catalogue slots

`features/catalogue/presentation/catalogue_slots.dart`:

```dart
class CatalogueSlots extends InheritedWidget {
  final Widget Function(BuildContext, Programme)? programmeHeroAction;   // compare (C.4)
  final Widget Function(BuildContext, Programme)? programmeBarLeading;   // heart (F.7)
  final Future<void> Function(BuildContext, Programme)? onApply;         // AP.1 → AP.3 / AP.2
  final Widget Function(BuildContext, int universityId)? universityCard; // AP.5's card on U.7
  final Widget Function(BuildContext)? bottomOverlay;                    // selection bar (AP.5)
  final void Function(BuildContext, Programme)? onProgrammeOpened;       // consumes `save=1`
}
```

- Provided by the page builders in `app/router/catalogue_routes.dart`: each catalogue page is
  wrapped in the selection, heart and compare `BlocProvider`s (cubits from `getIt`, in the route
  builder, as §4 allows) and `CatalogueSlots`, whose builders come from
  `app/router/catalogue_slot_builders.dart` and only read those cubits from context.
- Absent → every slot is empty; 005's behaviour and tests are unchanged, except P.1's Apply,
  which becomes a no-op without `onApply` (P.6 is gone).
- The tab shell shows the selection bar above the tab bar itself (app layer), while Explore's
  branch is current.
- (Implement, T037) `universityCard` brings its own gap above it, so it can build to nothing;
  `bottomOverlay` pads the bottom inset itself, and P.1 strips it, since P.1's action bar below
  pads it. With no selection `bottomOverlay` is null (an empty bottom bar would still drop the
  page's inset).

## 3. Sign-out and expiry

`AuthRepositoryImpl.signOut()` → `UserDataCleaner.signedOut()`; `expireSession()` →
`UserDataCleaner.sessionExpired()` (data-model §6). Apply registers `SelectionStore`
(signed out: clear; expired: keep), saved registers `SavedStore` (both: clear).
