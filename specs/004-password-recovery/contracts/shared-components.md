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

- One `TextField` holds the value: it is invisible, but focusable and selectable.
- It sits under a `Row` of `length` boxes painted from `FieldFrame`'s tokens:
  - the box with the caret has the focused border, as A.7 draws it;
  - filled boxes show their digit in the heading style.
- Tapping a box focuses the field.

**Input**

- `keyboardType: number`, `autofillHints: [AutofillHints.oneTimeCode]`,
  `textInputAction: done`.
- Platform autofill and the clipboard both arrive as plain text.
- A formatter keeps digits only, folds Arabic-Indic and Persian digits to `0`–`9`, and cuts the
  text to `length`. The folding uses `core/utils/digits.dart`, which this spec extracts from 003's
  private `CountryCatalog._digitValue`; the catalog then calls it too, so there is one copy.
- Pasting "481 516", "481-516" or "٤٨١٥١٦" fills all six boxes. A paste that yields more than
  six digits keeps the first six.

**Direction and size**

- The boxes are always laid out left to right (`Directionality(textDirection: ltr)`), in
  Western digits, in both languages (FR-005).
- Box width is `(width − gaps) / length`, clamped to the token range, so six boxes fit at
  360 × 640 × 1.3 without overflow. Each box is at least 48 × 48.

**Semantics**

- One node: label "Code", value "digit {n} of 6" for the next box, and the digits typed so far.
- The painted boxes are excluded, so screen readers see a single field.

## `AppSnackbar` (no frame yet: token frame for Maro to approve)

```text
void showAppSnackbar(BuildContext context, {
  required String message,
  AppSnackbarTone tone = AppSnackbarTone.success,
  IconData? icon,
})
```

- It uses the root `ScaffoldMessenger`, so it survives the pop back to Profile.
- It floats above the tab bar and lasts 4 s.
- The success tone uses the Success token with its contrast pair; the radius and shadow are
  002's card tokens.
- The message is announced with `SemanticsService.announce` (FR-023).
- The text supports wrapping at text scale 1.3; the margins are directional.

## Reused without change

`AppStepHeader` (back + "n / 3" + progress), `AppTextField`, `AppPasswordField`, `AppChecklist`
(A.14), `AppBanner` (A.7's error and the Sign in notices), `AppButton` (primary, loading),
`AppTextLink`, `AppListRow` (the Profile row), `OfflineBanner`, `AppScaffold`.
