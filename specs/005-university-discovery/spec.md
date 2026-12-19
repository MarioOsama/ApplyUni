# Feature Specification: University & Programme Discovery (with Guest Browsing)

**Feature Branch**: `005-university-discovery`

**Created**: 2026-11-05

**Status**: Draft

**Input**: User description: "University discovery and guest mode for the Apply Uni student app:
browse, filter and search universities, view a university's details as the starting point for
applying, and let students do all of this as a guest before creating an account. Use the designs
in docs/design/universities/ and docs/design/guest/, the guest-mode designs, and the components,
shell and auth from specs 002–004." (Full description: why, ten user stories, acceptance criteria
and out-of-scope list, captured in the requirements below as changed by the clarifications.)

## Clarifications

### Session 2026-11-05 (Maro, during specify)

- Q: The designs filter by **field** and **level** and list programmes. Only the dev server's new
  catalogue (fields, levels, programmes) can supply that, and prod doesn't have it yet. The
  universities list's only filter is its category (Private / Government / Foreign), and no frame
  shows it. Which filters does 005 build? → A: **Fields and levels**, as designed, using the dev
  server's `departments`, `degrees` and `programs`. CLAUDE.md v1.14 adds them to roadmap row 005,
  with a new blocker: 005 can't ship to the stores until prod serves them. The category filter
  isn't built.
- Q: Apply at university level, with a multi-university selection ("apply to all"), as in the
  brief, or at programme level, as in the design? → A: **Programme level.** The student applies
  for one programme at one university, from the programme's details (P.1). There is no
  multi-university selection in 005, and the university details screen (U.7) has no Apply button.
- Q: The brief moves favourites and compare to a later spec. The roadmap had favourites in 005.
  → A: **Favourites and compare get their own spec.** CLAUDE.md v1.14 renumbers the roadmap:
  006 Saved (favourites) & compare, 007 Apply, 008 My applications, 009 My documents, 010
  Notifications, 011 Profile, settings, contact us & account deletion, 012 Release. The Apply
  placeholder in this spec stands in for spec 007.
- Q: Add a "Continue as guest" link to Welcome (frame G.1)? → A: **No.** Guests keep entering
  from Sign in and Create account, as spec 003 built. G.1 is dropped.
- Q: The brief says search and the filter can be combined; the designs keep them apart. How do
  they combine? → A: **They stay separate, as designed.** Search finds universities by name
  across the whole catalogue; the field + level results have no search; each is cleared on its
  own (FR-009). The brief's "combined" criterion is dropped.
- Q: Programme-level apply needs a programme details screen. Is there a frame? → A: Yes, exported
  to `docs/design/programs/` (P.1–P.5). P.4 (compare) belongs to spec 006.

### Session 2026-11-07 (Maro, clarify)

- Q: The guest frames say "Log in", the built Sign in screen and specs 003–004 say "Sign in".
  Which term does the app use? → A: **"Sign in" everywhere.** The guest frames' strings change
  ("Sign in to apply", "Sign in or create an account"); Sign in and 003–004's strings stay.
- Q: Six parts had no frame (not found, empty catalogue, the language picker, the Apply
  placeholder, the signed-in Notifications placeholder, and the loading, error and offline states
  of U.2, U.7 and P.2). How do we get them? → A: Maro added them to `docs/design/`: U.10–U.16,
  P.6–P.9, G.8 and N.1 (Design Sources).
- Q: Which level chips show, and in what order? → A: **Only levels with at least one programme,
  in study order**: Certificate, Foundation, Diploma, Bachelor, Masters, Phd, Doctor, with any
  other level the catalogue adds at the end (FR-010).
- Q: Which level do Explore, U.7's Programmes selector and P.2 start on? → A: **None on Explore,
  then the student's choice carries.** Explore starts with no level (every programme). U.7 and
  P.2 start on the level chosen on Explore when that university offers it, otherwise on every
  level (FR-010, FR-016, FR-019).
- Q: The offline frames (U.9, U.13, U.16, P.9) offer "Open Saved" and say saved programmes and
  applications still open, but 005 keeps nothing offline and Saved is spec 006. What does 005
  show? → A: **Hide "Open Saved" and reword the copy** so it promises nothing saved. Spec 006
  brings both back. The reworded strings go to Maro for review (FR-036).
- Q: What shows for a programme identifier that matches nothing? → A: **U.10's layout with
  programme copy** ("We can't find this programme", the same line and the same two actions). No
  new frame; the strings go to Maro for review (FR-024).
- Q: The catalogue has 40 distinct field names, with typos and overlaps. Which fields show? → A:
  **Every distinct name once, as the catalogue spells it**, sentence-cased (FR-011). The typos
  and overlaps go to the backend team as a note to clean up at the source.
- Q: What does "+ {n} more {level} programmes" on U.2 do? → A: **It expands the card in place**
  to list all of that university's programmes in that field at that level; going back to U.2
  keeps it expanded (FR-013, FR-034).
- Q: In what order do universities show? The catalogue sorts by raw name, so Arabic-prefixed
  names come last and the first one becomes the featured card. → A: **As the catalogue sends
  them.** Abeer controls the order at the source; the featured card is the first one (FR-002).
- Q: If a guest's sign-up is interrupted by closing the app, is the pending Apply remembered?
  → A: **No, it is forgotten when the app closes.** Nothing is stored for a guest; once signed in
  they land on Explore (Edge Cases).
- Q: How many programmes does U.7's Programmes section list? → A: **The first 3 at the selected
  level**, then "See every programme at this university", which opens P.2 on the same level
  (FR-016).
- Q: The catalogue can hold a programme's study mode, scholarship, description and image, which
  P.1 doesn't show. What does the details screen do with them? → A: **Show them, as P.10
  designs.** Maro added P.10, P.1 with every field at full length. The details screen is built
  from P.10, and each part whose field is missing is hidden; P.1 is the result when all four are
  empty (FR-020).

### Session 2026-11-07 (Maro, plan)

- Q: The catalogue never fills the scholarship percentage. Its scholarship field holds free text
  ("10% discount, $4170 after discount per year.", "$1000 discount on the first year"), so P.10's
  badge and struck-through reduced fee can't be built from it. What does the fee card show? → A:
  **A text line in the fee card**: the scholarship text as the catalogue sends it, under the fee.
  The big figure stays the full fee. With a percentage and no text, the line says "{n}%
  scholarship"; with neither, the card is P.1's (FR-020).
- Q: Some programme images come as a path without an address ("programs_images/…jpg"), unlike
  the universities' full addresses. What does the app do with them? → A: **Resolve them against
  the website's storage address**, where the universities' images already live
  (`https://abeereducation.com/storage/`, checked 2026-11-07: the image loads). Full addresses
  are used as sent (FR-003).
