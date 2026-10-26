# Research: Design System & App Shell (002)

Decisions behind [plan.md](plan.md). Each entry follows Decision / Rationale / Alternatives.
Inputs: the spec, the Claude Design exports in `docs/design/`, the spec 001 code on branch
`001-project-foundation`, and Maro's answers from 2026-10-24 (marked **[Maro]**).

---

## R1. Cairo: bundle static weights generated from the design's variable font

**Decision**: Generate six static TTFs from `docs/design/assets/fonts/Cairo-Variable.ttf`, at
`wght` 400, 500, 600, 700, 800 and 900 with `slnt` 0. Use `fontTools.varLib.instancer`, a local
tool that is not a project dependency, the same way 001 used Pillow for the splash assets. Subset
each file to the Latin, Latin Ext and Arabic ranges that `fonts.css` uses. Declare one `Cairo` family in `pubspec.yaml` with a `weight:` per file. The
generation command and the SHA-256 of each output are recorded in `assets/fonts/cairo/README.md`.

**Rationale**:
- Flutter's `FontWeight` doesn't reliably drive a variable font's `wght` axis. Getting real
  weights from a variable font needs `fontVariations` on every style.
- 001's PR screenshots showed Arabic button labels rendering non-bold, which breaks the
  contrast assumption FR-043 relies on. Static files at each weight make bold real on every
  platform and engine.
- The variable font has the axes `wght 200–1000` and `slnt −11…11`, and named instances
  Regular through Black, so these instances are the designer's own.
- `OFL.txt` declares no Reserved Font Name ("Copyright 2009 The Cairo Project Authors"), so
  modified (instanced or subset) copies may keep the name "Cairo".
- The font has all the glyphs FR-010 needs: Arabic letters, Arabic-Indic digits (U+0660…), "·",
  "’" and "–".
- No runtime download (FR-009), and no `google_fonts` package, per the brief.
- The source font has no glyphs for the bidi isolates U+2066–U+2069 (or ZWJ/ZWNJ/LRM/RLM),
  although `fonts.css`'s ranges include them. Subsetting can't add glyphs, so they aren't in the
  outputs. Found in T001 (2026-10-25). See R8 for how they still render invisibly.

**Alternatives considered**:
- Ship `Cairo-Variable.ttf` with `fontVariations` on every style. One file, about 600 KB, but
  every `TextStyle` copy has to carry the variation, and a missed one silently renders at 400.
- Download static files from Google Fonts. Not the design's exact build, and the source isn't
  pinned.
- `google_fonts`. Rejected: it downloads at runtime and isn't approved.

## R2. One family for both languages; the Arabic line-height boost

**Decision**: There is one family, Cairo, for English and Arabic. `AppTypography` builds two
text-style sets from one scale, `en` and `ar`, as the brief asks. They differ only in line
height: Arabic adds **+0.15** to every style that has a design line height: Display, Hero,
Title L, Title, Title S, Heading and Body, and the component styles with a line height in
data-model §2 (bodySmall, bodySmallLoose, bodyNotification, bodyNote, detailValue,
fieldTileLabel, feeNote, navSubtitle; **[Maro]**, 2026-10-25). That is the top of the design's "+0.1 to +0.15" range,
and it matches what the Foundations specimen renders (EN 1.25, AR 1.4). Styles with no design
line height keep the font's natural line height in both languages, as the exports do in CSS
(`line-height: normal`).

**Rationale**: The design specifies one family (`tokens.json` → `font.family: "Cairo"`). The
brief's "font family switches by locale" therefore becomes "text styles switch by locale". The
exact boost, +0.15, was accepted by **[Maro]** on 2026-10-24.

**Alternatives considered**: +0.1, the lowest boost. Its tall Arabic glyphs looked tight in the
specimen.

**Cairo's natural line height is tall: 1.874.** Measured with fontTools: `hhea` ascent 1303,
descent −571, lineGap 0, unitsPerEm 1000; `USE_TYPO_METRICS` is set, with the same typo values.
Styles with no design line height (button, badge, tab, label, …) render at about 1.87 × size.
At text scale 1.3 they grow further. A 12.5 pt badge line is about 30 pt, more than the
designed 26 badge height. Every designed height is therefore a minimum (R4), and the
no-overflow tests run with the real font (R16).

