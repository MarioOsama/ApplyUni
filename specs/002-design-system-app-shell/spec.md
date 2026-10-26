# Feature Specification: Design System & App Shell

**Feature Branch**: `002-design-system-app-shell`

**Created**: 2026-10-24

**Status**: Approved (Maro, 2026-10-24)

**Input**: User description: "Design system and app shell for the Apply Uni app, implemented from
the Claude Design exports in docs/design/ (foundations/, components/, shell/)." (Full description:
design tokens, bundled fonts, one light theme, reusable components in every designed state, the
tabbed app shell, a dev-only component gallery, and responsiveness/accessibility/RTL rules,
captured in the requirements below.)

## Clarifications

### Session 2026-10-25 (during implementation)

- Q: Cairo has no glyphs for the bidi isolates U+2066–U+2069. How do they render? → A: Through the
  shaper, which treats them as invisible; no glyphs are patched into the font (research R8). A
  width test and the device check confirm it.
- Q: The Arabic unread count has no `many` form (11–99). → A: Add it ("{count} إشعارًا غير مقروء").
- Q: Does the Arabic +0.15 line-height boost apply to component styles with a line height? → A:
  Yes, to all 13 styles that have a design line height (FR-005).
- Q: The theme's plain text button is raspberryDeep, but C:Button draws `AppButton.text` in navy.
  → A: `AppButton.text` follows the export (navy). A plain `TextButton` stays raspberryDeep, the
  link color.
- Q: Strokes scale with width, so a 1-pt hairline is about 0.9 px on a 360-wide phone. → A: Keep
  them scaled, as the contract says.
- Q: FR-006's spacing list omits 2, 18 and 22, which the plan defines. → A: Add them to FR-006.
- Q: An audit of the component exports found task text that differs from them (button icon
  size, row icon bubble, trailing check color, empty-state and tint-banner body color, banner
  titles, error label weight, current tracker step) and values with no token. → A: Follow the
  exports, keep R6's slate-dark time on blush, map one-off values to the nearest token, use
  slate dark for secondary text on ghost, and add the missing skeleton, tracker and `feeNote`
  tokens (data-model §2 and §5).
- Q: A list row, card, field tile, university card or notification row has no `onTap`. Is it
  disabled? → A: No. Content components without `onTap` are plain content: not dimmed, not
  announced as disabled. Contract rule 3 (null callback = disabled) covers controls only.
- Q: How wide may a list row's trailing (a long badge) get? → A: It takes what it needs, but
  never squeezes the title narrower than the title's longest word; then it ellipsizes. No new
  ratio token.
- Q: The keyboard focus ring is drawn outside the component, so on full-width rows it falls
  off-screen or under the next row. → A: List rows and notification rows draw it inset, inside
  their box. Buttons, chips and cards keep the outside ring.
- Q: Logos are cropped by a cover fit, but the exports use `contain`. → A: Logos use contain,
  photos keep cover.
- Q: Unread notification rows aren't announced. → A: Add the localized "Unread" label to the
  row's announcement.
- Q: The compact university card's fee line is a whole sentence passed by the caller, so the fee
  isn't forced LTR inside the component (contract rule 5). → A: The card takes the raw `fee` and
  prints the localized "From {fee} / year" with the fee forced LTR.
- Q: An audit of the shell exports (NavBar, TabBar, ActionBar, Shell) found task text that differs
  from them and values with no token. → A (2026-10-26): Follow the exports. The contact action
  button is 56 tall; nav bar padding is per variant with a bottom hairline; new text roles
  `navSubtitle` 15/400/1.5 and `navAction` 14/700; the modal title stays centred between
  equal-width slots; the action bar keeps at least 12 below its button when the phone has no
  bottom inset; the hero's share and save icons are 20; a shared Ghost bell button; new tokens
  `navLogoHeight` 49 and `AppStrokes.dotRing` 2; status-bar-only overlay styles; `AppScaffold`
  has no outer safe area; `titleL` and `heading` keep their line heights (0.05 from the export).
- Q: The large nav bar's bell badge has no rule for big counts. → A: Above 99 it shows "99+";
  screen readers still hear the real count.
- Q: A phone field with no country-code picker draws its code box disabled. → A (2026-10-26):
  No picker means a fixed code: the box is drawn in full colour without the chevron, is not
  tappable, and is read as plain text. It looks disabled only when the whole field is.
- Q: A very long title can squeeze a list row's badge to an empty sliver. → A (2026-10-26):
  The badge never gets narrower than its padding plus an ellipsis; at that point the title
  gives up its longest-word floor and wraps or ellipsizes in the space left.
- Q: Tracker steps show done / current / upcoming only visually. → A (2026-10-26): Each step
  announces its state with a localized label ("…, completed", "…, current step",
  "…, upcoming").
- Q: A loading button blocks taps but is still announced as enabled. → A (2026-10-26): While
  loading it is announced as disabled, with its "Loading" label; it still looks unchanged
  (R13).
- Q: The Phase 6 device check found an email typed in the Arabic app shown as "@maro". What
  direction do text fields type in? → A (2026-10-26): `AppTextField` types left-to-right
  automatically for email, URL and visible-password keyboards, like the phone field; label,
  hint and error keep the app's direction.