- Q: U.7's Programmes section has a level selector ("Diploma ▾") with no frame for what opens.
  What opens? → A: **A sheet like the language sheet (G.8)**, listing "All levels" and the level
  chips' levels; tapping one applies it and closes the sheet. Drawn from the design tokens, for
  Maro to review with the other Claude-drawn frames (FR-016).
- Q: Most programme durations are a bare number ("3", "1.5"; 1,920 of 2,193, all between 1 and 5
  except one "5200"); the rest are text ("3 years", "Full time: 1 year | Part time: 2 years"). The
  unit isn't documented. How does a bare number show? → A: **As "{n} years"** in the app's
  language, with Western digits ("3 years"). Text prints as sent, left to right. A bare number
  above 10 isn't a duration and is left out (FR-004).
- Q: The app has no link scheme or app-link domain, so nothing outside the app can open a
  location in it. What does 005 build for opening by identifier? → A: **Inside the app only.**
  Locations open from anywhere in the app (the guest return path now, notifications in spec 010,
  a Dev tools field in dev builds). Outside links come with the spec that gets a confirmed public
  web address (FR-023, Out of Scope).

### Resolved during plan (2026-11-07)

Decisions taken while planning, from the designs, the captured catalogue and earlier specs. Maro
can overturn any of them before `/speckit.tasks`.

- Q: U.1 has a search field but no area for results, and the results frames (U.5, U.6) are the
  Universities screen. What does Explore's field do? → A: It is an **entry**: tapping it opens
  the Universities list (U.4) with the search field focused and the keyboard up. Search text
  lives on that screen (US2, US3 #8, FR-009).
- Q: A programme can belong to a university that isn't in the universities list (35 programmes
  of one such university on 2026-11-07). How does it show? → A: With what the programme itself
  carries: the university's name, a neutral logo placeholder and no location. Its university
  header doesn't open U.7, since U.7 would show "not found" (Edge Cases, FR-003).
- Q: The designs' Arabic copy draws counts in Arabic-Indic digits ("٢٬٥٦٥"). The app shows every
  number in Western digits in both languages (specs 002–004). Which wins? → A: **Western digits,
  as the rest of the app**, with a comma between thousands ("2,565 programmes" in both
  languages). 005 departs from the Arabic frames here, as 003 and 004 did (FR-037).
- Q: How many programmes does a university's card on U.2 show before "+ {n} more"? → A: **2**, as
  U.2 draws (FR-013).
- Q: How is a removed programme recognised? → A: The catalogue answers a programme it doesn't
  have with a rejection ("Program not found."); any rejection of a programme lookup reads as "not
  found" (FR-024). A university is "not found" when its identifier isn't in the universities list.
