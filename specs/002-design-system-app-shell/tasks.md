---

description: "Task list for spec 002: design system & app shell"
---

# Tasks: Design System & App Shell

**Input**: Design documents from `specs/002-design-system-app-shell/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md),
[data-model.md](data-model.md), [contracts/design-system.md](contracts/design-system.md),
[contracts/app-shell.md](contracts/app-shell.md), [quickstart.md](quickstart.md)

**Tests**: requested. FR-052, Maro's plan brief and CLAUDE.md §10 all ask for them. Each component
task names its widget file **and** its test file, and the test is part of the task.

**Organization**: tasks are grouped by user story. The stories are not fully independent: every
story builds on US1's tokens, and the shell (US3) uses a few US2 components. See Dependencies.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel with the other [P] tasks of its phase (different files, no
  dependency on an unfinished task).
- **[Story]**: the user story the task belongs to (US1–US5).
- Paths are relative to the repo root.

## Rules every task must meet (definition of a finished task)

A task is checked off only when all of these hold. They are not repeated in each task.

1. `fvm flutter analyze --fatal-infos --fatal-warnings` is clean. `very_good_analysis` requires
   doc comments on **every public** class, constructor parameter group and getter
   (`public_member_api_docs`). Comments explain *why*, not *what* (CLAUDE.md §11).
2. `dart format --output=none --set-exit-if-changed lib test tool` passes.
3. Once T009 exists, `dart run tool/check_design_tokens.dart` reports `0 violations`:
   - no literal colors, font sizes or layout numbers outside `lib/core/theme/`;
   - no ScreenUtil (`.w/.h/.r/.sp`) outside `lib/core/theme/`;
   - `lib/app/dev/` is imported only by `lib/main_dev.dart` and files inside `lib/app/dev/`.
4. `fvm flutter test --exclude-tags golden` is green, on the whole suite and not just the new
   test.
5. One public widget per file and about 300 lines at most. Shared building blocks go in
   `lib/core/widgets/src/`, which the barrel does not export.
6. Layout is RTL-safe (`EdgeInsetsDirectional`, `AlignmentDirectional`, start/end). User-facing
   text comes from the caller or `context.l10n`.
7. Generated files (`*.freezed.dart`, `lib/l10n/app_localizations*.dart`) are regenerated and left
   in the working tree. CI's "generated code is committed" step fails on stale output.
8. Nothing is committed unless Maro asks (see Notes for suggested commit points).

## Component test standard (CTS)

Every component test in US2 and US3 uses `test/helpers/component_harness.dart` (T024) and covers:

1. **Variants and designed states.** Every variant and state the export shows, in `en` (LTR) and
   `ar` (RTL). Assert the token values through the widget tree, for example a `BoxDecoration`
   color equal to `AppColors.navy`, a `minHeight` equal to `AppSizes.buttonHeight`, or a text
   style equal to `context.appText.button`. Never compare against a literal.
2. **Derived states (FR-051, R13).**
   - Disabled: opacity is `AppStateTokens.disabledOpacity` and semantics report
     `enabled: false`.
   - Pressed: the overlay is `pressedOverlayOnFilled` or `pressedOverlayOnLight`. Render it with
     `ForcedInteractionState` (T022).
   - Focus: the ring is `focusRingWidth` / `focusRingGap`.
   - Loading: the spinner is `loadingIndicatorSize`, and taps are ignored.
3. **No overflow.** At 360 × 640 and at 440 × 956 (the largest guaranteed phone, FR-046), both
   with text scale 1.3, in `en` and `ar`, using a long label and the longest sample text,
   `tester.takeException()` is `null`.
4. **Tap targets and semantics.** Each tappable part has a hit area of at least
   `AppSizes.minTapTarget` (48 × 48, unscaled). Icon-only controls announce a localized label in
   both languages.
5. **RTL.** Start/end padding mirrors (compare `getTopLeft` / `getTopRight` between `en` and `ar`),
   and directional icons mirror.

---

## Phase 1: Setup (assets and dependencies)

**Purpose**: bundle the fonts, icon font, licences and logo, and add `shimmer`. Nothing in the
app uses them yet.

- [X] T001 Generate the six static Cairo fonts from the design's variable font, following
  research R1. This uses local tools only: fontTools 4.59 is installed, and it is not a project
  dependency.
  - Run the scripts from `$CLAUDE_JOB_DIR/tmp`, not from the repo.
  - For each weight, run
    `python -I -m fontTools.varLib.instancer docs/design/assets/fonts/Cairo-Variable.ttf wght=<w> slnt=0 -o <tmp>/Cairo-<w>.ttf`.
    The weights are 400 Regular, 500 Medium, 600 SemiBold, 700 Bold, 800 ExtraBold and 900 Black.
  - Subset each instance with `python -I -m fontTools.subset <tmp>/Cairo-<w>.ttf --unicodes=<ranges> --layout-features='*' --name-IDs='*' --notdef-outline --output-file=assets/fonts/cairo/Cairo-<Name>.ttf`.
    - `<ranges>` is the union of the three `unicode-range` lists in
      `docs/design/assets/fonts/fonts.css` (Arabic, LatinExt and Latin).
    - Cairo has no glyphs for the bidi isolates U+2066–U+2069, although Latin's `U+2000-206F`
      covers them. They render through the shaper instead (R8); T008 checks this.
    - `--layout-features='*'` keeps the Arabic shaping (GSUB/GPOS).
  - Check each output:
    - `OS/2.usWeightClass` equals its weight.
    - The cmap contains U+0627, U+0660, U+00B7, U+2019 and U+2013.
    - The six files total about 1 MB or less.
  - Copy `docs/design/assets/fonts/OFL.txt` to `assets/licenses/cairo-OFL.txt`.
  - Write `assets/fonts/cairo/README.md`: the source file, the exact commands, the ranges, and
    the SHA-256 of each output.
- [X] T002 [P] Bundle the Lucide icon font, following research R3.
  - Download `https://registry.npmjs.org/lucide-static/-/lucide-static-0.469.0.tgz` into a new,
    empty directory under `$CLAUDE_JOB_DIR/tmp`.
  - Compute `sha256` (base64) of the tarball, extract it there with `tar -xzf`, and compute the
    same for `package/font/lucide.ttf`. One of them must equal
    `sv5mDjSQUZ+QlavL0+PxsN5M9+ETkHKyXur0ZI7o8HM=`, and research R3 gives 680,144 bytes.
    - If neither matches, **stop and tell Maro**.
    - Otherwise record which file the value belongs to, and correct R3's wording if it names the
      wrong one.
  - Copy `package/font/lucide.ttf` to `assets/fonts/lucide/lucide.ttf`, and `package/LICENSE` to
    `assets/licenses/lucide-ISC.txt`.
  - Check every codepoint in data-model §6 against `package/font/lucide.css`, and fix data-model
    if one differs.
  - Write `assets/fonts/lucide/README.md`: the source URL, the version, the integrity values for
    the tarball and the TTF, and the TTF size.
- [X] T003 [P] Generate the root-NavBar logo variants from
  `docs/design/brand/applyuni_logo_fullcolour_1024.png`, using the 001 Pillow method from
  `docs/design/brand/README.md`.
  - Use a local `python -I` script in `$CLAUDE_JOB_DIR/tmp`.
  - Crop to the alpha bounds, then resize with Lanczos to 140, 280 and 420 px wide.
  - Write `assets/images/brand/applyuni_logo_fullcolour.png`, plus the same file name under `2.0x/`
    and `3.0x/`.
  - Never re-export from a PDF or screenshot (FR-013).
  - Add the outputs to the "Platform assets" list in `docs/design/brand/README.md`.
- [X] T004 Update `pubspec.yaml` (depends on T001–T003).
  - `flutter: fonts:`
    - family `Cairo`, with the six files at `weight: 400…900`
    - family `Lucide`, with `assets/fonts/lucide/lucide.ttf`
  - `flutter: assets:` → `assets/images/brand/` and `assets/licenses/`.
  - Add `shimmer: ^3.0.0` under `dependencies`. 4.0.0 needs Dart 3.12 (R14).
  - Run `fvm flutter pub get`. Confirm that `pubspec.lock` resolves shimmer to `3.0.0`, and keep
    the lock file.
- [X] T005 [P] Create `dart_test.yaml` at the repo root, declaring the `golden` tag with a
  one-line description. Golden tests are Linux-only (R16).

---

## Phase 2: Foundational (test infrastructure, l10n keys, shared tools)

**Purpose**: everything later tasks need in order to compile and be tested.

**⚠️ CRITICAL**: no user-story task starts before this phase is done.

- [X] T006 Load the real fonts in every widget test (R16).
  - Add `test/helpers/app_fonts.dart` with `loadAppFonts()`. It reads the six Cairo files and
    `lucide.ttf` from disk (`File('assets/fonts/...').readAsBytes()`) and registers them with
    `FontLoader('Cairo')` and `FontLoader('Lucide')`.
  - Add `test/flutter_test_config.dart`, whose `testExecutable` calls `loadAppFonts()` before
    `testMain()`.
- [X] T007 Run the full 001 suite with the real fonts (`fvm flutter test --exclude-tags golden`).
  - Fix any 001 test whose expectations relied on the default test font's metrics. Cairo's
    natural line height is 1.874 (R2); `test/app/responsive_layout_test.dart` is the likely one.
  - Fix the expectations, not the fonts. Note each change in the commit message.