- Q: English content that truncates in the Arabic app draws its "…" on the left, so the start
  looks cut. → A (2026-10-26): Caller-supplied texts that can truncate lay out in their
  content's own direction (first strong character) and stay aligned to the app's start
  side, so English ends in "…" on the right and Arabic on the left in either language.
- Q: Phase 3–5 reviews left small differences from the exports. Are they accepted? → A
  (2026-10-26): Yes, all of them:
  - With the real Cairo font the tab bar is 85–86 pt tall on the design frame, not the export's 84,
    because the labels sit 1–2 pt taller.
  - The 48 pt hit areas around 44 pt nav-bar visuals shift those visuals by 2–4 pt (back and close
    at 18 instead of 16, the back title at 70 instead of 66, the large bell 22 from the edge, the
    hero buttons 2 lower and further in).
  - `AppScaffold`'s top slot keeps an 8 pt gap, and the large bar an 8 pt gap before the bell.
  - The tab and contact details no export specifies (for example the tab's 12 pt pressed corner
    and inset focus ring) stay as built and shown in the gallery.
  - Where the framework's text-contrast check misreads thin strokes, it stays skipped and the
    real colours are checked instead. That is two not-found layouts, and every tab layout,
    because Linux CI misreads the tab labels in layouts Windows reads right (2026-10-26);
    there every text on screen is checked against the fill it is drawn on.

### Session 2026-10-24

- Q: The TabBar export has Explore, Saved, Applications, Profile, but V1 had no favourites
  feature. What are the tabs? → A: Keep the design's four tabs in its order. Favourites are now in
  V1 (CLAUDE.md v1.7): students save universities/programmes to the Saved tab, built in spec 005.
  In 002, Saved is a placeholder tab like the others.
- Q: How are requested components handled when the design doesn't include them? → A: Defer each
  to the spec that first needs it (e.g. password field → 003, upload tile and file row → 008).
  That spec gets the design from Claude Design first and adds the component to the shared
  library. 002 ships only designed components.
- Q: How are interaction states handled when the design doesn't show them? → A: Derive them by
  one written rule built from the tokens. The plan writes the rule down; Maro approves it in the
  gallery.
- Q: White text on the design's gradient fails contrast at its light end (#FF6B96, 2.69:1). What
  does the primary button use? → A: A Raspberry Deep → Raspberry gradient, built only from
  existing tokens. White text is about 5.9:1 at the dark end and 4.12:1 at the light end, the
  ratio Maro already accepted for Raspberry in 001. This is a recorded deviation from the export.
- Q: Android back from a non-first tab root, and re-tapping the active tab? → A: Keep the common
  pattern: back from a non-first tab root goes to Explore first, then leaves the app. Re-tapping
  the active tab pops it to its root.
- Q: Should the app be locked to portrait on phones, or must every screen also work in
  landscape? → A: Portrait only on phones. The orientation is locked on Android and iOS, and
  landscape is out of scope for V1.
- Q: Should the app support tablets (iPad and Android tablets), or only phones? → A: Phones
  only. The iOS app becomes iPhone-only, so iPads run it in iPhone compatibility mode. Android
  tablets get the phone layout with no extra guarantee. The largest guaranteed screen is
  440 × 956.
- Q: Can the empty state be shown with no buttons at all, for example on the "Coming soon" tab
  placeholders? → A: Yes. It has 0, 1 or 2 actions: the primary is optional, and a secondary
  appears only together with a primary.
- Q: How should we prove that a developer can build a full list screen (list, loading, empty,
  error and offline) using only existing components, with no new styling? → A: The dev-only tab
  test sub-screen becomes a sample list screen with a switch for list, loading, empty, error and
  offline. It is built only from components and tokens, and it is tested.

## Design sources

This spec implements these Claude Design exports (direction 1a, frame 402 × 874 pt). They are the
source of truth for every value and state below; where this spec and an export disagree on a
visual value, the export wins, except where CLAUDE.md or accessibility rules override it (see
FR-040 to FR-045).

| Area        | Exports                                                                                                                                                                                                            |
| ----------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Foundations | `docs/design/foundations/Foundations.dc.html`, `docs/design/foundations/tokens.json`                                                                                                                               |
| Fonts       | `docs/design/assets/fonts/` (Cairo, SIL Open Font License)                                                                                                                                                        |
| Brand       | `docs/design/brand/` (approved logo rasters)                                                                                                                                                                       |
| Components  | `docs/design/components/Components.dc.html` and one file each: Button, Chip, StatusBadge, TextField, Banner, ListRow, UniversityCard, FieldTile, StatTile, ProgressSegments, TrackerTimeline, NotificationRow, EmptyState, SkeletonCard |
| Shell       | `docs/design/shell/Shell.dc.html`, NavBar, TabBar, ActionBar                                                                                                                                                       |

## User Scenarios & Testing *(mandatory)*

The "users" of this spec are two groups: **students**, who see a consistent, readable app in
English and Arabic on any phone; and **the team** (developers building specs 003–010, and Maro
reviewing against Claude Design), who need ready-made, approved building blocks.