- Q: With no level chosen (Explore's default), what do U.2 and U.3 say? → A: U.2 says "{n}
  universities offer this field" and "+ {n} more programmes". U.3 can then only mean the field
  has no programmes at all (one field today, "Non-Engineering"): it says "No {field} programmes
  yet" with one action, "Change field", back to Explore. The strings go to Maro for review
  (FR-013, FR-015).

### Resolved from the designs and the captured data (2026-11-05)

These come from the designs' notes and from real catalogue responses captured on 2026-11-05.
They are recorded as decisions so Maro can confirm or overturn them in `/speckit.clarify`.

- Q: Where does a university's information come from when its details are opened? → A: The
  catalogue has no single-university lookup, so details are built from the universities list and
  that university's programmes. Opening a university by its identifier loads the list first; an
  identifier that isn't in the list is "not found" (User Story 6).
- Q: Is there a university description for U.7's "Read more"? → A: Not in today's responses. The
  description block is shown only when the catalogue supplies one.
- Q: University names come in one mixed form ("جامعة APU", "TAYLOR'S جامعة تایلورز"). How does
  "search in the current language" work? → A: Search matches the name exactly as the catalogue
  sends it, in either script, whatever the app language. U.6 already tells students to "try the
  name in English or Arabic".
- Q: Field names? → A: The catalogue has them in English only, often in capitals, and the same
  field name appears under several entries (up to 8; corrected 2026-11-07: an entry isn't one
  university's, and one entry can hold programmes from up to 21 universities). Each field is shown once, and its
  name stays in English in both languages until the catalogue has Arabic (design note). Levels
  have Arabic names, which are used in Arabic.
- Q: Fees and currency? → A: Fees print exactly as the catalogue sends them ("5800", "5800$").
  The currency isn't confirmed, so the designs' "your counsellor confirms the currency" notes stay.
- Q: The heart (save) and share buttons on U.7 and P.1? → A: Hidden in 005. Saving is spec 006.
  Sharing isn't in any spec and needs a public web address for a university or programme, which
  nobody has confirmed.
- Q: U.3 and P.3 offer "Ask a counsellor". → A: It leads to Contact Us (spec 011), so it is
  hidden in 005. ("Open Saved" on the offline frames: Clarifications, 2026-11-07.)
- Q: What does the guest Notifications prompt (G.6) hang off? → A: The bell on Explore (U.1). For
  a signed-in student, the bell opens the Notifications placeholder until spec 010. It shows no
  unread dot in 005, because there is no notification data yet.

### Session 2026-11-09 (Maro, after Phase 13)

Maro asked for Explore's "Browse by field" to show fewer tiles, with a way to see every field.

- Q: How is the change tracked? → A: **Amend 005**: this spec, the plan and a new Phase 14 in
  tasks.md, on this branch and in its PR.
- Q: Which fields does Explore show? → A: **The first 6, in catalogue order** (the order the
  tiles already follow), the same 6 at every level (FR-011).
- Q: Where is the way to every field? → A: **A "See all {n}" link at the end of the "Browse by
  field" heading**, as the Universities section does. It opens the new All fields screen (U.17).
  It shows only when there are more than 6 fields (FR-041).
- Q: What does U.17 look like? No Claude Design frame draws it. → A: **The tile grid with the
  level chips**: a back app bar titled "Browse by field", the level chips, a count line, then
  every field in Explore's two-column grid. It opens on Explore's level, and the level chosen
  there goes back to Explore, as U.2's does. A field opens U.2. Drawn from the design tokens, for
  Maro to review with the other Claude-drawn frames (CLAUDE.md §8 v1.12; FR-041).
- Q: Where does Explore's programme count go, now that the link takes its place? → A: **Only on
  U.17**: Explore no longer shows it; U.17's count line reads "{n} fields · {count} programmes",
  following the chosen level (FR-012).
- Cost, checked against SC-003 (Explore to a programme in 4 taps or fewer): a field among the
  first 6 still takes 3 (level, field, programme); the other 34 take 4 (level, "See all", field,
  programme), at the limit but within it.

## Design Sources

The exports below are the source of truth for every screen in this spec. Where this spec and an
export disagree on a visual value, the export wins, except where CLAUDE.md, accessibility rules
or a decision above override it.

| Screen                                    | Exports (EN and AR, 402 × 874)                                          |
| ----------------------------------------- | ----------------------------------------------------------------------- |
| Notes                                     | `docs/design/universities/README.md`, `docs/design/programs/README.md`, `docs/design/guest/README.md` |
| Source files                              | `Universities Screens.dc.html`, `Programme Screens.dc.html`, `Guest Screens.dc.html` |
| U.1 Explore (home)                        | `docs/design/universities/en/U1-explore.png`, `ar/U1-explore.png`       |
| U.2 Field + level results                 | `docs/design/universities/en/U2-field-results.png`, `ar/…`              |
| U.3 Field + level · no results            | `docs/design/universities/en/U3-filter-no-results.png`, `ar/…`          |
| U.4 Universities list                     | `docs/design/universities/en/U4-universities-list.png`, `ar/…`          |
| U.5 Search · results                      | `docs/design/universities/en/U5-search-results.png`, `ar/…`             |
| U.6 Search · no results                   | `docs/design/universities/en/U6-search-no-results.png`, `ar/…`          |
| U.7 University details                    | `docs/design/universities/en/U7-university-details.png`, `ar/…`         |
| U.8 Loading                               | `docs/design/universities/en/U8-loading.png`, `ar/…`                    |
| U.9 Offline / error                       | `docs/design/universities/en/U9-offline-error.png`, `ar/…`              |
| U.10 University · not found               | `docs/design/universities/en/U10-university-not-found.png`, `ar/…`      |
| U.11 Universities · empty catalogue       | `docs/design/universities/en/U11-empty-catalogue.png`, `ar/…`           |
| U.12 / U.13 Field results · error / offline | `docs/design/universities/en/U12-field-results-error.png`, `U13-field-results-offline.png`, `ar/…` |
| U.14 / U.15 / U.16 University details · loading / error / offline | `docs/design/universities/en/U14-university-details-loading.png`, `U15-…-error.png`, `U16-…-offline.png`, `ar/…` |
| U.17 All fields                           | No export: drawn from the design tokens (Maro, 2026-11-09), from U.1's heading and tiles and U.2's header; for review |
| P.1 Programme details                     | `docs/design/programs/en/P1-programme-details.png`, `ar/…`              |
| P.2 Programmes at a university            | `docs/design/programs/en/P2-university-programmes.png`, `ar/…`          |
| P.3 Programmes · none at this level       | `docs/design/programs/en/P3-programmes-no-results.png`, `ar/…`          |
| P.10 Programme details · every field (full length) | `docs/design/programs/en/P10-programme-details-all-fields.png`, `ar/…` (field placement in the README) |
| P.5 Programme details · loading           | `docs/design/programs/en/P5-programme-loading.png`, `ar/…`              |
| P.6 Apply · placeholder                   | `docs/design/programs/en/P6-apply-placeholder.png`, `ar/…`              |
| P.7 / P.8 / P.9 Programmes at a university · loading / error / offline | `docs/design/programs/en/P7-university-programmes-loading.png`, `P8-…-error.png`, `P9-…-offline.png`, `ar/…` |
| G.2 Sign in · continue as guest           | `docs/design/guest/en/G2-sign-in-guest.png`, `ar/…` (spec 003, unchanged) |
| G.3 "Sign in to apply" sheet               | `docs/design/guest/en/G3-login-to-apply.png`, `ar/…`                    |
| G.4 Saved · guest                         | `docs/design/guest/en/G4-saved-guest.png`, `ar/…`                       |
| G.5 Applications · guest                  | `docs/design/guest/en/G5-applications-guest.png`, `ar/…`                |
| G.6 Notifications · guest                 | `docs/design/guest/en/G6-notifications-guest.png`, `ar/…`               |
| G.7 Profile · guest                       | `docs/design/guest/en/G7-profile-guest.png`, `ar/…`                     |
| G.8 Language sheet                        | `docs/design/guest/en/G8-language-sheet.png`, `ar/…`                    |
| N.1 Notifications · placeholder (signed in) | `docs/design/notifications/en/N1-notifications-placeholder.png`, `ar/…` (notes: `docs/design/notifications/README.md`) |

Not used: G.1 (Welcome guest link, dropped above) and P.4 (compare, spec 006).

Several frames were drawn by Claude from the Claude Design screens and the design tokens. They
are not Claude Design exports, and Maro reviews them before release (see Dependencies): U.4,
U.6, U.10–U.17, every AR frame except U.1, P.2, P.3, P.5–P.10, P.1 AR, G.3–G.8 and N.1.

The guest frames say "Log in"; the app says "Sign in" instead (Clarifications, 2026-11-07). The
frames' READMEs were updated on 2026-11-07 with the renumbered roadmap (CLAUDE.md v1.14) and the
decisions above; the frames and their `.dc.html` sources were not changed.

## User Scenarios & Testing *(mandatory)*

The users of this spec are students (V1 has students only), signed in or browsing as a guest.
A student who is choosing where to study opens Explore, narrows the catalogue by field and level
or looks a university up by name, reads a university's and a programme's details, and starts an
application for one programme. A guest can do all of this except apply, and is asked to sign in
or create an account at that moment.

"Catalogue" below means the universities, fields, levels and programmes the app shows, as the
server provides them.

### User Story 1 - Browse the universities (Priority: P1)

On Explore (U.1), the student sees the universities as a short carousel with "See all", which
opens the full Universities list (U.4). Each university shows what the design shows: photo (on
the featured card), logo, name, location, fee from per year, number of students and number of
programmes. While the catalogue loads, the student sees placeholders (U.8). If loading fails
they see an error with "Try again"; if the phone is offline they see the offline state (U.9).
They can pull down to refresh.

**Why this priority**: Seeing the universities is the first thing every student does, and the
reason they install the app. Everything else in this spec starts here.

**Independent Test**: Open Explore on a dev build: placeholders show, then the universities.
"See all" opens the list with the right count. Turn on airplane mode and pull to refresh: the
offline state shows. Turn it off and tap "Try again": the list returns.

**Acceptance Scenarios**:

1. **Given** the student opens Explore, **When** the catalogue is loading, **Then** placeholders
   shaped like the content show (U.8), with no layout jump when the content arrives.
2. **Given** the catalogue has loaded, **When** the student views Explore, **Then** the
   universities carousel and "See all {count}" show, and tapping "See all" opens the Universities
   list (U.4) with its count.
3. **Given** a university that has no fee, student count, programme count, photo or logo,
   **When** it is shown, **Then** that item is left out (no empty label, no "0", no "null"); a
   missing photo or logo shows a neutral placeholder.
4. **Given** loading fails because the server can't be reached or answers with an error,
   **When** the screen shows, **Then** the error state (U.9) shows with "Try again", and "Try
   again" reloads.
5. **Given** the phone is offline, **When** the student opens Explore or pulls to refresh,
   **Then** the offline banner and offline state show (U.9); content already loaded in this
   session stays visible under the banner.
6. **Given** the catalogue lists no universities, **When** the list shows, **Then** the empty
   state (U.11) shows, and pull to refresh still works.
7. **Given** any list in this spec, **When** the student pulls down, **Then** it reloads from
   the server and shows a refresh indicator while it does.

---

### User Story 2 - Search universities by name (Priority: P1)

The student taps "Search universities by name" on Explore, which opens the Universities list with
its search field ready, or searches on that list directly.
Results update as they type (U.5): the universities that match, then "Other universities". If
nothing matches, they see "No universities match '{text}'" with "Clear search" (U.6).

**Why this priority**: Many students already have a university in mind; finding it by name must
be fast.

**Independent Test**: Type "apu": one result, then the other universities. Type "oxford": the
no-results state with "Clear search"; tap it: the full list returns. Type an Arabic name in the
English app: it is found.

**Acceptance Scenarios**:

1. **Given** the Universities list, **When** the student types, **Then** the results update
   shortly after each keystroke, without a search button, and show "{n} result(s) for '{text}'".
2. **Given** a search, **When** the name contains the text anywhere, in either script, ignoring
   letter case, **Then** the university matches.
3. **Given** a search with matches, **When** the results show, **Then** the matches come first
   and the remaining universities follow under "Other universities" (U.5).
4. **Given** a search with no match, **When** the results show, **Then** U.6 shows the text the
   student typed and "Clear search", which empties the search and shows every university.
5. **Given** a search, **When** the student taps the clear (×) control in the field, **Then** the
   search empties and every university shows.
6. **Given** the student opens a university from search results and comes back, **When** the
   list shows again, **Then** the search text, the results and the scroll position are kept.

---

### User Story 3 - Browse by field and level (Priority: P1)

On Explore (U.1), the student picks a level from the chips (Diploma, Bachelor, Foundation, …)
and a field from the "Browse by field" tiles: the first 6 fields, with "See all {n}" opening every
field on All fields (U.17, amended 2026-11-09). Tapping a field opens its results (U.2): the
universities that offer programmes in that field at that level, each with its first matching
programmes (name, duration, intakes, fee) and "+ {n} more {level} programmes". The student can
change the level on that screen. If nothing matches, they see U.3 with "Show all {field}
programmes" (every level) and "Keep {level}, change field".

**Why this priority**: Most students know what they want to study and at what level, not which
university; this is the design's main way in ("Find your programme").

**Independent Test**: Pick "Diploma", tap "Accounting, banking & finance": the universities
offering a Diploma in that field show with their programmes. Switch to a level with no match:
U.3 shows. "Show all…" shows every level; back returns to Explore with the level kept. "See all"
opens every field on U.17 with Diploma chosen; a field there opens U.2.

**Acceptance Scenarios**:

1. **Given** Explore, **When** the catalogue has loaded, **Then** no level is chosen, the level
   chips show the levels that have programmes in study order (in Arabic, with their Arabic
   names), and the field tiles show the first 6 fields in catalogue order, each once, with "See
   all {n}" at the end of the heading, where {n} is the number of fields. (Amended 2026-11-09:
   the tiles showed every field, and the programme count, now on U.17, sat at the heading's end.)
2. **Given** Explore, **When** the student taps a level chip, **Then** it becomes the chosen
   level; tapping it again clears it, so every level is included.
3. **Given** a chosen level (or none), **When** the student taps a field, **Then** U.2 opens with
   the field as its title, the level chips with the same level chosen, and "{n} universities
   offer a {level} in this field".
4. **Given** U.2, **When** a university has more matching programmes than its card shows,
   **Then** "+ {n} more {level} programmes" shows, and tapping it expands the card in place to
   list the rest of that university's matching programmes.
5. **Given** U.2, **When** the student taps a university's header, **Then** its details (U.7)
   open; **when** they tap a programme, **Then** its details (P.1) open.
6. **Given** U.2, **When** the student changes the level, **Then** the results update for the
   same field.
7. **Given** a field and level with no programmes, **When** U.2 would show, **Then** U.3 shows
   instead: "Show all {field} programmes" clears the level and shows every level for that field;
   "Keep {level}, change field" returns to Explore with the level kept.
8. **Given** the student goes back from U.2 to Explore, **When** Explore shows, **Then** the
   chosen level is kept. Going back is how the field filter is
   cleared.
9. **Given** Explore with a chosen level (or none), **When** the student taps "See all {n}",
   **Then** All fields (U.17) opens with the level chips on the same level, "{n} fields ·
   {count} programmes" for that level, and every field as a tile, each once, in catalogue order.
10. **Given** U.17, **When** the student changes the level, **Then** the count follows it; **when**
    they tap a field, **Then** U.2 opens with U.17's level, and coming back from U.2 shows U.2's
    last level on U.17; **when** they go back, **Then** Explore shows U.17's last level.

---

### User Story 4 - Read a university's details (Priority: P1)

Tapping a university opens its details (U.7): photo, logo, name, location, the "Fees from",
"Students" and "Programmes" tiles, a description with "Read more" when there is one, and a
Programmes section with a level selector listing the first 3 of that university's programmes
at that level (name, duration, fee per year) and "See every programme at this university". Tapping a programme opens its details (P.1). The full programme list at the
university, filtered by level, is P.2; when a level has none, P.3 offers "Show all programmes".

**Why this priority**: A student decides where to apply by reading about the university and its
programmes; it is the step before applying.

**Independent Test**: Open APU from the list: its details show with the information the
catalogue has, nothing empty. Change the Programmes level: the list updates. Open a programme:
P.1 opens. Open P.2 and pick a level with no programmes: P.3 shows.

**Acceptance Scenarios**:

1. **Given** a university in a list, **When** the student taps it, **Then** U.7 opens with the
   information already shown in the list visible at once, and its programmes load in place with
   placeholders.
2. **Given** U.7, **When** any item (photo, location, fee, student count, programme count,
   description) is missing, **Then** it is left out, and the remaining items close up without
   gaps.
3. **Given** a description longer than the preview, **When** the student taps "Read more",
   **Then** the full text shows, readable at text scale 1.3.
4. **Given** a level chosen on Explore, **When** U.7 or P.2 opens, **Then** it starts on that level
   if the university offers it, otherwise on every level; **when** the student changes the
   Programmes level, **Then** only that level's
   programmes show; with none at that level, the section says so and offers every level.
5. **Given** U.7 or P.1, **When** the student opens "every programme at this university",
   **Then** P.2 opens with the university's logo, name and programme count, and level chips.
6. **Given** P.2, **When** the chosen level has no programmes, **Then** P.3 shows "No {level}
   programmes here yet" and "Show all programmes", which clears the level.
7. **Given** P.2, **When** the university has many programmes, **Then** they keep loading as the
   student scrolls, without a "load more" button.
8. **Given** U.7, **When** the student goes back, **Then** they return to the list, search or
   field results exactly as they left them.

---

### User Story 5 - Read a programme's details and start applying (Priority: P1)

Tapping a programme opens its details (P.10, or P.1 when the optional items are missing): the
programme's image or the university's photo, logo, name and location; the level and field tags;
the programme name; "Tuition per year" (with any scholarship) and the note that the counsellor
confirms the currency; Duration, Study mode and Intakes; "About this programme"; the counsellor
note; and "See every programme at this university". A fixed bar at the bottom holds "Apply for this programme" and
"Free · about 3 minutes". Apply opens the application, which spec 007 builds; until then it
opens a placeholder that shows which programme and university were chosen.

**Why this priority**: Applying is the outcome that matters to students and to Abeer; this is
where it starts.

**Independent Test**: Open "Diploma in Accounting" at APU: P.1 shows its details. Tap Apply as a
signed-in student: the placeholder opens and names that programme and university.

**Acceptance Scenarios**:

1. **Given** a programme, **When** P.1 opens, **Then** it shows the items listed above that the
   catalogue has; any missing item (fee, duration, study mode, intakes, field, scholarship,
   description, image) is left out, and with none of the optional four it matches P.1.
2. **Given** a programme with a scholarship, **When** its details show, **Then** the fee card
   keeps the full fee as the big figure and adds a line with the scholarship text as the
   catalogue sends it; with only a percentage, the line says "{n}% scholarship".
3. **Given** P.1 is loading (opened by its identifier), **When** it shows, **Then** P.5's
   placeholders show.
4. **Given** a signed-in student on P.1, **When** they tap "Apply for this programme", **Then**
   the Apply placeholder (P.6) opens with that programme and its university; "Back to programme"
   returns to P.1.
5. **Given** P.1, **When** the student scrolls, **Then** the Apply bar stays fixed at the bottom
   and never covers the last item.
6. **Given** a guest on P.1, **When** they tap Apply, **Then** User Story 7 applies.

---

### User Story 6 - Open a university or programme by its identifier (Priority: P2)

The details screens (U.7 and P.1) can be opened directly from their identifier, for example
later from a notification (spec 010), and now from the guest return path. If the data isn't
loaded yet, it loads first. If the
university or programme no longer exists, the student sees a clear "not found" state with a way
back to Explore.

**Why this priority**: Notifications (spec 010) and the guest return path (User Story 7) need
it; it isn't a browsing journey on its own.

**Independent Test**: From a cold start, open a university's location inside the app (in dev
builds, from Dev tools): its
details show after loading. Open one for an identifier that doesn't exist: "not found" shows,
and its action returns to Explore.

**Acceptance Scenarios**:

1. **Given** nothing is loaded yet (a cold start), **When** a university's or programme's
   identifier is opened inside the app,
   **Then** the right details screen shows its loading state, then its details.
2. **Given** an identifier that matches no university or programme, **When** it is opened,
   **Then** a "not found" state shows, with an action that returns to Explore; back does the
   same.
3. **Given** the phone is offline, **When** an identifier is opened, **Then** the offline state
   shows with "Try again", not "not found".
4. **Given** a guest, **When** an identifier is opened, **Then** the details show exactly as for a
   signed-in student.

---

### User Story 7 - A guest is asked to sign in when they apply (Priority: P2)

A guest who taps "Apply for this programme" sees the "Sign in to apply" sheet (G.3). It names the
programme and university and offers "Sign in", "Create an account" and "Stay as a guest". After
signing in or creating an account, the student comes straight back to that programme's Apply.

**Why this priority**: It turns a browsing guest into an applicant without losing what they
chose; without it, guests hit a dead end.

**Independent Test**: As a guest, open a programme and tap Apply: G.3 shows with its names. "Stay
as a guest" closes it. Tap Apply again, "Sign in", sign in: the Apply placeholder opens for the
same programme.

**Acceptance Scenarios**:

1. **Given** a guest on P.1, **When** they tap Apply, **Then** G.3 slides up over P.1 with "Sign in
   to apply", the programme and university names, and the three actions.
2. **Given** G.3, **When** the guest taps "Stay as a guest", swipes it down or taps outside it,
   **Then** it closes and P.1 is unchanged.
3. **Given** G.3, **When** the guest taps "Sign in" and signs in, **Then** the Apply placeholder
   opens for the same programme and university, and back from it returns to that programme's
   P.1.
4. **Given** G.3, **When** the guest taps "Create an account" and finishes creating one and
   signing in, **Then** the same happens as in scenario 3.
5. **Given** the guest opened Sign in or Create account from G.3, **When** they go back instead,
   **Then** they return to P.1 as a guest.
6. **Given** a student coming back after signing in, **When** that programme no longer exists,
   **Then** the "not found" state of User Story 6 shows instead.

---

### User Story 8 - Guest tabs and notifications (Priority: P2)

Saved, Applications and Profile stay visible to guests. Saved (G.4) and Applications (G.5) show
a friendly "sign in to see …" state with "Sign in" and "Create an account". Profile (G.7) says
"You're browsing as a guest" and offers "Sign in", "Create an account" and the Language setting.
The bell on Explore opens a Notifications prompt (G.6) with the same two actions. After logging
in or creating an account from any of these, the student returns to where they started, now
signed in.

**Why this priority**: Guests must understand what an account gives them and how to get one,
everywhere they look. Spec 003 already shows a basic prompt; this spec brings it to the designs.

**Independent Test**: As a guest, open each of Saved, Applications and Profile, and the bell:
each shows its frame. Change the language from Profile: the app switches. Sign in from
Applications: the Applications tab opens signed in.

**Acceptance Scenarios**:

1. **Given** a guest, **When** they open Saved or Applications, **Then** the tab shows its guest
   state (G.4, G.5) and the tab stays active in the tab bar.
2. **Given** a guest, **When** they open Profile, **Then** G.7 shows the guest line, the "Sign in
   or create an account" card and the Language row with the current language.
3. **Given** a guest on G.7, **When** they pick a language in the sheet (G.8), **Then** the app switches
   language and direction at once and remembers the choice; they stay a guest.
4. **Given** a guest on Explore, **When** they tap the bell, **Then** G.6 opens; back returns to
   Explore.
5. **Given** any of these guest states, **When** the guest signs in or creates an account,
   **Then** they return to the same tab or screen, now signed in.
6. **Given** a signed-in student, **When** they tap the bell, **Then** the Notifications
   placeholder opens (spec 010 builds the list).
7. **Given** a guest, **When** any screen in this spec shows, **Then** no sign-out and no
   personal data are shown, and the session-expired message never appears.

---

### User Story 9 - Continue as a guest and leave guest mode (Priority: P2)

This is spec 003's guest mode, restated so this spec's acceptance covers it end to end. On Sign
in or Create account, "Continue as guest" opens Explore without an account. Reopening the app
keeps the guest on Explore. Signing in or creating an account ends guest mode. Signing out of a
real account goes to Sign in, not to guest mode. A guest can open Sign in at any time from the
guest prompts and Profile.

**Why this priority**: Spec 003 built it; this spec only has to keep it working with the real
Explore.

**Independent Test**: Fresh install → Sign in → "Continue as guest": Explore loads real
universities without an account. Kill and reopen: still a guest on Explore. Sign in, then sign
out: Sign in opens.

**Acceptance Scenarios**:

1. **Given** Sign in or Create account, **When** the student taps "Continue as guest", **Then**
   Explore opens with the real catalogue, without an account.
2. **Given** a guest, **When** the app is closed and reopened, **Then** Explore opens as a guest.
3. **Given** a guest, **When** they sign in or create an account, **Then** guest mode ends.
4. **Given** a signed-in student who signs out, **When** the app shows its next screen, **Then**
   it is Sign in, not guest browsing.

---

### User Story 10 - Switch language from Explore (Priority: P3)

The "EN · ع" pill on Explore (U.1) switches the app between English and Arabic for anyone,
signed in or a guest.

**Why this priority**: Language is already switchable elsewhere; this is a shortcut the design
asks for.

**Independent Test**: Tap the pill on Explore: the app switches to Arabic, right to left, and
stays on Explore with the same level.

**Acceptance Scenarios**:

1. **Given** Explore, **When** the student taps the language pill, **Then** the app switches
   language and direction at once, remembers the choice, and keeps the screen's level.

---

### Edge Cases

- **Weak or slow connection**: placeholders show until data arrives; a request that takes too
  long ends in the error state with "Try again", never an endless spinner.
- **Connection lost after loading**: what is already on screen stays, under the offline banner;
  new requests (another field, a university's programmes) show the offline state in their own
  area, with "Try again".
- **Server rejects a guest's request as unauthorised** (e.g. prod while the universities list
  still needs a session): the guest sees the error state with "Try again", never the
  session-expired message, and stays a guest.
- **Signed-in student's session expires while browsing**: spec 003's behaviour applies (Sign in
  with "session expired").
- **The catalogue changes between screens** (a university or programme removed): opening it
  shows "not found" (User Story 6); refreshing a list drops it.
- **Very long names** (university, field, programme, intakes): they wrap; nothing is cut off at
  text scale 1.3 on a 360 × 640 phone, in English and Arabic.
- **Mixed-script names** (Arabic and Latin in one name): they show as sent and keep their reading
  order in both app languages; fees, durations, intakes, counts inside fees and programme names
  stay left to right in Arabic (design notes).
- **Images fail to load or are missing**: a neutral placeholder takes the image's place at the
  same size.
- **A field with many entries in the catalogue**: it shows once, and its results include the
  programmes of every entry.
- **A level or field with no programmes at all**: U.3 (field results) or P.3 (a university's
  programmes) shows. A field with no programmes at any level shows U.3's no-level form ("No
  {field} programmes yet", "Change field").
- **Rapid typing or clearing in search**: only the latest text's results show; earlier results
  never replace newer ones.
- **Language switched while a list is shown**: the list stays, with the screen's text and the
  level names in the new language; search text and the chosen level are kept.
- **Guest taps Apply, then closes the app before finishing signing in or creating an account**:
  the pending Apply is forgotten; once signed in they land on Explore. Nothing was stored for the
  guest.
- **Duplicate taps** on a university, programme or Apply: one screen opens, not two.
- **A programme whose university isn't in the universities list**: it shows with the university
  name the programme carries, a neutral logo and no location, and its university header doesn't
  open U.7 (FR-003). On U.2 that university comes after the listed ones.
- **A field spread over many entries**: its results can take several requests (up to 27 for the
  biggest field with no level on 2026-11-07); placeholders show until all of them have arrived,
  and a failure in any of them shows the error state with "Try again".
- **Back from a screen opened by its identifier** with nothing under it (User Story 6): returns
  to Explore,
  never leaves the app blank.

## Requirements *(mandatory)*

### Functional Requirements

**Explore and the universities list**

- **FR-001**: Explore (U.1) MUST show the header (logo, language pill, bell), "Find your
  programme", the search entry, the level chips, "Browse by field" with its field tiles (the
  first 6, and "See all {n}" when there are more: FR-041; amended 2026-11-09, the programme count
  moved to U.17), and the universities carousel with "See all {count}".
