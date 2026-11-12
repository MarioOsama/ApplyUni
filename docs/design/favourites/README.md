# Favourites screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Favourites Screens.dc.html`.
Built for spec 006 (favourite programmes; the Saved tab).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| F.1 | Saved programmes | en/F1-saved-list.png | ar/F1-saved-list.png | new, from 6.1 |
| F.2 | Saved · pick to compare | en/F2-select-to-compare.png | ar/F2-select-to-compare.png | new, from 6.1 |
| F.3 | Saved · empty | en/F3-saved-empty.png | ar/F3-saved-empty.png | new, from S.5 |
| F.4 | Saved · loading | en/F4-saved-loading.png | ar/F4-saved-loading.png | new |
| F.5 | Saved · error | en/F5-saved-error.png | ar/F5-saved-error.png | new |
| F.6 | Saved · offline | en/F6-saved-offline.png | ar/F6-saved-offline.png | new |
| F.7 | Programme saved (heart on P.1) | en/F7-saved-toast.png | ar/F7-saved-toast.png | new, over P.1 |
| F.8 | Save failed, rolled back | en/F8-save-failed.png | ar/F8-save-failed.png | new, over P.1 |
| F.9 | Guest · sign in to save (sheet) | en/F9-guest-sign-in-to-save.png | ar/F9-guest-sign-in-to-save.png | new, over P.1, G.3's sheet |

Every frame was built by Claude on 2026-11-10 from UI v2 · 1a (6.1, S.5, 3.6) and the design
tokens. They are not Claude Design exports: review them, or redraw them in Claude Design.

Notes
- Programmes only (Maro, 2026-11-10): 6.1's Programmes / Universities switch is removed.
- F.1: a row opens the programme (P.1, where Apply and Compare live); the heart removes it.
  Compare opens F.2, where 2 or 3 are picked; F.2's button opens `../compare/` C.1 or C.3.
- F.7/F.8: the heart on P.1 fills at once; if the server refuses, it empties again and F.8's
  message shows with Retry. The heart's filled look is the raspberry outline with the blush fill
  (the icon font has no filled heart).
- F.9: a guest tapping the heart gets this sheet; after signing in the programme is saved and
  F.7's message shows. The Saved tab itself shows G.4 to guests (`../guest/`).
- F.4–F.6: Saved lives on the server, so loading, error and offline have their own frames.
- The `Wishlist` endpoints are on the dev and, since 2026-11-10, the prod Swagger. The earlier
  idea of hiding the hearts and the Saved list when the endpoint is off was **not built**
  (spec 006 plan, Complexity Tracking): they always show. A guest's heart and Saved tab never
  call `Wishlist` (it answers 401 without a session).
- U.7's heart and P.1's share button stay hidden (spec 006 clarifications, 2026-11-10); only P.1's
  heart is built.
- F.1: the row's heart is the shared `AppBareIconButton`, and the logo is 40 pt (the frame draws
  44). F.2 hides the tab bar and the shell shows its "Compare {n} programmes" bar in its place, so
  messages float above it (Maro, 2026-11-12); a fourth programme can't be picked (disabled row).
- No frame (token-drawn, Maro approved 2026-11-10): "Removed from Saved" with Undo, the failed
  removal message, and the left-the-catalogue notice. Strings: `specs/006-apply-saved-compare/strings-for-review.md`.
- Wording: "Sign in" everywhere (not "Log in"), as in specs 003–005.
- Digits: Western digits in both languages, as the app does (spec 005); these frames already
  draw them that way. Fees, programme names, durations and intakes print as the API sends them,
  LTR inside Arabic (`<bdi dir="ltr">`).
- Values are illustrative (names, fees, study modes, the sixth university "INTI" and its
  placeholder logo). Universities offer different programme ids, so "the same programme" at
  several universities is matched by name; how is spec 006's research question.

## Implemented by (spec 006)

EN and AR alike. All paths are under `lib/`; features: `features/saved/presentation/`.

| # | Files |
|---|---|
| F.1 | `features/saved/presentation/pages/saved_page.dart`, `features/saved/presentation/widgets/saved_list_view.dart`, `saved_row.dart`, `features/saved/presentation/bloc/saved_cubit.dart`, `saved_list_state.dart`, `core/widgets/app_bare_icon_button.dart` |
| F.1 snackbar: Removed + Undo, F.8 on removal | `features/saved/presentation/widgets/show_saved_effect.dart`, `features/saved/presentation/bloc/saved_effect.dart`, `core/widgets/app_snackbar.dart` |
| F.2 | `features/saved/presentation/widgets/saved_pick_list.dart`, `saved_compare_bar.dart`, `core/widgets/app_checkbox_row.dart`; the bar is hosted by the shell: `app/router/saved_pick_bottom.dart`, `core/widgets/app_shell_scaffold.dart`; the hand-off to Compare: `app/router/saved_compare_handoff.dart` |
| F.3, F.5, F.6 | `features/saved/presentation/widgets/saved_status_view.dart` |
| F.4 | `features/saved/presentation/widgets/saved_skeleton.dart` |
| F.7, F.8 | `features/saved/presentation/widgets/heart_button.dart`, `features/saved/presentation/bloc/heart_cubit.dart`, `heart_state.dart`, `core/widgets/app_icon_button.dart`, `core/widgets/app_snackbar.dart`; plugged into P.1 by `app/router/catalogue_slot_builders.dart` (the `programmeBarLeading` slot) |
| F.9 | `app/router/catalogue_slot_builders.dart` (`programmeHeart`, the pending save `?save=1`), `app/router/require_account.dart`, `app/router/account_prompt.dart`, `core/widgets/app_account_prompt_sheet.dart` |
| Saved tab (signed in) / G.4 (guest) | `app/router/tab_root_page.dart`, `app/router/guest_tab_prompt.dart`; `SavedCubit` is provided by the shell route in `app/router/app_router.dart` |
| Wishlist data (no frame) | `features/saved/data/`, `features/saved/domain/`, `app/di/saved_dependencies.dart` |