### User Story 1 - On-brand foundations in both languages (Priority: P1)

A student opens the app in English or Arabic and every piece of text, color, spacing and corner
matches the ApplyUni design. Text uses the Cairo typeface in both scripts with real bold weights,
Arabic text gets a little more line height, and nothing depends on a network connection to look
right. A default platform control dropped onto a screen already looks on-brand.

**Why this priority**: Every later screen draws from these values. If they're wrong, every
feature inherits the error; if they're right, features never style anything themselves.

**Independent Test**: Open the gallery's foundations section on a device with networking off, in
English and Arabic, and compare each color swatch, type style, spacing step, radius and icon size
with the Foundations export.

**Acceptance Scenarios**:

1. **Given** the app is installed and the device is offline, **When** any screen opens, **Then**
   all text renders in Cairo (no system fallback typeface), in both English and Arabic.
2. **Given** the language is Arabic, **When** a bold style (button, row title, heading) is shown on
   a real device, **Then** it renders visibly bold, not regular weight.
3. **Given** the language switches from English to Arabic, **When** titles and body text are
   shown, **Then** their line height is larger by the design's Arabic boost (+0.15, FR-005)
   and switching back restores the English line height.
4. **Given** the gallery foundations section, **When** it is compared with the Foundations
   export, **Then** every color, type style, spacing step, radius, size and icon size shown there
   has a matching named value in the app.
5. **Given** a device in system dark mode, **When** the app opens, **Then** it still shows the
   light theme.
6. **Given** a standard platform control with no custom styling (e.g. a plain text button, a
   text input, a divider, a progress indicator), **When** it is placed on a screen, **Then** it
   uses the brand colors, Cairo type and token radii.

---

### User Story 2 - Reusable components in every designed state (Priority: P1)

A developer building a feature screen picks ready-made components (buttons, chips, badges, text
fields, banners, list rows, cards, tiles, tracker, notification rows, empty/error/offline states,
skeletons) and gets exactly what Claude Design shows, in every state the design shows, in both
languages, without writing any styling.

**Why this priority**: This is the reason the spec exists: build each piece once so features stay
consistent and quick to build.

**Independent Test**: Open each component in the gallery, step through every variant and state,
and compare with the matching component export side by side, in English and Arabic.

**Acceptance Scenarios**:

1. **Given** the Button export, **When** the gallery shows Button, **Then** it shows the primary
   (gradient), navy, outline, text, icon and floating variants, with and without a leading icon,
   matching the export's heights, radii, fonts and colors.
2. **Given** the TextField export, **When** the gallery shows TextField, **Then** it shows the
   default (with value and with placeholder), focus, error (label, field and message in error
   style) and valid (success check) states, with and without a country-code prefix box.
3. **Given** the Chip and StatusBadge exports, **When** the gallery shows them, **Then** chips
   appear in md and sm sizes, selected and unselected, plus tag and tag-neutral; badges appear in
   rose, apricot, neutral and closed tones.
4. **Given** the Banner export, **When** the gallery shows it, **Then** the info, tint, error and
   offline tones match the export, with and without a title.
5. **Given** the ListRow export, **When** the gallery shows it, **Then** every leading option
   (logo, icon, checkbox on, checkbox off, none) and trailing option (chevron, check, price,
   heart, badge, added, none) is shown, with and without a top divider.
6. **Given** the UniversityCard, FieldTile and StatTile exports, **When** the gallery shows them,
   **Then** the card shows its full and compact variants and the stat tile its outline, detail and
   fee variants.
7. **Given** the ProgressSegments and TrackerTimeline exports, **When** the gallery shows them,
   **Then** progress shows each step from 0 to the total, and the timeline shows done, current
   (with note) and upcoming steps, each colored by its plumage color in feather order.
8. **Given** the NotificationRow export, **When** the gallery shows it, **Then** apricot and plain
   tones are shown, read and unread, with and without an appended university name.
9. **Given** the EmptyState and SkeletonCard exports, **When** the gallery shows them, **Then** the
   empty state shows blush and neutral tones, with zero, one or two actions, and the skeleton shows 1 to
   4 rows with a shimmer animation.
10. **Given** a state the design doesn't show (pressed, disabled, loading, helper text, focus
   indicator), **When** the gallery shows it, **Then** it follows the written derivation rule for
   that state, uses only token colors, and is labelled "derived".
11. **Given** a Button in its loading state, **When** it is tapped, **Then** nothing happens, and
   it keeps the same size as the idle button in both languages.

---

### User Story 3 - Tabbed app shell with independent histories (Priority: P1)

A student moves between the main areas of the app with a bottom tab bar. Each tab remembers where
they were inside it, pushed screens and flows cover the tab bar, and the Android back button
behaves the way they expect.

**Why this priority**: Every feature screen from 003 onward lives inside this shell; 003 puts it
behind the login guard.

**Independent Test**: Launch the dev build, switch between all tabs, push a test sub-screen inside
one tab, switch away and back, and use the Android back button from each position.

**Acceptance Scenarios**:

