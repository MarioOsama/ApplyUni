# Research: University & Programme Discovery (spec 005)

Phase 0 of `/speckit.plan`, 2026-11-07. Every decision below is checked against CLAUDE.md v1.14
and builds on specs 001–004. Numbers come from the dev server (`env/dev.json`), read without a
session.

## R1. Captures and the full catalogue crawl

**Decision**: the data layer is written from 21 fixtures captured on 2026-11-07, listed in
`test/fixtures/api/catalogue/README.md`, with the log in `api-samples-2026-11-07.json`. No DTO is
PROVISIONAL. The 2026-11-05 universities captures (held outside the repo) are superseded.

**What was read** (no token, GET only, nothing created):

- `GET /api/Universities`: 28 universities, all in Malaysia, in the catalogue's order. Every one
  has a full `logoUrl` and `imageUrl` on `https://abeereducation.com/storage/…`. 5 have no
  `studentsCount` and 10 no `annualFeeFromUsd`. None has a description.
- `GET /api/departments`: 158 entries, 40 distinct names once case and spaces are ignored,
  49 entries spelled in capitals.
- `GET /api/degrees`: 8 levels with `nameAr`. "International Schools" (id 4) has no programmes.
- `GET /api/programs`: query `universityId`, `degree`, `department`, `q`, `page` (dev Swagger).
  Data is `{items, page, perPage, total, lastPage}` with a **fixed `perPage` of 15**. A page past
  the last answers 200 with no items; an unknown university answers 200, total 0.
- `GET /api/programs/{id}`: one programme. An unknown id answers
  `400 {"success":false,"message":"Program not found.","data":null}`.
- **The whole catalogue was crawled** (171 pages, 2,565 programmes) to measure field results
  (R6) and to find filled optional fields. The crawl stays outside the repo
  (`~/Projects/apply_uni/api-captures/2026-11-07/crawl/`). Its counts:

| Field | Filled | Notes |
|---|---|---|
| `duration` | 2,193 | 1,920 a bare number (1–5, two in Arabic-Indic digits, one "5200"); 273 text |
| `intake` | 2,187 | free text ("March, September", "Mar, July, Nov") |
| `feePerYear` | 2,166 | text: "2650", "7000$", "USD14,829" |
| `feePerYearUsd` | 2,166 | number; not shown (the spec prints `feePerYear` as sent) |
| `scholarshipFeePerYear` | 84 | free text ("10% discount, $4170 after discount per year.") |
| `scholarshipPercentage` | 0 | type unknown (never filled) |
| `imageUrl` | 2 | a path without an address: `programs_images/…jpg` |
| `studyMode` | 1 | "4000" |
| `description` | 0 | |

- University **37** ("London South Bank of Malaysia", 35 programmes) is in the programmes but **missing from
  `/Universities`**. University **8** is listed but has no programmes.
- One department id holds programmes from up to 21 universities (median 1; 39 of 157 ids span
  more than one university).

**Alternatives**: capturing only page 1 of each query. Rejected: R6's request counts and the
missing university needed the whole crawl.

## R2. Where the code goes

**Decision**: a new feature `features/catalogue/` (data, domain, presentation) holds universities,
fields, levels and programmes, and the Apply placeholder (P.6). The shell-level guest pages stay
in `app/router/`, where 003 put `GuestTabPrompt`:

- G.4, G.5 and G.7 replace `GuestTabPrompt`'s body;
- G.6 and N.1 are a new `/notifications` route that spec 010 replaces;
- the G.3 sheet comes from the reworked `requireAccount` (R13).

Explore's root page in `TabRootPage` becomes the catalogue's `ExplorePage`, built by the route.

**Rationale**: one feature owns one API area (the catalogue endpoints), so its cache and DTOs stay
private (CLAUDE.md §4: no cross-feature `data/` imports). Spec 007 imports nothing from it: P.6's
route carries ids only (FR-022).

**Alternatives**: separate `universities` and `programmes` features. Rejected: U.2, U.7 and P.1
each need both, which would mean cross-feature imports or a shared core contract for no gain.