## R3. Icons: bundle Lucide's own icon font (no package) **[Maro]**

**Decision**:
- Bundle `lucide.ttf` from the npm package `lucide-static@0.469.0`, the exact version the
  design names, as `assets/fonts/lucide/lucide.ttf`, with its ISC `LICENSE`.
  - Size of `lucide.ttf`: 680,144 bytes.
  - sha256 of `lucide.ttf` (base64): `sv5mDjSQUZ+QlavL0+PxsN5M9+ETkHKyXur0ZI7o8HM=` (verified on
    2026-10-24, re-checked on 2026-10-25). This is the TTF's hash, not npm's tarball
    integrity: npm's `dist.integrity` is sha512 of the tarball. The tarball's values are in
    `assets/fonts/lucide/README.md`.
- Declare a `Lucide` font family.
- `AppIcons` holds `const IconData` constants, one per icon the design uses. The codepoints come
  from `lucide.css` (see [data-model.md](data-model.md) §6).
- Directional icons (chevron-left and chevron-right, used for back and "go") set
  `matchTextDirection: true`, so `Icon` mirrors them in RTL with no extra code. This is the
  "directional icon helper" the brief asks for.
- **Every `IconData` is `const`**. The gallery's icon grid reads a `const` list `AppIcons.all`
  and never builds `IconData` from a codepoint at runtime. A non-const `IconData` makes release
  builds fail icon tree-shaking. CI doesn't build release, so the quickstart has a release build
  of the dev flavor (§7).

**Rationale**:
- The design's icons come from the Lucide icon font with a 2 pt stroke, not from custom SVGs. So
  `flutter_svg` isn't needed, and per the brief no approval request is raised.
- Material Icons don't match: their shapes and stroke weights differ.
- Release builds tree-shake icon fonts reached through `const IconData`, so only the glyphs used
  ship.
- The font is Lucide's own build and is pinned by checksum.

**Alternatives considered**:
- `flutter_svg` with Lucide SVG files: needs a new dependency.
- The `lucide_icons` package: not approved, and its versions don't track the design's 0.469.
- Material icons as stand-ins: they don't match the design.

## R4. Scaling: `.sp` with a design-size floor; `.w` and `.r` for dimensions; an unscaled 48 tap floor **[Maro]**

001 configures ScreenUtil with `minTextAdapt: true` and `splitScreenMode: true`. On a 360 × 640
phone that gives:
- scaleWidth 0.896.
- scaleHeight = max(640, 700) / 874 = 0.80.
- `.sp` and `.r` use the minimum of the two, 0.80.

So 18 pt text would render at 14.4, and `56.h` at 44.8, under the 48 tap floor.

**Decision**:
- **Text**: `size.sp`, floored at the design size (`max(size.sp, size)`), in one helper inside
  `core/theme/`. Text never shrinks below the Claude Design size, and it grows on larger phones.
  This keeps legibility, and keeps FR-043's 18 pt bold rule true on small phones.
- **Dimensions** (spacing, sizes, icon sizes): `.w`. This follows the width-based 402 frame
  (0.896 on a 360-wide phone) and is unaffected by short screens.
- **Radii**: `.r`, as 001 does.
- **`.h` is not used** for component dimensions.
- **Minimum tap target**: a fixed, unscaled `48` logical pixels (`AppSizes.minTapTarget`), not
  `48.w`, which would be 43 on a 360-wide phone.
- **Component heights** from the design (56, 52, 40, 26, the 84 tab bar, …) are `minHeight`
  constraints, never fixed heights. Text at a 1.3 scale then grows the control instead of
  clipping it. This matters because of Cairo's 1.874 natural line height (R2).
- Scaling happens **only in token getters**. Widgets never call `.w`, `.h`, `.r` or `.sp`, as the
  brief requires, and the token scan enforces it (R12).

**Alternatives considered**: Pure `.sp` with no floor. Rejected **[Maro]**: the 18 pt label would
render at 14.4 and badges at about 10.