1. **Given** the app opens to the shell, **When** it is shown, **Then** the tab bar shows the
   designed tabs in the designed order, each with its icon and label, the active tab in Raspberry
   Deep with the bolder label weight and the rest in Slate. The tabs are, in order: Explore
   (compass), Saved (heart), Applications (file-text), Profile (circle-user).
2. **Given** any tab, **When** it is opened for the first time, **Then** it shows a placeholder
   screen built from the large NavBar and the EmptyState component, with localized text.
3. **Given** a sub-screen pushed inside tab A, **When** the student switches to tab B and back to
   A, **Then** tab A still shows the pushed sub-screen.
4. **Given** a pushed sub-screen inside a tab, **When** the student presses the Android back
   button or the NavBar back control, **Then** they return to that tab's root and the same tab is
   still selected.
5. **Given** a tab root other than the first tab, **When** the student presses Android back,
   **Then** the app goes to the first tab; **Given** the first tab's root, **When** they press
   back, **Then** the app closes (to the launcher) as normal.
6. **Given** a list sub-screen (back NavBar) inside a tab, **When** it is shown, **Then** the tab
   bar stays visible; **Given** a flow or detail screen (modal or hero NavBar with an ActionBar),
   **When** it is shown, **Then** it covers the tab bar.
7. **Given** the selected tab, **When** the student taps it again while on a sub-screen, **Then**
   that tab returns to its root.
8. **Given** the shell in Arabic, **When** it is shown, **Then** the tab order mirrors (first tab
   on the right) and back chevrons point right.

---

### User Story 4 - Dev-only component gallery for design review (Priority: P2)

Maro (or any reviewer) opens a gallery in the dev build that lists every token and every
component in every state, flips it to Arabic and to large text with one tap, and compares it
side by side with the Claude Design exports, without any feature screen existing.

**Why this priority**: It is how the design is reviewed and signed off, and how later specs check
they're using the components correctly. It is not shipped to students.

**Independent Test**: In the dev build, open the gallery, use its language and text-size
switches, and verify each section; then build prod and confirm the gallery cannot be reached.

**Acceptance Scenarios**:

1. **Given** the dev build, **When** a tester opens the gallery from the dev entry point, **Then**
   it shows a foundations section (colors, type scale in English and Arabic, spacing, radii,
   sizes, shadows, icons) and a section per component.
2. **Given** the gallery, **When** the tester toggles English/Arabic, **Then** every component on
   the page flips direction and renders Arabic text in Cairo; toggling back restores English and
   left-to-right layout.
3. **Given** the gallery, **When** the tester toggles text size between 1.0 and 1.3, **Then**
   every component re-renders at that scale with no overflow.
4. **Given** the prod build, **When** a user tries any way to reach the gallery (navigation,
   deep link, typed location), **Then** it is not reachable and the gallery is not included in
   the prod app.

---

### User Story 5 - Works on every phone size, text size and direction (Priority: P2)

A student on a small phone, or one who uses larger text, or who reads Arabic, sees every
component laid out correctly: nothing overflows or clips, taps are easy, icons that mean a
direction point the right way, and mixed English/Arabic names don't scramble a row.

**Why this priority**: The roadmap's later specs all depend on this, and fixing it per screen is
what this spec avoids.

**Independent Test**: Run the gallery and shell on a 360 × 640 screen, the 402 × 874 design frame
and a large phone, at text scale 1.0 and 1.3, in both languages, with a screen reader on.

**Acceptance Scenarios**:

1. **Given** a 360 × 640 screen at text scale 1.3, **When** every gallery section and the shell
   are shown in both languages, **Then** no component overflows or clips text.
2. **Given** any tappable component, **When** its tappable area is measured, **Then** it is at
   least 48 × 48, even where the design draws it at 44.
3. **Given** a screen reader, **When** it focuses an icon-only control (icon button, floating
   button, back, close, bell, heart), **Then** it announces a localized label.
4. **Given** Arabic, **When** a row shows a university name that mixes scripts (e.g. "جامعة
   APU"), **Then** the name keeps its own order and does not flip the rest of the row.
5. **Given** Arabic, **When** a fee, phone number, code or file name is shown, **Then** it stays
   left-to-right and appears exactly as provided (no reformatting).
6. **Given** Arabic, **When** a primary button or action bar is shown, **Then** its gradient runs
   in the mirrored direction (225°) and directional icons are mirrored.

### Edge Cases

- **Very long labels or names** (a long university name, a long Arabic translation of a button,
  a long badge): text wraps or truncates as each component's export shows it (titles wrap;
  single-line badges, chips and tab labels truncate with an ellipsis), never overflows.
- **Missing or broken network images** (university logo or photo fails to load, or is slow):
  the card or row keeps its size and shows a neutral placeholder in the line/ghost colors; it
  never collapses or shows a broken-image icon.
- **Empty optional content**: a component given no subtitle, no icon, no badge or no secondary
  action lays out as the export does without that part (no blank gap).
- **Out-of-range tracker values**: progress or timeline given a step below 0 or above the total
  clamps to the valid range; more than five steps reuses the plumage colors in order.
- **Text scale above 1.3**: components stay usable (they may wrap or grow), but 1.3 is the
  guaranteed no-overflow limit.