- **FR-002**: The Universities list (U.4) MUST show every university the catalogue lists, with
  its count, in exactly the order the catalogue sends them (the app doesn't re-sort). The first is a featured card (photo, logo, name, location
  and the Fees from / Students / Programmes tiles); the rest are rows (logo, name, location and
  "from {fee} / year").
- **FR-003**: Any university, field, level or programme item the catalogue doesn't supply MUST
  be left out of the screen, with no empty label, "0" or placeholder text; a missing image MUST
  show a neutral placeholder of the same size. An image sent as a path without an address MUST
  load from the website's storage address. A programme whose university isn't in the
  universities list MUST show that university's name from the programme, a neutral logo, no
  location, and a university header that doesn't open U.7.
- **FR-004**: Fees MUST print exactly as the catalogue sends them, inside the localized frame
  ("from {fee} / year", "{fee} / year"). The designs' notes that the counsellor confirms the
  currency MUST stay. A duration sent as a bare number MUST show as "{n} years" in the app's
  language (Western digits); one above 10 MUST be left out; a duration sent as text MUST print as
  sent.
- **FR-004a**: Explore's search field MUST be an entry: tapping it opens the Universities list
  (U.4) with its search field focused. Searching happens on that screen.

**Search**

- **FR-005**: Search MUST match universities whose name contains the typed text anywhere,
  ignoring letter case and leading or trailing spaces, in either script, whatever the app
  language. Common Arabic letter-form differences (أ/إ/آ/ا, ة/ه, ى/ي) MUST NOT stop a match.
