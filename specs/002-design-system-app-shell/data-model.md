# Data Model: Design System & App Shell (002)

002 has no domain entities and no API data. Its "data" is the design-token set, the component
inventory and the shell's tab model. Every value cites its source:
- **T** = `docs/design/foundations/tokens.json`
- **F** = `Foundations.dc.html`
- **C:Name** = `components/Name.dc.html`
- **S:Name** = `shell/Name.dc.html`
- **Δ** = a deviation from the design, with its reason (FR-040)

Unit: design points (pt). Scaled per [research.md](research.md) R4: text with `.sp` floored at
the design size, dimensions with `.w`, radii with `.r`, and the tap target unscaled.

## 1. Colors: `AppColors` (raw) → `AppColorsExtension` (semantic)

| Token | Value | Source | Use (from source) |
|---|---|---|---|
| `raspberry` | `#DF416A` | T color.raspberry | Primary accents, unread dots, heart, error border |
| `raspberryLight` | `#FF6B96` | T color.raspberryLight | Defined but not used under text (Δ FR-043) |
| `raspberryDeep` | `#B82F53` | T color.raspberryDeep | Links, error text, active tab, tag text, gradient start (Δ) |
| `navy` | `#182841` | T color.navy | Icons, outline buttons, selected chips, offline banner |
| `ink` | `#110C2D` | T color.ink | Primary text |
| `slate` | `#737477` | T color.slate | Secondary text on White, placeholders, inactive tabs, chevrons |
| `slateDark` | `#4A4B4E` | T color.slateDark | Secondary text on Ghost/Blush (Δ R6) |
| `white` | `#FFFFFF` | T color.white | Cards, headers, bars |
| `ghost` | `#F9F8FF` | T color.ghost | App background, inset tiles |
| `blush` | `#FFF5F8` | T color.blush | Icon bubbles, unread rows, error fields, fee card |
| `blushLine` | `#F6D3DD` | T color.blushLine | Border on Blush |
| `line` | `#ECEAF5` | T color.line | Card borders, dividers, empty segments, skeleton base |
| `lineStrong` | `#E2E0EC` | T color.lineStrong | Inputs, unselected chips |
| `control` | `#C9C6DA` | T color.control | Unchecked checkbox border |
| `controlSoft` | `#D9D6E6` | T color.controlSoft | Upcoming tracker ring |
| `skeletonSoft` | `#F1F0F6` | T color.skeletonSoft | Skeleton second tone / shimmer highlight |
| `success` | `#0B874B` | T color.success | Valid check, "Added" |
| `successTint` | `#E7F3EC` | T color.successTint | Success bubble |
| `apricotTint` | `#FEF4EE` | T color.apricotTint | Action-needed row, tracker note, current-step halo |
| `plumage1`…`plumage5` | `#DF416A #F5995D #F9D24F #0B874B #314F8B` | T plumage | Tracker only, plus apricot (plumage2) action-needed tones (FR-003) |

There is no "rose" or `#FF6B96` text use. Colors that appear in the exports only as
annotations, such as `rgba(223,65,106,.04)` in the Shell page, are not tokens.

**`AppColorsExtension`** (semantic, FR-002), read with `context.appColors`:

| Role | Maps to |
|---|---|
| `primary` / `primaryGradient` | raspberry / `AppGradients.primary` (raspberryDeep → raspberry, Δ) |
| `error` / `errorSurface` / `errorBorder` | raspberryDeep / blush / raspberry |
| `success` / `successSurface` | success / successTint |
| `warning` / `warningSurface` | plumage2 / apricotTint |
| `info` / `infoInverse` | navy / white-on-navy |
| `textPrimary` / `textSecondary` / `textSecondaryOnTint` | ink / slate / slateDark |
| `statusRose`, `statusApricot`, `statusNeutral`, `statusClosed` | (bg, fg) pairs from C:StatusBadge: (blush, raspberryDeep), (plumage2, navy), (ghost, navy), (line, navy) |
| `plumage` | `[plumage1 … plumage5]` |
| `shimmerBase` / `shimmerHighlight` | line / skeletonSoft |

## 2. Typography: `AppTypography` → `AppTextStyles` extension (`context.appText`)

Family `Cairo` for both locales (T font.family). Arabic adds **+0.15** to every style that has a
line height (R2). "—" means the font's natural line height, as in the exports.

