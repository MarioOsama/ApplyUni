# Compare screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Compare Screens.dc.html`.
Built for spec 006 (compare programmes, 2 or 3 at a time; guests too).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| C.1 | Compare 3 programmes (was P.4) | en/C1-compare-3.png | ar/C1-compare-3.png | UI v2 · 3.7 (was P.4), changed |
| C.2 | Compare · only differences | en/C2-compare-differences.png | ar/C2-compare-differences.png | new, from 3.7 |
| C.3 | Compare 2 programmes | en/C3-compare-2.png | ar/C3-compare-2.png | new, from 3.7 |
| C.4 | Added to compare (from P.1) | en/C4-added-to-compare.png | ar/C4-added-to-compare.png | new, over P.1 |
| C.5 | Compare full (3) | en/C5-compare-full.png | ar/C5-compare-full.png | new, over P.1 |
| C.6 | Compare · fewer than 2 | en/C6-compare-needs-more.png | ar/C6-compare-needs-more.png | new |

C.1 is 3.7 from UI v2 · 1a (exported before as `../programs/` P.4) with its "Apply to all 3"
button removed and a study-mode row, remove buttons and the differences switch added. The other
frames were built by Claude on 2026-11-10 from 3.7, 3.6 and the design tokens. Review them, or
redraw them in Claude Design.

Notes
- Rows: programme, fee per year, duration, level, study mode, intakes; scholarship appears as
  a row too when any programme has one. A row is hidden when every value is missing. Values
  that are the same for all are grey; "Only show differences" (C.2) hides those rows.
- No Apply button here: one application is one programme, and compared programmes differ.
  Each column opens its programme (P.1).
- Adding: the compare button in P.1's hero (C.4: filled when the programme is in the
  comparison) and F.2 in Saved. At 3, C.5's message shows instead. The comparison lives in
  memory for the session.
- C.6: with fewer than 2, the screen asks for another programme.
- AR: columns read right to left and the row labels stay at the start (right). With 3 columns
  the table fits a 402 pt screen; narrower phones scroll it sideways with the labels fixed.
- Wording: "Sign in" everywhere (not "Log in"), as in specs 003–005.
- Digits: Western digits in both languages, as the app does (spec 005); these frames already
  draw them that way. Fees, programme names, durations and intakes print as the API sends them,
  LTR inside Arabic (`<bdi dir="ltr">`).
- Values are illustrative (names, fees, study modes, the sixth university "INTI" and its
  placeholder logo). Universities offer different programme ids, so "the same programme" at
  several universities is matched by name; how is spec 006's research question.
