# Contract: Design-system API (what specs 003–011 build with)

This is the public surface of `lib/core/theme/` and `lib/core/widgets/`. Features import the
barrel `package:apply_uni_app/core/widgets/widgets.dart` and the theme accessors only. Values are
listed in [../data-model.md](../data-model.md).

## Rules for every component

1. **Plain inputs only.** Every component takes values and callbacks: no blocs, no `getIt`, no
   repositories. Images come in as `ImageProvider?`. Text comes from the caller, except the
   generic strings in rule 6.
2. **Tokens only.** Nothing outside `core/theme/` uses literal colors, sizes or font sizes, or
   ScreenUtil extensions. CI enforces this with `tool/check_design_tokens.dart`.
3. **Disabled means `onPressed`/`onTap` is null** on controls (buttons, icon buttons, chips,
   fields, the phone prefix). The derived disabled state then applies
   (`AppStateTokens.disabledOpacity`), and semantics report `enabled: false`. Content components
   (`AppListRow`, `AppCard`, `AppFieldTile`, `AppUniversityCard`, `AppNotificationRow`) are
   different: without `onTap` they are plain, non-interactive content, never dimmed and never
   announced as disabled. The phone prefix without `onCountryCodeTap` is a fixed code and
   follows the content rule: full colour, no chevron, read as text. It is dimmed only when
   the whole field is disabled. A loading `AppButton` keeps its look (R13) but semantics
   report `enabled: false`.
4. **Tap targets.** Every tappable component's hit area is at least `AppSizes.minTapTarget`
   (48 × 48), whatever its visual size.
5. **Direction.**
   - Layout uses `EdgeInsetsDirectional` and `AlignmentDirectional` only.
   - Directional icons come from `AppIcons` constants with `matchTextDirection`.
   - Names are isolated, and fees, phones, codes and file names are forced LTR, inside the
     component (R8). Callers pass raw strings.
   - Caller-supplied text that can truncate takes its direction from its first strong
     character and keeps the ambient start alignment, so the ellipsis marks the real cut
     (Maro, 2026-10-26).
   - `AppTextField` types LTR for email, URL and visible-password keyboards, like
     `AppPhoneField` (Maro, 2026-10-26).
6. **Localized generic text** comes from `context.l10n`:
   - Retry
   - Back, Close
   - Notifications
   - Save, Share
   - Switch language
   - Loading
   - Valid
   - "{step} of {total}"
   - Select country code
   - Unread (notification rows)
   - "From {fee} / year" (compact university card)
7. **Icon-only controls** require a `semanticLabel`, or use a localized default from rule 6.
8. **One public widget per file**, at most about 300 lines. Building blocks shared by several
   components live in `lib/core/widgets/src/`, which the barrel doesn't export. Examples: the
   NavBar header frame, `AppImage`, the state wrapper that applies the pressed, disabled and
   focus tokens. Dart's `_private` names are file-scoped, so shared parts can't be private.

## Theme accessors

| Accessor | Returns |
|---|---|
| `AppTheme.light(Locale)` | `ThemeData` (light only), Cairo, locale text styles, Material component themes, extensions |
| `context.appColors` | `AppColorsExtension`: semantic roles (data-model §1) |
| `context.appText` | `AppTextStyles`: named and component styles (data-model §2) |
| `AppSpacing`, `AppRadii`, `AppSizes`, `AppIconSizes`, `AppStrokes`, `AppShadows`, `AppGradients`, `AppMotion`, `AppStateTokens` | Scaled token getters (read inside `ScreenUtilInit`) |
| `AppIcons` | `const IconData` (Lucide) |

## Components (constructor surface)

Parameters marked `?` are optional. Every constructor also takes `key`.