- [X] T008 [P] Add `lib/core/utils/bidi.dart` (R8), with tests in
  `test/core/utils/bidi_test.dart`.
  - `isolate(String)` wraps the string in U+2068 FSI … U+2069 PDI.
  - `ltr(String)` wraps it in U+2066 LRI … U+2069 PDI.
  - Tests: the wrapping is exact, the content is untouched, an empty string still works, and
    nothing is reformatted (digits and separators stay as passed).
  - Rendering test (needs T006's real fonts): with Cairo, `isolate('abc')`, `ltr('abc')` and
    an Arabic sample each lay out to the same width as the unwrapped string, so the isolates draw
    no box and pull in no fallback glyph (R8).
- [X] T009 [P] Add the token scan, `tool/check_design_tokens.dart`, using the SDK only, in the
  style of `tool/check_coverage.dart` (R12). Its test is `test/tool/check_design_tokens_test.dart`.
  - **Scope**: scan `lib/**/*.dart`, except `lib/core/theme/`, `lib/l10n/` and generated
    `*.g.dart` / `*.freezed.dart`.
  - **Rules**. Each one fails with file:line:
    1. `Color(0x`, and `\bColors\.` except `Colors.transparent`.
    2. `fontSize:` followed by a numeric literal.
    3. Numeric literals other than `0` and `double.infinity` inside `EdgeInsets*(`,
       `BorderRadius*`, `Radius.circular(`, `SizedBox(` `width:`/`height:` and
       `BoxConstraints(`.
    4. `\b\d+(\.\d+)?\.(w|h|r|sp)\b`.
    5. `package:flutter_screenutil/` imported outside `lib/core/theme/` and `lib/app/app.dart`.
    6. `package:apply_uni_app/app/dev/` imported outside `lib/app/dev/` and
       `lib/main_dev.dart`.
    7. `\bplumage` (`AppColors.plumage1…5` or `appColors.plumage`) used outside
       `lib/core/theme/`, `lib/core/widgets/app_progress_segments.dart`,
       `app_tracker_timeline.dart`, `app_status_chip.dart` (apricot tone),
       `app_notification_row.dart` (apricot bubble) and `lib/app/dev/gallery/` (FR-003).
  - **Output**: prints `N violations` and exits with 1 when N > 0.
  - **Tests**: each rule has a hit and a near-miss. `AppColors.x`, `Color.r` and `1.3` text scale
    are not flagged. A plumage use in another widget file is flagged.
  - **CI**: add a "Check design tokens" step to `.github/workflows/ci.yml`, right after
    "Analyze": `dart run tool/check_design_tokens.dart`.
  - Run it on the current `lib/` and confirm `0 violations`. A dry run of these rules on 001's
    code already found none.
- [X] T010 Add every string components, tabs and placeholders own (R15, FR-030) to
  `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`, then run `fvm flutter gen-l10n`.
  - Each key gets an `@key` description in the existing style, saying where it shows and what
    must not be translated.
  - Integer placeholders are declared `"type": "int"` with **no** `format`. They then interpolate
    as Western digits in both languages (Maro, 2026-10-24).

  | Key | EN | AR |
  |---|---|---|
  | `tabExplore` | Explore | استكشاف |
  | `tabSaved` | Saved | المحفوظة |
  | `tabApplications` | Applications | الطلبات |
  | `tabProfile` | Profile | حسابي |
  | `actionRetry` | Retry | إعادة المحاولة |
  | `actionBack` | Back | رجوع |
  | `actionClose` | Close | إغلاق |
  | `actionSave` | Save | حفظ |
  | `actionShare` | Share | مشاركة |
  | `notificationsLabel` | Notifications | الإشعارات |
  | `notificationsUnreadLabel` | Notifications, new unread | الإشعارات، توجد إشعارات جديدة |
  | `notificationsUnreadCount` | `{count, plural, =1{1 unread notification} other{{count} unread notifications}}` | `{count, plural, =1{إشعار واحد غير مقروء} =2{إشعاران غير مقروءين} few{{count} إشعارات غير مقروءة} many{{count} إشعارًا غير مقروء} other{{count} إشعار غير مقروء}}` |
  | `switchLanguageLabel` | Switch language | تغيير اللغة |
  | `loadingLabel` | Loading | جارٍ التحميل |
  | `validLabel` | Valid | صحيح |
  | `stepOfTotal` | `{step} of {total}` | `{step} من {total}` |
  | `selectCountryCodeLabel` | Select country code | اختيار رمز الدولة |
  | `placeholderComingSoon` | Coming soon | قريبًا |
  | `placeholderExploreBody` | Find universities and programmes here. | ستجد الجامعات والبرامج هنا. |
  | `placeholderSavedBody` | Universities and programmes you save will appear here. | ستظهر هنا الجامعات والبرامج التي تحفظها. |
  | `placeholderApplicationsBody` | Your applications and their status will appear here. | ستظهر هنا طلباتك وحالتها. |
  | `placeholderProfileBody` | Your profile and settings will appear here. | سيظهر هنا ملفك الشخصي وإعداداتك. |
  | `devToolsLabel` | Dev tools | أدوات المطوّر |

  Keep `homeTitle` and `homeFoundationReady` for now. T062 removes them along with the home page.

**Checkpoint**: the suite is green with real fonts, the token scan runs in CI, and the l10n keys
exist.

---

## Phase 3: User Story 1 — On-brand foundations in both languages (Priority: P1) 🎯 MVP base

**Goal**:
- Every design token exists with its exact value and source.
- Cairo renders with real weights in both languages, with Arabic line heights +0.15.
- `AppTheme.light(Locale)` makes plain Material controls on-brand.

**Independent Test**:
- `fvm flutter test test/core/theme` passes. It covers the families, the Arabic boost, the
  floors, the gradient direction, the extensions, and on-brand defaults for plain controls.
- The app still launches (001 home page) in Cairo, in EN and AR, with networking off.

- [X] T011 [US1] Replace `lib/core/theme/app_colors.dart` with every color token from data-model
  §1 (FR-001). The exact values are:
  - `raspberry #DF416A`, `raspberryLight #FF6B96`, `raspberryDeep #B82F53`
  - `navy #182841`, `ink #110C2D`
  - `slate #737477`, `slateDark #4A4B4E`
  - `white #FFFFFF`, `ghost #F9F8FF`, `blush #FFF5F8`, `blushLine #F6D3DD`
  - `line #ECEAF5`, `lineStrong #E2E0EC`, `control #C9C6DA`, `controlSoft #D9D6E6`,
    `skeletonSoft #F1F0F6`
  - `success #0B874B`, `successTint #E7F3EC`, `apricotTint #FEF4EE`
  - `plumage1…5 #DF416A #F5995D #F9D24F #0B874B #314F8B`

  Each token's doc comment cites its source (`tokens.json` key) and its use. `raspberryLight`'s
  comment says it never sits under text (FR-043).

  Rename the 001 names `primary`, `primaryAccessible`, `body`, `surface` and `tint` to
  `raspberry`, `raspberryDeep`, `slate`, `ghost` and `blush`, and fix **every** use in the same
  task, so the build stays green:
  - `lib/core/theme/app_theme.dart`
  - `lib/core/widgets/offline_banner.dart`
  - `lib/core/widgets/app_scaffold.dart`
  - `lib/features/home/**`
  - `lib/features/not_found/**`
  - the tests under `test/`
- [X] T012 [US1] Replace `lib/core/theme/app_spacing.dart` and `lib/core/theme/app_radii.dart`, and
  update `lib/core/theme/app_shadows.dart` (depends on T011, which touches the same consumers).
  - **Spacing** (data-model §3), all `.w` getters: `s2 s4 s6 s8 s10 s12 s14 s16 s18 s20 s22 s24`,
    with the aliases `screenMargin`=20, `cardPadding`=16, `rowPaddingX`=14, `rowPaddingY`=12 and
    `sectionGap`=24.
  - **Radii** (data-model §4), `.r` getters with `Radius` and `BorderRadius` forms:
    - `badgeSmall` 6, `badge` 7, `tag` 8, `logo` 10, `bubble` 12
    - `field` 14, `card` 16, `cardLarge` 18, `sheet` 24
    - `pill` (`StadiumBorder` / a very large radius)
  - **Shadows**: remove `AppShadows.card`, because the design is flat (FR-007). Add
    `segmentThumb` (0 1 3, navy @ 12%) and `heroScrim` (a navy @ 45% → navy @ 0% gradient over
    the top 40%).
  - Fix every use of the old `xs…xl` / `sm…lg` / `card` names in `lib/` and `test/` in this task.
- [X] T013 [P] [US1] Add the size, icon-size and stroke tokens from data-model §5. Each value
  cites its source in its doc comment.
  - **`lib/core/theme/app_sizes.dart`**, `.w` getters:
    - `buttonHeight` 56, `buttonSecondaryHeight` 52, `iconButton` 56, `floatingButton` 44,
      `fieldHeight` 52
    - `prefixBoxWidth` 96, `chipMd` 40, `chipSm` 36, `tagHeight` 28
    - `badgeHeight` 26, `badgeSmallHeight` 24, `badgeClosedHeight` 28
    - `logoRow` 40, `logoCompact` 36, `logoFull` 44
    - `iconBubble` 44, `fieldTileBubble` 40, `emptyBubble` 88
    - `checkbox` 26, `trailingCheck` 24
    - `timelineDot` 28, `timelineConnector` 3, `timelineHalo` 5
    - `progressSegment` 6, `unreadDot` 9, `bellBadge` 18
    - `tabBarContent` 50 (+ safe area = 84 on the design frame), `tabItemWidth` 84
    - `navTopRoot` 8 / `navTopSub` 4 below the safe area
    - `hero` 260, `heroSheetEdge` 24
    - `cardCompactWidth` 250, `photoCompact` 110, `photoFull` 128, `navLogoWidth` 140
  - **`minTapTarget`**: a `const double` **48, unscaled** (R4).
  - **`lib/core/theme/app_icon_sizes.dart`**: tab 24, nav 24, rowLarge 22, row 20, bubble 20,
    inline 18, inlineSmall 16, inlineTiny 15, empty 36.
  - **`lib/core/theme/app_strokes.dart`**: hairline 1, outline 1.5, focus 1.5, error 2,
    checkbox 2.
- [X] T014 [P] [US1] Add the gradient, motion and state tokens.
  - **`lib/core/theme/app_gradients.dart`**:
    - `primary` is a `LinearGradient` from `raspberryDeep` to `raspberry`, with
      `begin: AlignmentDirectional.topStart` and `end: AlignmentDirectional.bottomEnd`. That is
      135° in LTR and 225° in RTL (R7, FR-043).
    - `exportPrimary` (raspberry → raspberryLight) is kept **only** for the gallery's deviation
      panel. Its doc comment says so.
  - **`lib/core/theme/app_motion.dart`**: `shimmerPeriod` 1500 ms, `stateChange` 150 ms.
  - **`lib/core/theme/app_state_tokens.dart`** (R13):
    - `disabledOpacity` 0.4
    - `pressedOverlayOnFilled` = white @ 0.12
    - `pressedOverlayOnLight` = navy @ 0.08
    - `loadingIndicatorSize` 22, `loadingStroke` 2.5
    - `focusRingWidth` 2, `focusRingGap` 2
- [X] T015 [P] [US1] Add `lib/core/theme/app_icons.dart`.
  - Write `abstract final class AppIcons` with one `static const IconData` per row of data-model
    §6, using `fontFamily: 'Lucide'`.
  - Only `chevronLeft` (`e072`) and `chevronRight` (`e073`) set
    `matchTextDirection: true`.
  - Add a `static const List<IconData> all` covering every constant, plus a parallel
    `static const List<String> names`, both for the gallery.
  - Every `IconData` must be `const`: a runtime `IconData(...)` breaks release tree-shaking (R3).
- [X] T016 [US1] Rewrite `lib/core/theme/app_typography.dart` and add
  `lib/core/theme/app_text_styles.dart` (depends on T012, which edits `app_theme.dart`).
  - **`AppFontWeights`**: `regular…black` = w400…w900.
  - **The text-size helper** (R4): it returns `max(size.sp, size)`, so text is never smaller than
    the design size. It is the only place `.sp` is used.
  - **`AppTypography.en` and `AppTypography.ar`**: two style sets from one scale, family `Cairo`.
    Every named style and component style from data-model §2 has its exact size, weight and line
    height:
    - display 38/900/1.15
    - hero 30/900/1.15
    - titleL 28/800/1.2
    - title 24/800/1.25
    - titleS 22/800/1.25
    - heading 19/700/1.3
    - button 18/700
    - navTitle 17/700
    - bodyStrong 16/700
    - input 16/400
    - rowTitle 15/700
    - body 15/400/1.6
    - label 14/600
    - caption 13/400
    - badge 12.5/700
    - tab 11/600, with tabActive 11/700
    - the component styles `meta` … `bellCount`, as tabled
  - Arabic adds **+0.15** to the line height of every style that has a design line height
    (FR-005, R2): display, hero, titleL, title, titleS, heading and body, and the component
    styles bodySmall, bodySmallLoose, bodyNotification, bodyNote, detailValue and
    fieldTileLabel (Maro, 2026-10-25). A style with no design line height leaves `height` null
    (natural) in both languages.
  - **`AppTextStyles`** is a `ThemeExtension` holding every named and component style, with
    `copyWith` / `lerp`, read through `context.appText`.
  - **`toTextTheme()`** maps onto the Material slots in data-model §2.
  - Update the one call site in `lib/core/theme/app_theme.dart` to the `en` text theme, so the
    build stays green until T018. Delete the 001 `labelLarge` 14 floor and its test, which the
    design-size floor replaces.
- [X] T017 [US1] Add `lib/core/theme/app_colors_extension.dart` (depends on T011 and T014).
  - `AppColorsExtension` is a `ThemeExtension` with the semantic roles from data-model §1 and
    FR-002:
    - `primary`, `primaryGradient`
    - `error`, `errorSurface`, `errorBorder`
    - `success`, `successSurface`
    - `warning`, `warningSurface`
    - `info`, `infoInverse`
    - `textPrimary`, `textSecondary`, `textSecondaryOnTint`
  - Status tones as (background, foreground) pairs:
    - `statusRose` (blush, raspberryDeep)
    - `statusApricot` (plumage2, navy)
    - `statusNeutral` (ghost, navy)
    - `statusClosed` (line, navy)
  - `plumage` is a list of 5 colors. `shimmerBase` is line and `shimmerHighlight` is skeletonSoft.
  - Add a `BuildContext` extension `appColors`.
- [X] T018 [US1] Change `AppTheme.light()` to `AppTheme.light(Locale locale)` in
  `lib/core/theme/app_theme.dart` (R5). Update every caller **in this task**:
  - `lib/app/app.dart`, which passes the locale from `LocaleCubit`'s state
  - `pumpApp` and `pumpRouterApp` in `test/helpers/pump_app.dart`, which pass their `locale`.
    Also give both helpers a `settle = true` flag. With `settle: false` they `pump()` once
    instead of calling `pumpAndSettle()`, because indeterminate spinners and shimmer animate
    forever and would time out.
  - `test/core/theme/app_theme_test.dart`
  - `test/app/theme_mode_test.dart`

  The theme sets:
  - `useMaterial3`, `fontFamily: 'Cairo'`, and the locale's text theme
  - both extensions
  - `scaffoldBackgroundColor` ghost
  - `splashFactory: NoSplash.splashFactory`, because the design shows no ripple (R13)
  - `materialTapTargetSize: padded`
  - `iconTheme` / `primaryIconTheme` in navy, size `AppIconSizes.nav` (FR-012)
  - `textSelectionTheme`: a raspberry cursor, and a raspberry @ 0.24 selection (derived)
  - `scrollbarTheme`: a control thumb, pill, no track (derived; FR-015 "scroll areas")

  `ColorScheme.light` maps:
  - primary → raspberry, onPrimary → white
  - secondary → navy, onSecondary → white
  - surface → white, onSurface → ink
  - error → raspberryDeep
  - outline → lineStrong, outlineVariant → line

  Component themes, using tokens only:
  - **Input decoration**: field r14, lineStrong 1 border, navy 1.5 when focused, raspberry 2
    border on blush for errors.
  - **Buttons**: elevated, outlined (navy 1.5, pill, 52), text (raspberryDeep) and icon.
  - **App bar**: white, ink, no elevation.
  - **Card**: white, line border, r16, elevation 0.
  - **Chip**: per C:Chip.
  - **Bottom navigation bar**: fixed, white, raspberryDeep / slate, tab styles (R5).
  - **Divider**: line, 1.
  - **Progress indicator**: navy on line (derived).
  - **Checkbox**: 2-pt control border, r8, navy fill (C:ListRow).
  - **Radio and switch**: navy selected, control unselected (derived).
  - **Snack bar**: navy, white label style, r12 (derived).
  - **Dialog**: white, r18, titleS / body (derived).
  - **Bottom sheet**: white, top r24 (derived).
- [X] T019 [P] [US1] Ship the font licences (FR-011).
  - Add `lib/app/font_licenses.dart` with `registerFontLicenses()`. It adds `LicenseEntryWithLineBreaks`
    for the package `Cairo`, from `assets/licenses/cairo-OFL.txt`, and for `Lucide`, from
    `assets/licenses/lucide-ISC.txt`, through `LicenseRegistry.addLicense`.
  - Call it in `lib/app/bootstrap.dart` before `runApp`.
  - Test, in `test/app/font_licenses_test.dart`: after the call, `LicenseRegistry.licenses` has
    entries for both packages.
- [X] T020 [P] [US1] Add token tests in `test/core/theme/tokens_test.dart`, using `pumpApp` sizes
  inside `ScreenUtilInit`.
  - On the 402 × 874 frame, every spacing, radius, size and icon-size getter equals its design
    value.
  - On 360 × 640:
    - `AppSizes.minTapTarget` is still 48.
    - Spacing is value × (360 / 402).
    - The `button` style's `fontSize` is ≥ 18, because of the floor (R4).
  - `AppIcons.all` has the same length as `AppIcons.names`, every entry uses family `Lucide`, and
    only the two chevrons have `matchTextDirection`.
  - Data-model §1's values are matched one by one.
- [X] T021 [US1] Extend the theme tests in `test/core/theme/app_theme_test.dart`, after T018.
  - `AppTheme.light(en)` and `AppTheme.light(ar)` both use family `Cairo` and carry both
    extensions.
  - The Arabic line height minus the English one is 0.15 (`closeTo`, 1e-9) for the 13 boosted
    styles (every style with a design line height), and the line height is null in both
    languages for every other style.
  - Resolving `AppGradients.primary.begin` for `TextDirection.rtl` gives `Alignment.topRight`
    (225°).
  - Plain controls are on-brand (US1 #6): pump a bare `TextButton`, `TextField`, `Divider` and
    `LinearProgressIndicator` with `pumpApp`, and assert the colors, family and radii come from
    the tokens.
  - Dark mode stays light: this is already in `test/app/theme_mode_test.dart`, so keep it passing.

**Checkpoint**: the theme and tokens are complete and tested. The 001 home page now renders in
Cairo with brand colors.

---

## Phase 4: User Story 2 — Reusable components in every designed state (Priority: P1)

**Goal**: build every designed component in `lib/core/widgets/` (data-model §7), in every
designed and derived state, in both directions.

**Independent Test**: `fvm flutter test test/core/widgets` passes, with every component test
following the CTS. Visual review happens in the US4 gallery.

**Order**: T022–T024 first. Then T025 (Button) → T027 (EmptyState), because the shell (US3) needs
EmptyState early. After that, the [P] components can run in any order.

- [X] T022 [US2] Add the interaction building blocks.
  - **`lib/core/widgets/src/interactive_surface.dart`**: `InteractiveSurface` (`child`,
    `onTap?`, `shape`, `filled: bool`, `semanticLabel?`, `button: true`, `selected?`). It:
    - draws the pressed overlay: `pressedOverlayOnFilled` when `filled`, otherwise
      `pressedOverlayOnLight`
    - shows the focus ring (`focusRingWidth` navy at `focusRingGap`, following `shape`) on
      keyboard or switch-access focus. By default it sits outside the box; `insetFocusRing: true`
      draws it inside the box instead, for full-width rows (Maro, 2026-10-25)
    - when `onTap == null`: applies `disabledOpacity`, `ExcludeFocus`, and semantics
      `enabled: false`
    - makes the hit area at least `AppSizes.minTapTarget` on both axes, with the visual child
      centred at its own size (FR-041)
  - **`lib/core/widgets/src/forced_interaction_state.dart`**: `ForcedInteractionState`, an
    `InheritedWidget` holding `Set<WidgetState>`. `InteractiveSurface` and the field frame read
    it, so the gallery and tests can render pressed or focused states statically. It is
    dev/test-only, and its doc comment says so.
  - **Tests**, in `test/core/widgets/src/interactive_surface_test.dart`: overlay colors, the
    disabled rule, the focus ring, a 44-visual child getting a 48 hit area, and the forced
    states.
- [X] T023 [P] [US2] Add `lib/core/widgets/src/app_image.dart` (R9).
  - `AppImage` (`image: ImageProvider?`, `width`, `height`, `borderRadius`, `semanticLabel?`,
    `fit: BoxFit.cover`). Logos pass `BoxFit.contain`, as the exports do (Maro, 2026-10-25).
  - It shows a placeholder box (ghost fill, line hairline border, same size) while loading, on
    error and when `image` is null. It never collapses and never shows a broken-image icon (spec
    edge case).
  - With no `semanticLabel`, it is excluded from semantics (FR-044).
  - Tests, in `test/core/widgets/src/app_image_test.dart`: a `MemoryImage` of a 1 × 1 PNG, a
    failing provider, and null. Assert the size is kept and the placeholder decoration is used.
- [X] T024 [P] [US2] Add the component test harness, `test/helpers/component_harness.dart`.
  - `pumpComponent(tester, builder, {locale, size, textScale, background, animated = false})`
    wraps `pumpApp`, and defaults the background to the Ghost scaffold. With `animated: true` it
    passes `settle: false` and then calls `pump(AppMotion.stateChange)`. Use it for anything with
    a spinner or shimmer (T025 loading, T044, T051 `isLoading`, and the gallery sections that
    contain them), because `pumpAndSettle` never finishes there.
  - `forEachLayout(...)` runs a body for `en` and `ar` × (402 × 874 @ 1.0, 360 × 640 @ 1.3,
    440 × 956 @ 1.3). 440 × 956 is the largest guaranteed phone (FR-046).
  - `expectNoOverflow(tester)`.
  - `expectMinTapTarget(tester, finder)`, which checks ≥ `AppSizes.minTapTarget`.
  - `expectLocalizedLabel(tester, finder, en:, ar:)`.
  - A small self-test goes in `test/helpers/component_harness_test.dart`.
- [X] T025 [US2] Add `lib/core/widgets/app_button.dart`, `AppButton`, with tests in
  `test/core/widgets/app_button_test.dart` (C:Button, FR-016, FR-043, FR-051).
  - **Constructors**: `.primary`, `.navy`, `.outline` and `.text`, each taking `label`,
    `onPressed?`, `icon?`, `isLoading = false`, `expand = true` and `semanticLabel?`.
  - **Variants**:
    - **primary**: `AppGradients.primary` fill, white `button` style (18/700, never smaller),
      `minHeight` `buttonHeight` 56, pill, horizontal padding `s24`.
    - **navy**: navy fill, white `button` style, 56, pill.
    - **outline**: transparent, `AppStrokes.outline` navy border, `buttonSecondary` 16/700 navy,
      `minHeight` 52, pill, padding `s22`.
    - **text**: at least 44 visual height, `buttonText` 15/700, **navy**, as C:Button draws it
      (Maro, 2026-10-25). The theme's plain `TextButton` stays raspberryDeep, the link color
      (`tokens.json` raspberryDeep: "links"); `AppButton.text` is not a link.
  - **Leading icon**: optional. `AppIconSizes.row` 20 with an `s8` gap on primary, navy and
    outline; `AppIconSizes.inline` 18 with an `s6` gap on text (C:Button; Maro, 2026-10-25).
  - **Width**: `expand` gives full width, otherwise the content width.
  - **Loading**: the label and icon are replaced by a spinner `loadingIndicatorSize` /
    `loadingStroke` in the label color. The size is unchanged in EN and AR (compare
    `tester.getSize` between idle and loading), taps are ignored, and semantics say
    `loadingLabel` (US2 #11) and report the button disabled, with no visual change (Maro,
    2026-10-26).
  - **Pressed / disabled**: through `InteractiveSurface`, with `filled` for primary and navy.
  - **Tests**: the CTS, plus a check that the primary gradient begins top-right in RTL.
- [X] T026 [P] [US2] Add `lib/core/widgets/app_icon_button.dart`, `AppIconButton`, with tests in
  `test/core/widgets/app_icon_button_test.dart` (C:Button icon and floating).
  - **Constructors**: `.outlined` and `.floating`, each taking `icon`, `onPressed?`, and a
    **required** `semanticLabel`.
  - **outlined**: a 56 circle with an outline navy border and a navy icon.
  - **floating**: a 44 **visual** white circle, for use on photos, with a 48 hit area (FR-041).
  - **Tests**: the CTS, including that the label is announced.
- [X] T027 [US2] Add `lib/core/widgets/app_empty_state.dart`, `AppEmptyState`, with tests in
  `test/core/widgets/app_empty_state_test.dart` (C:EmptyState, FR-026). Depends on T025.
  - **Parameters**: `icon`, `title`, `body`, `primaryLabel?`, `onPrimary?`, `secondaryLabel?`,
    `onSecondary?`, `tone: AppEmptyTone.blush | neutral`.
  - **Bubble**: `emptyBubble` 88, with an `AppIconSizes.empty` 36 icon.
    - blush: blush bubble, raspberryDeep icon.
    - neutral: white bubble with a line hairline border, navy icon.
  - **Text**: title in `title` 24/800, centred and wrapping. Body in `body`, **navy**, as
    C:EmptyState draws it (navy passes AA on Ghost; Maro, 2026-10-25).
  - **Gaps**: `s14` between bubble, title and body, `s24` from body to the first action, `s10`
    between actions.
  - **Actions**: primary is `AppButton.primary`; the optional secondary is `AppButton.outline`.
  - **Actions are optional** (FR-026, clarified 2026-10-24): 0, 1 or 2 actions, as in
    `contracts/design-system.md`. Assert that each label and its callback are given together or
    not at all, and that a secondary action requires a primary.
  - **Tests**: the CTS, with 0, 1 and 2 actions. With no actions there is no blank gap.
- [X] T028 [US2] Add the error and offline presets, depending on T027. Each has tests in
  `test/core/widgets/app_error_state_test.dart` and `app_offline_state_test.dart`.
  - **`lib/core/widgets/app_error_state.dart`**: `AppErrorState` (`title`, `body`, `onRetry`,
    `secondaryLabel?`, `onSecondary?`). It renders `AppEmptyState` neutral with `AppIcons.cloudOff`
    and a primary of `l10n.actionRetry` → `onRetry`.
  - **`lib/core/widgets/app_offline_state.dart`**: `AppOfflineState` (`title`, `body`,
    `onRetry?`). It renders neutral with `AppIcons.wifiOff`, and a Retry action only when
    `onRetry` is given.
- [X] T029 [P] [US2] Add `lib/core/widgets/app_chip.dart`, `AppChip`, with tests in
  `test/core/widgets/app_chip_test.dart` (C:Chip, FR-017).
  - **Constructors**: `.md` and `.sm` (`label`, `selected`, `onSelected?`); `.tag` and
    `.tagNeutral` (`label`), which are non-interactive.
  - **md / sm**: `minHeight` `chipMd` 40 / `chipSm` 36, pill, horizontal padding `s18` for md
    (sm per export). The style is `chipMd` / `chipSm`: 700 when selected, 600 when unselected.
    - selected: navy fill, white text.
    - unselected: white or transparent, with a lineStrong hairline border (accepted Δ, FR-040).
  - **tag**: blush / raspberryDeep, `tag` 13/700. **tagNeutral**: ghost / navy, 13/600. Both are
    `tagHeight` 28 and r8.
  - **Labels**: one line, ellipsis.
  - **Pressed / disabled**: derived.
- [X] T030 [P] [US2] Add `lib/core/widgets/app_status_chip.dart`, `AppStatusChip` (`label`,
  `tone: AppStatusTone.rose | apricot | neutral | closed`), with tests in
  `test/core/widgets/app_status_chip_test.dart` (C:StatusBadge, FR-018).
  - **Colors**: from `context.appColors.statusRose/Apricot/Neutral/Closed`.
  - **Sizes**:
    - rose and apricot: `badgeHeight` 26, r7, `badge` 12.5/700
    - neutral: `badgeSmallHeight` 24, r6, `badgeSmall` 12/700
    - closed: `badgeClosedHeight` 28, r8, with a leading `AppIcons.ban` at `inlineTiny` 15
      (the export's 14 maps to the nearest token) and an `s6` gap
  - **Labels**: one line, ellipsis. It never maps API statuses; that belongs to 007.
- [X] T031 [P] [US2] Add `lib/core/widgets/app_text_field.dart`, `AppTextField`, and the shared
  `lib/core/widgets/src/field_frame.dart`, with tests in
  `test/core/widgets/app_text_field_test.dart` (C:TextField, FR-019, FR-051).
  - **Parameters**: the contract's, plus a private-to-`src` prefix slot for T032.
  - **Layout**: the label sits above the field in `caption` at weight 600, in
    `textSecondaryOnTint` (fields sit on Ghost, R6), with a `s4` gap, and stays visible while
    typing. The field has `minHeight` `fieldHeight` 52, r14, a white fill and
    the `input` 16/400 style.
  - **Borders**:
    - default: lineStrong hairline (accepted Δ).
    - focus: navy `AppStrokes.focus` 1.5, with a raspberry caret.
    - error: raspberry `AppStrokes.error` 2 on blush. The label (at weight 700, per C:TextField)
      and the message turn raspberryDeep,
      the message gets a leading `AppIcons.circleAlert`, and it uses the `message` style
      13.5/600.
  - **Valid**: an `AppIcons.check` in success at the end, with the semantic label `validLabel`.
  - **Helper (derived)**: `caption` in `textSecondaryOnTint`, because fields sit on Ghost.
    Update research R13's helper row to say so. The error message replaces it.
  - **Disabled (derived)**: `disabledOpacity`, not focusable.
  - **Forcing states**: the frame reads `ForcedInteractionState`, so the focused look can be
    forced for the gallery.
- [X] T032 [US2] Add `lib/core/widgets/app_phone_field.dart`, `AppPhoneField`, with tests in
  `test/core/widgets/app_phone_field_test.dart` (C:TextField prefix). Depends on T031.
  - **Parameters**: as `AppTextField`, plus `countryCode` and `onCountryCodeTap?`.
  - **Prefix box**: `prefixBoxWidth` 96, r14. It shows `ltr(countryCode)` and an
    `AppIcons.chevronDown`, and is tappable through `InteractiveSurface` with the semantic label
    `selectCountryCodeLabel`. Without `onCountryCodeTap` it is a fixed code: full colour, no
    chevron, not tappable, read as text; it is dimmed only when the field is disabled (Maro,
    2026-10-26).
  - **Input**: `textDirection: TextDirection.ltr` and `keyboardType: phone`, so the number stays
    LTR in Arabic (FR-045).
  - **Not included**: the country picker itself (deferred).
- [X] T033 [P] [US2] Add `lib/core/widgets/app_banner.dart`, `AppBanner`, with tests in
  `test/core/widgets/app_banner_test.dart` (C:Banner, FR-020).
  - **info**: a white card, line hairline border, r16, an optional icon, and the
    `bodySmallLoose` body.
  - **tint**: ghost, r14, an icon, and the `bodyNote` body in **navy**, as C:Banner draws it
    (Maro, 2026-10-25).
  - **error**: blush, a raspberry border, r16, an `AppIcons.circleAlert` icon, a bold title and
    the `bodySmall` body.
  - **offline**: a navy bar, r12, an `AppIcons.wifiOff` icon, and white text.
  - **Title**: optional on info and tint. It is a bold run at the start of the body paragraph
    (`<b>title </b>body` in C:Banner), never a separate line, so there is no gap to manage.
- [X] T034 [US2] Change `lib/core/widgets/offline_banner.dart` to render `AppBanner.offline` with
  `l10n.offlineBanner` (FR-020). It keeps its `ConnectivityCubit` logic. Depends on T033. Update
  `test/core/widgets/offline_banner_test.dart` to match.
- [X] T035 [P] [US2] Add `lib/core/widgets/app_list_row.dart`, `AppListRow`, with
  `AppRowLeading` / `AppRowTrailing` as sealed classes in
  `lib/core/widgets/app_list_row_parts.dart`. Tests go in `test/core/widgets/app_list_row_test.dart`
  (C:ListRow, FR-021).
  - **Leading**:
    - `logo(ImageProvider?)`: `AppImage` `logoRow` 40, r10, excluded from semantics.
    - `icon(IconData)`: a bare navy glyph at `AppIconSizes.rowLarge` 22, no bubble, as C:ListRow
      draws it (Maro, 2026-10-25).
    - `checkbox(bool)`: `checkbox` 26, r8. Off has a control `AppStrokes.checkbox` border
      (accepted Δ); on is per the export.
    - `none`.
  - **Title**: `rowTitle` 15/700, `isolate()`d, and it wraps.
  - **Subtitle**: `caption`, slate, with an optional `isolate()`d `subtitleName` prefix.
  - **Trailing**:
    - `chevron`: slate, `matchTextDirection`.
    - `check`: a navy `trailingCheck` 24 circle with a white 15 (`inlineTiny`) check, as C:ListRow
      draws it (Maro, 2026-10-25).
    - `price(String)`: `ltr()`, `statValueSmall`.
    - `heart`: raspberry, semantic label `actionSave`.
    - `badge(String)`: `badgeSmall`, r6, ellipsis.
    - `added(String)`: success.
    - `none`.
  - **Divider**: an optional line hairline at the top.
  - **Padding**: `rowPaddingX` 14 / `rowPaddingY` 12.
  - **Pressed**: derived when `onTap` is set. Without `onTap` the row is plain content: not
    dimmed, not announced as disabled (Maro, 2026-10-25; contract rule 3).
  - **Focus ring**: inset (`insetFocusRing: true`), because rows are full width.
  - **Trailing width**: the trailing takes what it needs, but never squeezes the title narrower
    than the title's longest word; past that it ellipsizes. No ratio constant (Maro,
    2026-10-25). A badge never gets narrower than its padding plus a measured ellipsis; when
    both floors can't fit, the badge's wins and the title wraps or ellipsizes (Maro,
    2026-10-26).
  - **`copyWith({bool? divider})`**: for T037.
  - **Tests**: the CTS for every leading × trailing pair the export shows, plus a check that a
    mixed-script title is wrapped in FSI/PDI.
- [X] T036 [P] [US2] Add `lib/core/widgets/app_card.dart`, `AppCard` (`child`, `padding?`,
  `large = false`, `onTap?`), with tests in `test/core/widgets/app_card_test.dart`.
  - White, with a line hairline border.
  - Radius r16, or r18 when `large`.
  - Default padding `cardPadding` 16.
  - Pressed (derived) applies only when tappable. Without `onTap` it is plain content.
- [X] T037 [US2] Add `lib/core/widgets/app_list_card.dart`, `AppListCard` (`rows`), with tests in
  `test/core/widgets/app_list_card_test.dart`. Depends on T035 and T036.
  - An `AppCard` with no padding, holding the rows.
  - Every row after the first gets `divider: true`, through `copyWith`.
- [X] T038 [P] [US2] Add `lib/core/widgets/app_university_card.dart`, `AppUniversityCard`, with
  tests in `test/core/widgets/app_university_card_test.dart` (C:UniversityCard, FR-022).
  - **`.full`**: an r18 card with an `AppImage` photo `photoFull` 128 and a logo `logoFull` 44,
    r10. The name is `cardName` 17/700 and `isolate()`d, and the country is in `caption`. It
    has a chevron (mirrored) and three stat cells (label `meta` 12/400 in `textSecondaryOnTint`,
    because the cells are ghost (R6); value `statValueSmall` 16/800 `ltr()`) on ghost, r12.
  - **`.compact`**: `cardCompactWidth` 250, photo `photoCompact` 110, logo `logoCompact` 36 r8,
    the name, and `l10n.universityFeeLine` with `ltr(fee)` (the caller passes the raw `fee`;
    Maro, 2026-10-25).
  - **Logos**: `BoxFit.contain`; photos keep cover.
  - **No `onTap`**: plain content, not dimmed, not announced as disabled.
  - **Images**: a missing or failed photo or logo keeps the card's size (spec edge case).
  - **Pressed**: derived.
- [X] T039 [P] [US2] Add `lib/core/widgets/app_field_tile.dart`, `AppFieldTile` (`label`, `icon`,
  `onTap?`), with tests in `test/core/widgets/app_field_tile_test.dart` (C:FieldTile, FR-023).
  - A `fieldTileBubble` 40 bubble on blush, r12, with a raspberryDeep icon at
    `AppIconSizes.bubble`.
  - The label is in `fieldTileLabel` 15/600/1.3.
  - Pressed is derived. Without `onTap` the tile is plain content, not disabled.
- [X] T040 [P] [US2] Add `lib/core/widgets/app_stat_tile.dart`, `AppStatTile`, with tests in
  `test/core/widgets/app_stat_tile_test.dart` (C:StatTile, FR-023).
  - **`.outline`**: r14, a line border, label `statLabel` 12.5, value `statValue` 19/800.
  - **`.detail`**: an icon, the label, and `detailValue` 16/700/1.35.
  - **`.fee`**: a blush card with a blushLine hairline border, r16, the label, the value in
    `display` 38/900 `ltr()`, and an optional note in `feeNote` 13/400/1.5, navy.
  - **Fee values**: printed exactly as passed.
- [X] T041 [P] [US2] Add `lib/core/widgets/app_progress_segments.dart`, `AppProgressSegments`
  (`step`, `total`, `label`), with tests in `test/core/widgets/app_progress_segments_test.dart`
  (C:ProgressSegments, FR-024).
  - **Inputs**: `total` is asserted to be 2–5. `step` is clamped to 0…total (spec edge case).
  - **Segments**: `progressSegment` 6 tall, pill, `s4` gap. Filled segments use `plumage[i]` in
    order; empty ones use line.
  - **Text**: the label in `message` 13.5/600, and the count from `l10n.stepOfTotal`.
  - **Tests**: every step 0…total for total 2–5. In `ar`, the count reads `"1 من 4"` with
    Western digits.
- [X] T042 [P] [US2] Add `lib/core/widgets/app_tracker_timeline.dart`, `AppTrackerTimeline`
  (`steps: List<AppTrackerStep(label, date?)>`, `current`, `note?`), with tests in
  `test/core/widgets/app_tracker_timeline_test.dart` (C:TrackerTimeline, FR-024).
  - **Container**: r18, top and step gap `s18`.
  - **Done steps**: a `timelineDot` 28 check on their plumage color, and a `timelineConnector` 3
    gradient connector to the next step's color. Style `timelineStep` 700, plus the date.
  - **Current step**: a **solid** plumage dot with a `timelineHalo` 5 apricotTint halo drawn
    outside it (`BorderSide.strokeAlignOutside`, no layout space, no `BoxShadow`), style 800,
    and the optional note on apricotTint, r12, in `bodyNote`.
  - **Label rows** have a `minHeight` of `timelineDot` 28 with the text centred, matching the
    export's 28 line height. Connectors are at least `timelineConnectorMin` 20 long.
  - **Upcoming steps**: an empty controlSoft ring, a slate label at 600, and no date.
  - **Plumage colors**: more than 5 steps reuse the plumage colors in order. `current` is clamped.
  - **Semantics**: each step is one node announcing its state with a localized label
    (completed / current step / upcoming), then its date when shown (Maro, 2026-10-26).
- [X] T043 [P] [US2] Add `lib/core/widgets/app_notification_row.dart`, `AppNotificationRow`, with
  tests in `test/core/widgets/app_notification_row_test.dart` (C:NotificationRow, FR-025).
  - **Parameters**: `title`, `body`, `time`, `icon`, `tone: AppNotificationTone.apricot | plain`,
    `unread`, `university?`, `onTap?`.
  - **Tone**: apricot is a plumage2 bubble with a navy icon. plain is an `iconBubble` 44 circle:
    white with a blushLine hairline when unread, ghost with no border when read. Icons are navy
    at `AppIconSizes.bubble` 20 (the export's 19 maps to it).
  - **Unread rows**: a blush background and a raspberry `unreadDot` 9.
  - **Time**: slate on white, slateDark on blush (FR-042).
  - **Body**: `bodyNotification` 14/400/1.45, with the `isolate()`d university appended.
  - **Unread**: the row's announcement ends with `l10n.notificationUnreadLabel`.
  - **Focus ring**: inset (`insetFocusRing: true`), because rows are full width.
  - **No `onTap`**: plain content, not dimmed, not announced as disabled.
- [X] T044 [P] [US2] Add the shimmer and skeleton components (C:SkeletonCard, FR-027, R14). Tests
  go in `test/core/widgets/app_shimmer_test.dart` and `app_skeleton_card_test.dart`.
  - **`lib/core/widgets/app_shimmer.dart`**: `AppShimmer` (`child`, `enabled = true`) wraps
    `Shimmer.fromColors` with `shimmerBase` / `shimmerHighlight` and `AppMotion.shimmerPeriod`.
    It renders the child **static** when `MediaQuery.disableAnimations` is true.
  - **`lib/core/widgets/app_skeleton_card.dart`**: `AppSkeletonCard` (`rows = 2`, asserted 1–4).
    It is an r18 card with a header (logo block plus two lines) and its rows, in the line and
    skeletonSoft tones. Bar heights are `skeletonBarTitle` / `skeletonBar` / `skeletonBarSmall`,
    the trailing block is `skeletonTrailingWidth` × `skeletonTrailingHeight`, and widths come
    from `AppSkeletonFractions`. It is wrapped in `Semantics(label: l10n.loadingLabel)` with the children
    excluded.
  - **Tests**: 1–4 rows, the static case with reduced motion, and that it reads "Loading" in EN
    and AR.
- [X] T045 [US2] Create the barrel `lib/core/widgets/widgets.dart`, exporting every **public** US2
  component plus `AppScaffold` and `OfflineBanner`. It never exports `src/`. Depends on
  T025–T044.
  - Add a compile test in `test/core/widgets/widgets_barrel_test.dart` that imports only the
    barrel and builds one of each.

**Checkpoint**: all non-shell components are built and tested in both directions.

---

## Phase 5: User Story 3 — Tabbed app shell with independent histories (Priority: P1)

**Goal**:
- The app launches into the four-tab shell: Explore, Saved, Applications, Profile.
- Each tab keeps its own history, and flows cover the tab bar.
- Android back follows pop → Explore → exit.
- Dev builds get the Dev tools page, per-tab test sub-screens and a flow screen.

**Independent Test**: `fvm flutter test test/app` passes, including the sample list screen test
(T064, SC-009). Then run quickstart §3 on an Android emulator.

**Depends on**: US1, plus T022–T027 and T033–T034 from US2. T064 also needs T028, T029, T035–T037
and T044. Everything else can run in parallel with the rest of US2.

- [X] T046 [US3] Add the NavBar frame and the first two `AppAppBar` variants (S:NavBar, FR-028).
  Tests go in `test/core/widgets/app_app_bar_test.dart`.
  - **`lib/core/widgets/src/nav_bar_frame.dart`**: a white header painted through the top
    safe area, then `navTopRoot` / `navTopSub`. Padding is per variant (shell audit,
    2026-10-26): root `s20` sides / `s20` bottom, large `s20` / `s16`, back `s16` / `s14`, modal
    `s16` / `s12`. It always draws a `hairline` `line` bottom border. It wraps its content in an
    `AnnotatedRegion<SystemUiOverlayStyle>` with **dark** status-bar icons (FR-037), using a
    status-bar-only style (the SDK's `.dark` and `.light` also repaint the Android navigation
    bar).
  - **`lib/core/widgets/src/nav_bell_button.dart`**: the shared bell (root and large): a 44
    `floatingButton` Ghost circle, `rowLarge` navy glyph, 48 hit area, with a dot or a badge.
  - **`lib/core/widgets/app_app_bar.dart`**: the public `AppAppBar`, which delegates to one
    `src/` body per variant (one public widget per file).
    - **`.large`** (`title`, `subtitle?`, `onBell?`, `unreadCount?`), in
      `src/app_bar_large.dart`. The title is `titleL` 28/800 with a subtitle. The bell is
      optional (a null `onBell` hides it, as the export's `showBell`); it uses the shared
      bell and a `bellBadge` 18 count (min width 18, `s4` side padding) in `bellCount` 11/700.
      The count is `int.toString()`, so digits stay Western, and above 99 it shows "99+" (Maro,
      2026-10-26). Its semantics are `notificationsUnreadCount` with the real count. The
      subtitle is `navSubtitle` in slate.
    - **`.back`** (`title`, `onBack?`, `trailing?`), in `src/app_bar_back.dart`. It has an
      `AppIcons.chevronLeft` back control (mirrored, 44 visual / 48 hit, semantics
      `actionBack`) and a `heading` title at w800.
  - **Tests**: the CTS; the status-bar style is dark; the back chevron points right in `ar`.
- [X] T047 [US3] Add `AppAppBar.root` in `src/app_bar_root.dart` and extend
  `app_app_bar.dart` and its test (S:NavBar root). Depends on T046.
  - **Parameters**: `title`, `subtitle?`, `languageLabel`, `onLanguage?`, `onBell?`, `hasUnread`.
  - **Logo**: `AppImage(AssetImage('assets/images/brand/applyuni_logo_fullcolour.png'))`, at
    `navLogoWidth` 140 × `navLogoHeight` 49, `BoxFit.contain`, with the semantics label
    `appTitle`.
  - **Language toggle**: a text control showing `languageLabel` (for example "EN · ع"), with the
    semantics `switchLanguageLabel`. Visual height `chipSm` 36, hit area 48. Its Line border on
    White (1.19:1) is an accepted Δ (plan, FR-040).
  - **Bell**: the shared bell with an unread dot: an `unreadDot` fill plus an
    `AppStrokes.dotRing` Ghost ring outside it (as the export), at `top: s8` / `end: s10`. Semantics
    `notificationsUnreadLabel` or `notificationsLabel`. A null `onBell` shows the bell disabled.
  - **Title**: `titleL`, plus a subtitle in `navSubtitle`, slate.
  - No 002 screen wires `onLanguage` (spec assumption).
- [X] T048 [US3] Add `AppAppBar.modal` (`title`, `onBack?`, `close = false`, `actionLabel?`,
  `onAction?`) in `src/app_bar_modal.dart`, and extend the public file and its test. Depends on
  T047.
  - **Leading**: back (a chevron) or close (`AppIcons.x`, semantics `actionClose`).
  - **Title**: centred `navTitle` 17/700, one line with an ellipsis, between two equal-width
    slots (each the larger of the 48 hit area and the measured action), so it stays centred.
    The slots never squeeze the title below its longest word; past that the action ellipsizes
    (the list-row rule, no ratio constant).
  - **Action**: an optional trailing action link in `navAction` 14/700, raspberryDeep.
- [X] T049 [US3] Add `AppAppBar.hero` (`photo?`, `onBack?`, `onShare?`, `onSave?`) in
  `src/app_bar_hero.dart`, and extend the public file and its test. Depends on T048.
  - **Photo**: a `hero` 260 `AppImage` photo under `AppShadows.heroScrim`.
  - **Buttons**: `AppIconButton.floating` for back, share and save, with the semantics
    `actionBack`, `actionShare` and `actionSave`. Share and save are shown only when their
    callbacks are given, and pass `iconSize: AppIconSizes.row` (20, as the export); back keeps
    22. Add the optional `iconSize` to `AppIconButton.floating` (and its test) in this task.
    The 260 photo starts at the very top of the screen; the buttons sit at the top inset plus
    `navTopSub`, `s16` from the sides.
  - **Sheet edge**: a `heroSheetEdge` 24 rounded white edge.
  - **Status bar**: `AnnotatedRegion` with **light** icons (FR-037).
  - **Tests**: the status-bar style is light, and a missing photo keeps the 260 height.
- [X] T050 [P] [US3] Add `lib/core/widgets/app_tab_bar.dart`, `AppTabBar` (`currentIndex`, `onTap`,
  `items: List<AppTabItem(icon, label)>`), with tests in `test/core/widgets/app_tab_bar_test.dart`
  (S:TabBar, FR-029).
  - **Bar**: white, with a top line hairline. It is at least `tabBarContent` 50 plus the bottom
    safe area (84 on the design frame; Cairo's real metrics make the content about 54, so tests
    assert `>=`, not `== 84`).
  - **Items**: each is `tabItemWidth` 84 wide, with an `AppIconSizes.tab` 24 icon above an 11-pt
    label.
    - Active: raspberryDeep, `tabActive` w700.
    - Inactive: slate, `tab` w600.
  - **Labels**: one line, ellipsis.
  - **Semantics**: `selected` and `button`.
  - **Pressed**: derived.
  - **Tests**: the CTS. In `ar` the first item is the rightmost (US3 #8).
- [X] T051 [P] [US3] Add `lib/core/widgets/app_action_bar.dart`, `AppActionBar`, with tests in
  `test/core/widgets/app_action_bar_test.dart` (S:ActionBar, FR-029).
  - **Constructors**: `.primary`, `.navy` and `.contact`, each taking `label`, `onPressed?`,
    `isLoading = false`, `onSave?`, `secondaryLabel?`, `onSecondary?` and `caption?`.
  - **Bar**: white, with a top line hairline, pinned at the bottom. Below the button it pads
    `max(bottom inset, AppSpacing.s12)`, so a phone with no bottom inset still has a gap.
  - **Main button**:
    - primary and navy use `AppButton`.
    - contact is a private 56-tall (`buttonHeight`) outline button built in this file:
      `InteractiveSurface`, a navy `AppStrokes.outline` border, `AppIcons.messageCircle` at
      `AppIconSizes.row` 20, an `s8` gap and the `buttonContact` 17/700 label.
  - **Save button**: an optional `AppIconButton.outlined` with `AppIcons.heart` and the semantics
    `actionSave`.
  - **Optional parts**: a secondary outline action and a caption. Each one shown or hidden is
    tested.
- [X] T052 [P] [US3] Update `lib/core/widgets/app_scaffold.dart`, `AppScaffold` (`body`, `navBar?`,
  `actionBar?`, `top?`, `scrollable = true`), and its test in
  `test/core/widgets/app_scaffold_test.dart` (S:Shell layout).
  - **Background**: ghost. **No outer `SafeArea`**: the navBar paints white through the top
    inset, and the actionBar (or, in the shell, the tab bar) owns the bottom inset. Without a
    navBar the body still keeps clear of the top inset.
  - **Slots**: the navBar at the top, then the optional `top` widget (for example
    `OfflineBanner`), then the body.
  - **Body**: horizontal `screenMargin` 20, and scrollable when `scrollable`.
  - **Bottom**: the actionBar pinned at the bottom.
  - Update its current uses.
- [X] T053 [US3] Add `lib/core/widgets/app_shell_scaffold.dart`, `AppShellScaffold`
  (`currentIndex`, `onTabSelected`, `tabs`, `child`), with tests in
  `test/core/widgets/app_shell_scaffold_test.dart`. Depends on T050.
  - It shows `child` above an `AppTabBar`, hosted as `Scaffold.bottomNavigationBar` so a
    page's `AppScaffold` doesn't add the bottom inset again. It takes plain values only; no
    router imports.
- [X] T054 [US3] Add `AppAppBar`, `AppTabBar`, `AppActionBar` and `AppShellScaffold` to
  `lib/core/widgets/widgets.dart`, and extend `widgets_barrel_test.dart`. Depends on T045 and
  T046–T053.
- [X] T055 [P] [US3] Add `lib/app/router/app_tab.dart`, the enum `AppTab`, with tests in
  `test/app/router/app_tab_test.dart` (data-model §8).
  - **Values**: `explore`, `saved`, `applications`, `profile`, in this order.
  - **Icons**: `AppIcons.compass`, `heart`, `fileText`, `circleUser`.
  - **`label(AppLocalizations)`**: `tabExplore` …
  - **Paths**: `/explore`, `/saved`, `/applications`, `/profile`, with their route names.
  - **`placeholderBody(AppLocalizations)`**.
- [X] T056 [P] [US3] Add `lib/app/router/dev_routes.dart`, the value type `DevRoutes`, with no
  imports from `app/dev/` (R11).
  - **Fields**: `routes` (`List<RouteBase>`, top-level, root navigator),
    `tabSubRoutes` (`List<RouteBase> Function(AppTab)`) and `entry` (`WidgetBuilder`, the "Dev
    tools" button placeholders show).
- [X] T057 [US3] Extend `lib/app/router/app_routes.dart`.
  - **Tab routes**: `explore`, `saved`, `applications` and `profile`, with their paths.
  - **Dev routes**: `devTools` `/dev`, `devGallery` `/dev/gallery`, `devFlow` `/dev/flow`, and
    `devTabSub` `dev-sub` (relative to each tab; each tab's route is named
    `AppRoutes.devTabSubOf(tab)`, because go_router rejects duplicate names).
  - Keep `home` `/` (contracts/app-shell.md).
- [X] T058 [US3] Move `TestErrorButton` from
  `lib/features/home/presentation/widgets/test_error_button.dart` to
  `lib/core/widgets/test_error_button.dart`, and its test to
  `test/core/widgets/test_error_button_test.dart`. Its API is unchanged.
  - Update `HomePage`'s import; the page is still there until T062.
  - Add it to the barrel.
- [X] T059 [US3] Add `lib/app/router/tab_placeholder_page.dart`, `TabPlaceholderPage` (`tab`,
  `flavor`, `errorReporter`, `devEntry?`), with tests in
  `test/app/router/tab_placeholder_page_test.dart` (FR-032, FR-038). Depends on T052, T055, T058.
  - **Layout**: an `AppScaffold` with:
    - `navBar`: `AppAppBar.large(title: tab.label)`
    - `top`: `OfflineBanner`
    - body: `AppEmptyState(tone: blush, icon: tab.icon, title: placeholderComingSoon, body: tab.placeholderBody)`
  - **Dev entry**: shown below when `devEntry != null`.
  - **Test error button**: on the **Profile** tab only, and only when
    `flavor == Flavor.prod && !kReleaseMode`. The page takes `isRelease` (default
    `kReleaseMode`) so tests can cover the release case; `devEntry` is a `WidgetBuilder?`, as
    `DevRoutes.entry`.
  - **Tests**: each tab in EN and AR, the dev entry shown or hidden, and the test error button's
    visibility rule.
- [X] T060 [US3] Add `lib/app/router/shell_page.dart`, `ShellPage`, which binds a
  `StatefulNavigationShell` to `AppShellScaffold` (R10).
  - **Back**: wrap the shell in `PopScope(canPop: shell.currentIndex == 0, onPopInvokedWithResult: (didPop, _) { if (!didPop) shell.goBranch(0); })`.
  - **Tab taps**: `shell.goBranch(i, initialLocation: i == shell.currentIndex)`.
  - **Tabs**: built from `AppTab.values` with localized labels.
- [X] T061 [US3] Rewrite `AppRouter.create` in `lib/app/router/app_router.dart` (contracts/app-shell.md,
  R10, R11). Depends on T056, T057, T059, T060.
  - **Navigator key**: add `static final GlobalKey<NavigatorState> rootNavigatorKey`, and pass it
    as `GoRouter(navigatorKey: rootNavigatorKey, …)`. Routes that set `parentNavigatorKey:
    AppRouter.rootNavigatorKey` (T065 and later flow screens) assert that the router owns it.
  - **New parameter**: `DevRoutes? dev`, with
    `assert(dev == null || flavor == Flavor.dev)`.
  - **`/`**: keep it as `initialLocation`, with a route-level `redirect` to `/explore`. The guard
    chain is unchanged.
  - **Shell**: `StatefulShellRoute.indexedStack` with one `StatefulShellBranch` per `AppTab`.
    Each branch's root `GoRoute` builds `TabPlaceholderPage`, with `dev?.tabSubRoutes(tab)`
    nested as its children.
  - **ConnectivityCubit**: the shell builder provides it with
    `BlocProvider(create: (_) => sl<ConnectivityCubit>())`. This stays the only getIt call site,
    so keep its comment.
  - **Dev routes**: `...?dev?.routes` at top level, on the root navigator.
  - **Errors**: `errorBuilder` stays `NotFoundPage`.
  - **Tests**: update `test/app/app_boot_test.dart`, `test/app/router/app_router_test.dart`,
    `test/app/responsive_layout_test.dart` and `test/app/theme_mode_test.dart` in **this task**.
    The app now opens on Explore.
- [X] T062 [US3] Delete `lib/features/home/` in full, following R17. Depends on T061.
  - Move `DevLanguageSwitch` to `lib/app/dev/dev_language_switch.dart`, and its test to
    `test/app/dev/dev_language_switch_test.dart`.
  - Delete `test/features/home/presentation/pages/home_page_test.dart`, along with the now-empty
    `test/features/home/` folders.
  - Remove the ARB keys `homeTitle` and `homeFoundationReady` from both ARB files, and run
    `fvm flutter gen-l10n`.
  - Grep that nothing references `features/home` any more.
- [X] T063 [US3] Restyle `lib/features/not_found/presentation/pages/not_found_page.dart` and
  update `test/features/not_found/presentation/pages/not_found_page_test.dart` (R17).
  - Use `AppScaffold` with `AppAppBar.back`, plus `AppEmptyState(tone: neutral, icon: AppIcons.searchX, title: notFoundTitle, body: notFoundMessage, primaryLabel: goHome, onPrimary: () => context.go('/'))`.
- [X] T064 [P] [US3] Add the dev-only test screens, `lib/app/dev/dev_tab_sub_page.dart` and
  `lib/app/dev/dev_flow_page.dart` (FR-039, SC-009, US3 #6). Depends on T028, T029, T035–T037 and
  T044.
  - **`DevTabSubPage(tab)`**: an `AppScaffold` with `AppAppBar.back(onBack: () => context.pop())`
    (a null `onBack` would render the control disabled, per contract rule 3), and a title like
    "<Tab> test sub-screen".
    - Its body is a **sample list screen** built only from existing components and tokens
      (SC-009, clarified 2026-10-24).
    - A dev-only state switcher, a row of `AppChip.sm`, shows each state:
      - list: an `AppListCard` of sample rows
      - loading: three `AppSkeletonCard`s
      - empty: `AppEmptyState`
      - error: `AppErrorState`
      - offline: `AppOfflineState`
    - The switcher state is local to the page (a `StatefulWidget` is enough).
    - The labels are English and dev-only (R15).
  - **Test** in `test/app/dev/dev_tab_sub_page_test.dart`:
    - each of the five states builds in `en` and `ar` at 360 × 640 × 1.3 and 440 × 956 × 1.3
      with no exception
    - the switcher changes the body
    - the back control pops
    - The token scan (T009) passing on the file is the "no new styling" check.
  - **`DevFlowPage`**: an `AppScaffold` with `AppAppBar.modal(close: true)` and
    `AppActionBar.primary`.
- [X] T065 [US3] Add `lib/app/dev/dev_tools_page.dart` and `lib/app/dev/dev_routes_factory.dart`.
  Depends on T062 and T064.
  - **`DevToolsPage`** (`/dev`): the app-wide `DevLanguageSwitch` (`LocaleCubit`), a link to
    each tab's `dev-sub` route, and a link to `/dev/flow`. The gallery link is added in T070.
  - **`createDevRoutes()`** returns `DevRoutes`:
    - `routes`: `/dev` and `/dev/flow`, with `parentNavigatorKey: AppRouter.rootNavigatorKey`.
    - `tabSubRoutes`: one `dev-sub` `GoRoute` per tab, building `DevTabSubPage`.
    - `entry`: an `AppButton.outline(label: l10n.devToolsLabel)` that goes to `/dev`.
- [X] T066 [US3] Wire the dev routes through. Depends on T065.
  - `bootstrap(Env Function() loadEnv, {DevRoutes? dev})` in `lib/app/bootstrap.dart` passes
    `dev` to `AppRouter.create`.
  - `lib/main_dev.dart` calls `bootstrap(..., dev: createDevRoutes())`.
  - `lib/main_prod.dart` is unchanged.
  - Run `dart run tool/check_design_tokens.dart` to confirm the import boundary holds.
- [X] T067 [P] [US3] Add the shell behaviour tests in `test/app/router/shell_navigation_test.dart`.
  Use `pumpRouterApp` with a test `DevRoutes` whose sub-routes and flow are simple pages. Create
  one router per `testWidgets`, because `rootNavigatorKey` is a `static final` `GlobalKey`; T068
  follows the same rule.
  - **Launch**: `/` → `/explore`. The tab bar shows the four tabs in order, and Explore is
    active in raspberryDeep.
  - **Branch state**: push the Explore sub-screen, switch to Saved and back, and the sub-screen
    is still shown (US3 #3).
  - **10 switches** (SC-007): the stacks of two tabs survive **10 consecutive** tab switches.
  - **Back pops in the branch**: `tester.binding.handlePopRoute()` on a sub-screen pops within
    the branch, and so does tapping the NavBar back chevron. The same tab stays selected
    (US3 #4).
  - **Back at a tab root**: at the Saved root it goes to Explore. At the Explore root,
    `handlePopRoute` returns `false` (US3 #5).
  - **Re-tap**: re-tapping the active tab while on a sub-screen returns to its root (US3 #7).
  - **Flow**: from Applications, open `/dev/flow`. The tab bar is gone. Back closes the flow, and
    Applications is still selected, not Explore (US3 #6).
  - **Rapid taps**: rapid taps across tabs end on the last tapped tab, with no duplicate pages.
  - **Language change**: re-pumping with `ar` keeps the current tab and its pushed sub-screen,
    the tab order mirrors, and the back chevron points right (US3 #8, spec edge case).
- [X] T068 [P] [US3] Add the dev/prod config tests in `test/app/router/dev_routes_config_test.dart`
  (FR-049, SC-008).
  - **Prod config**: with `dev: null`, `/dev`, `/dev/gallery`, `/dev/flow` and
    `/explore/dev-sub` all show `NotFoundPage`, and no placeholder shows a Dev tools entry.
  - **Assert**: `AppRouter.create(flavor: Flavor.prod, dev: <DevRoutes>)` throws an
    `AssertionError`.
  - **Dev config**: with `Flavor.dev` and a test `DevRoutes`, the routes resolve.

**Checkpoint**: the app launches into the shell, the back and re-tap rules are tested, and the dev
tools work. **MVP**: Phases 1–3, the US2 tasks the shell needs, and Phase 5.

---

## Phase 6: User Story 4 — Dev-only component gallery for design review (Priority: P2)

**Goal**: `/dev/gallery` shows every token and component in every state, with EN/AR and 1.0/1.3
switches. The prod build doesn't contain it.

**Independent Test**: `fvm flutter test test/app/dev` passes. Then run quickstart §4 in the dev
build.

**Depends on**: US2 and US3 (it shows their components and uses `DevRoutes`).

**Gallery rules**:
- Labels are English-only literals (R15).
- Spacing, sizes and colors still come from tokens; the token scan covers `lib/app/dev/`.
- Derived states carry a "derived" tag, and deviations a "Δ" tag.
- Sample content (FR-047) includes:
  - the mixed-script name "جامعة APU"
  - a long label
  - a missing image (`null`) and a broken image (`AssetImage('assets/images/brand/missing.png')`)

  The bundled brand logo is the sample image.

- [X] T069 [US4] Add the gallery state and cubit, with tests in
  `test/app/dev/gallery/gallery_cubit_test.dart`. Run `fvm dart run build_runner build --delete-conflicting-outputs`
  and keep `gallery_state.freezed.dart`.
  - **`lib/app/dev/gallery/gallery_state.dart`**: a freezed `GalleryState` (`locale`, which is
    `Locale('en')` or `Locale('ar')`; `textScale`, which is 1.0 or 1.3).
  - **`lib/app/dev/gallery/gallery_cubit.dart`**: `GalleryCubit`, with `toggleLocale()` and
    `toggleTextScale()`. It never touches `LocaleCubit`.
  - **Tests**: `bloc_test` covering every transition. The coverage gate counts `*_cubit.dart`
    files, so this one needs 100%.
- [X] T070 [US4] Add the gallery page and its scaffolding. Depends on T069.
  - **`lib/app/dev/gallery/gallery_frame.dart`**: `GalleryFrame` (`state`, `child`). It wraps the
    child in `Localizations.override(locale)`, which brings `Directionality`, then
    `Theme(data: AppTheme.light(locale))`, then `MediaQuery` with `TextScaler.linear(textScale)`.
  - **`lib/app/dev/gallery/gallery_section.dart`**: `GallerySection` (a title and children) and
    `GallerySpecimen` (a label, an optional `derived` or `deviation` tag, and a child). These are
    shared helpers.
  - **`lib/app/dev/gallery/gallery_page.dart`**: `GalleryPage`. It has an `AppAppBar.modal` with
    the EN/AR and 1.0/1.3 toggles, and a `GalleryFrame` around a scrollable list of the 16
    section widgets below. The modal bar holds one action, so it switches EN/AR (naming the
    language a tap switches to), and two `AppChip.sm` chips in the scaffold's `top` slot switch
    1.0/1.3. Only the list sits inside `GalleryFrame`; the page chrome keeps the app's locale.
  - **Section stubs**: create one stub file per section now (a title only), so the section tasks
    can run in parallel without editing `gallery_page.dart`.
  - **Route**: add `/dev/gallery` to `createDevRoutes()`, with a `BlocProvider(create: (_) => GalleryCubit())`
    in the route builder, and add a "Component gallery" link to `DevToolsPage`.
- [X] T071 [P] [US4] Fill `lib/app/dev/gallery/sections/foundations_colors_section.dart`.
  - A swatch for every `AppColors` token, with its name and hex.
  - The plumage row.
  - Every `AppColorsExtension` role, including the status tone pairs.
- [X] T072 [P] [US4] Fill `lib/app/dev/gallery/sections/foundations_type_section.dart`.
  - Every named and component style.
  - Each style shows its size, weight and line height, with sample text in English and Arabic
    side by side, whatever the gallery locale. Use the `en` and `ar` `AppTypography` sets
    directly, so the +0.15 shows.
- [X] T073 [P] [US4] Fill `lib/app/dev/gallery/sections/foundations_scales_section.dart`.
  - Spacing bars, radius samples, `AppSizes`, `AppStrokes`, `AppShadows` (`segmentThumb`,
    `heroScrim`), `AppMotion`, and `AppStateTokens`, which is tagged "derived".
- [X] T074 [P] [US4] Fill `lib/app/dev/gallery/sections/foundations_icons_section.dart`.
  - A grid over `AppIcons.all` / `names` (no runtime `IconData`).
  - The icon sizes.
  - The two chevrons shown mirrored in RTL.
- [X] T075 [P] [US4] Fill `lib/app/dev/gallery/sections/buttons_section.dart`.
  - `AppButton`: every variant with and without an icon, full width and content width.
  - `AppIconButton`: outlined and floating.
  - Pressed and focused (forced with `ForcedInteractionState`), disabled and loading, all tagged
    "derived".
  - A long Arabic label.
- [X] T076 [P] [US4] Fill `lib/app/dev/gallery/sections/fields_section.dart`.
  - `AppTextField`:
    - default, with a value and with a placeholder
    - focus (forced)
    - error
    - valid
    - helper and disabled, tagged "derived"
  - `AppPhoneField`.
  - The lineStrong border, tagged "Δ".
- [X] T077 [P] [US4] Fill `lib/app/dev/gallery/sections/chips_badges_section.dart`.
  - `AppChip` md and sm, selected and unselected, tag and tagNeutral.
  - Pressed and disabled, tagged "derived".
  - `AppStatusChip`: all four tones.
  - A long badge that truncates.
- [X] T078 [P] [US4] Fill `lib/app/dev/gallery/sections/banners_section.dart`.
  - `AppBanner`: info, tint, error and offline, with and without a title.
- [X] T079 [P] [US4] Fill `lib/app/dev/gallery/sections/rows_cards_section.dart`.
  - `AppListRow`: every leading × trailing option the export shows, with and without a divider,
    the "جامعة APU" mixed-script title, a long title, and missing and broken logos.
  - `AppCard`, normal and large, and `AppListCard`.
  - Pressed, tagged "derived".
- [X] T080 [P] [US4] Fill `lib/app/dev/gallery/sections/tiles_section.dart`.
  - `AppUniversityCard`, full and compact, including a failed photo.
  - `AppFieldTile`, and `AppStatTile` outline, detail and fee.
- [X] T081 [P] [US4] Fill `lib/app/dev/gallery/sections/tracker_section.dart`.
  - `AppProgressSegments`: totals 2–5, each at every step from 0 to the total, plus an
    out-of-range step.
  - `AppTrackerTimeline`: done, current with a note, and upcoming steps, plus 7 steps (reused
    plumage).
- [X] T082 [P] [US4] Fill `lib/app/dev/gallery/sections/notifications_section.dart`.
  - `AppNotificationRow`: apricot and plain × read and unread × with and without a university.
- [X] T083 [P] [US4] Fill `lib/app/dev/gallery/sections/states_section.dart`.
  - `AppEmptyState`: blush and neutral, with 0, 1 and 2 actions.
  - `AppErrorState` and `AppOfflineState`.
  - `AppSkeletonCard` with 1–4 rows.
- [X] T084 [P] [US4] Fill `lib/app/dev/gallery/sections/nav_bars_section.dart`.
  - `AppAppBar` in all five variants with their options:
    - root, with unread on and off
    - large, with a bell and a count
    - back, with a trailing count
    - modal, with back or close and an action
    - hero, with and without a photo
- [X] T085 [P] [US4] Fill `lib/app/dev/gallery/sections/bars_section.dart`.
  - `AppTabBar`: each tab active, with pressed tagged "derived".
  - `AppActionBar`: primary, navy and contact × save on and off × secondary on and off × caption
    on and off.
- [X] T086 [P] [US4] Fill `lib/app/dev/gallery/sections/deviations_section.dart` (FR-040–FR-043).
  - The export gradient (`AppGradients.exportPrimary`) next to the adopted one, with white
    "Apply now" on each, and their contrast ratios.
  - Slate vs Slate Dark on Ghost and on Blush.
  - A 44 visual control with its 48 hit area outlined.
  - The lineStrong 1.3:1 and control 1.67:1 borders, tagged as accepted Δ.
  - The derived Material theme values, each tagged "derived": `SnackBar`, `AlertDialog`, a
    bottom-sheet sample, `Radio`, `Switch`, `Checkbox` and a `Scrollbar`.
- [X] T087 [US4] Add a gallery smoke test in `test/app/dev/gallery/gallery_page_test.dart`.
  Depends on T070–T086.
  - Pump `GalleryPage` at 360 × 640.
  - For each state of `en`/`ar` × 1.0/1.3: scroll through every section, check
    `tester.takeException()` is null, and check that every section title is found.
  - The AR toggle gives an RTL `Directionality` and Cairo text, and toggling back restores LTR
    (US4 #2, SC-006).
  - The app's `LocaleCubit` state is unchanged by the gallery toggle.

**Checkpoint**: the gallery is ready for Maro's review.

---

## Phase 7: User Story 5 — Works on every phone size, text size and direction (Priority: P2)

**Goal**: audit the built components and shell as a whole for small screens, text scale, RTL,
bidi, semantics, tap targets and contrast. Each component already passed the CTS; this phase
checks everything together.

**Independent Test**: `fvm flutter test test/audit` passes.

**Depends on**: US2, US3 and US4.

- [X] T088 [P] [US5] Add contrast tests in `test/audit/contrast_test.dart` (FR-042, SC-005).
  - Compute the WCAG 2.x ratio from the token colors for every text/background pair in research
    R6, plus the status tones, the tab colors and the banner tones.
  - Assert ≥ 4.5 for normal text, or ≥ 3 for large text.
  - The single allowed exception is white on raspberry at 4.12, and only for the `button` style,
    which is ≥ 18 pt bold.
- [X] T089 [P] [US5] Add tap-target and label guideline tests in
  `test/audit/tap_target_guideline_test.dart` (FR-041, FR-044, SC-004). The screen list shared
  with T092 is `audit_screens.dart`; the scroll-through scan is `tap_target_scan.dart`.
  - Call `tester.ensureSemantics()` first. Pump **each gallery section on its own** inside
    `GalleryFrame`, because the gallery is a lazy list and off-screen sections are never built.
    Pump the shell screens too: the four tab roots, a sub-screen and the flow.
  - For each of them, in `en` and `ar`, run
    `expect(tester, meetsGuideline(androidTapTargetGuideline))` and
    `expect(tester, meetsGuideline(labeledTapTargetGuideline))`.
- [X] T090 [P] [US5] Add semantics tests in `test/audit/semantics_labels_test.dart` and
  `test/audit/semantics_images_test.dart`, with shared helpers in `semantics_cases.dart` (US5 #3,
  FR-044).
  - In `en` and `ar`, these icon-only controls announce their localized label: icon button,
    floating, back, close, bell (with and without unread), heart, share, save, the language
    toggle and the country-code box.
  - Skeletons read `loadingLabel`.
  - Logos next to a name and photos are excluded from semantics.
- [X] T091 [P] [US5] Add RTL and bidi tests in `test/audit/rtl_bidi_text_test.dart` (isolates,
  LTR values) and `test/audit/rtl_direction_test.dart` (gradients, mirroring) (US5 #4–#6, FR-045).
  - In `ar`, a row titled "جامعة APU" renders the FSI/PDI-wrapped text, and the subtitle keeps
    its position.
  - Fees, phone codes and prices are LRI-wrapped and equal the input.
  - `AppButton.primary`, `AppActionBar.primary` and `AppEmptyState`'s primary all resolve their
    gradient to topRight → bottomLeft.
  - Directional chevrons are mirrored. Non-directional icons (heart, bell) are not.
- [X] T092 [P] [US5] Add a small-screen sweep in `test/audit/small_screen_sweep_test.dart` (US5 #1,
  SC-003).
  - At 360 × 640 × 1.3 and 440 × 956 × 1.3, in `en` and `ar`, pump each of these and assert there
    is no exception:
    - the shell's four tab roots
    - each `dev-sub` in all five sample states
    - the flow and the not-found page
    - every gallery section, each pumped on its own inside `GalleryFrame` (the gallery is a lazy
      list)
  - Repeat with `MediaQuery.boldText: true`: still no overflow, and the text is still in Cairo
    (spec edge case).
- [X] T093 [P] [US5] Lock the app to portrait on phones (FR-046, clarified 2026-10-24). Depends
  on T066, which also edits `bootstrap.dart`.
  - Add `lib/app/orientation.dart` with `lockPortrait()`, which calls
    `SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])`.
  - Call it in `lib/app/bootstrap.dart` before `runApp`, after `WidgetsFlutterBinding.ensureInitialized()`.
  - `ios/Runner/Info.plist`: `UISupportedInterfaceOrientations` lists only
    `UIInterfaceOrientationPortrait`. Remove the `UISupportedInterfaceOrientations~ipad` key; the
    app is iPhone-only (T094).
  - `android/app/src/main/AndroidManifest.xml`: add `android:screenOrientation="portrait"` to the
    main activity, so there is no rotated frame before Flutter starts.
  - Test in `test/app/orientation_test.dart`: mock `SystemChannels.platform` and assert that
    `SystemChrome.setPreferredOrientations` is sent with `['DeviceOrientation.portraitUp']`.
- [X] T094 [P] [US5] Make the iOS app iPhone-only (FR-046, clarified 2026-10-24; Maro approved
  this store-configuration change in the clarify session).
  - In `ios/Runner.xcodeproj/project.pbxproj`, set every `TARGETED_DEVICE_FAMILY = "1,2";` to
    `TARGETED_DEVICE_FAMILY = 1;`. There are nine, one per build configuration (Debug, Release and
    Profile, plain and per flavor), all in the Runner project's configuration list; the Runner
    target inherits them.
  - Change nothing else in the project: signing, bundle IDs and flavors stay as they are.
  - This can't be built on Windows. CI's `ios-build` job (simulator build) is the check, plus
    the iOS run in T103.

**Checkpoint**: every automated acceptance check for SC-002 to SC-009 passes. The app is
portrait-only and iPhone-only.

---

## Phase 8: Polish & cross-cutting concerns

- [X] T095 Add golden tests (R16). Use **one task**, because a golden committed without Linux
  baselines turns CI red.
  - **Tests**: `test/core/widgets/goldens/buttons_golden_test.dart`,
    `fields_golden_test.dart`, `cards_golden_test.dart` (ListRow card, UniversityCard) and
    `tab_bar_golden_test.dart`, in EN and AR.
    - Tag each with `@Tags(['golden'])`.
    - Mark each `skip: !Platform.isLinux`.
    - Use `matchesGoldenFile('goldens/<name>_<locale>.png')`.
  - **Baselines**: generate them in Linux with the quickstart §5 Docker command
    (`ghcr.io/cirruslabs/flutter:3.35.5`). Docker 29.7 is installed on this machine.
    - Run `docker pull ghcr.io/cirruslabs/flutter:3.35.5` first, so a missing tag shows up
      before the test run.
    - From Git Bash, prefix the command with `MSYS_NO_PATHCONV=1`, or MSYS rewrites `-w /app`.
      From PowerShell, use `-v "${PWD}:/app"`.
    - The container's `flutter pub get` rewrites `.dart_tool/package_config.json` with Linux
      paths, so run `fvm flutter pub get` on Windows afterwards.
  - **Check**: confirm `flutter test --tags golden` passes in the same container.
  - Never write baselines on Windows.
- [X] T096 [P] Update `README.md`:
  - the fonts (how Cairo was generated, and where the licences are)
  - Lucide icons (how to add a codepoint from `lucide.css`)
  - the gallery (`/dev/gallery`, its toggles, and that it is dev-only)
  - the token scan
  - goldens (the Linux-only Docker command)
- [X] T097 Amend `CLAUDE.md` as **v1.9** (approved in Maro's plan brief, "§8 if the component list
  changed").
  - Rewrite §8's component list to the built components. Note that the upload tile and
    `dotted_border` move to spec 008, and that the other deferred components are added by their
    specs (FR-050).
  - In the same edit, align §8's "Use `.w/.h/.r/.sp` for dimensions" with research R4: scaling
    happens only inside `core/theme/` tokens, text uses `.sp` floored at the design size, `.h` is
    not used, and the 48 tap target is unscaled.
  - Add a changelog line.
  - Sync `.specify/memory/constitution.md` to 1.9.0 with the same change.
- [X] T098 Run the quickstart §2 gates and fix anything that fails:
  - `fvm flutter analyze --fatal-infos --fatal-warnings`
  - `dart format --output=none --set-exit-if-changed lib test tool`
  - `dart run tool/check_design_tokens.dart`
  - `fvm flutter test --coverage --exclude-tags golden`
  - `dart run tool/check_coverage.dart`
- [X] T099 Run quickstart §3 (shell) and §4 steps 2–5 (gallery toggles, 360 × 640 at 1.3,
  TalkBack, offline) on an Android emulator in the dev flavor. Record the results in the PR notes.
  - Results (2026-10-26, dev release APK, `ApplyUni_API_35`), for the PR notes:
    - §3 steps 1–7 pass, steps 6–7 in Arabic. Step 7's five states at 360 × 640 and
      440 × 956, both at text scale 1.3, show no clipped text. Step 8 (rotation) passed in
      Phase 7.
    - §4 step 2: AR flips the gallery and EN restores it without a restart. Step 3: Arabic at
      1.3 on 360 × 640 shows no clipping; long labels wrap and badges truncate on the right
      side. Step 5: in airplane mode the fonts and icons render, the offline banner shows,
      and missing and broken logos show the placeholder.
    - §4 step 4: TalkBack runs on the emulator, but its speech can't be captured there (no
      root, no speech log). The labels it reads were checked in the accessibility tree in EN
      and AR, and by the T090 tests. Listening with TalkBack moves to T103.
- [X] T100 Run quickstart §6 (prod `--route /dev/gallery` shows Not found, with no Dev tools entry)
  and §7 (release `apk` builds of **both** flavors succeed, and the log shows `lucide.ttf`
  tree-shaken).
  - Results (2026-10-26): the prod release APK opened at `/dev/gallery` shows "Page not found",
    and none of the four tabs has a Dev tools entry. Both release APKs build; `lucide.ttf`
    goes from 680 KB to 16.8 KB (dev) and 3.7 KB (prod).
- [X] T101 Set CLAUDE.md §15 row 002 to 🟡 when the PR opens.
  - The PR goes into `dev` after 001 merges, with screenshots in EN and AR.
  - The PR body has no "Generated with Claude Code" line.
  - Committing the untracked `docs/design/*` exports and this spec folder happens **only when
    Maro asks**.
- [ ] T102 **[Maro]** Sign off the gallery against Claude Design, section by section (SC-001),
  and approve every "derived" state and theme value (FR-051, R5, R13). This is a manual review,
  and only Maro can check it.
- [ ] T103 **[Device]** Check, on a real Android phone and an iOS simulator in Arabic, that the
  primary button label, the ActionBar label and the tab labels render in true bold (FR-043,
  SC-005, US1 #2). Widget tests can't catch this. On the same devices, check that an isolated
  name and an `ltr()` value in Arabic show no boxes or gaps (R8). On the Android phone, also
  listen with TalkBack in EN and AR: icon-only controls read their localized labels, and
  skeletons read "Loading" (quickstart §4 step 4, moved here from T099).
- [ ] T104 Set CLAUDE.md §15 row 002 to ✅, **only** once T102 and T103 are done and every
  Definition of Done item in CLAUDE.md §14 holds.

---

## Dependencies & Execution Order

### Phase dependencies

| Phase | Depends on | Blocks |
|---|---|---|
| 1 Setup | — | everything |
| 2 Foundational | Setup | all stories |
| 3 US1 (tokens, theme) | Foundational | US2–US5 |
| 4 US2 (components) | US1 | US4, US5; partly US3 (see below) |
| 5 US3 (shell) | US1, plus US2's T022–T027 and T033–T034 (T064 also needs T028, T029, T035–T037, T044) | US4, US5 |
| 6 US4 (gallery) | US2, US3 | US5's sweeps (T089, T092) |
| 7 US5 (audit) | US2, US3, US4 | — |
| 8 Polish | all stories | — |

### Within phases: tasks that edit the same file are never [P] with each other

- `lib/core/theme/app_theme.dart`: T011 → T012 → T016 → T018
- `test/core/theme/app_theme_test.dart`: T016 → T018 → T021
- `test/app/theme_mode_test.dart`: T018 → T061
- `lib/core/widgets/app_app_bar.dart` and its test: T046 → T047 → T048 → T049
- `lib/core/widgets/widgets.dart`: T045 → T054 → T058
- `lib/app/router/app_router.dart` and the 001 router/boot tests: T061 only
- ARB files: T010 → T062
- `lib/app/bootstrap.dart`: T019 → T066 → T093
- `lib/app/dev/dev_routes_factory.dart` and `dev_tools_page.dart`: T065 → T070
- `test/helpers/pump_app.dart`: T018 only (locale-aware theme and the `settle` flag)

### Story dependencies, in short

- **US1** stands alone after Foundational.
- **US2** needs US1.
- **US3** needs US1 and six US2 tasks. The rest of US2 can run alongside it.
- **US4** needs US2 and US3.
- **US5** is an audit over US2, US3 and US4. Its independent test is the audit suite.

---

## Parallel examples

```text
# Phase 1, after T001 starts:
T002 Lucide download and verify   |  T003 logo variants   |  T005 dart_test.yaml

# Phase 2:
T008 bidi.dart  |  T009 token scan + CI step   (T006 → T007 and T010 run alongside)

# US1, after T011 → T012:
T013 sizes/icon sizes/strokes  |  T014 gradients/motion/state  |  T015 AppIcons
T019 font licences             |  T020 token tests

# US2, after T022–T025 and T027:
T029 Chip | T030 StatusChip | T031 TextField | T033 Banner | T035 ListRow | T036 Card
T038 UniversityCard | T039 FieldTile | T040 StatTile | T041 ProgressSegments
T042 TrackerTimeline | T043 NotificationRow | T044 Shimmer + Skeleton

# US3, alongside the rest of US2:
T050 TabBar | T051 ActionBar | T052 Scaffold | T055 AppTab | T056 DevRoutes | T064 dev pages
then T067 shell tests | T068 dev/prod config tests

# US4, after T070 creates the section stubs:
T071–T086 (16 section files)

# US5:
T088 | T089 | T090 | T091 | T092 | T093 | T094
```

---

## Implementation Strategy

### MVP: an on-brand app that launches into the shell

1. Phase 1 Setup and Phase 2 Foundational.
2. Phase 3, US1 (tokens and theme).
3. From US2: T022–T027 and T033 → T034 (OfflineBanner). Add T028, T029, T035–T037 and T044 for the
   sample list screen (T064).
4. Phase 5, US3 (shell, placeholders, dev tools).
5. **Stop and validate**: quickstart §3 on an emulator; `test/app` green.

### Incremental delivery

1. MVP (above).
2. The rest of US2, then a barrel check.
3. US4 gallery → Maro starts reviewing sections (T102 can begin per section).
4. US5 audit → fix any defect it finds in the component it belongs to.
5. Polish: goldens, docs, CLAUDE.md v1.9, gates, device checks, PR.

---

## Notes

- **Commits** happen only when Maro asks (his standing rule). Suggested points, in Conventional
  Commits, each building and passing tests:
  - after each checkpoint
  - after T009 (`ci:`)
  - after T011/T012 (`refactor(theme):`)
  - after each component group (`feat(design-system):`)
  - after T061/T062 (`feat(shell):`)
- **If reality diverges from the plan** (a value in an export differs from data-model, or an API
  doesn't fit), update plan.md / data-model.md / the contracts first, then the code (CLAUDE.md
  §2.7).
- **Adding any package other than `shimmer`** needs Maro's approval first. `dotted_border` is
  **not** added in 002.
- **Coverage**: `lib/core/theme/` and `lib/core/widgets/` are excluded from the gate.
  `gallery_cubit.dart` counts in the blocs group (≥ 80%; T069 aims for 100%).
  `lib/core/utils/bidi.dart` isn't counted, but T008 tests it fully.