| Style | Size | Weight | LH (en / ar) | Source / use | Material slot |
|---|---|---|---|---|---|
| `display` | 38 | 900 | 1.15 / 1.30 | T type.display; fee figure | displayLarge |
| `hero` | 30 | 900 | 1.15 / 1.30 | T type.hero | displayMedium |
| `titleL` | 28 | 800 | 1.2 / 1.35 | T type.titleL; tab-root title (S:NavBar large) | headlineLarge |
| `title` | 24 | 800 | 1.25 / 1.40 | T type.title; EmptyState title | headlineMedium |
| `titleS` | 22 | 800 | 1.25 / 1.40 | T type.titleS | headlineSmall |
| `heading` | 19 | 700 | 1.3 / 1.45 | T type.heading; back NavBar title uses w800 (S:NavBar) | titleLarge |
| `button` | 18 | 700 | — | T type.button | labelLarge |
| `navTitle` | 17 | 700 | — | T type.navTitle | — |
| `bodyStrong` | 16 | 700 | — | T type.bodyStrong | titleMedium |
| `input` | 16 | 400 | — | T type.input | bodyLarge |
| `rowTitle` | 15 | 700 | — | T type.rowTitle | titleSmall |
| `body` | 15 | 400 | 1.6 / 1.75 | T type.body | bodyMedium |
| `label` | 14 | 600 | — | T type.label | labelMedium |
| `caption` | 13 | 400 | — | T type.caption (field label uses 600) | bodySmall |
| `badge` | 12.5 | 700 | — | T type.badge | labelSmall |
| `tab` | 11 | 600 / 700 active | — | T type.tab | (BottomNavigationBar) |

**Component styles.** These are sizes the exports use that the named scale lacks. They're tokens
too, so no widget writes a size.

| Style | Spec | Source |
|---|---|---|
| `meta` | 12 / 400 | C:UniversityCard stat label |
| `badgeSmall` | 12 / 700 | C:StatusBadge neutral, C:ListRow badge |
| `statLabel` | 12.5 / 400 | C:StatTile outline label |
| `message` | 13.5 / 600 | C:TextField error message, C:ProgressSegments label |
| `bodySmall` | 13.5 / 400 / 1.5 | C:Banner error body |
| `bodySmallLoose` | 13.5 / 400 / 1.55 | C:Banner info body |
| `bodyNotification` | 14 / 400 / 1.45 | C:NotificationRow body |
| `bodyNote` | 14 / 400 / 1.55 | C:Banner tint body, C:TrackerTimeline note |
| `chipMd` | 15 / 700 sel · 600 unsel | C:Chip md |
| `chipSm` | 14 / 700 sel · 600 unsel | C:Chip sm |
| `tag` | 13 / 700 (tag) · 600 (neutral) | C:Chip tag |
| `buttonSecondary` | 16 / 700 | C:Button outline |
| `buttonText` | 15 / 700 | C:Button text |
| `buttonContact` | 17 / 700 | S:ActionBar contact |
| `statValue` | 19 / 800 | C:StatTile outline value |
| `statValueSmall` | 16 / 800 | C:UniversityCard stat, C:ListRow price |
| `detailValue` | 16 / 700 / 1.35 | C:StatTile detail value |
| `feeNote` | 13 / 400 / 1.5 | C:StatTile fee note (navy) |
| `navSubtitle` | 15 / 400 / 1.5 | S:NavBar root and large subtitle (slate) |
| `navAction` | 14 / 700 | S:NavBar modal action link (raspberryDeep) |
| `cardName` | 17 / 700 | C:UniversityCard full name |
| `timelineStep` | 16 / 600 · 700 · 800 (upcoming · done · current) | C:TrackerTimeline |
| `fieldTileLabel` | 15 / 600 / 1.3 | C:FieldTile |
| `bellCount` | 11 / 700 | S:NavBar large bell badge |

Weights are tokens (`AppFontWeights.regular…black` = 400…900).

## 3. Spacing: `AppSpacing` (`.w`)

| Token | pt | Source / use |
|---|---|---|
| `s2` | 2 | S:NavBar large bell badge inset; C:Banner icon nudge |
| `s4` | 4 | F/T gap; segment gap, label → field |
| `s6` | 6 | F tag gap; back NavBar gap |
| `s8` | 8 | F chip gap, stat grid |
| `s10` | 10 | F tile grid, button stack |
| `s12` | 12 | F logo → text, card stack |
| `s14` | 14 | F row padding x |
| `s16` | 16 | F card padding, block gap |
| `s18` | 18 | C:Chip md padding x, C:TrackerTimeline top/step gap |
| `s20` | 20 | T screenMargin |
| `s22` | 22 | C:Button outline padding x |
| `s24` | 24 | F section gap; C:Button primary padding x |
| aliases | `screenMargin`=20, `cardPadding`=16, `rowPaddingX`=14, `rowPaddingY`=12, `sectionGap`=24 | T space |

