import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/src/field_frame.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// A labelled password field with a show/hide eye at its end (A.3, A.5,
/// spec 003 shared-components).
///
/// It is `AppTextField`'s frame with the text hidden: every designed state
/// (default, focus, error, helper, disabled) looks the same. The field owns
/// whether the password is shown and starts hidden; the eye toggles it and
/// is announced as "Show password" or "Hide password".
///
/// The value is passed on exactly as typed, never trimmed (FR-005), and the
/// keyboard neither autocorrects nor suggests words. The input types left
/// to right in Arabic too, as the export's `dir="ltr"` dots do.
class AppPasswordField extends StatefulWidget {
  /// Creates a password field labelled [label].
  ///
  /// The texts are shown as passed; they usually come from `context.l10n`.
  const AppPasswordField({
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.enabled = true,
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

  /// A line of help under the field, such as "At least 6 characters". The
  /// error message replaces it.
  final String? helperText;

  /// The error message. Non-null puts the field in its error state.
  final String? errorText;

  /// False fades the field and makes it and its eye unusable.
  final bool enabled;

  /// The keyboard's action button, such as next or done.
  final TextInputAction? textInputAction;

  /// Called on every edit, with the value as typed.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed.
  final ValueChanged<String>? onSubmitted;

  /// The field's focus node, or null for one the field owns.
  final FocusNode? focusNode;

  /// Autofill hints, usually [AutofillHints.password] on Sign in and
  /// [AutofillHints.newPassword] on Create account.
  final Iterable<String>? autofillHints;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _visible = false;

  void _toggle() => setState(() => _visible = !_visible);

  @override
  Widget build(BuildContext context) {
    return FieldFrame(
      label: widget.label,
      controller: widget.controller,
      hint: widget.hint,
      helperText: widget.helperText,
      errorText: widget.errorText,
      enabled: widget.enabled,
      // visiblePassword also keeps Android keyboards from learning it.
      keyboardType: TextInputType.visiblePassword,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      focusNode: widget.focusNode,
      autofillHints: widget.autofillHints,
      textDirection: TextDirection.ltr,
      obscureText: !_visible,
      autocorrect: false,
      enableSuggestions: false,
      suffix: _Eye(
        visible: _visible,
        onTap: widget.enabled ? _toggle : null,
      ),
    );
  }
}

/// The eye toggle: a [AppSizes.minTapTarget] square around a Slate glyph.
class _Eye extends StatelessWidget {
  const _Eye({required this.visible, required this.onTap});

  final bool visible;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final glyph = SizedBox.square(
      dimension: AppSizes.minTapTarget,
      child: Center(
        child: Icon(
          // The eye offers to show; the crossed eye offers to hide.
          visible ? AppIcons.eyeOff : AppIcons.eye,
          size: AppIconSizes.row,
          color: context.appColors.textSecondary,
        ),
      ),
    );
    final onTap = this.onTap;
    // A disabled field already fades its whole box, eye included. A
    // disabled surface would fade the eye a second time, so it is drawn
    // plain and silent instead.
    if (onTap == null) return ExcludeSemantics(child: glyph);
    final l10n = context.l10n;
    return InteractiveSurface(
      shape: const CircleBorder(),
      onTap: onTap,
      semanticLabel: visible ? l10n.authHidePassword : l10n.authShowPassword,
      child: glyph,
    );
  }
}