## R3. Session cache (FR-035)

**Decision**: `CatalogueMemoryCache`, a lazy singleton in `features/catalogue/data/`, keeps for
the life of the process:

- the universities list, levels, fields, the total count and the total per level;
- each field-results set, keyed by (field, level);
- each programme by id.

It stores the **future** of each load, so two screens asking at once share one request (duplicate
taps, a fast back-and-forth). A failed future is dropped so "Try again" reloads. Pull to refresh
passes `refresh: true`, which replaces the entry. Paged programme lists (P.2) and U.7's first
three aren't cached: each opening reads its first page again, and the bloc keeps the pages while
the screen lives.

**Not per-user**: the catalogue is public and the same for everyone, so CLAUDE.md §7's "logout
clears per-user caches" doesn't apply. Signing in or out keeps it. Nothing is written to disk
(FR-035: nothing survives closing the app).

**Note on the brief**: it mentions a `SessionCleaner`, but none exists. Sign-out and expiry clear
storage through `AuthRepository` (003) and 004's attempt counter. 005 adds nothing to them.

**Alternatives**: `shared_preferences` or a file cache. Rejected: FR-035 doesn't ask for it, and
CLAUDE.md §7 keeps prefs for non-sensitive settings.

## R4. Explore's load (US1, US3, SC-001)

**Decision**: `ExploreCubit.load()` asks `GetExploreOverviewUseCase` for one `ExploreOverview`:

- universities, levels and fields;
- the total programme count (`programs?page=1` → `total`);
- the total per level (`programs?degree={id}&page=1` → `total`, one request per level, 8 today).

The per-level totals drive two things: chips show only levels with a total above 0 (FR-010), and
the "{n} programmes" count follows the chosen level without another request (FR-012).

Requests go through one pool of 4 (R6), universities first. Explore shows U.8 until everything
arrives, then the content, or U.9 on any failure, as one screen state.

Measured on dev: one request takes 0.4–0.8 s (Universities 0.8 s). 12 requests at 4 at a time
take about 1.5–2 s, inside SC-001's 3 s.

**Alternatives**:
- Show the universities first and stream in the browse section. Rejected: two loading states
  that U.8 doesn't draw, for under a second's gain.
- Use the field tiles for every department. Rejected (R5).

## R5. Fields: grouping, names, order, icons (FR-011)

**Decision**:

- **Group key**: the name trimmed, inner spaces collapsed, lower-cased. Every department id with
  that key belongs to the field (up to 8 ids).
- **Field id**: the smallest department id in the group. It is stable while the catalogue keeps
  that entry, and it is what the route carries (`/explore/field/:fieldId`). Any member id resolves
  to the same group.
- **Display name**: the first spelling in catalogue order that isn't all capitals. If every
  spelling is in capitals, that spelling in sentence case: lower-cased, first letter upper-cased
  ("ACCOUNTING, BANKING, FINANCE" → "Accounting, banking, finance"; "LAW" → "Law"). Typos stay
  ("Buissness administration"). The app keeps no list of its own.
