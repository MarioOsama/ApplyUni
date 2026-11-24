# Programme screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Programme Screens.dc.html`.

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| P.1 | Programme details (fee, duration, intakes, Apply) | en/P1-programme-details.png | ar/P1-programme-details.png | UI v2 · 3.6 / 7.2 |
| P.2 | Programmes at a university, filtered by level | en/P2-university-programmes.png | ar/P2-university-programmes.png | new, from 3.5 + 3.2 |
| P.3 | Programmes · none at this level | en/P3-programmes-no-results.png | ar/P3-programmes-no-results.png | new, from 3.3 |
| P.4 | Compare programmes: moved to [`../compare/`](../compare/README.md) as C.1 (2026-11-10) | — | — | UI v2 · 3.7 |
| P.5 | Programme details · loading | en/P5-programme-loading.png | ar/P5-programme-loading.png | new, from S.1 |
| P.6 | ~~Apply · placeholder~~ **removed 2026-11-12**: replaced by the apply flow in [`../apply/`](../apply/README.md) (AP.1–AP.13). The PNGs stay for history. | en/P6-apply-placeholder.png | ar/P6-apply-placeholder.png | new |
| P.7 | Programmes at a university (P.2) · loading | en/P7-university-programmes-loading.png | ar/P7-university-programmes-loading.png | new, from S.1 |
| P.8 | Programmes at a university (P.2) · error with retry | en/P8-university-programmes-error.png | ar/P8-university-programmes-error.png | new |
| P.9 | Programmes at a university (P.2) · offline | en/P9-university-programmes-offline.png | ar/P9-university-programmes-offline.png | new |
| P.10 | Programme details · every field the catalogue can hold (full length) | en/P10-programme-details-all-fields.png | ar/P10-programme-details-all-fields.png | new, from 3.6 |

P.1 (EN) is a Claude Design frame; P.1 AR is 7.2 with 3.6's field tag, counsellor note
and "every programme" row added. P.2, P.3, P.5 and the other AR frames were built by Claude on
2026-11-05 from the 1a screens and the design tokens. They are not Claude Design exports: review
them, or redraw them in Claude Design.

Notes
- P.6–P.9 were added by Claude on 2026-11-07. P.6 was removed by spec 006 (2026-11-12).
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
- P.6 (removed 2026-11-12) was what Apply opened until spec 006 built the apply flow. Apply on P.1
  now starts AP.1 → AP.3 (or AP.2) in [`../apply/`](../apply/README.md), and the route
  `/explore/programme/:id/apply` no longer exists. A guest's Apply goes through the same flow and
  meets G.3 at the selection sheet's Continue, not at Apply.
- P.7–P.9 keep P.2's header (university name and level chips come from the cached list).
- P.1 scrolls: the frame shows the first screen. Below the intakes it continues with the
  counsellor note and "See every programme at this university" (opens P.2); the Apply bar stays
  fixed. Full length is in the UI v2 page (3.6, 1050 pt).
- P.1's Apply starts the apply flow (spec 006): it picks this programme and this university, then
  opens Pick universities (AP.3). Another programme already picked asks first (AP.2). Guests use
  the same flow and see the "Sign in to apply" sheet ([`../guest/`](../guest/README.md) G.3) at
  Continue.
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
- P.1's heart button is built by spec 006 (F.7–F.9, filled in through the catalogue's
  `programmeBarLeading` slot). The share button and "Ask a counsellor" on P.3 stay hidden (Contact
  Us is spec 009). P.9's Open Saved is still hidden and its copy reworded, as in
  [`../universities/`](../universities/README.md) U.13/U.16.
- P.1's hero compare button (C.4, C.5) is the `programmeHeroAction` slot; the selection bar
  (AP.5) is the `bottomOverlay` slot on P.1, P.2, U.4 and U.7, and U.7's "In your application"
  card is the `universityCard` slot. All are filled by `lib/app/router/catalogue_slot_builders.dart`
  (spec 006); without them the screens are 005's.

## Implemented by (spec 005)

The files that build each frame, EN and AR alike. Dev tools → "Catalogue screens" (dev flavor)
opens each state on its own, with no server.

| # | Files |
|---|---|
| P.1, P.10 | `lib/features/catalogue/presentation/pages/programme_details_page.dart`, `lib/features/catalogue/presentation/widgets/programme_details_view.dart`, `lib/features/catalogue/presentation/widgets/programme_details_content.dart`, `lib/features/catalogue/presentation/widgets/fee_card.dart`, `lib/features/catalogue/presentation/widgets/programme_tiles.dart`, `lib/features/catalogue/presentation/widgets/read_more_text.dart`, `lib/features/catalogue/presentation/widgets/every_programme_link.dart` |
| P.2, P.3 | `lib/features/catalogue/presentation/pages/university_programmes_page.dart`, `lib/features/catalogue/presentation/widgets/university_programmes_list.dart`, `lib/features/catalogue/presentation/widgets/programme_row.dart` |
| P.4 | moved to `../compare/` (C.1) |
| P.5 | `lib/features/catalogue/presentation/widgets/programme_details_skeleton.dart` |
| P.6 | removed in spec 006 (the two placeholder files are deleted); see `../apply/` |
| P.7 | `lib/features/catalogue/presentation/widgets/university_programmes_skeleton.dart`, `lib/features/catalogue/presentation/widgets/programme_rows_skeleton.dart` |
| P.8, P.9 | `lib/features/catalogue/presentation/widgets/catalogue_status_view.dart` |
| Programme not found (no frame) | `lib/features/catalogue/presentation/widgets/not_found_view.dart` |

P.4 (Compare) moved to `../compare/` for spec 006.

## Slots added by spec 006

P.1, P.2, U.4 and U.7 read optional slots from `lib/features/catalogue/presentation/catalogue_slots.dart`;
the app layer fills them. Details: `specs/006-apply-saved-compare/contracts/routing-and-slots.md` §2.

| Slot | On | Filled with |
|---|---|---|
| `onApply` | P.1's Apply | AP.1 (`lib/features/apply/presentation/widgets/apply_action.dart`) |
| `programmeBarLeading` | P.1's action bar | the heart, F.7–F.9 (`lib/features/saved/presentation/widgets/heart_button.dart`) |
| `programmeHeroAction` | P.1's hero | the compare button, C.4/C.5 (`lib/features/compare/presentation/widgets/compare_button.dart`) |
| `universityCard` | U.7 | "In your application" (`lib/features/apply/presentation/widgets/in_application_card.dart`) |
| `bottomOverlay` | U.4, U.7, P.2, P.1 | the selection bar, AP.5 (`lib/features/apply/presentation/widgets/selection_bar.dart`), only while a selection exists |
| `onProgrammeOpened` | P.1 | carries out F.9's pending save (`?save=1`) once the programme loads |