## R5. Theme: `AppTheme.light(Locale)` plus two theme extensions

**Decision**: `AppTheme.light(locale)` returns `ThemeData` with:
- `useMaterial3`.
- `fontFamily: 'Cairo'`.
- the locale's text theme (R2).
- a `ColorScheme.light` mapped to tokens.
- component themes for Material controls: input decoration, elevated, outlined, text and icon
  buttons, app bar, card, chip, bottom navigation bar, snack bar, dialog, bottom sheet, divider,
  checkbox, radio, switch, progress indicator and text selection.

Two `ThemeExtension`s carry what Material has no slot for:
- `AppColorsExtension`: the semantic roles from FR-002 (success, successTint, warning = apricot,
  warningTint, info, error, errorSurface, errorBorder), the status-badge tone colors, the tracker
  plumage list and the shimmer base/highlight. Read with `context.appColors`.
- `AppTextStyles`: the design's 16 named styles plus the component styles from data-model §2.
  Material's `TextTheme` has only 15 slots, and the names should match the design for review.
  Read with `context.appText`.

`themeMode` stays `light`. `App` rebuilds the theme from `LocaleCubit`'s locale.

**Bottom navigation**: `BottomNavigationBar` (fixed type), not `NavigationBar`. The design's
TabBar has no indicator pill. It shows a 24 icon over an 11 pt label, active in Raspberry Deep
w700, inactive Slate w600, with a white background and a top Line border. That is
`BottomNavigationBar`'s layout. `NavigationBar` is 80 tall with an indicator.
*Update (implementation, 2026-10-26)*: `AppTabBar` is built on `InteractiveSurface` instead,
because `BottomNavigationBar` can't give fixed `tabItemWidth` items or the token pressed
overlay. The theme's `bottomNavigationBarTheme` stays only as the fallback look of a raw
`BottomNavigationBar`; no 002 screen uses one.

**Derived values**: These theme slots style Material widgets that 002 does not wrap in
components. The design doesn't show them, so their values are derived from tokens and labelled
"derived" in the gallery for Maro's review (FR-051).
- snack bar: Navy background, white Label style, radius 12.
- dialog: white, radius 18, Title S title, Body body.
- bottom sheet: white, top radius 24 (`tokens.json` radius.sheet).
- radio and switch: Navy selected, Control unselected.

**Rationale**: A default widget looks on-brand (FR-015), and components read semantic colors
without raw tokens.

## R6. Contrast fixes inside the design's palette (FR-042, FR-043)

These were measured with WCAG 2.x relative luminance:

| Pair | Ratio | Use in design | Decision |
|---|---|---|---|
| White on Raspberry Deep | 5.88 | — | Start of the adopted primary gradient **[Maro]** |
| White on Raspberry | 4.12 | Primary button (export start) | End of the adopted gradient; text only at 18 pt bold (accepted in 001) |
| White on Raspberry Light | 2.69 | Primary button (export end) | Not used under text (FR-043) |
| Slate on White | 4.67 | Row subtitles, inactive tab, placeholder | Keep |
| Slate on Ghost | 4.43 | TextField label on Ghost forms | Use **Slate Dark** (8.26) for secondary text placed on Ghost |
| Slate on Blush | 4.38 | NotificationRow time on unread rows | Use **Slate Dark** (8.17) |
| Raspberry Deep on Blush / White / Ghost | 5.51 / 5.88 / 5.57 | Tags, error text, active tab | Keep |
| Navy on Plumage 2 | 6.76 | Apricot badge, bubble | Keep |
| Success on White | 4.58 | "Added", valid check | Keep |
| Navy on Line | 12.44 | Closed badge | Keep |

**Rule**: secondary text placed directly on Ghost or Blush uses Slate Dark; on White it uses
Slate. Each deviation is shown in the gallery next to the export value (FR-040).

**Not covered by the spec (non-text contrast, WCAG 1.4.11)**:
- Line Strong field and chip borders on White: 1.3:1.
- Control unchecked checkbox border: 1.67:1.

Both are under the 3:1 guideline for component boundaries. **[Maro]** keep the design and record
each as an accepted deviation (Δ) in the gallery and in spec FR-040.