- **Order**: by each group's first appearance in `/departments`.
- **Icons**: the presentation layer matches keywords in the group key to Lucide icons from
  `AppIcons` (002's icon font). For example: `account|bank|financ` → landmark,
  `architect|interior` → building, `art|design|multimedia|fashion|cinema` → palette,
  `business|buiss|manag|market|logistic|human resource` → briefcase, `engineer` → cog,
  `comput|information|technolog|intelligence` → cpu, `medic|health|nurs|pharm|dent|physio|biomed`
  → stethoscope, `law|relation` → scale, `educat|teach|childhood|learning` → graduation cap,
  `science|bio|micro|agri` → flask, `tourism|culinary` → plane, `media|communication` →
  megaphone, `psych|philosoph` → brain, `sport` → trophy, `econom` → chart. Anything else gets
  book-open. New codepoints are added to `AppIcons` from `lucide-static@0.469.0`, as 002 did. The
  table lives in one presentation file with a test per keyword.

**Alternatives**: hide typo'd fields, or merge overlaps ("Marketing management" into "Business,
management, marketing"). Rejected by Maro, 2026-11-07: every distinct name, and the backend
cleans up at the source (`backend-note.md`).

## R6. Field results (U.2, FR-013): requests, concurrency, grouping

**The cost, from the crawl.** No endpoint returns a field's programmes grouped by university, and
pages are fixed at 15, so U.2 must read **every page of every department id in the field** to
know its universities and counts. Worst case, the number of requests:

| Field (largest five) | Ids | Programmes | Universities | Requests, no level | Most requests, one level |
|---|---|---|---|---|---|
| Engineering | 6 | 358 | 24 | 27 | 14 |
| Art, design, multimedia | 8 | 222 | 28 | 21 | 13 |
| Buissness administration | 8 | 262 | 28 | 21 | 12 |
| Science | 7 | 221 | 24 | 19 | 12 |
| Information & communication technology | 6 | 218 | 25 | 17 | 10 |
| **Median over 40 fields** | 4 | | | 5 | 4 |

"No level" is Explore's default (FR-010), so Engineering's 27 is a real first tap.

**Timing on dev** (Engineering, 27 requests): 11.4 s one at a time; 3.0 s 4 at a time; 3.2 s 6 at
a time; 3.1 s 8 at a time. The server gains nothing past 4 at once.

**Decision**:

1. Read page 1 of each department id in the field (with `degree` when a level is chosen) through
   a pool of 4. Each page 1 gives that id's `lastPage`.
2. Read the remaining pages through the same pool.
3. Group the programmes by university. Universities follow the universities list's order;
   universities missing from it (R10) come after the listed ones, by name. Programmes keep the
   catalogue's order within a university.
4. U.2 shows placeholders (U.8's) until every page arrives. Any failure fails the whole set
   (U.12 / U.13 with "Try again"), because partial counts would be wrong.
5. The result is cached per (field, level) (R3), so back-and-forth and switching back to a level
   already seen cost nothing.

Expected: the median field ~1 s; the worst, Engineering with no level, ~3–3.5 s on dev.
SC-001 covers Explore, not U.2, so no criterion fails. But U.2's first open of a big field is
slow, and that is said here. **`backend-note.md` asks for a `perPage` parameter or a
field-grouped endpoint**, either of which turns 27 requests into one or two.

**The pool without a package**: `core/utils/bounded_pool.dart` runs async jobs at most N at a
time, with a `Completer` per job and a queue, in about 30 lines. It is used by the catalogue
repository only. `bloc_concurrency` and `rxdart` aren't added (no package changes).

**Alternatives**:
- Crawl the whole catalogue once (171 requests). Rejected: ~20 s for the first field.
- Show page 1 and load more while scrolling. Rejected: a university's programmes can sit on
  any page, so the cards, "{n} universities" and "+ {n} more" would change while the student
  reads.
- Use `departments/{id}/programs`. Same paging, no gain.

## R7. Levels: order, names, the chosen level (FR-010, FR-014, FR-016, FR-019)

**Decision**:

- **Study order** by English name, case-insensitive: Certificate, Foundation, Diploma, Bachelor,
  Masters, Phd, Doctor. Any other name follows in `/degrees` order. The match is by name, not id,
  because prod's ids aren't known.
- **Visible levels**: total above 0 (R4). "International Schools" is hidden today.
- **Names**: `nameAr` in Arabic, `name` in English. A missing `nameAr` falls back to `name`.
- **The chosen level travels in the route.** U.2, U.4, U.7, P.1 and P.2 take `?level={degreeId}`
  and pass it along, so U.7 and P.2 start on Explore's level from any path
  (catalogue-routing §1). U.2
  returns its level when it closes, through back, the app bar or "Keep {level}, change field",
  and Explore applies it (FR-014). U.7 and P.2 only start from it; their own changes stay theirs
  (FR-016, FR-019).
- An unknown or hidden `level` in a link reads as no level.

**Alternatives**: a shared "selected level" object above the shell. Rejected: CLAUDE.md §4 allows
exactly two global blocs, and U.7 and P.2 sit on the root navigator, outside the Explore branch's
widget tree.

## R8. University details (U.7, FR-016, FR-017)

**Decision**:

- **Header** from the cached universities list (FR-017: no wait when opened from a list). Opened
  by link with a cold cache, U.14 shows while the list loads. An id that isn't in the list → U.10.
- **Programmes section**: `programs?universityId={id}&degree={level}&page=1` gives the first 3 and
  the total. If Explore's level returns total 0, the section starts on every level (one more
  request, `programs?universityId={id}&page=1`), as FR-016 says.
- **Level selector**: opens `AppPickerSheet` (G.8-style; Maro, 2026-11-07) with "All levels" and
  the visible levels. A level with no programmes at this university shows the section's "none at
  this level" line with "Show all levels". *Amended (Maro, 2026-11-08):* the line reuses P.3's
  strings, "No {level} programmes here yet" and "Show all programmes"; there are no new strings.
  Offline or a failed load shows a line in the section ("This list needs a connection." /
  "We couldn't load this university's programmes…") with "Try again", under a header that
  stays. The levels for the sheet load beside the rest and never hold the screen up.
- **Tiles**: "Fees from" is `annualFeeFromUsd` printed without a trailing `.0` (7000.0 → "7000"),
  "Students" is `studentsCount`, "Programmes" is `programsCount`. Each is left out when null
  (FR-003). There is no description today, so the block is built but hidden.
- "See every programme at this university" pushes P.2 with the section's level. *Amended (Maro,
  2026-11-08):* it is drawn as P.10's row (graduation cap, the text, a chevron, between
  hairlines), a shared feature widget (`EveryProgrammeLink`) that P.1 reuses.