| Widget | Constructors and main parameters |
|---|---|
| `AppButton` | `.primary` / `.navy` / `.outline` / `.text` (`label`, `onPressed?`, `icon?`, `isLoading = false`, `expand = true`, `semanticLabel?`) |
| `AppIconButton` | `.outlined` / `.floating` (`icon`, `onPressed?`, `semanticLabel`); `.floating` also takes `iconSize?` (default `AppIconSizes.rowLarge`; the hero's share and save pass `row`) |
| `AppTextField` | (`label`, `controller?`, `hint?`, `helperText?`, `errorText?`, `isValid = false`, `enabled = true`, `keyboardType?`, `textInputAction?`, `onChanged?`, `focusNode?`, `autofillHints?`). Error shows when `errorText != null` |
| `AppPhoneField` | as `AppTextField` plus `countryCode`, `onCountryCodeTap?` |
| `AppChip` | `.md` / `.sm` (`label`, `selected`, `onSelected?`); `.tag` / `.tagNeutral` (`label`) |
| `AppStatusChip` | (`label`, `tone: AppStatusTone.rose \| apricot \| neutral \| closed`) |
| `AppBanner` | `.info` / `.tint` (`body`, `title?`, `icon?`); `.error` (`body`, `title?`; title optional since spec 004); `.offline` (`body`) |
| `AppListRow` | (`title`, `subtitle?`, `subtitleName?`, `leading: AppRowLeading`, `trailing: AppRowTrailing`, `divider = false`, `onTap?`). `AppRowLeading.logo(ImageProvider?) \| icon(IconData) \| checkbox(bool) \| none`. `AppRowTrailing.chevron \| check \| price(String) \| heart \| badge(String) \| added(String) \| none` |
| `AppCard` | (`child`, `padding?`, `large = false`, `onTap?`) |
| `AppListCard` | (`rows: List<AppListRow>`). Dividers are added automatically |
| `AppUniversityCard` | `.full` (`name`, `country`, `photo?`, `logo?`, stat cells `[(label, value)] × 3`, `onTap?`); `.compact` (`name`, `fee`, `photo?`, `logo?`, `onTap?`; the card prints `l10n.universityFeeLine` with `ltr(fee)`) |
| `AppFieldTile` | (`label`, `icon`, `onTap?`) |
| `AppStatTile` | `.outline` (`label`, `value`); `.detail` (`label`, `value`, `icon`); `.fee` (`label`, `value`, `note?`) |
| `AppProgressSegments` | (`step`, `total` (2–5), `label`). The count text comes from l10n |
| `AppTrackerTimeline` | (`steps: List<AppTrackerStep(label, date?)>`, `current`, `note?`) |
| `AppNotificationRow` | (`title`, `body`, `time`, `icon`, `tone: AppNotificationTone.apricot \| plain`, `unread`, `university?`, `onTap?`) |
| `AppShimmer` | (`child`, `enabled = true`) |
| `AppSkeletonCard` | (`rows = 2`) (1–4). Announced as "Loading" |
| `AppEmptyState` | (`icon`, `title`, `body`, `primaryLabel?`, `onPrimary?`, `secondaryLabel?`, `onSecondary?`, `tone: blush \| neutral`). 0, 1 or 2 actions: each label comes with its callback, and a secondary requires a primary (asserted) |
| `AppErrorState` | (`title`, `body`, `onRetry`, `secondaryLabel?`, `onSecondary?`) |
| `AppOfflineState` | (`title`, `body`, `onRetry?`) |
| `AppAppBar` | `.root` (`title`, `subtitle?`, `languageLabel`, `onLanguage?`, `onBell?`, `hasUnread`); `.large` (`title`, `subtitle?`, `onBell?`, `unreadCount?`); `.back` (`title`, `onBack?`, `trailing?`); `.modal` (`title`, `onBack?`, `close = false`, `actionLabel?`, `onAction?`); `.hero` (`photo?`, `onBack?`, `onShare?`, `onSave?`) |
| `AppTabBar` | (`currentIndex`, `onTap`, `items: List<AppTabItem(icon, label)>`) |
| `AppActionBar` | `.primary` / `.navy` / `.contact` (`label`, `onPressed?`, `isLoading = false`, `onSave?`, `secondaryLabel?`, `onSecondary?`, `caption?`) |
| `AppScaffold` | (`body`, `navBar?`, `actionBar?`, `top?`, `scrollable = true`). No outer `SafeArea`: the nav bar owns the top inset and paints white through it; the action bar or the tab bar owns the bottom inset |
| `AppShellScaffold` | (`currentIndex`, `onTabSelected`, `tabs`, `child`) |
| `OfflineBanner` | unchanged API (reads the route-scoped `ConnectivityCubit`) |
| `TestErrorButton` | moved from `features/home`; unchanged API |

## Deferred (FR-050). Don't build these ad hoc in features

Each item is added here by the spec named, after its design exists:
- password field (003)
- snackbar helper (003)
- search field, section header and segment control (005)
- dropdown and bottom-sheet picker (006)
- checkbox, radio and switch tiles (006/010)
- multi-line field (006/010)
- confirm dialog (008)
- upload tile and file row with `dotted_border` (008)
- avatar header (010)

Until then the Material widgets fall back to the theme's derived values.
