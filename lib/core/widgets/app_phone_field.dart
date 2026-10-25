import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/src/field_box_style.dart';
import 'package:apply_uni_app/core/widgets/src/field_frame.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// A phone number field: an `AppTextField` with a country-code box at its
/// start (C:TextField `prefix`, FR-019).
///
/// The number is typed and shown left to right in both languages, and the
/// code is isolated as LTR, so `+20 100 123 4567` never reorders in Arabic
/// (FR-045, R8). The code box stays white with a lineStrong border in every
/// state; only the number's box shows focus, error and valid.
///
/// Tapping the code box calls [onCountryCodeTap]; the picker it opens
/// belongs to the calling feature. Without [onCountryCodeTap] the box is
/// drawn disabled, like any control without its callback.
class AppPhoneField extends StatelessWidget {
  /// Creates a phone field labelled [label], showing [countryCode].
  ///
  /// The texts are shown as passed; they usually come from `context.l10n`.
  /// [countryCode] is printed exactly as given, for example `+971`.
  const AppPhoneField({
    required this.label,
    required this.countryCode,
    this.onCountryCodeTap,
    this.controller,
    this.hint,
    this.helperText,
    this.errorText,
    this.isValid = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.focusNode,
    this.autofillHints,
    super.key,
  });

  /// The label above the field, and the number's screen-reader label.
  final String label;

  /// The dialling code shown in the box, such as `+20`.
  final String countryCode;

  /// Called when the code box is tapped. Null, or a disabled field,
  /// disables the box.
  final VoidCallback? onCountryCodeTap;

  /// The number being edited, or null to keep it inside the field.
  final TextEditingController? controller;

  /// The placeholder shown while the number is empty.
  final String? hint;

  /// A line of help under the field. The error message replaces it.
  final String? helperText;

  /// The error message. Non-null puts the field in its error state.
  final String? errorText;

  /// Whether to show the valid check at the end. An error hides it.
  final bool isValid;

  /// False fades the field and the code box, and makes both inert.
  final bool enabled;

  /// The keyboard to show; null shows the phone keypad.
  final TextInputType? keyboardType;

  /// The keyboard's action button, such as next or done.
  final TextInputAction? textInputAction;

  /// Called on every edit of the number.
  final ValueChanged<String>? onChanged;

  /// The number's focus node, or null for one the field owns.
  final FocusNode? focusNode;

  /// Autofill hints for the platform's autofill service, from
  /// `AutofillHints`.
  final Iterable<String>? autofillHints;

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
      keyboardType: keyboardType ?? TextInputType.phone,
      textInputAction: textInputAction,
      onChanged: onChanged,
      focusNode: focusNode,
      autofillHints: autofillHints,
      // Phone numbers read left to right in Arabic too (FR-045).
      textDirection: TextDirection.ltr,
      prefix: _CountryCodeBox(
        countryCode: countryCode,
        onTap: enabled ? onCountryCodeTap : null,
      ),
    );
  }
}

/// The 96-wide country-code box with its chevron.
class _CountryCodeBox extends StatelessWidget {
  const _CountryCodeBox({required this.countryCode, required this.onTap});

  final String countryCode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InteractiveSurface(
      shape: RoundedRectangleBorder(borderRadius: AppRadii.fieldBorder),
      onTap: onTap,
      semanticLabel: context.l10n.selectCountryCodeLabel,
      child: Container(
        width: AppSizes.prefixBoxWidth,
        constraints: BoxConstraints(minHeight: fieldMinHeight),
        decoration: fieldRestingDecoration(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                ltr(countryCode),
                style: context.appText.input.copyWith(
                  color: colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
            SizedBox(width: AppSpacing.s4),
            // Decorative: the box's label already says it opens a picker.
            // Slate, not Slate Dark: it sits on the white box.
            Icon(
              AppIcons.chevronDown,
              size: AppIconSizes.inlineSmall,
              color: colors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