- **Language change while a sub-screen is open**: the shell, current tab and its history are kept;
  only direction and text change.
- **Device font-weight or bold-text accessibility setting**: text stays in Cairo and remains
  within its component.
- **Tapping a tab rapidly or during a transition**: the shell ends on the last tapped tab with no
  duplicated screens.
- **Prod build with a dev-only deep link**: falls through to the existing not-found handling.

## Requirements *(mandatory)*

### Functional Requirements

**Design tokens**

- **FR-001**: The app MUST define named color tokens for every color in the design foundations:
  Raspberry, Raspberry Light, Raspberry Deep, Navy, Ink, Slate, Slate Dark, White, Ghost, Blush,
  Blush Line, Line, Line Strong, Control, Control Soft, Skeleton Soft, Success, Success Tint,
  Apricot Tint, and Plumage 1–5, with the exact values in the foundations export. Raspberry
  Light stays defined but no text-bearing surface uses it (FR-043). They replace the placeholder
  color values from spec 001.
- **FR-002**: The semantic roles the team asked for MUST map onto existing design colors, not new
  ones:
  - primary: Raspberry. Filled surfaces use the Raspberry Deep → Raspberry gradient (FR-043).
  - error: Raspberry Deep text with a Raspberry border on Blush.
  - success: Success and Success Tint.
  - action-needed (warning): Plumage 2 (apricot) and Apricot Tint.
  - info and offline: Navy on White or Ghost, and White on Navy.

  No color outside the foundations may be introduced.
- **FR-003**: Plumage colors MUST be usable only by the tracker components (ProgressSegments,
  TrackerTimeline) and the action-needed tones that the design draws with Plumage 2 (apricot
  StatusBadge, apricot NotificationRow bubble). No other component may use them.
- **FR-004**: The app MUST define a type scale with the design's named styles (Display, Hero,
  Title L, Title, Title S, Heading, Button, Nav title, Body strong, Input, Row title, Body, Label,
  Caption, Badge, Tab), each with the design's size, weight and line height, plus the smaller
  per-component styles used in the exports (e.g. 12 and 13.5 pt meta text).
- **FR-005**: Arabic MUST use the same named styles with the design's line-height boost applied
  to titles and body text: +0.15 on every style that has a design line height (Maro,
  2026-10-24).
- **FR-006**: The app MUST define named spacing (2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24), radius (6, 7,
  8, 10, 12, 14, 16, 18, 24, pill), size (button 56, outline button 52, field 52, chip 40/36, logo
  in row 40, icon bubble 44, empty-state bubble 88, tab bar 84, hero 260) and icon-size (tab/nav
  24, row 20–22, inline 15–18) tokens. Where the foundations give a range, each component uses the
  exact value its own export shows.
- **FR-007**: The app MUST define the design's elevation values (the segment-thumb shadow and the
  hero photo scrim). The design is otherwise flat (borders, not shadows); no other shadow may be
  added.
- **FR-008**: Every color, text style, spacing, radius, size and shadow used by a component or
  the shell MUST come from these tokens. Widget code MUST contain no literal colors, font sizes or
  layout numbers.

**Fonts and icons**

- **FR-009**: The Cairo typeface MUST be bundled with the app, with real weights 400, 500, 600,
  700, 800 and 900 for both Latin and Arabic glyphs. The app MUST never download fonts at runtime.
- **FR-010**: Text MUST render in Cairo in both languages with no fallback to a system typeface
  for any character the design uses (Latin, Arabic, Arabic-Indic and Western digits, common
  punctuation, ·, ’, –).
- **FR-011**: The Cairo license (SIL OFL) MUST ship with the app's licenses.
- **FR-012**: Icons MUST come from the design's icon set (Lucide, 2 pt stroke) and be available
  offline. Directional icons (chevrons, back) MUST mirror in Arabic. Icon colors follow the
  foundations rule: Navy by default, Raspberry Deep on Blush, Slate when inactive.
- **FR-013**: The brand logo in the root NavBar MUST use the approved brand raster from
  `docs/design/brand/`, never a re-export.

**Theme**

- **FR-014**: The app MUST have exactly one light theme, built from the tokens, and MUST ignore
  the device's dark-mode setting.
- **FR-015**: The theme MUST style standard platform controls (text buttons, inputs, dividers,
  progress indicators, selection controls, scroll areas, dialogs and sheets where used) so that an
  unstyled control already uses brand colors, Cairo type and token radii. App background is Ghost;
  cards and bars are White.

**Components** (each MUST match its export in every variant and state the export shows, in both
directions)

- **FR-016**: **Button** variants:
  - primary: Raspberry Deep → Raspberry gradient (FR-043), 56 tall, pill.
  - navy: 56 tall, pill.
  - outline: 52 tall, 1.5 pt Navy border, pill.
  - text: at least 44 visual height.
  - icon: 56 circle, outlined.
  - floating: 44 white circle, for use on photos.

  Every variant takes an optional leading icon and can be full-width or content-width.
- **FR-017**: **Chip**: md (40) and sm (36), selected (Navy fill, white bold) and unselected
  (white or transparent with Line Strong border); tag (Blush / Raspberry Deep) and tag-neutral
  (Ghost / Navy), both 28 tall and non-interactive.