- **FR-006**: Results MUST update as the student types, without a search button, and only the
  latest text's results MUST ever show.
- **FR-007**: Search results MUST show the count and the matches first, then "Other
  universities" (U.5). No match MUST show U.6 with the typed text and "Clear search".
- **FR-008**: Clearing the search (the × control or "Clear search") MUST show every university
  again.
- **FR-009**: Search and the field + level filter MUST stay separate, as designed. Search finds
  universities by name across the whole catalogue, whatever level is chosen on Explore. The field
  + level results (U.2) have no search. Each is cleared on its own: "Clear search" or × for
  search, back to Explore for the field.

**Fields and levels**

- **FR-010**: The level chips MUST list only the levels that have at least one programme, in study
  order: Certificate, Foundation, Diploma, Bachelor, Masters, Phd, Doctor, then any other level
  the catalogue adds, in the catalogue's order. Arabic shows the levels' Arabic names. At most one
  level is chosen; tapping the chosen chip clears it, which includes every level. Explore starts
  with no level chosen.
- **FR-011**: The field tiles MUST list each field once, even when the catalogue lists it under
  several entries. Field names MUST stay in English in both languages, spelled as the catalogue
  sends them, except that names sent all in capitals are shown in sentence case, as in the
  design ("Accounting, banking, finance"). Every distinct name shows, typos and overlaps
  included; the app keeps no list of its own. **Amended 2026-11-09:** Explore shows the first 6
  fields in catalogue order, the same at every level; All fields (U.17) shows every field
  (FR-041).
