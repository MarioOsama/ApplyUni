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
- Favourites need the server's favourites endpoint (dev only for now); with it off, the hearts
  and the Saved list are hidden (spec 006 plan).
- Wording: "Sign in" everywhere (not "Log in"), as in specs 003–005.
- Digits: Western digits in both languages, as the app does (spec 005); these frames already
  draw them that way. Fees, programme names, durations and intakes print as the API sends them,
  LTR inside Arabic (`<bdi dir="ltr">`).
- Values are illustrative (names, fees, study modes, the sixth university "INTI" and its
  placeholder logo). Universities offer different programme ids, so "the same programme" at
  several universities is matched by name; how is spec 006's research question.
