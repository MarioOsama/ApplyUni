# Applications screens — Apply Uni mobile (direction 1a)

iPhone 16 Pro, 402 × 874 pt. PNGs are @2x (804 × 1748 px). Source: `Applications Screens.dc.html`.
Built for spec 007 (My applications).

| # | Screen | EN | AR | Origin |
|---|---|---|---|---|
| MA.1 | Applications (list) | en/MA1-applications-list.png | ar/MA1-applications-list.png | new, from 5.1 |
| MA.2 | Application details | en/MA2-application-details.png | ar/MA2-application-details.png | new, from 5.2 / 4.1 |
| MA.3 | Applications · empty | en/MA3-applications-empty.png | ar/MA3-applications-empty.png | new, from S.4 |
| MA.4 | Applications · loading | en/MA4-applications-loading.png | ar/MA4-applications-loading.png | new, from S.1 |
| MA.5 | Applications · error | en/MA5-applications-error.png | ar/MA5-applications-error.png | new |
| MA.6 | Applications · offline | en/MA6-applications-offline.png | ar/MA6-applications-offline.png | new |
| MA.7 | Application · not found | en/MA7-application-not-found.png | ar/MA7-application-not-found.png | new |

Every frame was built by Claude on 2026-11-25 from UI v2 · 1a (5.1, 5.2, S.4, 4.1) and the design
tokens. They are not Claude Design exports: review them, or redraw them in Claude Design.

Notes
- **No statuses anywhere** (deferred, spec 007's decision): 5.1's status badges, progress
  segments and "Action needed" row, 5.2's tracker and 5.3 (Closed) are left out. 5.1's bell is
  left out too (notifications are their own spec).
- MA.1: one card per application, newest first: programme, field · level, the universities'
  logos and count, and the sent date. Pull to refresh. A card opens MA.2.
- MA.2 shows what the response carries: programme, field · level, sent date, each university
  (a row opens that university, U.7), and the details sent (name, phone). Anything missing is
  left out; a programme or university that left the catalogue shows the name the response
  carries, else "Unavailable".
- MA.3's button opens Explore (U.1). The apply flow's success screen (`../apply/` AP.13) opens
  MA.1 with the new application at the top.
- MA.7 is `/applications/:id` when the id doesn't exist or isn't the student's.
- Guests see G.5 on this tab (`../guest/`).
- Wording and digits as in the other folders: "Sign in", Western digits in both languages;
  file names, sizes, fees and programme names stay LTR inside Arabic (`<bdi dir="ltr">`).
  Dates are drawn as "12 October 2026" / "12 أكتوبر 2026"; the app formats them with `intl`.
- Values are illustrative (names, dates, file names and sizes).