- **FR-018**: **StatusBadge**: tones rose (in progress), apricot (action needed), neutral (saved
  tag) and closed (with a "ban" icon). Features MUST be able to choose the tone; mapping
  application statuses to tones belongs to spec 007.
- **FR-019**: **TextField**: label above the field, value or placeholder, and the states default,
  focus (Navy 1.5 pt border, Raspberry caret), error (Raspberry 2 pt border on Blush, label and
  message in Raspberry Deep with an alert icon) and valid (Success check at the end); optional
  country-code prefix box with a chevron. The label stays visible while typing.
- **FR-020**: **Banner**: tones info (white card, Line border, icon), tint (Ghost, icon), error
  (Blush, Raspberry border, alert icon, bold title + body) and offline (Navy bar, wifi-off icon).
  The offline tone MUST replace the placeholder offline banner from spec 001.
- **FR-021**: **ListRow**: leading logo, icon, checkbox on/off or none; title (bidi-isolated) and
  optional subtitle with optional isolated name prefix; trailing chevron, check, price, heart,
  badge, added or none; optional top divider for stacking inside a card.
- **FR-022**: **UniversityCard**: full (photo 128, logo 44, name, country, chevron, three stat
  cells) and compact (250 wide, photo 110, logo 36, name, "From {fee} / year").
- **FR-023**: **FieldTile** (icon bubble on Blush + label) and **StatTile** in outline, detail
  (with icon) and fee (Blush card, Display figure, note) variants.
- **FR-024**: **ProgressSegments**: N segments (2–5), filled segments in plumage order, label and
  a localized "step of total" count. **TrackerTimeline**: steps with label and optional date; done
  steps show a check on their plumage color and a gradient connector to the next color; the
  current step shows a solid plumage dot with an Apricot Tint halo and an optional note on Apricot
  Tint; upcoming steps show an empty
  Control Soft ring, Slate label and no date.
- **FR-025**: **NotificationRow**: tones apricot (action needed) and plain; unread rows on Blush
  with a Raspberry dot; title, time, body and optional isolated university name.
- **FR-026**: **EmptyState**: 88 icon bubble in blush (Raspberry Deep icon) or neutral (white,
  Line border, Navy icon) tone, title, body, and zero, one or two actions: an optional primary
  action, and an optional secondary (outline) action that appears only together with a primary.
  With no actions it lays out with no gap (e.g. the tab placeholders). It MUST also serve as the **error-with-retry** state (neutral tone, retry
  action) and the **offline** full-screen state (neutral tone, cloud-off or wifi-off icon), as the
  design shows.
- **FR-027**: **SkeletonCard**: header (logo block + two lines) and 1–4 rows in Line and Skeleton
  Soft tones, animated with a shimmer while loading. Skeletons MUST be announced to screen
  readers as loading, not as content.
- **FR-028**: **NavBar** in five variants: root (logo, language toggle "EN · ع", bell with unread
  dot, title L + subtitle), large (tab-root title + subtitle, optional bell with count), back (back
  control, title, optional trailing count), modal (back or close, centered nav title, optional
  trailing action link in Raspberry Deep) and hero (260 photo with the design's scrim, floating
  back/share/save buttons, rounded sheet edge).
- **FR-029**: **TabBar** (84 including the home-indicator inset) and **ActionBar** pinned at the
  bottom: primary, navy and contact (outline with message icon) variants; optional save (heart)
  button, optional secondary outline action, optional caption.
- **FR-030**: Components MUST take all user-facing text from their caller; any text a component
  owns itself (e.g. "step of total", tab labels, default semantic labels) MUST be localized in
  English and Arabic.
- **FR-031**: Components MUST NOT contain feature logic, fetch data, or know about specific API
  values; they display what they are given.

**App shell**

- **FR-032**: The app MUST provide a shell with a bottom TabBar with four tabs in this order:
  Explore, Saved, Applications, Profile (labels and icons as in the TabBar export, Arabic labels
  استكشاف, المحفوظة, الطلبات, حسابي). Each tab opens a placeholder root built from NavBar
  (large) and EmptyState, with localized placeholder text. The features behind them come in later
  specs: Explore and Saved in 005, Applications in 007, Profile in 010.
- **FR-033**: Each tab MUST keep its own navigation history; switching tabs MUST preserve each
  tab's stack, and returning from a pushed screen MUST keep the selected tab.
- **FR-034**: The TabBar MUST show only on tab roots and their list sub-screens; flow and detail
  screens MUST cover it and use the ActionBar, as the shell export describes.
- **FR-035**: The Android back button MUST pop the current tab's stack first, then go to the first
  tab, then leave the app.
- **FR-036**: Re-selecting the active tab MUST return it to its root.
- **FR-037**: The status bar MUST be dark by default and light over photo headers (hero NavBar).
- **FR-038**: The shell MUST sit behind the existing route-guard extension point from spec 001, so
  spec 003 can put it behind the login guard without changing the shell. The shell becomes the
  app's launch location in place of the spec 001 placeholder home. The spec 001 tools MUST stay
  reachable where they were:
  - the app-wide language switch, in the dev build (on a dev-only tools screen)
  - the "send test error" tool, in prod debug builds only (on a tab placeholder)
