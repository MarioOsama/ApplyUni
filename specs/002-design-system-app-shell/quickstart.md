# Quickstart: validate spec 002

These steps check that the design system and shell meet [spec.md](spec.md). They use the commands
in CLAUDE.md §13: `fvm flutter …`, or plain `flutter …` when the global version is exactly the
`.fvmrc` one.

## 1. Prerequisites

- Branch `002-design-system-app-shell`, which is stacked on `001-project-foundation`.
- `env/dev.json` and `env/prod.json`, as in 001.
- Real devices or emulators: Android (a 360 × 640 class phone and a 440 × 956 class large phone)
  and an iPhone simulator. The app is phones-only and portrait-only (R18).

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm flutter gen-l10n
```

## 2. Automated gates

```bash
fvm flutter analyze --fatal-infos --fatal-warnings
dart format --output=none --set-exit-if-changed lib test tool
dart run tool/check_design_tokens.dart     # SC-002 + dev-import boundary (research R12)
fvm flutter test --coverage --exclude-tags golden   # on Windows/macOS
dart run tool/check_coverage.dart
```

Expected:
- No analyzer issues, and the token scan reports `0 violations`.
- All tests pass, with Cairo and Lucide loaded in every widget test (R16), including:
  - per-component LTR/RTL state tests and the 360 × 640 × 1.3 no-overflow tests (SC-003)
  - the theme family and line-height tests
  - shell back and re-tap tests (SC-007)
  - the prod-config gallery-absent test (SC-008)

## 3. Shell (US3) on Android

```bash
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

1. The app opens on **Explore**. The tab bar shows Explore, Saved, Applications and Profile, with
   Explore in Raspberry Deep.
2. In Explore, open **Dev tools** → "Explore test sub-screen". The tab bar stays visible.
   Then open Dev tools → "Flow screen" from Applications. The tab bar is hidden. Press back:
   the flow closes, and Applications is still selected.
3. Switch to Saved, then back to Explore. The sub-screen is still shown.
4. Tap Explore again. You are back at its root.
5. Press system back from Saved's root. You land on Explore. Press back again and the app closes.
6. Dev tools → switch the app to Arabic. The tab order mirrors and back chevrons point right. The
   current tab and its stack are kept.
7. On the Explore test sub-screen, step through its switch: list, loading, empty, error and
   offline. Each is built only from existing components (SC-009), and nothing overflows on the
   360 × 640 and 440 × 956 phones.
8. Rotate the device. The app stays in portrait (R18). On an iPad simulator, if you try one, the
   app runs in iPhone compatibility mode.

## 4. Gallery review against Claude Design (US1, US2, US4, US5)

Open Dev tools → **Component gallery**, or `--route /dev/gallery`.

1. Put each section next to its export in `docs/design/` (Foundations, Components, Shell) and
   compare:
   - every variant and state
   - values (color swatches with hex, the type specimen in EN and AR)
   - the recorded deviations (marked Δ)
   - the derived states (marked "derived")

   Maro signs off each section (SC-001).
2. Toggle **AR**. Everything flips, the text stays in Cairo, and bold labels look bold. Toggle
   back without a restart (SC-006).
3. Toggle text scale **1.3** on a 360 × 640 emulator. Nothing overflows (SC-003).
4. Turn on TalkBack / VoiceOver. Icon-only controls read localized labels, and skeletons read
   "Loading" (SC-004).
5. With networking off, the fonts and icons still render. The broken-image samples show the
   placeholder.

**Device-only check (FR-043)**: on a real Android phone and an iOS simulator in Arabic, the primary
button label and the tab labels render in true bold. Widget tests use a test font and can't catch
this (see the memory note from 001's T134).

## 5. Golden tests (Linux only)

Goldens are compared on Linux only. CI runs them in the full `flutter test`.

- Create or update baselines in Linux, never on Windows or macOS:

  ```bash
  docker run --rm -v "$PWD":/app -w /app ghcr.io/cirruslabs/flutter:3.35.5 \
    sh -c "flutter pub get && flutter test --tags golden --update-goldens"
  ```

- Commit the changed `test/**/goldens/*.png`, and review the diffs in the PR.

## 6. Prod has no gallery (FR-049, SC-008)

```bash
fvm flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json --route /dev/gallery
```

Expected: the 001 "Page not found" screen, and no Dev tools button on any tab. The token-scan
import check (§2) shows that nothing reachable from `main_prod.dart` imports `lib/app/dev/`.

## 7. Release builds tree-shake the icon font

CI doesn't build release, and a non-const `IconData` only fails at release build time. Run both:

```bash
fvm flutter build apk --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
fvm flutter build apk --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Expected: both succeed, and the log shows `lucide.ttf` reduced by icon tree-shaking.