## R7. Primary gradient and RTL

**Decision**: `AppGradients.primary` is a `LinearGradient` from Raspberry Deep to Raspberry
**[Maro]**, with `begin: AlignmentDirectional.topStart` and `end: AlignmentDirectional.bottomEnd`.
That is 135° in LTR. Flutter resolves directional alignments with the ambient `TextDirection`
when it paints the decoration, so RTL gets 225° automatically (FR-045, the shell export's Arabic
rule).

## R8. Bidi isolation and fixed-LTR values

**Decision**: `core/utils/bidi.dart` has two helpers:
- `isolate(String)` wraps catalogue names in U+2068 FSI … U+2069 PDI, which does what `<bdi>`
  does.
- `ltr(String)` wraps fees, phone numbers, codes and file names in U+2066 LRI … U+2069 PDI.

Components that show names or values apply them internally: ListRow title and subtitle name,
UniversityCard name, NotificationRow university, the price trailing, and the TextField prefix.
Values print exactly as passed; there's no number formatting (spec assumption).

**Rationale**: Flutter has no `<bdi>`. Unicode isolates are the standard equivalent.

**Rendering** **[Maro, 2026-10-25]**: Cairo has no glyphs for U+2066–2069 (R1). We rely on the
shaper: ICU applies the isolates during bidi resolution, and HarfBuzz treats them as
default-ignorable, so they draw nothing. No glyphs are patched into the font. This is checked by
width in T008 (with the real Cairo loaded) and on devices in T103.

## R9. Images are passed in as `ImageProvider?`

**Decision**: Logos and photos (ListRow logo, UniversityCard photo and logo, hero NavBar photo,
root NavBar brand logo) take an `ImageProvider?`. A shared private `_AppImage` shows a Line/Ghost
placeholder box at the token size while loading, on error and when the provider is null (spec
edge case). Features pass `NetworkImage(url)`.

**Rationale**:
- Widget tests and the gallery can use in-memory or deliberately failing providers. There is no
  network in tests (CLAUDE.md §10).
- No image-cache package is added. Network image caching beyond Flutter's in-memory
  `ImageCache` is a question for spec 005, if it is ever needed.

## R10. App shell: `StatefulShellRoute.indexedStack`; Android back verified

**Decision**:
- Routes: `'/'` stays the `initialLocation` and redirects at route level to `/explore`. That keeps
  001's contract: spec 003's `AuthGuard` still runs on the launch location, and the guard hook in
  `AppRouter.create` is unchanged.
- One `StatefulShellBranch` per tab, in this order: `/explore`, `/saved`, `/applications`,
  `/profile`.
- The shell builder wraps the shell scaffold in `PopScope`:
  - `canPop: currentIndex == 0`.
  - `onPopInvokedWithResult`: when the pop was blocked, `goBranch(0)`.
- Tapping a tab calls `goBranch(i, initialLocation: i == currentIndex)`. Re-tapping the active
  tab returns it to its root (FR-036).
- List sub-screens are nested routes inside their branch, so the tab bar stays visible. Flow and
  detail screens use `parentNavigatorKey: rootNavigatorKey`, so they cover the tab bar (FR-034).

**Verified on 2026-10-24** with a throwaway widget test on Flutter 3.35.5 / go_router 17 (deleted
after the run):
1. `handlePopRoute()` on a branch sub-screen pops inside the branch.
2. At a non-first branch root it switches to branch 0.
3. At branch 0's root it returns `false`, so the system closes the app.

Branch stacks survived tab switches, and re-tap returned to the root.
`AndroidManifest.xml` has no `enableOnBackInvokedCallback`, so predictive back is off and this
path is the one in use.

**Alternatives considered**:
- `StatefulShellRoute` with a custom container (animated): not needed.
- A per-branch `BackButtonListener`: more code for the same result.

## R11. Dev-only code is never compiled into prod: injected from `main_dev.dart`

**Decision**:
- `lib/app/dev/` holds the gallery, a Dev Tools page and per-tab test sub-screens. The path comes
  from Maro's brief.