## R9. A university's programmes (P.2, FR-019)

**Decision**: `UniversityProgrammesBloc`, a Bloc as CLAUDE.md §4 asks for paginated lists:

- `Started(universityId, level)`, `LevelChanged`, `NextPageRequested`, `Refreshed`.
- Pages of 15. The next page is asked for when the list is within one screen of its end. A
  `NextPageRequested` while a page is loading is ignored: a hand-written "drop while busy"
  transformer, in `core/utils/event_transformers.dart` with 003's sequential one moved beside it.
- The end comes at `page == lastPage`, or at an empty page (a page past the last answers 200 with
  no items).
- A failed next page keeps the loaded items and shows a "Try again" row at the end. A failed first
  page shows P.8 or P.9.
- The header (logo, name, count) comes from the cached list. ~~Count = `total` of the current
  level's query.~~ *Amended (Maro, 2026-11-08):* the count is the university's
  `programmeCount`, as P.2 draws it ("{name} · 30 programmes"), and it doesn't change with the
  level. The crawl found it matches the programmes for 27 of 28 universities; the other is
  null with 0 programmes, so the header shows the name alone. The count line under the header
  ("3 Diploma programmes at this university") is the level's `total`.
- *Added (2026-11-08):* a fifth event, `Retried` ("Try again" on P.8 / P.9), and an internal
  `LevelsLoaded`. `NextPageRequested(retry)`: after a failed next page only the "Try again" row
  (`retry: true`) asks again, scrolling doesn't. `Started` falls back to every level when the
  start level has none (US4 #4); `LevelChanged` never does (P.3). Each first-page load takes a
  generation number and older replies, a late next page included, are dropped.

## R10. Programme details (P.1 / P.10, FR-020 – FR-022, FR-024)

**Decision**:

- `GetProgrammeUseCase(id)` → `ProgrammeLookup.found(Programme)` or `.notFound`. The repository
  maps a `ServerFailure` with status 400 from `GET programs/{id}` to `notFound`. That is the only
  400 the endpoint gave for an id it doesn't have, and a numeric path id has nothing else to
  reject. A validation 400 (problem details) would come as `ValidationFailure`, not
  `ServerFailure`, so it isn't confused. This is deliberately status-based, unlike 004, which
  matched reply texts: 004's endpoint gave different 400s that needed telling apart, and this
  one gives a single kind. Network, timeout and 5xx stay failures (U.9-style states
  with "Try again", never "not found": FR-024). `Failure` gets no new type (CLAUDE.md §6).
- **University header**: logo and location from the cached list. If the programme's university
  isn't in it (university 37), the header shows the programme's `university.name` with a neutral
  logo, no location and no chevron, and it doesn't open U.7 (spec FR-003, Edge Cases).
- **Hero**: the programme's image, or the university photo, or the neutral placeholder.
- **Fee card**: `feePerYear` as sent. The scholarship line is `scholarshipFeePerYear` trimmed, or
  "{n}% scholarship" from `scholarshipPercentage` when there's no text (Maro, 2026-11-07).
  `scholarshipPercentage` was never filled, so its type isn't known. The DTO reads it as `Object?`
  and accepts a number or a numeric string; anything else counts as missing. This is recorded as
  an unconfirmed field (plan, PROVISIONAL items).
- **Tiles**: Duration (R16), Study mode as sent (only one programme has it, "4000"; the backend
  note flags it), Intakes as sent. With Study mode shown, Intakes takes the full row (P.10).
- **About this programme**: built and hidden today (no description in the catalogue). Four lines,
  then "Read more" expands it in place.
- **Apply**: signed in → push P.6 at `/explore/programme/{id}/apply?university={universityId}`.
  A guest → `requireAccount` with the G.3 copy and that same path as `returnTo` (R13).
- **P.6** reads the programme from the cache (it is always there after P.1; a cold link loads it)
  and shows the "Your choice is kept" card. "Back to programme" pops, or opens P.1 with `go` when
  P.6 is the first page.

## R11. Search (US2, FR-005 – FR-009, SC-002)

**Decision**:

- Search runs **on the phone** over the cached list of 28. `UniversitiesBloc` filters with
  `foldArabic` (002's `core/utils/arabic_folding.dart`: alef forms, taa marbuta, alef maqsura) and
  a lower-case `contains`, after trimming.
- **Debounce of 250 ms** with a hand-written transformer (`core/utils/event_transformers.dart`).
  Each result is computed from the newest text, so an older result can't replace a newer one
  (FR-006). Well inside SC-002's half second.
- Results: matches in catalogue order, then "Other universities" with the rest (U.5). No match →
  U.6.
- Count line on U.4: "{n} universities in {country}" when every university has the same country
  (Malaysia today), otherwise "{n} universities". Search shows "{n} result(s) for '{text}'".
- Explore's field is an **entry** that opens U.4 with the field focused (spec, "Resolved during
  plan").
- **No logging** of search text (FR-040). Bloc states override `toString` to hide the text,
  as 004 did for emails.

**Alternatives**: the server's `q` parameter. It searches programmes, not universities, so it
doesn't apply.

## R12. Routes and navigators (FR-023, FR-034)

**Decision**: every catalogue route is under `/explore`.

- **U.1–U.3 keep the tab bar** (the frames draw it). They are in the Explore branch.
- **Every other screen covers it** (U.4–U.7, U.10, U.14–U.16, P.1–P.9; the frames draw no tab
  bar). These use `parentNavigatorKey: rootNavigatorKey`, like 004's Change password.

Pushing from a root page always lands on the root navigator. That avoids go_router's known trap,
where a branch route pushed from a root page opens under it.

| Screen | Path | Navigator | Access |
|---|---|---|---|
| U.1 Explore | `/explore` | branch 0 | guest |
| U.2 / U.3 field results | `/explore/field/:fieldId?level=` | branch 0 | guest |
| U.4–U.6 universities, search | `/explore/universities?focus=1` | root | guest |
| U.7 university | `/explore/university/:universityId?level=` | root | guest |
| P.2 / P.3 programmes | `/explore/university/:universityId/programmes?level=` | root | guest |
| P.1 programme | `/explore/programme/:programmeId` | root | guest |
| P.6 Apply placeholder | `/explore/programme/:programmeId/apply?university=` | root | **account** |
| G.6 / N.1 notifications | `/notifications` | root | guest |

- Distinct segment names (`university` / `universities`, `programme`) keep U.7 from nesting under
  U.4. That way a link to U.7 builds Explore → U.7, and back returns to Explore, as the spec's
  Edge Cases ask.
- P.2 nests under U.7, and P.6 under P.1. A link (`go`) therefore builds Explore → U.7 → P.2, or
  Explore → P.1 → P.6. `push` stacks only the leaf page.
- In-app navigation uses `push`, so back restores each screen's bloc as it was (FR-034).
- Ids that don't parse as integers reach U.10 or the programme not-found state, not the app's
  not-found page.
- **Inside the app only** (Maro, 2026-11-07). The app has no link scheme or app-link domain, and
  no public web address is confirmed, so 005 adds none. FR-023 is met with `go` to a location
  from inside the app. Dev builds get an "Open location" field on Dev tools to check cold starts.
- Duplicate taps: navigation goes through a small `pushOnce` guard in the page that ignores a
  second push while the first route is still opening.

## R13. Guest Apply and the return path (US7, FR-026, FR-027, SC-005)

**Decision**: `requireAccount` changes from "push Sign in" (003 FR-043) to "show a sheet":

```text
requireAccount(context, returnTo:, prompt: AccountPrompt(title, message))
  signed in → true
  guest     → showAppAccountPromptSheet(...) → false
                Sign in          → push /sign-in?from=<returnTo>
                Create an account→ push /sign-up?from=<returnTo>
                Stay as a guest  → close
```

- **`returnTo` for Apply is the Apply path** (`/explore/programme/{id}/apply?university={uid}`),
  not P.1's location. The doc comment's "usually the current location" changes to "the location
  of the action's result".
- **After Sign in**, `AuthScreenExit` calls `go`, and the guard sends the student to `from`.
  Because P.6 nests under P.1 under `/explore`, `go` builds Explore → P.1 → P.6 (FR-027: P.1
  behind it).
- **After Create account**, the guard's rule 2 moves to Account created carrying the sign-up
  screen's `from` (`AuthGuard._returnTarget`, checked in the code on 2026-11-07), and its
  Continue does the same. No 003 change.
- **Back** from Sign in or Create account pops to P.1, still a guest.
- **Access table**: `accessOf` moves from an exact-path set to rules:
  - guest-allowed: `/`, the tab roots, `/notifications`, and `/explore/**` except paths that end
    in `/apply`;
  - account-only: the Apply path, and anything not listed (default kept).

  `isValidReturnPath` accepts the Apply path (it has a route, and it isn't an auth or reset
  path).
- **Pinned by router tests** (contracts/catalogue-routing.md §4): both endings land on P.6 with
  P.1 under it; back from Sign in returns to P.1; the access rules; and a cold start with a guest
  session forgets any pending Apply (nothing is stored).

This changes 003's FR-043 and its `requireAccount` contract. The sheet replaces the direct push
for every action that needs an account (005 FR-026). 005 has one caller (Apply); spec 006's save
and later callers pass their own `AccountPrompt`.

## R14. Guest tabs, notifications, language (US8, US10)

**Decision**:

- **G.4, G.5, G.7**: `GuestTabPrompt` is rebuilt to the frames. It keeps the tab bar and passes
  `from` = the tab path (003). G.7 adds the Language row, which opens the language sheet.
- **G.8 language sheet**: `AppPickerSheet` with English and العربية. Tapping one calls
  `LocaleCubit.setLanguage` and closes the sheet; there is no Save.
- **Bell on U.1**: pushes `/notifications`. The page shows G.6 for a guest and N.1 for a signed-in
  student (no unread dot: FR-031). It is a router page in `app/router/` until spec 010.
- **Language pill on U.1**: reuses 003's `AuthLanguageSwitch` logic through `AppLanguagePill`.
  It is moved to `core/l10n/` so a non-auth feature can use it without importing auth's
  presentation (CLAUDE.md §4). Explore's cubit state survives the rebuild, so the level stays
  (US10).
- A guest never sees A.10: 003's `ErrorInterceptor` expires a session only when the failed
  request carried a stored token. Guests carry none (checked in R1 and pinned by a test).

## R15. Images (FR-003; Maro, 2026-11-07)

**Decision**: `CatalogueImageUrl.resolve(raw)`, in `features/catalogue/data/`, called by the DTO
mapping:

- null, empty or blank → null (placeholder);
- `http://` or `https://` → as sent;
- anything else → `AppLinks.catalogueStorage.resolve(raw without a leading "/")`.

`AppLinks.catalogueStorage` = `https://abeereducation.com/storage/` is added to
`core/config/app_links.dart`, so §14's "no hardcoded URLs" stays true. It is the same for both
flavors: the dev server's universities point there too. Checked:
`…/storage/programs_images/01K0F1M1A8PEQWKSBZJGQ8T4XQ.jpg` → 200 image/jpeg.

Display is through 002's `AppImage` (`Image.network`, memory cache only, neutral placeholder on
error). No disk cache and no new package.

## R16. Numbers, fees, durations, text direction (FR-004, FR-037)

**Decision**:

- **Counts** use `NumberFormat.decimalPattern('en')` in both languages: Western digits and a
  comma ("2,565"), as 002–004 do. The Arabic frames' Arabic-Indic digits are a recorded departure
  (spec, "Resolved during plan"). ICU plurals pick the words.
- **Fees**: `feePerYear` as sent ("2650", "7000$", "USD14,829") inside "from {fee} / year" or
  "{fee} / year", in an LTR isolate.
- **Durations** (Maro, 2026-11-07):
  - a bare number (Western or Arabic-Indic digits, read with 004's `digitValue`) up to 10 → the
    `durationYears` ICU plural, "{n} years", with the number as sent but in Western digits
    ("1.5 years");
  - above 10 → left out;
  - text → as sent, in an LTR isolate.
- **Isolates** come from 002's `core/utils/bidi.dart`. The left-to-right isolate wraps fees,
  durations, intakes, programme names and search text inside Arabic strings. `isolate()` (first
  strong) wraps university names, as `AppUniversityCard` already does: they are mixed-script
  ("جامعة APU") and keep their own direction.
- **Amended 2026-11-08 (Maro, T037)**: the search text uses `isolate()` (first strong), not
  the LTR isolate. A student may type in either script, so an Arabic query reads right to left
  in "{n} results for “{text}”" and in U.6's title.

## R17. Shared components (CLAUDE.md §8)

**Decision**: new in `core/widgets/` (contracts/shared-components.md):

| Component | Why | Design |
|---|---|---|
| `AppSearchField` | U.1 entry, U.4–U.6 field. §8 lists "search field" as one the first spec that needs it adds | U.5 EN is a Claude Design frame. It is promoted from 002's private `CountrySearchField`, which then uses it |
| `AppPickerSheet<T>` | G.8 language sheet, U.7 level sheet | G.8 (Claude-drawn); the level sheet follows it (Maro, 2026-11-07) |
| `AppAccountPromptSheet` | G.3, and any later "needs an account" action | G.3 (Claude-drawn), on A.12's sheet |

The brief names `AppSearchField` as existing; it doesn't yet. The others it names exist:
`AppListCard`, `AppShimmer`, `AppEmptyState`, `AppErrorState`, `AppOfflineState`, plus
`AppUniversityCard`, `AppFieldTile`, `AppChip`, `AppStatTile`, `AppSkeletonCard`, `AppImage` and
the app bars (root, back, hero).

Feature-private widgets (U.2's university card with programme rows, the fee card, the programme
tiles, the level section) stay in `features/catalogue/presentation/widgets/`.

## R18. Offline (FR-032, FR-036)

**Decision**: each cubit or bloc reads 003's `GetConnectivityStatusUseCase` (registered in
`app/di/injection.dart`, used by Create account) before a load. An
offline start shows the screen's offline state (U.9, U.13, U.16, P.9), with no "Open Saved" and
the reworded copy. A `NetworkFailure` during a load shows the same offline state; other failures
show the error state. Content already on screen stays under 003's `OfflineBanner` when the
connection drops (US1 #5).
