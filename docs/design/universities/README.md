# University discovery screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Universities Screens.dc.html`.
Built for spec 005 (`GET /api/Universities`, plus the dev server's `departments`, `degrees` and
`programs`; CLAUDE.md v1.14).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| U.1 | Explore (home): search entry, level chips, fields, universities carousel | en/U1-explore.png | ar/U1-explore.png | UI v2 · 3.1 / 7.1 |
| U.2 | Filter by field + level | en/U2-field-results.png | ar/U2-field-results.png | UI v2 · 3.2 |
| U.3 | Filter · no results | en/U3-filter-no-results.png | ar/U3-filter-no-results.png | UI v2 · 3.3 |
| U.4 | Universities list (all, search empty) | en/U4-universities-list.png | ar/U4-universities-list.png | new, from 3.4 |
| U.5 | Search · results | en/U5-search-results.png | ar/U5-search-results.png | UI v2 · 3.4 |
| U.6 | Search · no results | en/U6-search-no-results.png | ar/U6-search-no-results.png | new, from 3.3 + 3.4 |
| U.7 | University details | en/U7-university-details.png | ar/U7-university-details.png | UI v2 · 3.5 |
| U.8 | Loading (skeletons) | en/U8-loading.png | ar/U8-loading.png | UI v2 · S.1 |
| U.9 | Offline / API error with retry | en/U9-offline-error.png | ar/U9-offline-error.png | UI v2 · S.2 |
| U.10 | University · not found (deep link, removed university) | en/U10-university-not-found.png | ar/U10-university-not-found.png | new |
| U.11 | Universities · empty catalogue (API returns none) | en/U11-empty-catalogue.png | ar/U11-empty-catalogue.png | new |
| U.12 | Filter (U.2) · error with retry | en/U12-field-results-error.png | ar/U12-field-results-error.png | new |
| U.13 | Filter (U.2) · offline | en/U13-field-results-offline.png | ar/U13-field-results-offline.png | new |
| U.14 | University details (U.7) · loading | en/U14-university-details-loading.png | ar/U14-university-details-loading.png | new, from S.1 |
| U.15 | University details (U.7) · error with retry | en/U15-university-details-error.png | ar/U15-university-details-error.png | new |
| U.16 | University details (U.7) · offline | en/U16-university-details-offline.png | ar/U16-university-details-offline.png | new |

The EN frames of U.1–U.3, U.5 and U.7–U.9 and the AR frame of U.1 come from Claude Design (UI v2 · 1a).
U.4, U.6 and the other AR frames were built by Claude on 2026-11-05 from those screens and the
design tokens. They are not Claude Design exports: review them, or redraw them in Claude Design.

Notes
- U.10–U.16 were added by Claude on 2026-11-07. U.2's loading state is U.8 (same header and chips).
- Error and offline differ: error (U.12, U.15) is a server failure with one Try again; offline (U.13, U.16)
  adds the navy banner and an Open Saved action. U.9 stays the offline/error state for Explore (U.1).
  In spec 005, Open Saved is hidden and the copy no longer mentions saved programmes or applications
  (005 keeps nothing offline); spec 006 brings both back with Saved (Maro, 2026-11-07).
- U.10 is the "not found" state for `/universities/:id` (spec 005, User Story 6). Its title stays generic
  because the university's name is unknown. A programme that isn't found uses the same layout with
  programme copy ("We can't find this programme"); there is no separate frame.
- U.11: shown when `GET /api/Universities` succeeds with an empty list; pull to refresh still works.
- Categories in the design are **fields** (U.1 tiles, U.2 title) and **levels** (chips). Spec 005
  takes fields from `departments` and levels from `degrees` (Maro, 2026-11-05); the API's
  `category` (Private / Government / Foreign) isn't used. Level chips show only levels with
  programmes, in study order (Certificate, Foundation, Diploma, Bachelor, Masters, Phd, Doctor), and
  Explore starts with no level chosen: Diploma is chosen in the frames only as an example. Fields
  show every distinct catalogue name once, sentence-cased.