- Only `main_dev.dart` imports it. It passes a `DevRoutes` value to `bootstrap()`, then on to
  `AppRouter.create(dev: …)`.
  - `DevRoutes` carries the top-level routes (`/dev`, `/dev/gallery`), a per-tab sub-route
    builder, and an entry widget (a "Dev tools" button) that tab placeholders show when it is
    present.
  - `main_prod.dart` passes nothing.
- `AppRouter.create` also asserts `dev == null || flavor == Flavor.dev`. That is the brief's
  "only when `Env.flavor == dev`".

Results:
- In prod the gallery code is unreachable from `main_prod`, so the compiler drops it. "Not
  shipped" (FR-049) holds, not just "not routable".
- A typed `/dev/gallery` location in prod reaches 001's not-found page.
- CI enforces the import boundary with the token-scan tool (R12): only `lib/main_dev.dart` and
  files under `lib/app/dev/` may import `package:apply_uni_app/app/dev/`.

**Dev tools page** (`/dev`):
- An **app-wide** language switch, which calls `LocaleCubit`. It moves here from 001's home
  page. Its job is testing the shell in Arabic (US3 #8); the gallery only overrides its own
  subtree.
- Links to the gallery and to each tab's test sub-screen (FR-039).

**Prod-debug tool**: 001's "Send test error" button stays a prod-debug-only tool (`flavor == prod
&& !isRelease`). It moves from the deleted home page to the Profile tab placeholder. It can't
live in `app/dev/`, which prod never compiles. This corrects FR-038's wording (the spec is
updated alongside this plan).

## R12. Token scan (SC-002) and import-boundary check in CI

**Decision**: Add `tool/check_design_tokens.dart`, using the SDK only, like
`tool/check_coverage.dart`, with a test in `test/tool/`. It scans `lib/` except `lib/core/theme/`
and generated `lib/l10n/`. It fails on:
- `Color(0x` and `Colors.` other than `Colors.transparent`.
- `fontSize:` followed by a numeric literal.
- numeric literals in `EdgeInsets*`, `BorderRadius*`, `Radius.circular`, `SizedBox(width|height:`
  and `BoxConstraints`. `0` and `double.infinity` are allowed.
- ScreenUtil in widgets: `flutter_screenutil` imported outside `lib/core/theme/`, `lib/app/app.dart`
  (`ScreenUtilInit`) and test helpers, or a numeric literal followed by `.w`, `.h`, `.r` or `.sp`
  (`\b\d+(\.\d+)?\.(w|h|r|sp)\b`). Scaling lives in tokens only (R4). The import rule
  catches extension use on variables without flagging Flutter's own `Color.r` getter.
- The `Colors.` rule matches `\bColors\.` only, so `AppColors.x` passes.
- `package:apply_uni_app/app/dev/` imported outside `lib/app/dev/` and `lib/main_dev.dart`
  (R11).
- `\bplumage` (the plumage tokens) used outside `lib/core/theme/`, the tracker components
  (`app_progress_segments.dart`, `app_tracker_timeline.dart`), the apricot tones
  (`app_status_chip.dart`, `app_notification_row.dart`) and `lib/app/dev/gallery/` (FR-003).

A dry run of the color, font-size, layout and ScreenUtil rules on 001's `lib/` (2026-10-24) found
no violations, so the CI step won't fail on existing code.

It runs in CI after Analyze.

**Rationale**: "A search finds no hardcoded colors or font sizes" (SC-002) becomes a gate, not a
manual check.

## R13. Derived interaction states: written as tokens (FR-051) **[Maro]**

**Decision**: One rule per state, applied the same way everywhere. The values live in
`AppStateTokens` in `core/theme/`, never inline:

| State | Rule | Token |
|---|---|---|
| Disabled | Whole control at 40% opacity; not focusable; semantics `enabled: false` | `disabledOpacity = 0.4` |
| Pressed (filled: gradient, navy) | White overlay at 12% | `pressedOverlayOnFilled = white @ 0.12` |
| Pressed (light: outline, text, chip, row, card, tile, tab) | Navy overlay at 8% | `pressedOverlayOnLight = navy @ 0.08` |
| Loading (button) | Label and icon replaced by a 22 indeterminate spinner (stroke 2.5) in the label color; same size; taps ignored; semantics "Loading" | `loadingIndicatorSize`, `loadingStroke` |
| Helper text (TextField) | Caption style below the field in Slate Dark (`textSecondaryOnTint`), because fields sit on Ghost (R6); replaced by the error message in error state | — |
| Focus indicator (keyboard / switch access) | 2 Navy outline at 2 offset, following the control's shape | `focusRingWidth = 2`, `focusRingGap = 2` |

Every derived state shows a "derived" label in the gallery, and Maro approves them there.
Pressed uses the 1.0× ink effect with no ripple splash (`InkRipple` off); the design shows no
ripples.

## R14. Shimmer: `shimmer ^3.0.0` (approved in the brief)

- **Purpose**: the shimmer sweep on SkeletonCard (FR-027).
- **Why the current set can't**: Flutter has no shimmer gradient-mask widget. Hand-writing one is
  a `ShaderMask` plus an animation controller: more code to own for no benefit.
- **Maintenance**: publisher `hunghd.dev` (verified), 160 pub points, about 5.5k likes.
- **Version**: the latest, 4.0.0 (2026-08-21), requires Dart ^3.12 / Flutter ≥ 3.44, which is
  incompatible with the pinned 3.9.2 / 3.35.5. 3.0.0 (2023-05-21, SDK `>=2.17 <4.0`) is the
  latest compatible version. It is pinned `^3.0.0`, which resolves to 3.0.0, and `pubspec.lock` is
  committed.
- **Colors**: base Line, highlight Skeleton Soft. These are the two skeleton tones from the
  export, which shows the skeleton static; the sweep between them is the derived part.
- **Reduced motion**: with `MediaQuery.disableAnimations`, the skeleton is static.

**`dotted_border` is not added in 002.** The dashed upload tile is deferred to spec 008 **[Maro]**,
and CLAUDE.md §3 adds a package in the spec that first uses it.

## R15. Text owned by components, localization and the gallery's language

- Components take user-facing text from callers (FR-030). Generic strings they own go in ARB
  (EN + AR):
  - tab labels
  - Retry
  - Back, Close
  - Notifications, and the unread notifications semantic label
  - Save, Share
  - "Switch language"
  - "Loading"
  - "Valid"
  - "{step} of {total}"
  - "Select country code"
  - placeholder-tab titles and bodies
  - "Dev tools", which shows in dev builds only but sits on a prod page
- Gallery labels stay **English-only and hardcoded**. The gallery is dev-only and never compiled
  into prod (R11). It is not user-facing, so CLAUDE.md §9's "user-facing strings" rule doesn't
  apply. Sample content (names, fees) is test data.
- **Gallery language toggle**: a local override. `Localizations.override` + `Directionality` +
  `Theme(AppTheme.light(locale))` + `MediaQuery(textScaler)` wrap the gallery subtree, so a
  reviewer can flip the gallery without changing the app. The shell is checked in Arabic with the
  app-wide switch on the Dev tools page (R11).

## R16. Tests and goldens

- **Real fonts in every widget test**: `test/flutter_test_config.dart` loads Cairo (all six
  weights) and Lucide with `FontLoader` before any test runs. With the default test font, the
  no-overflow checks wouldn't reflect Cairo's 1.874 line height (R2). Layout is the same on every
  platform, so these tests run everywhere. Only pixel comparisons (goldens) are Linux-only.
- **Widget tests**: one file per component. Each covers every variant and state, in `en` (LTR) and
  `ar` (RTL), plus a no-overflow pass at 360 × 640 and text scale 1.3. Overflow shows up as a
  `FlutterError` that `tester.takeException()` catches. Tests extend 001's `pumpApp`, which
  already takes `size`, `textScale` and `locale`.
- **Theme tests**: `AppTheme.light(en|ar)` uses family `Cairo`; Arabic line heights are boosted;
  extensions are present.
- **Router tests**:
  - tab switching keeps branch state; the back sequence (R10); re-tap
  - `/` redirects to `/explore`
  - with `dev: null` (prod config), `/dev/gallery` shows not-found
  - **a flow screen covers the tab bar** (US3 #6): from Applications, open the dev flow route on
    the root navigator. The tab bar is hidden. Back closes the flow, and Applications is still
    selected. The shell's `PopScope` must not send that back press to Explore.
- **Goldens** **[Maro]**: buttons, text fields, cards (ListRow card, UniversityCard) and the tab
  bar, in EN and AR.
  - They're rendered with real Cairo and Lucide, loaded through `FontLoader` in a golden helper,
    and tagged `golden` in `dart_test.yaml`.
  - They're skipped unless `Platform.isLinux`, because Windows and macOS rasterize differently.
  - Baselines are made on Linux only: run `flutter test --tags golden --update-goldens` in the
    CI image, or in a `ghcr.io/cirruslabs/flutter:3.35.5` Docker container (quickstart §5).
    Goldens written on Windows are never committed.
- **Coverage**: `tool/check_coverage.dart` excludes `lib/core/theme/` and `lib/core/widgets/`, and
  doesn't count `lib/app/`. 002 only adds UI, plus a small `GalleryCubit` in the blocs group that
  gets a `bloc_test`, so the gates are unaffected.

## R17. Things kept from 001 and things replaced

| 001 item | 002 |
|---|---|
| `AppColors` placeholder names (`primary`, `primaryAccessible`, `body`, `surface`, `tint`) | Renamed to the design names (`raspberry`, `raspberryDeep`, `slate`, `ghost`, `blush`); all uses updated |
| `AppSpacing` xs–xl, `AppRadii` sm–lg, `AppShadows.card` | Replaced by design scales (data-model §3–5); the card shadow is removed (the design is flat, FR-007) |
| `AppTypography` placeholders, `labelLarge` 14 floor | Replaced by the design scale with the design-size floor (R4) |
| `AppTheme.light()` | `AppTheme.light(Locale)`; `App` and `pumpApp` pass the locale |
| `AppScaffold` | Updated to the shell layout: Ghost background, top NavBar slot, 20 side margins, bottom ActionBar slot |
| `OfflineBanner` (full-width strip) | Keeps its connectivity logic; renders the designed offline Banner tone |
| `HomePage`, `DevLanguageSwitch`, `TestErrorButton` (in `features/home/`) | `HomePage` and the `features/home/` folder are deleted. `/` redirects to `/explore`. The language switch moves to `app/dev/` (R11). `TestErrorButton` moves to `core/widgets/` and shows on the Profile placeholder in prod debug builds |
| `NotFoundPage` | Restyled with EmptyState (neutral); "Go home" goes to `/` |

## R18. Phones only, portrait only **[Maro]**

**Decision** (clarify session, 2026-10-24):
- **Portrait lock**: the app is locked to portrait on phones.
  - `lockPortrait()` in `lib/app/orientation.dart` calls
    `SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])` from `bootstrap`.
  - iOS `Info.plist` lists only `UIInterfaceOrientationPortrait`.
  - The Android main activity sets `android:screenOrientation="portrait"`, so there is no rotated
    frame before Flutter starts.
- **iPhone-only**: the iOS app becomes iPhone-only (`TARGETED_DEVICE_FAMILY = 1` in all three
  build configurations), and the `~ipad` orientation key is removed.
  - iPads run it in iPhone compatibility mode, so there's no iPad review and no iPad screenshots.
  - Android tablets get the phone layout with no extra guarantee.
- **Size range**: the no-overflow guarantee (FR-046) covers 360 × 640 up to 440 × 956, the
  largest current phone, at text scale 1.0–1.3. The component harness and the audit sweep test
  both ends.

**Rationale**:
- Every Claude Design frame is a 402 × 874 portrait phone.
- In landscape a phone is about 360 pt tall, so the 84 tab bar, the 260 hero and the 56 buttons
  can't fit at text scale 1.3.
- On an iPad, ScreenUtil would scale every component about 2×.
- Changing the device family is store configuration, which CLAUDE.md §14 reserves for Maro; he
  decided it here.

**Alternatives considered**:
- Supporting landscape: a second layout and test matrix for every spec.
- Tablets with the phone layout scaled up, or with their own layout: needs iPad testing and
  screenshots, and for its own layout, Claude Design frames first.