- **FR-012**: U.17's programme count MUST reflect the chosen level, or all programmes when none
  is chosen. (Amended 2026-11-09: it was Explore's count; Explore no longer shows one.)
- **FR-013**: Field results (U.2) MUST show the universities offering programmes in that field at
  the chosen level (any level when none is chosen), with the count line, each university's first
  2 matching programmes (name, duration, intakes, fee) and "+ {n} more {level} programmes" when
  there are more; tapping it MUST expand that card in place to list all of that university's
  programmes in the field at that level.
- **FR-014**: Changing the level on U.2 MUST update its results for the same field and MUST
  carry back to the screen that opened it (Explore or U.17). U.17's level MUST carry back to
  Explore the same way.
- **FR-015**: No match for a field and level MUST show U.3 with "Show all {field} programmes"
  (clears the level) and "Keep {level}, change field" (back to Explore, level kept). "Ask a
  counsellor" MUST be hidden until Contact Us (spec 011).

**University details**

- **FR-016**: University details (U.7) MUST show the photo, logo, name, location, the three
  tiles, the description with "Read more" when one exists, and the Programmes section with a
  level selector and the first 3 of that university's programmes at the selected level (name,
  duration, "{fee} / year"), followed by "See every programme at this university", which opens P.2
  on the same level. The selector starts on the level chosen on Explore when the university
  offers it, otherwise on every level. It opens a sheet like G.8 that lists "All levels" and the
  level chips' levels; tapping one applies it and closes the sheet.
