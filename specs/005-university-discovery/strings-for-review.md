# Spec 005: strings for review

Maro reviews these with the Claude-drawn frames and the token-drawn level sheet before release
(quickstart §4); T071 finishes this list against the final ARB files and the PR links it. Written
by Claude Code on 2026-11-07 for T001; checked against the final ARB files on 2026-11-09 (T071).
The frames to review, and the file that builds each, are under "Frames for review" at the end.

Every other 005 string is copied from the frames in `docs/design/` (universities U.1–U.16,
programmes P.1–P.10, guest G.3–G.8, notifications N.1). Plural messages are shown in ICU form:
`=1{…}` is the text for one, `=2{…}` for two (Arabic only), `few{…}` 3–10, `many{…}` 11–99 and
`other{…}` the rest.

## Strings with no design copy

The frames have no text for these keys (semantics, states and cases the frames don't draw), so
they were written in the frames' tone.

| Key | EN | AR | Where it shows | Note |
|---|---|---|---|---|
| `universitiesCount` | {count, plural, =1{1 university} other{{count} universities}} | {count, plural, =1{جامعة واحدة} =2{جامعتان} few{{count} جامعات} many{{count} جامعة} other{{count} جامعة}} | U.4 count line with several countries; U.2's bold count | The frames only show one country |
| `exploreLanguageToggle` | EN · ع | EN · ع | U.1 language pill | Added at implement, T033 (Maro, 2026-11-07): the pill's visible text, the same in both languages, as the frame draws it. Its announced name is the pill's own label |
| `universityLogoLabel` | {university} logo | شعار {university} | every university logo | Accessibility label (FR-039; Maro, 2026-11-09: "Wire the labels in"). Announced only when the university has a logo |
| `universityPhotoLabel` | Photo of {university} | صورة {university} | university photos | Accessibility label (FR-039), only when the university has a photo; also P.1's hero when the programme has no image of its own |
| `levelSelectorLabel` | Programme level: {level} | مرحلة البرامج: {level} | U.7 level selector | Accessibility label |
| `levelSheetTitle` | Level | المرحلة | U.7 level sheet | The level sheet is token-drawn after G.8 (Maro, 2026-11-07) |
| `levelAll` | All levels | كل المراحل | U.7 level sheet and selector | The level sheet is token-drawn |
| `universitiesLoadErrorTitle` | We couldn’t load universities | تعذّر تحميل الجامعات | U.4 error / offline | U.4 has no error frame; follows U.9, and its body is U.9's `exploreLoadErrorBody` (T035) |
| `programmeLoadErrorBody` | We couldn’t load this programme. Try again in a moment. | تعذّر تحميل هذا البرنامج. حاول مجدداً بعد قليل. | P.1 error | The programme page has no error frame; follows U.15 |
| `programmeOfflineBody` | This programme needs a connection. | يحتاج عرض هذا البرنامج إلى اتصال. | P.1 offline | Follows U.16 |
| `programmesLoadMoreFailed` | Couldn’t load more programmes. | تعذّر تحميل المزيد من البرامج. | P.2 end of list | P.2's next-page failure |
| `fieldOfferAny` | {count, plural, =1{offers programmes in this field} other{offer programmes in this field}} | {count, plural, =1{تقدّم برامج في هذا المجال} other{تقدّم برامج في هذا المجال}} | U.2 count line | U.2 with no level chosen (Explore's default) |
| `fieldMoreAny` | {count, plural, =1{+ 1 more programme} other{+ {count} more programmes}} | {count, plural, =1{+ برنامج آخر} =2{+ برنامجان آخران} few{+ {count} برامج أخرى} many{+ {count} برنامجاً آخر} other{+ {count} برنامج آخر}} | U.2 card | U.2 with no level chosen |
| `fieldEmptyTitle` | No {field} programmes yet | لا توجد برامج في {field} بعد | U.3, no level | A field with no programmes at all ("Non-Engineering" today) |
| `fieldEmptyBody` | Try another field. | جرّب مجالاً آخر. | U.3, no level |  |
| `fieldChangeField` | Change field | تغيير المجال | U.3, no level |  |
| `programmeLabel` | Programme | البرنامج | programme not found / error / offline | Follows U.10's "University" |
| `programmeNotFoundTitle` | We can’t find this programme | لم نجد هذا البرنامج | programme not found | U.10's layout with programme copy (spec FR-024) |
| `durationYears` | {count, plural, =1{1 year} other{{count} years}} | {count, plural, =1{سنة واحدة} =2{سنتان} few{{count} سنوات} many{{count} سنة} other{{count} سنة}} | durations | The catalogue sends a bare number; shown as years (Maro, 2026-11-07) |
| `durationYearsDecimal` | {years} years | {years} سنة | durations | As durationYears, for 1.5, 2.5… |
| `programmeImageLabel` | Image of {programme} | صورة {programme} | P.10 image | Accessibility label (FR-039), only when the programme has its own image |
| `applyChoiceSelected` | Selected | محدّد | P.6 check mark | Accessibility label |
| `exploreSeeAllFieldsLabel` | See all {count} fields | عرض كل المجالات ({count}) | U.1, announced name of "See all {n}" at the end of "Browse by field" | Phase 14 (Maro, 2026-11-09). Not shown: the visible text is `exploreSeeAll`, as on the universities' link. Shown only with more than 6 fields |
| `exploreSeeAllUniversitiesLabel` | See all {count} universities | عرض كل الجامعات ({count}) | U.1, announced name of the universities' "See all {n}" | Phase 14: Explore now has two "See all" links, so each says what it opens (FR-039, FR-041) |
| `fieldsCount` | {count, plural, =1{1 field} other{{count} fields}} | {count, plural, =1{مجال واحد} =2{مجالان} few{{count} مجالات} many{{count} مجالاً} other{{count} مجال}} | U.17 count line, first half | Phase 14; U.17 has no frame (token-drawn) |
| `allFieldsSummary` | {fields} · {programmes} | {fields} · {programmes} | U.17 count line: "40 fields · 2,565 programmes" | Phase 14; the programmes half is `programmeCount`, which moved here from Explore (FR-012) |
| `allFieldsEmptyTitle` | No fields yet | لا توجد مجالات بعد | U.17 with no fields | Phase 14; the body and the Refresh button are U.11's (`universitiesEmptyBody`, `universitiesEmptyRefresh`) |

## Where the strings differ from the frames

Rules applied to every 005 string:

| What | Frame | In the app | Why |
|---|---|---|---|
| "Log in" | "Log in to apply", "Log in to keep a shortlist", … | "Sign in to apply", "Sign in to keep a shortlist", … | Spec Clarifications 2026-11-07: the app says "Sign in" everywhere, as in 003–004 |
| Digits in Arabic copy | Eastern Arabic: "٢٥٦٥ برنامجاً", "عرض الكل ٢٨", "٣ دقائق" | Western: "2,565 برنامجاً", "عرض الكل 28", "3 دقائق" | FR-037, 002's decision kept by 003–004. Explore's count has a thousands comma in both languages |
| P.1 caption "Free · about 3 minutes" (`programmeApplyHint`) | drawn in 005 | replaced 2026-11-12 by spec 006 AP.1: "Next: pick up to 5 universities that offer it" (`applyNextHint`); the old key is removed | Spec 006 AP.1 |
| Catalogue names in Arabic (university, programme, field, level, country) | translated: "٢٨ جامعة في ماليزيا", "تقدّم دبلومه في هذا المجال" | as the server sends them: "28 جامعة في Malaysia", "تقدّم Diploma في هذا المجال" | The catalogue has no Arabic names yet (G.8's note says so); the `{country}`, `{level}` and `{field}` placeholders print the server's text |
| "Open Saved" (U.9), "Ask a counsellor" (U.3), sentences about saved items working offline | shown | hidden or dropped; no key | FR-036: 005 keeps nothing offline, Saved is spec 006 and contact is spec 011 |
| P.4 Compare | drawn | no keys | Spec 006 |

Strings changed from their frame:

| Key | EN | AR | Where it shows | Change |
|---|---|---|---|---|
| `exploreLoadErrorBody` | Check your connection and try again. If you’re online, the catalogue may be busy. | تحقّق من اتصالك وحاول مجدداً. إن كنت متصلاً، فقد يكون الكتالوج مشغولاً. | U.9 | Reworded (FR-036): the frame's "Your saved programmes and applications still open." is dropped, since 005 keeps nothing offline |
| `fieldOfflineBody` | This field needs a connection. | يحتاج عرض هذا المجال إلى اتصال. | U.13 | Reworded (FR-036): saved-content sentence dropped |
| `universityOfflineBody` | This university needs a connection. | يحتاج عرض هذه الجامعة إلى اتصال. | U.16 | Reworded (FR-036): saved-content sentence dropped |
| `programmesOfflineBody` | This list needs a connection. | يحتاج عرض هذه القائمة إلى اتصال. | P.9 | Reworded (FR-036): saved-content sentence dropped |
| `fieldNoResultsBody` | This pairing has no matches yet. This field has programmes at other levels. | لا نتائج لهذا الاختيار بعد. لهذا المجال برامج في مراحل أخرى. | U.3 | Changed from the frame: EN named a shortened field ("Accounting does have…"); it now says "This field", as AR does |
| `fieldShowAll` | Show all {field} programmes | عرض كل برامج {field} | U.3 | Changed from the AR frame: AR names the field, so both languages use the same placeholder |
| `fieldKeepLevel` | Keep {level}, change field | إبقاء {level} وتغيير المجال | U.3 | Changed from the AR frame: "الشهادة" becomes the level name as the catalogue sends it |
| `programmesNoneAtLevelBody` | This university doesn’t list {level} programmes right now. Try another level. | لا تعرض هذه الجامعة برامج {level} حالياً. جرّب مرحلة أخرى. | P.3 | Reworded: "or ask a counsellor what's coming" is dropped, since Ask a counsellor is hidden until spec 011 |
| `programmeScholarshipPercent` | {percentage}% scholarship | منحة {percentage}% | P.10 fee card | Changed from P.10: the badge and the struck-through fee become a text line (Maro, 2026-11-07) |

## Reused keys

| Where | Key reused | Text |
|---|---|---|
| The bell on U.1 (screen readers), the Notifications screen's title | `notificationsLabel` | Notifications / الإشعارات |
| The language pill on U.1 (screen readers) | `switchLanguageLabel` | |
| G.8's choices | `languageEnglish`, `languageArabic` | English / العربية, as written in both languages |
| Banner on loaded content while offline | `offlineBanner` (002) | You're offline |
| Placeholders while loading (screen readers) | `loadingLabel` | |
| Back and close buttons, incl. the level sheet's close | `actionBack`, `actionClose` | |
| Explore's university carousel cards | `universityFeeLine` (002, inside `AppUniversityCard`) | From {fee} / year |
| G.7 "You're browsing as a guest" | `guestPromptTitle` (003) | You're browsing as a guest / أنت تتصفّح كضيف |
| "Sign in" on G.3–G.7 | `guestPromptSignIn` (003) | Sign in / تسجيل الدخول |
| U.7's Programmes section with none at the chosen level (Maro, 2026-11-08) | `programmesNoneAtLevelTitle`, `programmesShowAll` (P.3) | No {level} programmes here yet / Show all programmes |
| U.7's section offline or failed, P.2's next page failed | `programmesOfflineBody`, `programmesLoadErrorBody`, `catalogueTryAgain` | unchanged |
| Failure messages outside the catalogue's own states | `errorNetwork`, `errorTimeout`, `errorServer`, `errorUnknown`, `errorUnauthorized` | unchanged |

Not reused, though the text is close:

- `guestPromptCreateAccount` says "Create account"; the 005 frames say "Create an account", so
  G.3–G.7 use the new `accountPromptCreateAccount`. 003's `guestPromptCreateAccount` stays until
  T062 replaces 003's guest prompt; T062 removes it with the `guestPrompt*Body` keys if nothing
  else uses it.
- `signInCreateAccountLink` has the same text as `accountPromptCreateAccount`, but it is the
  Sign in screen's own link.
- `countrySheetSelected` says "Selected" too, but its Arabic is a heading ("المحدّدة"), not
  P.6's check-mark label (`applyChoiceSelected`, "محدّد").
- `actionRetry` says "Retry"; the frames say "Try again" (`catalogueTryAgain`). Resolved:
  `AppErrorState` and `AppOfflineState` take an optional `retryLabel`, and the catalogue passes
  `catalogueTryAgain` (Maro, 2026-11-07).

## Key names that differ from tasks.md

| tasks.md | In the ARB files | Why |
|---|---|---|
| `exploreProgrammeCount` | `programmeCount` | Also used by P.2's header ("· 30 programmes") |
| `feeFromPerYear` | `universityFromFee` | A university row's "from {fee} / year" |
| `feePerYear` | `programmeFeePerYear` | A programme row's "{fee} / year" |
| `fieldUniversitiesOffer` | `universitiesCount` + `fieldOfferLevel`; no level: `fieldOfferAny` | U.2 draws the count in bold and the rest plain, so they are two strings; the count is shared with U.4 |
| `fieldMoreProgrammes` | `fieldMoreAtLevel`; no level: `fieldMoreAny` | |
| `catalogueOffline*` / `catalogueError*` | `catalogueOfflineTitle`, `catalogueErrorTitle`, `catalogueTryAgain`, and one body per screen (`fieldLoadErrorBody`, `universityOfflineBody`, …) | Titles are shared; bodies name the screen |
| U.9's copy | `exploreLoadErrorTitle`, `exploreLoadErrorBody` | |
| "Read more" | `catalogueReadMore` | Shared by U.7 and P.10 |
| "Programmes" | `programmesLabel` | Tile label, section heading and P.2 title |
| U.10's copy | `universityNotFoundTitle`, `catalogueNotFoundBody`, `catalogueBrowseUniversities`, `catalogueBackToExplore` | The body and buttons are shared with the programme not-found state and N.1 |
| The search hint | `universitySearchHint` | |
| G.8's sheet title | `languageRowLabel` | Same word as G.7's row ("Language") |
| G.7's "Settings" heading | `settingsTitle` | Not in tasks.md's list |

## Frames for review (T075)

The frames Claude drew (plan Complexity Tracking), the token-drawn level sheet, and the file that
builds each. Paths are under `lib/`; `catalogue/` is `features/catalogue/presentation/`. Every
entry also opens on its own from Dev tools → "Catalogue screens" (T074), with no server.

Every AR frame except U.1 is Claude-drawn too: the AR screens are built by the same files as
their EN ones.

| Frame | Screen | Built by |
|---|---|---|
| U.4 | Universities list | `catalogue/pages/universities_page.dart`, `catalogue/widgets/universities_list_view.dart` |
| U.6 | Search · no results | `catalogue/pages/universities_page.dart` |
| U.10 | University · not found | `catalogue/widgets/not_found_view.dart`, from `catalogue/pages/university_details_page.dart` |
| U.11 | Universities · empty catalogue | `catalogue/pages/universities_page.dart` |
| U.12, U.13 | Field results · error, offline | `catalogue/pages/field_results_page.dart`, `catalogue/widgets/catalogue_status_view.dart` |
| U.14 | University details · loading | `catalogue/widgets/university_details_skeleton.dart` |
| U.15, U.16 | University details · error, offline | `catalogue/pages/university_details_page.dart`, `catalogue/widgets/catalogue_status_view.dart` |
| U.17 (token-drawn; Maro, 2026-11-09; **approved as drawn 2026-11-09**) | All fields: U.2's header with the level chips, the count line, every field in U.1's tile grid; loading, error, offline and empty states. Also Explore's "See all {n}" at the end of "Browse by field", with 6 tiles and no programme count | `catalogue/pages/all_fields_page.dart`, `catalogue/widgets/field_tile_grid.dart`, `catalogue/widgets/field_grid.dart` |
| Level sheet (token-drawn, after G.8) | U.7's level selector | `core/widgets/app_picker_sheet.dart`, opened by `catalogue/widgets/programmes_section.dart` |
| P.1 AR | Programme details | `catalogue/pages/programme_details_page.dart`, `catalogue/widgets/programme_details_view.dart`, `catalogue/widgets/programme_details_content.dart` |
| P.2 | Programmes at a university | `catalogue/pages/university_programmes_page.dart`, `catalogue/widgets/university_programmes_list.dart`, `catalogue/widgets/programme_row.dart` |
| P.3 | Programmes · none at this level | `catalogue/pages/university_programmes_page.dart` |
| P.5 | Programme details · loading | `catalogue/widgets/programme_details_skeleton.dart` |
| P.6 | Apply · placeholder | `catalogue/pages/apply_placeholder_page.dart`, `catalogue/widgets/apply_placeholder_view.dart` |
| P.7 | Programmes · loading | `catalogue/widgets/university_programmes_skeleton.dart`, `catalogue/widgets/programme_rows_skeleton.dart` |
| P.8, P.9 | Programmes · error, offline | `catalogue/pages/university_programmes_page.dart`, `catalogue/widgets/catalogue_status_view.dart` |
| P.10 | Programme details · every part | `catalogue/widgets/programme_details_content.dart`, `catalogue/widgets/fee_card.dart`, `catalogue/widgets/programme_tiles.dart`, `catalogue/widgets/read_more_text.dart` |
| G.3 | "Sign in to apply" sheet | `core/widgets/app_account_prompt_sheet.dart`, opened by `catalogue/pages/programme_details_page.dart` |
| G.4, G.5 | Saved and Applications tabs · guest | `app/router/guest_tab_prompt.dart` |
| G.6 | Notifications · guest | `app/router/notifications_placeholder_page.dart` |
| G.7 | Profile tab · guest | `app/router/guest_profile_page.dart`, `app/router/guest_account_card.dart` |
| G.8 | Language sheet | `core/widgets/app_picker_sheet.dart`, opened by `app/router/guest_profile_page.dart` |
| N.1 | Notifications · signed in | `app/router/notifications_placeholder_page.dart` |

The token-drawn states with no frame (plan Complexity Tracking, approved 2026-11-09) are reviewed
with them: U.7's Programmes section offline and error lines (`catalogue/widgets/programmes_section.dart`)
and P.2's next-page failure row (`catalogue/widgets/university_programmes_list.dart`).
