# Programme screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Programme Screens.dc.html`.

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| P.1 | Programme details (fee, duration, intakes, Apply) | en/P1-programme-details.png | ar/P1-programme-details.png | UI v2 · 3.6 / 7.2 |
| P.2 | Programmes at a university, filtered by level | en/P2-university-programmes.png | ar/P2-university-programmes.png | new, from 3.5 + 3.2 |
| P.3 | Programmes · none at this level | en/P3-programmes-no-results.png | ar/P3-programmes-no-results.png | new, from 3.3 |
| P.4 | Compare programmes: moved to [`../compare/`](../compare/README.md) as C.1 (2026-11-10) | — | — | UI v2 · 3.7 |
| P.5 | Programme details · loading | en/P5-programme-loading.png | ar/P5-programme-loading.png | new, from S.1 |
| P.6 | Apply · placeholder until spec 007 | en/P6-apply-placeholder.png | ar/P6-apply-placeholder.png | new |
| P.7 | Programmes at a university (P.2) · loading | en/P7-university-programmes-loading.png | ar/P7-university-programmes-loading.png | new, from S.1 |
| P.8 | Programmes at a university (P.2) · error with retry | en/P8-university-programmes-error.png | ar/P8-university-programmes-error.png | new |
| P.9 | Programmes at a university (P.2) · offline | en/P9-university-programmes-offline.png | ar/P9-university-programmes-offline.png | new |
| P.10 | Programme details · every field the catalogue can hold (full length) | en/P10-programme-details-all-fields.png | ar/P10-programme-details-all-fields.png | new, from 3.6 |

P.1 (EN) is a Claude Design frame; P.1 AR is 7.2 with 3.6's field tag, counsellor note
and "every programme" row added. P.2, P.3, P.5 and the other AR frames were built by Claude on
2026-11-05 from the 1a screens and the design tokens. They are not Claude Design exports: review
them, or redraw them in Claude Design.

Notes
- P.6–P.9 were added by Claude on 2026-11-07.
- P.10 (added 2026-11-07) is P.1 with every field the catalogue can hold, at full scroll length
  (804 px wide, taller than 1748). The samples seen so far left study mode, scholarship,
  description and image empty, so P.10's values for them are illustrative. Build the details
  screen from P.10 and hide each part whose field is missing; P.1 is what that looks like when
  the four are empty. Where each field goes:
  - **Image**: the hero shows the programme's own image; without one it falls back to the
    university photo (as in P.1). The frame shows the university photo as a stand-in. A path
    sent without an address ("programs_images/…jpg") loads from `https://abeereducation.com/storage/`.
  - **Scholarship**: **not as drawn** (Maro, 2026-11-07, spec 005 plan). The catalogue never
    fills the percentage and sends the scholarship as free text ("10% discount, $4170 after
    discount per year."), so the fee card keeps the full fee as the big figure and adds a line
    under it with that text as sent. With only a percentage, the line says "{n}% scholarship";
    with neither, the card is P.1's. The frame's badge and struck-through fee are not built.
  - **Study mode**: a tile next to Duration; Intakes then takes the full row.
  - **Description**: an "About this programme" section after the tiles, cut to four lines with
    "Read more".
  - Values print as the API sends them (LTR in Arabic), like fees.
- P.6 is what Apply opens (from P.1, or from G.3 after a guest signs in) until spec 007 builds the
  form. It shows the chosen programme and university, so the route only needs their ids.
- P.7–P.9 keep P.2's header (university name and level chips come from the cached list).
- P.1 scrolls: the frame shows the first screen. Below the intakes it continues with the
  counsellor note and "See every programme at this university" (opens P.2); the Apply bar stays
  fixed. Full length is in the UI v2 page (3.6, 1050 pt).
- P.1's Apply opens the application form (spec 007). For guests it opens the "Sign in to apply"
  sheet instead: [`../guest/`](../guest/README.md) G.3.
- P.2 is reached from "See every programme" (P.1) and from the Programmes section of
  university details ([`../universities/`](../universities/README.md) U.7).
- Fees print exactly as the API sends them ("5800", "5800$"). Currency is not confirmed.
- AR: the layout mirrors; programme names, durations, intakes and fees stay LTR
  (`dir="ltr"`, right-aligned) until the catalogue has Arabic. The frames draw counts in
  Arabic-Indic digits; the app keeps Western digits in both languages, as specs 002–004 do
  (spec 005, 2026-11-07).
- Compare (former P.4) is spec 006's and lives in [`../compare/`](../compare/README.md) since 2026-11-10.
- Spec 006 replaces P.6 with the apply flow in [`../apply/`](../apply/README.md) (AP.1–AP.13) and
  adds the heart and compare buttons to P.1's hero ([`../favourites/`](../favourites/README.md) F.7–F.9,
  [`../compare/`](../compare/README.md) C.4–C.5).
- P.1's heart and share buttons, and "Ask a counsellor" on P.3, are hidden in spec 005 (saving is
  spec 006, Contact Us spec 011). P.9's Open Saved is hidden and its copy reworded, as in
  [`../universities/`](../universities/README.md) U.13/U.16.

## Implemented by (spec 005)

The files that build each frame, EN and AR alike. Dev tools → "Catalogue screens" (dev flavor)
opens each state on its own, with no server.

| # | Files |
|---|---|
| P.1, P.10 | `lib/features/catalogue/presentation/pages/programme_details_page.dart`, `lib/features/catalogue/presentation/widgets/programme_details_view.dart`, `lib/features/catalogue/presentation/widgets/programme_details_content.dart`, `lib/features/catalogue/presentation/widgets/fee_card.dart`, `lib/features/catalogue/presentation/widgets/programme_tiles.dart`, `lib/features/catalogue/presentation/widgets/read_more_text.dart`, `lib/features/catalogue/presentation/widgets/every_programme_link.dart` |
| P.2, P.3 | `lib/features/catalogue/presentation/pages/university_programmes_page.dart`, `lib/features/catalogue/presentation/widgets/university_programmes_list.dart`, `lib/features/catalogue/presentation/widgets/programme_row.dart` |
| P.4 | moved to `../compare/` (C.1) |
| P.5 | `lib/features/catalogue/presentation/widgets/programme_details_skeleton.dart` |
| P.6 | `lib/features/catalogue/presentation/pages/apply_placeholder_page.dart`, `lib/features/catalogue/presentation/widgets/apply_placeholder_view.dart` |
| P.7 | `lib/features/catalogue/presentation/widgets/university_programmes_skeleton.dart`, `lib/features/catalogue/presentation/widgets/programme_rows_skeleton.dart` |
| P.8, P.9 | `lib/features/catalogue/presentation/widgets/catalogue_status_view.dart` |
| Programme not found (no frame) | `lib/features/catalogue/presentation/widgets/not_found_view.dart` |

P.4 (Compare) moved to `../compare/` for spec 006.
