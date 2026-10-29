import 'dart:async';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// The look of an [showAppSnackbar] message.
///
/// Only the success tone has a use yet (spec 004); other tones come with
/// the spec that needs them.
enum AppSnackbarTone {
  /// White on the Success token (4.58:1), for a done action such as
  /// "Password updated".
  success,
}

/// Shows [message] in a short floating note at the bottom of the screen
/// (spec 004, FR-023; drawn from the tokens, no Claude Design frame yet).
///
/// It goes through the app's root `ScaffoldMessenger`, so it stays when the
/// page that showed it is popped, and the next page's scaffold shows it,
/// floating above its tab bar. It lasts the snack bar's default 4 s,
/// replaces a note already showing, and wraps rather than cutting the text
/// at large text scales. [icon] defaults to the tone's icon.
///
/// The message is also announced: the snack bar is a live region, which
/// Android reads, but iOS does not read live regions.
void showAppSnackbar(
  BuildContext context, {
  required String message,
  AppSnackbarTone tone = AppSnackbarTone.success,
  IconData? icon,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      appSnackBar(context, message: message, tone: tone, icon: icon),
    );
  if (defaultTargetPlatform != TargetPlatform.android) {
    // The future only reports the platform call; nothing waits for it.
    unawaited(SemanticsService.announce(message, Directionality.of(context)));
  }
}

/// The snack bar [showAppSnackbar] shows. The messenger drives its
/// [animation]; the gallery passes a stopped one to draw it at rest.
SnackBar appSnackBar(
  BuildContext context, {
  required String message,
  AppSnackbarTone tone = AppSnackbarTone.success,
  IconData? icon,
  Animation<double>? animation,
}) => SnackBar(
  content: _AppSnackbarContent(message: message, tone: tone, icon: icon),
  backgroundColor: _background(context, tone),
  behavior: SnackBarBehavior.floating,
  // The design is flat (002 FR-007): cards have no shadow token.
  elevation: 0,
  shape: RoundedRectangleBorder(borderRadius: AppRadii.cardBorder),
  margin: EdgeInsetsDirectional.fromSTEB(
    AppSpacing.s16,
    0,
    AppSpacing.s16,
    AppSpacing.s16,
  ),
  padding: EdgeInsetsDirectional.symmetric(
    horizontal: AppSpacing.s16,
    vertical: AppSpacing.s14,
  ),
  animation: animation,
);

Color _background(BuildContext context, AppSnackbarTone tone) => switch (tone) {
  AppSnackbarTone.success => context.appColors.success,
};

// The tone's icon and the message.
class _AppSnackbarContent extends StatelessWidget {
  const _AppSnackbarContent({
    required this.message,
    required this.tone,
    required this.icon,
  });

  final String message;
  final AppSnackbarTone tone;
  // Null for the tone's icon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final glyph = switch (tone) {
      AppSnackbarTone.success => icon ?? AppIcons.circleCheck,
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Decorative: the message says it all.
        Icon(glyph, size: AppIconSizes.row, color: AppColors.white),
        SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text(
            message,
            style: context.appText.label.copyWith(color: AppColors.white),
          ),
        ),
      ],
    );
  }
}
