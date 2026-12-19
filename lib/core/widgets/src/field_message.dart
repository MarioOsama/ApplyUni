import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

/// The line under a field (C:TextField): the error message with its alert
/// icon, or else the derived helper text (R13).
///
/// The error replaces the helper. Build it only when one of them is set:
/// with neither it draws nothing but would still take the frame's gap.
class FieldMessage extends StatelessWidget {
  /// Shows [errorText] when set, otherwise [helperText].
  const FieldMessage({this.errorText, this.helperText, super.key})
    : assert(
        errorText != null || helperText != null,
        'A FieldMessage needs an error or a helper text.',
      );

  /// The error message, in raspberryDeep after an alert icon.
  final String? errorText;

  /// The helper text, shown only without [errorText].
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.appText;
    final errorText = this.errorText;
    if (errorText != null) {
      return Semantics(
        // Its own node, announced as soon as it appears.
        container: true,
        liveRegion: true,
        child: Row(
          children: [
            // Decorative: the message says what is wrong.
            Icon(
              AppIcons.circleAlert,
              size: AppIconSizes.inlineTiny,
              color: colors.error,
            ),
            SizedBox(width: AppSpacing.s6),
            Expanded(
              child: Text(
                errorText,
                style: text.message.copyWith(color: colors.error),
              ),
            ),
          ],
        ),
      );
    }
    return Semantics(
      container: true,
      child: Text(
        helperText ?? '',
        // Derived (R13): Slate Dark, because fields sit on Ghost (R6).
        style: text.caption.copyWith(color: colors.textSecondaryOnTint),
      ),
    );
  }
}