- **FR-017**: Information already shown in the list MUST appear at once on U.7; only the
  programmes load in place.
- **FR-018**: The heart (save) and share buttons MUST NOT be shown on U.7 or P.1 in this spec.
- **FR-019**: P.2 MUST list every programme at the university, filtered by level chips, with the
  header (logo, name, programme count), the count line and the fees note, loading more as the
  student scrolls. It starts on the level chosen on Explore when the university offers it,
  otherwise on every level. A level with none MUST show P.3 with "Show all programmes".

**Programme details and Apply**

- **FR-020**: Programme details MUST follow P.10: the hero (the programme's own image, or the
  university photo when it has none); the university's logo, name and location; the level and
  field tags; the programme name; "Tuition per year" with its note; Duration, Study mode and
  Intakes; "About this programme" (cut to four lines with "Read more"); the counsellor note; and
  "See every programme at this university" (opens P.2). With a scholarship, the fee card keeps
  the full fee as the big figure and adds a line under it with the scholarship text as sent, or
  "{n}% scholarship" when only a percentage is sent. Missing items MUST be left out, so a
  programme with no study mode, scholarship, description or image looks like P.1. Values print as
  the catalogue sends them, left to right in Arabic.
- **FR-021**: P.1 MUST keep the Apply bar ("Apply for this programme", "Free · about 3
  minutes") fixed at the bottom, without covering content.
  _(Note 2026-11-12, spec 006 AP.1: the caption under "Apply for this programme" is now "Next: pick
  up to 5 universities that offer it"; "Free · about 3 minutes" is no longer shown.)_
- **FR-022**: For a signed-in student, Apply MUST open the Apply placeholder (P.6): "Applications
  open soon", the chosen programme with its university and level under "Your choice is kept", and
  "Back to programme". It MUST
  carry both identifiers so spec 007 can replace it without changing the callers.

**Opening by identifier**

- **FR-023**: U.7 and P.1 MUST be openable from a university's or programme's identifier alone,
  from anywhere inside the app, loading their data first. Links from outside the app (a link
  scheme or app links) are not built in 005: they come with the spec that gets a confirmed public
  web address (Maro, 2026-11-07).
- **FR-024**: A university identifier that matches nothing MUST show U.10 ("We can't find this
  university", with "Browse universities", which opens the Universities list, and "Back to
  Explore"). A programme identifier that matches nothing MUST show the same layout with programme
  copy ("We can't find this programme"). An offline phone or a server error MUST show the offline or error state with
  "Try again", never "not found".

**Guest access**

- **FR-025**: Everything in User Stories 1–6 and 10 MUST work for a guest exactly as for a
  signed-in student, without an account.
- **FR-026**: When a guest taps Apply, the "Sign in to apply" sheet (G.3) MUST show, naming the
  programme and university, with "Sign in", "Create an account" and "Stay as a guest". This
  replaces spec 003's behaviour (FR-043 there) of opening Sign in straight away, for every
  action that needs an account.
- **FR-027**: After a guest signs in or creates an account from G.3, the app MUST open the Apply
  placeholder for the same programme and university, with that programme's P.1 behind it. Going
  back from Sign in or Create account MUST return to P.1 as a guest.
- **FR-028**: For a guest, Saved, Applications and Profile MUST show G.4, G.5 and G.7, and the
  Explore bell MUST open G.6. They replace spec 003's basic prompt. Each "Sign in" and "Create an
  account" MUST return the student to that tab or screen once signed in.
- **FR-029**: G.7's Language row MUST open the language sheet (G.8). Tapping a language MUST apply
  it at once and close the sheet. The choice MUST be remembered, and the student MUST stay a
  guest.
- **FR-030**: Spec 003's guest rules MUST keep holding: guest mode is remembered across launches,
  ends when the student signs in or creates an account, and doesn't return after signing out.
  Guests aren't offered sign-out and never see the session-expired message. Nothing personal is
  stored for a guest.
- **FR-031**: For a signed-in student, the bell MUST open the Notifications placeholder (N.1), with
  no unread dot.

**States, refresh and navigation**

- **FR-032**: Every screen in this spec that loads data MUST have loading (placeholders shaped
  like the content), empty, error with "Try again", and offline states, as designed: Explore and
  the lists U.8, U.9 and U.11; field results U.8, U.12 and U.13; university details U.14–U.16;
  programme details P.5; a university's programmes P.7–P.9.
- **FR-033**: Every list in this spec MUST support pull to refresh.
- **FR-034**: Returning from a details screen MUST restore the previous screen as it was: search
  text, chosen level, results, expanded "+ more" cards and scroll position.
- **FR-035**: The catalogue loaded in a session MAY be reused while the app stays open, so going
  back and forth doesn't reload it. Nothing from the catalogue needs to survive closing the app.
- **FR-036**: The offline and error states (U.9, U.13, U.16, P.9) MUST NOT mention saved content,
  and their "Open Saved" action MUST be hidden until spec 006. Their reworded copy goes to Maro
  for review.

**Language, layout and accessibility**

- **FR-037**: Every user-facing string MUST exist in English and Arabic. Arabic MUST lay out right
  to left with mirrored directional icons; fees, durations, intakes, programme names and search
  text MUST stay left to right inside Arabic text. Counts MUST use Western digits in both
  languages, with a comma between thousands, as the rest of the app does (specs 002–004); the
  Arabic frames' Arabic-Indic digits are not followed.
- **FR-038**: Every screen MUST work without overflow at text scale 1.3 on a 360 × 640 phone, in
  both languages.
- **FR-039**: Every control and image MUST have an accessible label, meet the minimum tap target
  and read in a sensible order in both directions. Placeholders MUST be announced as loading.
- **FR-040**: No search text, catalogue choice or guest activity MUST be sent to crash reports or
  logs in a way that identifies the student.
- **FR-041** (added 2026-11-09): When there are more than 6 fields, Explore's "Browse by field"
  heading MUST end with "See all {n}" ({n}: the number of fields), announced as "See all {n}
  fields" so it can't be confused with the universities' link. It MUST open All fields (U.17):
  a back app bar titled "Browse by field", the level chips (starting on Explore's level), the
  line "{n} fields · {count} programmes" for the chosen level, and every field as a tile in the
  same two-column grid. U.17 MUST handle loading, error with retry, offline, an empty catalogue
  and pull to refresh like Explore (FR-032), and keep the tab bar, as U.1–U.3 do. With 6 fields
  or fewer, the link MUST NOT show.

### Key Entities

- **University**: a place a student can study. Identifier, name (one mixed-script form, as sent),
  category, country, location, programme count, student count, fee from per year, logo, photo,
  and a description when the catalogue has one.
- **Field**: an area of study ("Accounting, banking & finance"). A name in English; the catalogue
  may hold the same field under several entries, which the app treats as one; an entry can hold
  programmes from many universities.
- **Level**: a study level (Diploma, Bachelor, Masters, …), with English and Arabic names.
- **Programme**: something a student applies for, at one university, at one level and in one
  field. Name, duration, intakes, fee per year (as published), and the university, level and
  field it belongs to; optionally an image, a description, a study mode and a scholarship
  (a percentage, a text describing it, or both).
- **Apply request (placeholder)**: the chosen programme and its university, handed to the Apply
  placeholder now and to spec 007 later.
- **Pending action**: for a guest who tapped Apply, the programme to return to after signing in.
  Holds no personal data.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: On a typical mobile connection, the universities on Explore appear within 3 seconds
  of opening the app in 95% of launches, with placeholders shown within half a second.
- **SC-002**: Search results update within half a second of the student pausing typing, in 100%
  of searches.
- **SC-003**: A student can go from Explore to a programme's details (choose a level, a field, a
  university's programme) in 4 taps or fewer.
- **SC-004**: A first-time student can go from launch to reading a university's details as a
  guest in 5 taps or fewer, with no account.
- **SC-005**: In 100% of guest Apply attempts that end in signing in or creating an account, the
  student lands on the Apply placeholder of the same programme.
- **SC-006**: Every screen in this spec shows no overflow, cut-off text or empty labels at text
  scale 1.3 on a 360 × 640 phone, in English and Arabic.
- **SC-007**: Every loading, empty, no-results, error, offline and not-found state in this spec can
  be reached in a test and shows its designed copy and action in both languages.
- **SC-008**: Coming back from a details screen restores the previous screen (search, level,
  scroll) in 100% of cases, with no reload placeholder.

## Assumptions

- The catalogue (universities, fields, levels, programmes) answers without a session on the dev
  server, so guests can browse there. Prod's universities list still needs a session, and prod
  has no fields, levels or programmes yet (see Dependencies).
- The universities list is small (28 today), so loading it whole and searching it on the phone is
  acceptable; the programme lists are long and arrive a page at a time.
- The design's frames show Diploma chosen only as an example (Explore starts with none, FR-010).
- Fields appear in the order the catalogue lists them. Fields get an icon from a set matched to
  their names, with a generic icon otherwise.
- The universities carousel on Explore shows the first universities in the catalogue's order;
  there is no ranking or "featured" flag in the catalogue.
- The whole catalogue was read on 2026-11-07 (2,565 programmes): no programme has a description
  or a scholarship percentage; 84 have scholarship text, 2 an image (a path without an address)
  and 1 a study mode ("4000"). P.10's values for the empty ones stay illustrative, and each part
  shows only when its field is sent.
- The brief lists "my documents" among the account-only areas. The shell has no Documents tab, so
  this spec gates nothing there; spec 009 decides where documents live and how guests reach them.
- The university's country and location are shown as sent; there is no map (out of scope).
- Spec 003's sign-in return path ("from") carries the student back after signing in; this spec
  doesn't change how sign-in itself works.

## Dependencies

- **Prod catalogue**: prod has no fields, levels or programmes yet, and its universities list
  answers `401` without a session (CLAUDE.md §15). This spec is built and tested against the dev
  server. It can't ship to the stores until prod serves the same catalogue publicly.
- **Real responses**: every catalogue response the app reads must be captured from the dev server
  and saved as a fixture before its data layer is written (CLAUDE.md §5). The universities captures
  of 2026-11-05 are superseded by the 2026-11-07 captures (21 fixtures: universities, fields,
  levels, and programmes as a list, by level, by university, by field and level, by identifier,
  beyond the last page, and not found). The programme lists report a total, which U.17's
  programme count (FR-012), U.2's counts (FR-013) and P.2's count (FR-019) rely on.
- **Catalogue clean-up (backend)**: field names have typos and overlaps ("buissness
  administration", "business, management, marketing", "marketing management"). The app shows
  them as sent; the backend team is asked to clean them up at the source, with the other
  findings of 2026-11-07 (`backend-note.md`: a fixed page of 15 programmes, image paths without
  an address, scholarship as free text, a university with programmes but missing from the
  universities list).
- **Frame review**: Maro reviews the frames Claude drew (Design Sources), and approves frames for
  the parts with none, before release.
- **Specs 002–004**: the shell, tabs, design-system components, sign-in, guest mode and its
  return path, and the language setting are reused.
- **Spec 004 not merged yet**: this branch is stacked on `004-password-recovery` (PR #5), which
  holds the dev-server configuration this spec needs.
- **Later specs**: 006 adds saving and compare (heart buttons, the Saved tab's content, "Open
  Saved"); 007 replaces the Apply placeholder; 010 replaces the Notifications placeholder and
  adds the unread dot; 011 adds Contact Us ("Ask a counsellor").

## Out of Scope

- Saved universities and programmes (favourites) and comparing programmes (spec 006, P.4).
- The application form and sending an application (spec 007); applying to several universities
  at once.
- My applications (spec 008), my documents (spec 009), the notifications list (spec 010).
- Contact Us and "Ask a counsellor", for anyone (spec 011).
- Filtering universities by category (Private / Government / Foreign).
- Sharing a university or programme.
- Opening the app from a link outside it (a link scheme or app links).
- Maps and directions.
- Keeping the catalogue available offline after the app is closed.
- A "Continue as guest" link on Welcome (G.1).
