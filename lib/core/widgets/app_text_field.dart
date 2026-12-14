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
/// **Multi-line** ([maxLines] other than 1): CT.1's text area. The box is at
/// least `AppSizes.textAreaHeight` tall, starts its text at the top and
/// grows with it. With [maxLength] the input stops at the limit and a
/// "count/max" counter shows under the box, on the start side, in Western
/// digits. An error or helper text takes that line instead.
///
/// **Locked** ([locked]): a value the student can read but not change, such as
/// the email a Google account shared (spec 009, A.17). The box is Ghost with
/// secondary text and a lock at its end; the field can't be focused or
/// edited, and screen readers hear it as read-only. Use [helperText] to say
/// where the value comes from.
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
    this.locked = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.autofillHints,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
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

  /// Whether the value is shown read-only, with a lock (see the class
  /// comment). Unlike [enabled] it isn't faded: the value must stay
  /// readable.
  final bool locked;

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

  /// The fewest lines a multi-line field shows, or null for the box's
  /// minimum height alone.
  final int? minLines;

  /// The most lines before the field scrolls. 1 (the default) is a
  /// single-line field; null or more than 1 makes it a text area.
  final int? maxLines;

  /// The most characters the field takes. A text area counts them under the
  /// box.
  final int? maxLength;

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
      locked: locked,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      focusNode: focusNode,
      autofillHints: autofillHints,
      minLines: minLines,
      maxLines: maxLines,
      maxLength: maxLength,
      textDirection: _typesLeftToRight ? TextDirection.ltr : null,
    );
  }
}
