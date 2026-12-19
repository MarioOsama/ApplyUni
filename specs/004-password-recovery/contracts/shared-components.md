# Contract: shared components added by 004

Both go in `core/widgets/`, are exported from `widgets.dart`, use theme tokens only, and get a
section in the dev gallery.

## `AppOtpField` (A.7, framed by the design)

```text
AppOtpField({
  required int length,                 // 6
  required String value,               // digits typed so far
  required ValueChanged<String> onChanged,
  ValueChanged<String>? onCompleted,   // fired once when value reaches length
  bool enabled = true,                 // false while a check runs
  bool hasError = false,               // error border on every box
  String? semanticLabel,               // "Code"
  FocusNode? focusNode,
  bool autofocus = true,
})
```

**Structure**

- One `TextField` holds the value. It lies **on top of** a `Row` of `length` boxes, transparent,
  on one line that never scrolls, so a tap or a long press (Paste) on any box reaches it and a
  drag over the boxes still scrolls the page.
- The boxes are painted from `FieldFrame`'s tokens (resting hairline 1, focused 1.5, error 2):
  - the box being typed has the focused border and the caret, as A.7 draws it;
  - filled boxes show their digit in the `otpDigit` text style (26 / 800).

**Input**

- `keyboardType: number`, `autofillHints: [AutofillHints.oneTimeCode]`,
  `textInputAction: done`.
- Platform autofill and the clipboard both arrive as plain text.
- A formatter keeps digits only, folds Arabic-Indic and Persian digits to `0`–`9`, and cuts the
  text to `length`. The folding uses `core/utils/digits.dart`, which this spec extracts from 003's
  private `CountryCatalog._digitValue`; the catalog then calls it too, so there is one copy.
- Pasting "481 516", "481-516" or "٤٨١٥١٦" fills all six boxes. A paste or autofill
  **replaces** what was typed, and only when it holds exactly six digits; anything else fills
  nothing (spec US2 scenario 3; Maro, 2026-10-28, at implement, over "keeps the first six").
  Several characters arriving at once count as a paste, so typing stays one digit at a time.
- If what arrives doesn't hold six digits itself, the field's whole new text is used when it
  holds exactly six: an autofill that sets the field to "481516" after "481" was typed only adds
  "516" (Maro, 2026-10-29). So a paste that completes a partly typed code fills it too.

**Direction and size**

- The boxes are always laid out left to right (`Directionality(textDirection: ltr)`), in
  Western digits, in both languages (FR-005).
- Boxes have a fixed width, `max(48, AppSizes.otpBoxWidth)`, and are `otpBoxHeight` tall. The
  gaps are flexible, up to s8, so they narrow before anything overflows at 360 × 640 × 1.3.
  No `LayoutBuilder`: the auth screens size their form with `IntrinsicHeight`.

**Semantics**

- One text-field node: label "Code", the digits typed so far as its value, and "digit {n} of 6"
  for the next box as its hint. It keeps the field's own actions (tap, paste).
- The painted boxes are excluded, so screen readers see a single field.

## `AppSnackbar` (no frame yet: token frame for Maro to approve)

```text
void showAppSnackbar(BuildContext context, {
  required String message,
  AppSnackbarTone tone = AppSnackbarTone.success,
  IconData? icon,
})
```

- It uses the root `ScaffoldMessenger`, so it survives the pop back to Profile. A second one
  replaces the first.
- It floats above the tab bar and lasts 4 s, the snack bar's default (no token: passing it
  would be a redundant argument).
- The success tone is white text and a white `circleCheck` on the Success token (4.58:1). The
  radius is 002's card radius. There is **no shadow** (`elevation: 0`): 002 has no card shadow
  token and forbids new shadows (002 FR-007) (implement, T037; Maro, 2026-10-29; the frame is
  still his in T050).
- The message is announced with `SemanticsService.announce` on iOS. On Android the snack bar's
  own live region reads it, so it isn't announced twice. FR-023 says "read out by screen
  readers" (implement, T037; Maro, 2026-10-29).
- The text supports wrapping at text scale 1.3; the margins and padding are directional.
- `appSnackBar(context, …, animation:)` builds the same snack bar without showing it, so the
  gallery can draw it at rest (Banners section).

## Reused without change

`AppStepHeader` (back + "n / 3" + progress), `AppTextField`, `AppPasswordField`, `AppChecklist`
(A.14), `AppButton` (primary, loading),
`AppTextLink`, `AppListRow` (the Profile row), `OfflineBanner`, `AppScaffold`.

## Changed

- `AppStepHeader` and `AuthTopBar.back` take an optional `endLabel`: text at the end side, in
  the step count's style (`navAction`, Text Secondary), with no progress line, wrapping when
  long. It can't be combined with a step. A.15 passes the "Profile" tab name (Maro, 2026-10-29,
  at implement). The gallery's Nav bars section shows it.
- `AppBanner.error`: `title` is now optional (Maro, 2026-10-28, at implement). A.6 and A.7 show
  their errors in an untitled error banner; 004 has no title strings. The gallery shows both.
- `AppIcons.keyRound` (Lucide `key-round`, `0xe4a7`), A.9's bubble icon; in the tokens test
  (implement, T034).

## Feature widgets added (`features/auth/presentation/widgets/`)

- `AuthTitle`: `subtitle` is now optional. A.8 shows its title alone, with the checklist below
  (Maro, 2026-10-28, at implement).
- `NewPasswordFields` (A.8, and A.15 in US4) takes the new password as a `String`, so A.8's
  `NewPasswordInput` and A.15's `ChangedPasswordInput` both fit (implement, T039): the new
  password (`AppPasswordField`, autofill `newPassword`, next) with 003's `AppChecklist` while it is focused, filled or wrong; the
  confirmation (`AppPasswordField`, unchanged, eye kept; done → submit) with one met
  `AppChecklist` item "Passwords match" once it matches (Maro, 2026-10-28, at implement).
- `SuccessBubble`: the 72 raspberry circle with a white icon, shared by Account created (A.4,
  check) and Password updated (A.9, key).
- `ChangePasswordSubmit` (A.15): the error banner and "Update password". A wrong current
  password and a refused new one show under their fields; the banner carries the rest, as on
  the reset steps. During the wait the button is disabled, counts down, and is a live region.
- `ForgotPasswordEmailPage.onSignIn` is optional: null hides "Remembered it? Sign in", as for
  the student's own account. The email field is disabled while the state's `emailFixed` is set
  (own account with an email).