- **FR-039**: The shell MUST include one dev-only test sub-screen per tab (or a shared one) so the
  per-tab history and back behaviour can be verified before feature screens exist; it MUST NOT
  appear in prod. It is also a sample list screen (back NavBar, list rows in a card) with a
  dev-only switch between its list, loading, empty, error and offline states. It is built only
  from existing components and tokens, and it demonstrates SC-009.

**Precedence, accessibility and RTL**

- **FR-040**: Where the design conflicts with CLAUDE.md or accessibility rules, those rules win and
  each deviation MUST be recorded in the gallery next to the affected component and in the plan.
  Known deviations:
  - FR-041 to FR-043: tap area, Slate on Ghost, primary gradient.
  - Non-text contrast, accepted by Maro: field and unselected-chip borders are 1.3:1 and the
    unchecked checkbox border is 1.67:1. Both are kept as designed and recorded.
- **FR-041**: Every tappable element MUST have a tappable area of at least 48 × 48, while keeping
  the design's visual size (e.g. 44 floating, back, close and bell buttons are drawn at 44 with a
  48 tappable area).
- **FR-042**: Text/background pairs MUST meet WCAG AA (4.5:1 normal, 3:1 large). Pairs the design
  uses that fall short MUST be fixed by moving to an approved foundations color, not a new one
  (e.g. Slate text on Ghost or Blush, about 4.4:1, uses the darker Slate Dark token instead).
- **FR-043**: Every primary-gradient surface with white text (primary Button, primary
  ActionBar, EmptyState primary action) MUST use a Raspberry Deep → Raspberry gradient in place of
  the export's Raspberry → Raspberry Light. The angle stays 135°, mirrored to 225° in Arabic.
  White text MUST be at the Button style (18 pt bold) or larger on it. Its lowest ratio is
  4.12:1 at the Raspberry end. That passes AA large text but not normal text, and Maro accepted
  it in 001. It holds only if labels render truly bold in Arabic too (FR-009), which MUST be
  checked on a real Android and iOS device. The gallery MUST show the export's gradient next to
  the adopted one, labelled as a deviation.
- **FR-044**: Every icon-only control MUST have a localized semantic label; decorative images
  (logos next to a name, photos) MUST be hidden from screen readers or labelled by their name.
- **FR-045**: Every component MUST lay out correctly in right-to-left: direction-aware padding and
  alignment, mirrored directional icons, mirrored gradient angle (135° → 225°), tab order
  mirrored. Catalogue names MUST be bidi-isolated; fees, phone numbers, codes and file names MUST
  stay left-to-right and print exactly as provided. Caller-supplied text that can truncate MUST
  lay out in its own content direction, aligned to the app's start side, so its ellipsis marks
  the real cut. Email, URL and password input MUST be typed left-to-right.
- **FR-046**: All components and the shell MUST scale from the 402 × 874 design frame and lay out
  without overflow from 360 × 640 up to 440 × 956 (the largest current phone), at text scale 1.0
  to 1.3, in portrait. The app MUST be locked to portrait on phones (Android and iOS); rotating
  the device MUST NOT change the layout. The app targets phones only: on iOS it is iPhone-only
  (iPads run it in iPhone compatibility mode), and Android tablets get the phone layout with no
  extra guarantee.

**Component gallery**

- **FR-047**: The dev build MUST include a gallery showing every token group and every component
  in every variant and state listed above, with sample content in English and Arabic (including a
  mixed-script name, a long label and a missing image).
- **FR-048**: The gallery MUST have switches for language (English/Arabic) and text scale (1.0 /
  1.3) that apply to the whole gallery at once.
- **FR-049**: The gallery MUST be excluded from prod builds: not routable, not linkable, and not
  shipped.

**Design gaps**

- **FR-050**: Components the team asked for that are not in the Claude Design exports are **out
  of scope for 002** and MUST NOT be invented here. Each is added to the shared component library
  by the first spec that needs it, after that spec gets its design from Claude Design:

  | Component                                                       | First needed by (expected) |
  | --------------------------------------------------------------- | -------------------------- |
  | Password field with show/hide                                   | 003                        |
  | Snackbar/toast (success, error)                                 | 003                        |
  | Search field                                                    | 005                        |
  | Segment control (`tokens.json` lists its thumb shadow)          | 005                        |
  | Dropdown/select field and bottom-sheet picker                   | 006                        |
  | Multi-line field                                                | 006 or 010                 |
  | Radio and switch rows                                           | 006 or 010                 |
  | Confirmation dialog                                             | 008                        |
  | Dashed upload tile; file row with progress and remove           | 008                        |
  | Avatar/profile header                                           | 010                        |

  The checkbox is not on this list: ListRow already includes it (on/off).