Where T gives a range (cardPadding 14–16, rowPadding 12–14 × 14–16, sectionGap 18–24), each
component uses its export's exact value.

## 4. Radii: `AppRadii` (`.r`)

| Token | pt | Source |
|---|---|---|
| `r6` badgeSmall | 6 | F; C:StatusBadge neutral, C:ListRow badge |
| `r7` badge | 7 | T radius.badge; C:StatusBadge rose/apricot |
| `r8` tag | 8 | T radius.tag; tags, checkbox, closed badge, compact logo |
| `r10` logo | 10 | F; ListRow logo, full-card logo |
| `r12` bubble | 12 | F; FieldTile bubble, offline banner, stat cell, tracker note |
| `r14` field | 14 | T radius.field/tile; text field, prefix box, StatTile |
| `r16` card | 16 | T radius.card; cards, error/info banner, fee tile |
| `r18` cardLarge | 18 | T radius.cardLarge; full UniversityCard, SkeletonCard, TrackerTimeline |
| `r24` sheet | 24 | T radius.sheet; hero sheet edge, bottom-sheet theme |
| `pill` | stadium | T radius.pill; buttons, chips, progress segments, dots |

## 5. Sizes: `AppSizes` (`.w` unless noted), icon sizes, elevation, motion

| Token | pt | Source |
|---|---|---|
| `minTapTarget` | **48, unscaled** | CLAUDE.md §8 (Δ the design uses 44, T size.hitTarget) |
| `buttonHeight` / `buttonSecondaryHeight` | 56 / 52 (min) | T size.button / buttonSecondary |
| `iconButton` / `floatingButton` | 56 / 44 visual | C:Button icon / floating |
| `fieldHeight` | 52 (min) | T size.field |
| `prefixBoxWidth` | 96 | C:TextField |
| `chipMd` / `chipSm` / `tagHeight` | 40 / 36 / 28 (min) | T size.chip/chipSmall, C:Chip |
| `badgeHeight` / `badgeSmallHeight` / `badgeClosedHeight` | 26 / 24 / 28 | C:StatusBadge |
| `logoRow` / `logoCompact` / `logoFull` | 40 / 36 / 44 | T size.logoRow, C:UniversityCard |
| `iconBubble` / `fieldTileBubble` / `emptyBubble` | 44 / 40 / 88 | T size, C:FieldTile |
| `checkbox` / `trailingCheck` | 26 / 24 | C:ListRow |
| `timelineDot` / `timelineConnector` / `timelineHalo` | 28 / 3 / 5 | C:TrackerTimeline |
| `timelineConnectorMin` | 20 (minimum connector length) | C:TrackerTimeline |
| `skeletonBarTitle` / `skeletonBar` / `skeletonBarSmall` | 14 / 13 / 11 (bar heights) | C:SkeletonCard |
| `skeletonTrailingWidth` / `skeletonTrailingHeight` | 48 / 16 | C:SkeletonCard |
| `progressSegment` | 6 | C:ProgressSegments |
| `unreadDot` / `bellBadge` | 9 / 18 | C:NotificationRow, S:NavBar |
| `tabBarContent` / `tabItemWidth` | 50 (84 incl. home inset on the design frame) / 84 | T layout.tabBar, S:TabBar |
| `navTopRoot` / `navTopSub` | 62 / 58 incl. 54 status bar → 8 / 4 below the safe area | T layout.navTop |
| `hero` / `heroSheetEdge` | 260 / 24 | F sizes, S:NavBar hero |
| `cardCompactWidth` / `photoCompact` / `photoFull` | 250 / 110 / 128 | C:UniversityCard |
| `navLogoWidth` / `navLogoHeight` | 140 / 49 | S:NavBar root (the asset's ratio) |
| **Icon sizes** `AppIconSizes` | tab 24, nav 24, rowLarge 22, row 20, bubble 19–20 → 20, inline 18, inlineSmall 16, inlineTiny 15, empty 36 | T icons.sizes, component exports |
| **Skeleton widths** `AppSkeletonFractions` (unitless, of the available width) | header 0.60 / 0.30; row column 0.65; row line a 0.80, 0.70, 0.75, 0.65 and line b 0.55, 0.40, 0.50, 0.45, by row index | C:SkeletonCard |
| **Elevation** `AppShadows` | `segmentThumb` = 0 1 3 navy@12% (reserved for the deferred segment control); `heroScrim` = navy@45% → navy@0% over the top 40% | T elevation |
| **Strokes** `AppStrokes` | hairline 1, outline 1.5, focus 1.5, error 2, checkbox 2, dotRing 2 (S:NavBar root unread dot) | component exports |
| **Motion** `AppMotion` | `shimmerPeriod` 1500 ms, `stateChange` 150 ms | derived (R14) |
| **State** `AppStateTokens` | `disabledOpacity` 0.4, `pressedOverlayOnFilled` white@0.12, `pressedOverlayOnLight` navy@0.08, `loadingIndicatorSize` 22, `loadingStroke` 2.5, `focusRingWidth` 2, `focusRingGap` 2 | derived (R13) |

## 6. Icons: `AppIcons` (Lucide 0.469 codepoints, family `Lucide`)

`matchTextDirection: true` is set on chevron-left and chevron-right only (R3).

| Name | Code | Name | Code | Name | Code |
|---|---|---|---|---|---|
| compass | e09f | heart | e0f5 | file-text | e0d0 |
| circle-user | e465 | bell | e05d | search | e154 |
| chevron-left ⇄ | e072 | chevron-right ⇄ | e073 | chevron-down | e071 |
| x | e1b1 | check | e070 | plus | e140 |
| share | e158 | landmark | e239 | building-2 | e28f |
| palette | e1dc | briefcase | e066 | cog | e30a |
| cpu | e0ad | stethoscope | e2f0 | graduation-cap | e233 |
| clock | e08b | calendar | e067 | badge-check | e240 |
| message-circle | e119 | mail | e112 | upload | e19d |
| file-check | e0c5 | file-image | e31c | folder | e0dc |
| send | e155 | receipt | e3d6 | phone-missed | e13a |
| ban | e055 | circle-alert | e07b | info | e0fe |
| wifi-off | e1ae | cloud-off | e091 | refresh-cw | e148 |
| search-x | e4b1 | columns-3 | e09d | globe | e0eb |
| shield | e15b | lock | e10e | log-out | e111 |

This is the full icon list from F §4. Later specs add codepoints from the same `lucide.css`
without any new asset.

## 7. Component inventory: brief → design → 002 outcome

Every item in Maro's plan brief, plus every exported component.
- **Built**: in `lib/core/widgets/`.
- **Deferred**: not built in 002 (FR-050); the spec that first needs it adds it after getting a
  design.
- **Theme-only**: Material theme values exist but there is no component.

| Brief name | Design export | 002 outcome | Variants / states (designed · derived) |
|---|---|---|---|
| AppButton (`.primary/.navy/.outline/.text`) | C:Button | **Built** | variant × optional leading icon × full/content width · pressed, disabled, loading (derived) |
| AppIconButton (`.outlined/.floating`) | C:Button icon, floating | **Built** (split from AppButton: icon-only needs a required `semanticLabel`) | · pressed, disabled (derived) |
| AppTextField | C:TextField | **Built** | default (value/placeholder), focus, error, valid · disabled, helper text (derived) |
| AppPhoneField | C:TextField `prefix` | **Built**: TextField + 96-wide country-code box with chevron and `onCountryCodeTap`; without it the code is fixed (no chevron, not tappable, not dimmed). The picker itself is deferred | as AppTextField |
| AppPasswordField | — | **Deferred → 003** | — |
| AppSearchField | — (T mentions "search field") | **Deferred → 005** | — |
| AppDropdownField, AppBottomSheetPicker | — (T radius.sheet only) | **Deferred → 006**; bottom-sheet **theme-only** (derived) | — |
| AppCheckboxTile, AppRadioTile, AppSwitchTile | ListRow checkbox only | **Deferred → 006/010**; checkbox, radio and switch **theme-only** (checkbox from C:ListRow; radio and switch derived) | — |
| AppAppBar (`.root/.large/.back/.modal/.hero`) | S:NavBar | **Built**, split into one file per variant behind a shared private header (≤ 300 lines each) | root (unread on/off), large (bell, count), back (trailing count), modal (back or close, trailing action), hero (save on/off) |
| AppSectionHeader | — (T type.heading + label "See all") | **Deferred → 005** | — |
| AppCard | card containers in C:Components | **Built**: White, Line border, r16 (or r18 `large`), optional padding | · pressed when tappable (derived) |
| AppListCard | ListRows stacked in a card (C:Components §3) | **Built**: AppCard + rows with top dividers | — |
| AppListRow | C:ListRow | **Built** | leading logo / icon / checkbox on / checkbox off / none × trailing chevron / check / price / heart / badge / added / none × divider · pressed, disabled (derived) |
| AppStatusChip | C:StatusBadge | **Built** (named per the brief; design name StatusBadge) | rose, apricot, neutral, closed |
| AppChip | C:Chip | **Built** | md / sm × selected / unselected; tag, tagNeutral · pressed, disabled (derived) |
| AppBanner | C:Banner | **Built** | info, tint, error, offline × title on/off |
| AppUniversityCard | C:UniversityCard | **Built** | full, compact · image loading/failed (derived placeholder) |
| AppFieldTile | C:FieldTile | **Built** | · pressed (derived) |
| AppStatTile | C:StatTile | **Built** | outline, detail, fee |
| AppProgressSegments | C:ProgressSegments | **Built** | total 2–5 × step 0…total (clamped) |
| AppTrackerTimeline | C:TrackerTimeline | **Built** | done / current (+note) / upcoming per step; > 5 steps reuse plumage |
| AppNotificationRow | C:NotificationRow | **Built** | apricot / plain × read / unread × university on/off |
| AppShimmer + AppSkeletonCard | C:SkeletonCard | **Built** | rows 1–4; static under reduced motion |
| AppEmptyState | C:EmptyState | **Built** | blush / neutral × 0, 1 or 2 actions (a secondary only with a primary; FR-026) |
| AppErrorState | C:EmptyState neutral (export example "We couldn't load programmes") | **Built** as a preset: neutral, cloud-off, caller's title/body, primary = localized Retry → `onRetry`, optional secondary | — |
| AppOfflineState | C:EmptyState neutral + wifi-off | **Built** as a preset (full-screen offline) | — |
| OfflineBanner (001) | C:Banner offline | **Updated** to render AppBanner.offline | — |
| AppSnackbar | — | **Deferred → 003**; snack-bar **theme-only** (derived) | — |
| AppConfirmDialog | — | **Deferred → 008**; dialog **theme-only** (derived) | — |
| AppUploadTile, AppFileRow | — | **Deferred → 008** (with `dotted_border`) | — |
| AppAvatar | — | **Deferred → 010** | — |
| AppTabBar | S:TabBar | **Built** | 4 tabs × active (EN/AR) · pressed (derived) |
| AppActionBar | S:ActionBar | **Built** | primary / navy / contact × save on/off × secondary on/off × caption on/off |
| AppShellScaffold | S:Shell layout | **Built** (`core/widgets`, plain values: `currentIndex`, `onTabSelected`, `tabs` (`List<AppTabItem>`), `child`) | — |
| AppScaffold (001) | S:Shell layout | **Updated**: navBar slot, scroll body with `screenMargin`, actionBar slot, Ghost background | — |

`AppIcons.all` is a `const` list of every constant, used by the gallery's icon grid (R3).

**Not a component, but used by components**: `core/utils/bidi.dart` (R8) and the private
`_AppImage` (R9).

## 8. Shell model

| Entity | Fields | Rules |
|---|---|---|
| `AppTab` (enum) | `explore`, `saved`, `applications`, `profile`. Each has an icon (compass, heart, file-text, circle-user), an l10n label, a branch path (`/explore`, `/saved`, `/applications`, `/profile`) and a route name | Order fixed by S:TabBar; mirrored automatically in RTL |
| Branch state | the navigation stack per tab | Kept across tab switches (indexedStack); re-tap active → root; back: pop → tab 0 → exit (R10) |
| Screen kind | tab root / list sub-screen / flow-detail | root & list sub-screen: TabBar visible; flow-detail: root navigator, ActionBar, no TabBar |
| `DevRoutes` (dev only) | `routes` (`/dev`, `/dev/gallery`, `/dev/flow`), `tabSubRoutes(AppTab)`, `entry` (`WidgetBuilder`) | Passed only by `main_dev.dart`; `null` in prod (R11). `/dev/flow` is a root-navigator flow screen (modal NavBar + ActionBar) for testing US3 #6. Each tab's `dev-sub` is a sample list screen with list / loading / empty / error / offline states (SC-009) |
| `GalleryState` (`GalleryCubit`) | `locale` (en/ar), `textScale` (1.0/1.3) | Local to the gallery route; doesn't touch `LocaleCubit` |
