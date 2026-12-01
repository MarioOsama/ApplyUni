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
- MA.2 shows what the response carries: programme, field · level, sent date, and each university
  (a row opens that university, U.7). The frame's "Your details" (name, phone) is left out: the
  reply has no per-application name or phone (see "As built"). Anything missing is left out; a
  programme or university that left the catalogue shows the name the response carries, else
  "Unavailable".
- MA.3's button opens Explore (U.1). The apply flow's success screen (`../apply/` AP.13) opens
  MA.1 with the new application at the top.
- MA.7 is `/applications/:id` when the id doesn't exist or isn't the student's.
- Guests see G.5 on this tab (`../guest/`).
- Wording and digits as in the other folders: "Sign in", Western digits in both languages;
  file names, sizes, fees and programme names stay LTR inside Arabic (`<bdi dir="ltr">`).
  Dates are drawn as "12 October 2026" / "12 أكتوبر 2026"; the app formats them with `intl`.
- Values are illustrative (names, dates, file names and sizes).

## As built (spec 007): where the app differs from the frames

### Code map

Every screen is in `lib/features/applications/presentation/`; routes in
`lib/app/router/applications_routes.dart` (`/applications/:id`) and the Applications tab in
`lib/app/router/tab_root_page.dart`.

| Frame | Drawn by |
|---|---|
| MA.1 Applications (list) | `pages/applications_page.dart` → `widgets/applications_list_view.dart`, `application_card.dart`, `application_logo_stack.dart`, `application_labels_text.dart`; state: `bloc/applications_cubit.dart` |
| MA.2 Application details | `pages/application_details_page.dart` → `widgets/application_details_content.dart`, `application_programme_card.dart`, `applied_university_row.dart`, `application_labels_text.dart`; state: `bloc/application_details_cubit.dart` |
| MA.3 empty, MA.5 error, MA.6 offline | `widgets/applications_status_view.dart` (shown by `applications_page.dart`) |
| MA.4 loading | `widgets/applications_skeleton.dart` (details: `application_details_skeleton.dart`) |
| MA.7 not found | `widgets/application_details_status_view.dart` (shown by `application_details_page.dart`) |

### Departures from the frames (spec 007, contracts/shared-components.md; for Maro's review)

- **MA.1:** the logo stack is 36 pt logos overlapping by 10 (the frame's ~33 / ~10); with four or
  more universities it shows the first three logos and the count, with no "+N" tile; with none,
  the logos and the count are left out. A missing programme name reads "Unavailable".
- **MA.2:**
  - The page covers the tab bar (root navigator), as the frame draws none, and its title starts
    after the back arrow (the shared back bar), where the frame centres it.
  - "Your details" is left out: `Application/mine` returns the latest send's name and phone at
    its top level, not one per application, and `Application/{id}` returns none.
  - The fee is shown as the server sends it ("5800$ / year"; the frame draws "5800 / year").
  - A university row has a chevron only when the catalogue still lists it; until the catalogue
    answers, rows show the application's own name with no fee or chevron.
- **MA.7:** the content sits under the bar, a little higher than the frame (as MA.3); the icon is
  Lucide `file-search` (`AppIcons.fileSearch`). It also shows for an id that isn't digits only
  (at most nine), without a request.
- **MA.3 / MA.5 / MA.6:** the empty state's content sits a little higher than the frame; MA.5 and
  MA.6 use the shared empty state with the frames' icons, as Saved does.
- **No statuses**, no bell, and the sent date is the day the server wrote (its `createdDate` has
  no offset), with the time dropped.
- **Coming from the apply flow:** AP.13's "Go to Applications" opens MA.1, which reloads and shows
  the new application at the top (`../apply/`).

### Privacy

The programme, university and field names, the name and phone the server echoes and the sheet id
never reach a log or Sentry (`test/features/applications/no_pii_in_logs_test.dart`).