- **FR-051**: Interaction states the design doesn't show MUST be derived from the tokens by one
  written rule per state, applied the same way to every component, with no new colors. The
  states are:
  - pressed: Button, Chip, ListRow, cards, tiles, tabs.
  - disabled: Button, Chip, TextField.
  - loading: Button. The label is replaced by a progress indicator. The button keeps its size and
    can't be tapped again.
  - helper text under TextField: Caption style in Slate Dark (fields sit on Ghost), replaced by
    the error message on error.
  - keyboard/accessibility focus indicator: every tappable component.

  The gallery MUST show each derived state labelled "derived". Maro approves the derived states
  in the gallery before 002 is done.

**Quality**

- **FR-052**: Widget tests MUST cover each component's variants and states (designed and
  derived) in left-to-right and
  right-to-left, the no-overflow check at 360 × 640 and text scale 1.3, the shell's per-tab
  history and back behaviour, and the gallery's absence from prod. Analysis MUST be clean and CI
  green.

### Key Entities

- **Design token**: a named design value (color, text style, spacing step, radius, size, icon
  size, elevation) with the exact value from the foundations export. The only source of visual
  values for components.
- **Component**: a reusable building block with variants (visual kinds) and states (default,
  focus, error, valid, selected, unread, loading, …), each matched to a component export.
- **Tab**: one top-level area of the shell, with an icon, a localized label, a root screen and its
  own navigation history.
- **Shell screen kind**: tab root (large/root NavBar, TabBar), list sub-screen (back NavBar,
  TabBar), flow/detail screen (modal/hero NavBar, ActionBar, no TabBar).
- **Gallery**: a dev-only catalogue of tokens and components with language and text-scale
  controls.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of the variants and states shown in the component and shell exports appear in
  the gallery, and Maro signs off each section as matching Claude Design side by side. Maro also
  approves every derived state (FR-051).
- **SC-002**: A search of component, shell and gallery code finds zero literal colors, font sizes
  or layout numbers outside the token definitions.
- **SC-003**: 0 overflow or clipped-text defects across every gallery section and the shell on a
  360 × 640 screen at text scale 1.3, in both languages.
- **SC-004**: 100% of tappable elements have a tappable area of at least 48 × 48, and 100% of
  icon-only controls have a localized screen-reader label.
- **SC-005**: 100% of text/background pairs used by components meet WCAG AA (4.5:1 normal text,
  3:1 large text). The only accepted exception is white 18 pt bold on the primary gradient's
  Raspberry end, at 4.12:1 (FR-043). It is verified to render bold in Arabic on a real Android
  and iOS device.
- **SC-006**: Switching the gallery to Arabic flips every component and renders all text in Cairo
  with visible bold weights; switching back restores English, with no restart.
- **SC-007**: Each tab keeps its own history through at least 10 consecutive tab switches, and the
  Android back button follows FR-035 from every position.
- **SC-008**: The gallery cannot be reached in a prod build by any route, link or typed location.
- **SC-009**: A developer can build a new list screen (NavBar, list rows in a card, empty, error,
  offline and loading states) using only existing components and tokens, with no new styling.
  The dev test sub-screen (FR-039) demonstrates this. Its five states pass the token search
  (SC-002) and the no-overflow check (SC-003).

## Assumptions

- **One typeface for both languages.** The design uses Cairo for English and Arabic; "switching
  the font with the language" therefore means Cairo renders both scripts with the Arabic line-height
  boost, not a change of typeface.
- **The exports are complete for what they show.** Values are taken from the component exports
  where `tokens.json` gives a range or differs slightly (e.g. badge radius 6 vs 7: each badge tone
  uses its export's value).
- **Semantic warning/info colors** are not separate hues in the design; they map to Apricot and
  Navy as in FR-002.
- **Saving (hearts)** is in V1 since CLAUDE.md v1.7: the heart trailing, save button and Saved
  tab are used by spec 005.
- **Features in the design that aren't in V1** (compare, share) are still built as component
  options (the outline button with the compare icon, the hero share button). They cost little,
  and the brief says to include what the design shows. Whether features use them is decided in
  their own specs.
- **Network images** (logos, photos) are passed in by features; this spec handles their loading
  placeholder and failure appearance only. Image caching is decided in the plan.
- **Fees and numbers** print exactly as the API sends them (design rule); this spec does not
  format currency or convert digits. Numbers the app formats itself ("1 of 4", unread counts)
  use Western digits in both languages (Maro, 2026-10-24).
- **Language switching**:
  - The gallery's language switch changes only the gallery, so a reviewer can flip it without
    changing the app.
  - The dev-only tools screen has an app-wide switch that uses the existing app-language control
    from spec 001. This is how the shell is checked in Arabic.
  - The root NavBar's language toggle is built as a component option only. No 002 screen wires it
    up.
  - The settings screen (010) stays the user-facing place to change language.
- **Hit target**: the design's 44 pt minimum is raised to 48 × 48 tappable area by CLAUDE.md; the
  visual size is unchanged.
- **Out of scope**: real feature screens and data (003–010), splash/launcher artwork and store
  assets (011), dark mode (V2), animations beyond what components need (shimmer, focus, press),
  landscape layouts on phones and tablet layouts (V1 is portrait-only and phones-only, FR-046).
- **Dependencies**: spec 001 (theme placeholders, app-language control, router and route-guard
  extension point, offline detection, flavors). Adding any new package for fonts, icons, shimmer
  or images needs Maro's approval in the plan.
