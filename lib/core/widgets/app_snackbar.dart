import 'dart:async';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// The look of an [showAppSnackbar] message.
enum AppSnackbarTone {
  /// White on the Success token (4.58:1), for a done action such as
  /// "Password updated" (spec 004).
  success,

  /// White on Ink with a white info icon, for a note such as "You can
  /// compare 3 at a time" (spec 006, C.5).
  neutral,

  /// White on Ink with a pale green check, for a change made, such as
  /// "Saved to your programmes" (spec 006, F.7, C.4).
  done,

  /// White on Ink with a raspberry alert icon, for a change that failed and
  /// was undone, such as "Couldn't save this programme" (spec 006, F.8).
  failed,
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
///
/// With [actionLabel] and [onAction] ("View", "Retry", "Undo"; spec 006),
/// the note ends with a text button at least 48 tall. A tap hides the note
/// and calls [onAction] once.
///
/// Returns the note's controller, so a page can close its own note when it
/// leaves (spec 008, N.13) without touching one another page showed. Most
/// callers ignore it.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAppSnackbar(
  BuildContext context, {
  required String message,
  AppSnackbarTone tone = AppSnackbarTone.success,
  IconData? icon,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final controller = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
  final shown = controller.showSnackBar(
    appSnackBar(
      context,
      message: message,
      tone: tone,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );
  if (defaultTargetPlatform != TargetPlatform.android) {
    // The future only reports the platform call; nothing waits for it.
    unawaited(SemanticsService.announce(message, Directionality.of(context)));
  }
  return shown;
}

/// The snack bar [showAppSnackbar] shows. The messenger drives its
/// [animation]; the gallery passes a stopped one to draw it at rest.
SnackBar appSnackBar(
  BuildContext context, {
  required String message,
  AppSnackbarTone tone = AppSnackbarTone.success,
  IconData? icon,
  String? actionLabel,
  VoidCallback? onAction,
  Animation<double>? animation,
}) => SnackBar(
  content: _AppSnackbarContent(
    message: message,
    tone: tone,
    icon: icon,
    actionLabel: actionLabel,
    onAction: onAction,
  ),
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
  AppSnackbarTone.neutral ||
  AppSnackbarTone.done ||
  AppSnackbarTone.failed => AppColors.ink,
};

// The tone's icon and its colour. On Ink, the frames' lighter tints are
// drawn with the nearest tokens: Success Tint for the check (16.5:1) and
// Raspberry Light for the alert (7.0:1).
(IconData, Color) _glyph(AppSnackbarTone tone) => switch (tone) {
  AppSnackbarTone.success => (AppIcons.circleCheck, AppColors.white),
  AppSnackbarTone.neutral => (AppIcons.info, AppColors.white),
  AppSnackbarTone.done => (AppIcons.circleCheck, AppColors.successTint),
  AppSnackbarTone.failed => (AppIcons.circleAlert, AppColors.raspberryLight),
};

// The tone's icon, the message and the optional action.
class _AppSnackbarContent extends StatefulWidget {
  const _AppSnackbarContent({
    required this.message,
    required this.tone,
    required this.icon,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final AppSnackbarTone tone;
  // Null for the tone's icon.
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  State<_AppSnackbarContent> createState() => _AppSnackbarContentState();
}

class _AppSnackbarContentState extends State<_AppSnackbarContent> {
  // A second tap while the note slides out must not run the action again.
  bool _acted = false;

  void _act() {
    if (_acted) return;
    _acted = true;
    ScaffoldMessenger.maybeOf(
      context,
    )?.hideCurrentSnackBar(reason: SnackBarClosedReason.action);
    widget.onAction?.call();
  }

  @override
  Widget build(BuildContext context) {
    final (toneGlyph, glyphColor) = _glyph(widget.tone);
    final label = widget.actionLabel;
    final hasAction = label != null && widget.onAction != null;
    return Row(
      children: [
        // Decorative: the message says it all.
        Icon(
          widget.icon ?? toneGlyph,
          size: AppIconSizes.row,
          color: glyphColor,
        ),
        SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text(
            widget.message,
            style: context.appText.label.copyWith(color: AppColors.white),
          ),
        ),
        if (hasAction) ...[
          SizedBox(width: AppSpacing.s8),
          TextButton(
            onPressed: _act,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.raspberryLight,
              minimumSize: const Size(
                AppSizes.minTapTarget,
                AppSizes.minTapTarget,
              ),
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s8,
              ),
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            child: Text(
              label,
              style: context.appText.bodyStrong.copyWith(
                color: AppColors.raspberryLight,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
