import 'package:apply_uni_app/core/widgets/src/field_frame.dart';
import 'package:flutter/material.dart';

/// A labelled single-line text field (C:TextField, FR-019).
///
/// The label sits above the field and stays visible while typing; it is
/// also what screen readers announce for the field. The designed states
/// are drawn by the field itself:
/// - **default**: a white box with a lineStrong hairline.
/// - **focus**: a navy border and a raspberry caret.
/// - **error** ([errorText] non-null): a raspberry border on blush, the
///   label and message in raspberryDeep, and an alert icon before the
///   message, which is announced when it appears.
/// - **valid** ([isValid]): a success check at the end, announced as
///   "Valid".
///
/// Helper text and disabled are derived (FR-051, R13): [helperText] shows
/// under the field until an error replaces it, and `enabled: false` fades
/// the field to `AppStateTokens.disabledOpacity` and makes it unfocusable.
///
/// Email, URL and password keyboards ([TextInputType.emailAddress],
/// [TextInputType.url], [TextInputType.visiblePassword]) type left to right
/// in Arabic too, so `maro@` never shows as `@maro`. This is automatic. Only
/// the input is forced: the label, hint, helper and error keep the app's
/// direction, and the input and hint stay on the field's start side (right
/// in Arabic), so the hint doesn't jump when typing starts.
class AppTextField extends StatelessWidget {
  /// Creates a text field labelled [label].
  ///
  /// The texts are shown as passed; they usually come from `context.l10n`.
  const AppTextField({
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.isValid = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofillHints,
    super.key,
  });

  /// The label above the field, and the field's screen-reader label.
  final String label;

  /// The text being edited, or null to keep it inside the field.
  final TextEditingController? controller;

  /// The placeholder shown while the field is empty.
  final String? hint;

  /// A line of help under the field. The error message replaces it.
  final String? helperText;

  /// The error message. Non-null puts the field in its error state.
  final String? errorText;

  /// Whether to show the valid check at the end. An error hides it.
  final bool isValid;

  /// False fades the field and makes it unfocusable.
  final bool enabled;

  /// The keyboard to show.
  final TextInputType? keyboardType;

  /// The keyboard's action button, such as next or done.
  final TextInputAction? textInputAction;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed, after the
  /// action's own move (next field, or closing the keyboard).
  final ValueChanged<String>? onSubmitted;

  /// The field's focus node, or null for one the field owns.
  final FocusNode? focusNode;

  /// Autofill hints for the platform's autofill service, from
  /// `AutofillHints`.
  final Iterable<String>? autofillHints;

  /// Whether [keyboardType] holds latin-script data that must read left to
  /// right. Compared by index: TextInputType has no usable `==` for these.
  bool get _typesLeftToRight {
    final index = keyboardType?.index;
    return index == TextInputType.emailAddress.index ||
        index == TextInputType.url.index ||
        index == TextInputType.visiblePassword.index;
  }

  @override
  Widget build(BuildContext context) {
    return FieldFrame(
      label: label,
      controller: controller,
      hint: hint,
      helperText: helperText,
      errorText: errorText,
      isValid: isValid,
      enabled: enabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      autofillHints: autofillHints,
      textDirection: _typesLeftToRight ? TextDirection.ltr : null,
    );
  }
}
