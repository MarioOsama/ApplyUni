# Apply screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Apply Screens.dc.html`.
Built for spec 006 (multi-select apply; CLAUDE.md §15 still lists apply as spec 007, see its prompt).
It replaces the Apply placeholder ([`../programs/`](../programs/README.md) P.6).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| AP.1 | Programme selection (Apply on P.1) | en/AP1-programme-selection.png | ar/AP1-programme-selection.png | new, P.1 |
| AP.2 | Change programme (sheet) | en/AP2-change-programme.png | ar/AP2-change-programme.png | new |
| AP.3 | Pick universities (multi-select) | en/AP3-pick-universities.png | ar/AP3-pick-universities.png | new, from 4.2 |
| AP.4 | Pick universities · limit reached (5) | en/AP4-pick-universities-limit.png | ar/AP4-pick-universities-limit.png | new, from 4.2 |
| AP.5 | Selection bar (on university details) | en/AP5-selection-bar.png | ar/AP5-selection-bar.png | new, over U.7 |
| AP.6 | Your application (basket sheet) | en/AP6-basket-sheet.png | ar/AP6-basket-sheet.png | new, over U.1, A.12's sheet |
| AP.7 | Apply form | en/AP7-apply-form.png | ar/AP7-apply-form.png | new, from 4.1 / 7.3 |
| AP.8 | Apply form · validation | en/AP8-apply-form-validation.png | ar/AP8-apply-form-validation.png | new, from S.3 |
| AP.9 | Review | en/AP9-review.png | ar/AP9-review.png | new, from 4.1 |
| AP.10 | Review · sending | en/AP10-review-sending.png | ar/AP10-review-sending.png | new |
| AP.11 | Review · send failed | en/AP11-review-send-failed.png | ar/AP11-review-send-failed.png | new |
| AP.12 | Review · offline | en/AP12-review-offline.png | ar/AP12-review-offline.png | new |
| AP.13 | Sent (success) | en/AP13-success.png | ar/AP13-success.png | new, from 4.3 |

Every frame was built by Claude on 2026-11-10 from UI v2 · 1a (3.6, 4.1–4.3, S.3, 7.3) and the
design tokens. They are not Claude Design exports: review them, or redraw them in Claude Design.

## Flow

P.1 "Apply for this programme" (AP.1) chooses the programme and selects that university →
AP.3 pick more universities that offer it (up to 5; AP.4 at the limit) → the selection bar
(AP.5) shows on Explore, university and programme screens while a selection exists → its
Review opens the basket sheet (AP.6: change the programme, remove or add universities) →
Continue → form (AP.7, AP.8) → Review (AP.9) → Send (AP.10 sending, AP.11 failed, AP.12
offline) → Sent (AP.13). Guests get the "Sign in to apply" sheet (`../guest/` G.3) at Continue.

Notes
- The form matches `Application/apply`: full name and phone. The phone's code picker is the
  `countryCode` (Maro, 2026-11-10: shown like A.3, +20 by default, A.13's sheet) until the backend
  confirms what `countryCode` means. 4.1's Documents section and email line are not part of
  this flow (documents are spec 009).
- AP.2: choosing a different programme while a selection exists asks first, naming which
  universities stay and which are removed. Switching applies at once; Keep closes the sheet.
- AP.4: at 5 the other rows are disabled with a note; removing one enables them again. 5 is the
  frames' maximum until Abeer Education confirms the real one.
- AP.5: the bar sits above the tab bar on tab screens, at the bottom on pushed screens; U.7 also
  gets an "In your application" card when that university is selected.
- AP.7 is filled from the account; edits stay in this application. Step counter 1/2 → 2/2.
- AP.10: everything is disabled while sending; the button can't be pressed twice.
- AP.11/AP.12 keep the form and the selection; Try again resends.
- AP.13 clears the selection. "Go to Applications" opens the Applications placeholder until
  spec 008. 4.3's "Turn on notifications" card is left out (notifications are spec 010).
- Wording: "Sign in" everywhere (not "Log in"), as in specs 003–005.
- Digits: Western digits in both languages, as the app does (spec 005); these frames already
  draw them that way. Fees, programme names, durations and intakes print as the API sends them,
  LTR inside Arabic (`<bdi dir="ltr">`).
- Values are illustrative (names, fees, study modes, the sixth university "INTI" and its
  placeholder logo). Universities offer different programme ids, so "the same programme" at
  several universities is matched by name; how is spec 006's research question.