- Fees print exactly as the API sends them ("5800", "5800$"). Currency is not confirmed.
- AR: the layout mirrors and the back chevron points right. Fees, counts inside fees, search text
  and programme names stay LTR (`<bdi dir="ltr">`). Field and programme names stay in English until
  the catalogue has Arabic. The frames draw counts in Arabic-Indic digits, as in 7.1; the app
  keeps Western digits in both languages, as specs 002–004 do (spec 005, 2026-11-07).
- University names are shown as the API sends them ("جامعة APU" in both languages).
- U.7 has no Apply button: in 1a, applying starts from a programme (3.6). The guest
  "Sign in to apply" prompt is in [`../guest/`](../guest/README.md) (G.3). U.7's Programmes section
  lists the first 3 programmes at the selected level, then "See every programme" (P.2). Its level
  selector ("Diploma ▾") opens a sheet like G.8 with "All levels" and the levels (no frame; drawn
  from the tokens for Maro's review, spec 005 plan).
- U.1's search field is an entry: tapping it opens U.4 with the field focused (spec 005 plan).
- U.7's heart and share buttons, and "Ask a counsellor" on U.3, are hidden in spec 005 (saving is
  spec 006, Contact Us spec 011).
- Images: `assets/` holds the logos and photos used in the frames (copies of abeereducation.com files).

## Implemented by (spec 005)

The files that build each frame, EN and AR alike. Dev tools → "Catalogue screens" (dev flavor)
opens each state on its own, with no server.

| # | Files |
|---|---|
| U.1 | `lib/features/catalogue/presentation/pages/explore_page.dart`, `lib/features/catalogue/presentation/widgets/explore_header.dart`, `lib/features/catalogue/presentation/widgets/level_chip_row.dart`, `lib/features/catalogue/presentation/widgets/field_grid.dart`, `lib/features/catalogue/presentation/widgets/field_tile_grid.dart`, `lib/features/catalogue/presentation/widgets/universities_carousel.dart` |
| U.2 | `lib/features/catalogue/presentation/pages/field_results_page.dart`, `lib/features/catalogue/presentation/widgets/field_results_list.dart`, `lib/features/catalogue/presentation/widgets/field_university_card.dart`, `lib/features/catalogue/presentation/widgets/programme_row.dart` |
| U.3 | `lib/features/catalogue/presentation/pages/field_results_page.dart` |
| U.17 All fields (no frame, token-drawn; Maro, 2026-11-09) | `lib/features/catalogue/presentation/pages/all_fields_page.dart`, `lib/features/catalogue/presentation/widgets/field_tile_grid.dart` |
| U.4, U.5, U.6, U.11 | `lib/features/catalogue/presentation/pages/universities_page.dart`, `lib/features/catalogue/presentation/widgets/universities_list_view.dart` |
| U.7 | `lib/features/catalogue/presentation/pages/university_details_page.dart`, `lib/features/catalogue/presentation/widgets/university_details_view.dart`, `lib/features/catalogue/presentation/widgets/university_header.dart`, `lib/features/catalogue/presentation/widgets/university_stat_tiles.dart`, `lib/features/catalogue/presentation/widgets/about_section.dart`, `lib/features/catalogue/presentation/widgets/programmes_section.dart` |
| U.7 level sheet (no frame) | `lib/core/widgets/app_picker_sheet.dart`, `lib/features/catalogue/presentation/widgets/programmes_section.dart` |
| U.8 | `lib/features/catalogue/presentation/widgets/catalogue_skeleton.dart` |
| U.9, U.12, U.13, U.15, U.16 | `lib/features/catalogue/presentation/widgets/catalogue_status_view.dart`, `lib/features/catalogue/presentation/widgets/catalogue_banners.dart` |
| U.10 | `lib/features/catalogue/presentation/widgets/not_found_view.dart` |
| U.14 | `lib/features/catalogue/presentation/widgets/university_details_skeleton.dart` |
