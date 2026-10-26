# Quickstart: validating Authentication & Session

**Spec**: [spec.md](spec.md) · **Plan**: [plan.md](plan.md)

Use `fvm flutter …`, or plain `flutter …` when the global Flutter is 3.35.5 (CLAUDE.md §13).

## Prerequisites

- Spec 002 merged into the 003 branch (003 is stacked on it).
- `env/dev.json` present (it points at the **production** server).
- For the captures and the real-server checks only: `env/capture.json` from Maro
  ([contracts/auth-api.md](contracts/auth-api.md#capture-procedure-first-data-layer-task)).
  Never commit it, never print it.
- The `ApplyUni_API_35` emulator and an iOS simulator; close the emulator after the checks.

## 1. Build and static checks

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze                      # zero issues
dart run tool/check_design_tokens.dart
dart run tool/generate_countries.dart --check   # asset matches CLDR + parser codes
```

## 2. Automated tests

```bash
flutter test --coverage
```

Expect green, with domain + data and blocs ≥ 80 %. The suites that prove the spec:

| Proves | Where |
|---|---|
| DTOs parse every fixture; requests match Swagger and have no extra keys | `test/features/auth/data/models/` |
| Outcome mapping: 400 wrapper → wrong credentials; field keys → fields; offline/timeout | `test/features/auth/data/repositories/` |
| Launch decision table (data-model §6), JWT `exp` with and without it | `test/features/auth/data/` + `domain/` |
| Expiry signal only for the current token (network-changes §1); 5 parallel 401s → 1 sign-out (SC-003) | `test/core/network/interceptors/` + `AuthBloc` test |
| Sign-out clears everything even when logout throws / is offline (SC-004) | repository + bloc tests |
| Guard rules 1–11 and `from` validation (auth-routing) | `test/app/router/auth_guard_test.dart` |
| Inputs: names 50, email 254, phone per country (EG with/without 0, pasted +20, Arabic digits), password 6–100 | `test/features/auth/presentation/bloc/` |
| 10 taps → 1 request (SC-006); 5 failures → 30 s wait survives a new cubit (SC-012) | cubit tests with a fake clock |
| Redactor hides the sign-in and sign-up bodies (SC-008) | `test/core/logging/` |
| Each auth screen: EN/AR, 360 × 640 × 1.3, keyboard open, loading / error / offline | `test/features/auth/presentation/pages/` |

## 3. Manual run (dev flavor)

```bash
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

Clear the app's data first. Then, in English and again in Arabic:

1. First launch → Welcome (1 of 3) → How it works (2 / 3) → Create account (3 / 3). Language pill
   on Welcome only.
2. Kill and relaunch → Sign in as root, with the pill and no back (FR-033).
3. "Continue as guest" → Explore. Saved, Applications, Profile show the guest prompt; its "Sign
   in" comes back to the tab with back (FR-041). Relaunch → Explore as guest (SC-011). Explore
   itself fails to load until the backend makes `Universities` public (known blocker).
4. Sign in with a wrong password 5 times → button disabled with a countdown; kill and relaunch
   within 30 s → still waiting (SC-012).
5. Airplane mode on Create account → submit shows offline, values kept, nothing sent.
6. Country code → sheet, search "مصر" / "egy" / "20", pick another country, the number is
   revalidated.
7. Terms / Privacy → in-app browser; close → values kept.

With the test account (`env/capture.json`, after the capture task):

8. Sign in → shell. Kill and relaunch → shell, no Sign in flash (SC-002).
9. Profile → Sign out → sheet → confirm → root Sign in; back doesn't return (FR-024). Repeat in
   airplane mode: same result within 1 s (SC-004).
10. Dev tools → "Simulate session expiry" (fires the session-expired signal the way a 401 does)
    → root Sign in with the expired banner, once (FR-019). Sign in again with the same account →
    back on Dev tools, the screen you were on (FR-028). Launch-time expiry (FR-018) is covered by the
    tests, because it needs a token whose `exp` has passed.

## 4. Device and design checks (Definition of Done)

- A real Android device and the iOS simulator: steps 1–10.
- Text scale 1.3 on a 360 × 640 emulator profile: no overflow, field and button visible with the
  keyboard (SC-007).
- Maro compares every screen with `docs/design/auth/` in EN and AR (SC-010), including A.10–A.13,
  which Claude Code drew.
- Review the debug log of the whole run: no password, token, name, email or phone (SC-008).
