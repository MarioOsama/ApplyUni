import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The resend line under the code boxes (A.7, FR-009, FR-037).
///
/// While [remaining] runs it reads "Resend in 0:42" and can't be tapped;
/// screen readers hear that resend isn't available yet. At zero it becomes
/// the "Resend code" link, and the change is announced. While a request
/// runs ([isBusy]) the link is faded and ignores taps.
class ResendLine extends StatelessWidget {
  /// Creates the line for the time left, [remaining], or null once resend
  /// is open.
  const ResendLine({
    required this.remaining,
    required this.isBusy,
    required this.onResend,
    super.key,
  });

  /// The time until resend opens, or null when it is open.
  final Duration? remaining;

  /// Whether a request runs.
  final bool isBusy;

  /// Asks for a new code.
  final VoidCallback onResend;

  /// [remaining] as m:ss in Western digits, in every language (research
  /// R11). Seconds round up, so the line reads 1:00 when a code was just
  /// sent and never 0:00 while it still waits.
  static String format(Duration remaining) {
    final seconds = (remaining.inMilliseconds / Duration.millisecondsPerSecond)
        .ceil();
    final minutes = seconds ~/ Duration.secondsPerMinute;
    final rest = seconds % Duration.secondsPerMinute;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remaining = this.remaining;
    if (remaining != null) {
      return Semantics(
        label: l10n.resetResendUnavailable,
        value: l10n.resetResendIn(ltr(format(remaining))),
        excludeSemantics: true,
        child: Text(
          // The time stays left to right inside Arabic text (R11).
          l10n.resetResendIn(ltr(format(remaining))),
          textAlign: TextAlign.center,
          style: context.appText.label.copyWith(
            fontWeight: AppFontWeights.bold,
            color: context.appColors.textSecondary,
          ),
        ),
      );
    }
    // One node: the link, its hint, and the live region that announces it
    // as it appears, now that resend has opened.
    return MergeSemantics(
      child: Semantics(
        liveRegion: true,
        hint: l10n.resetResendAvailable,
        child: IgnorePointer(
          ignoring: isBusy,
          child: Opacity(
            opacity: isBusy ? AppStateTokens.disabledOpacity : 1,
            child: Center(
              child: AppTextLink(label: l10n.resetResendCode, onTap: onResend),
            ),
          ),
        ),
      ),
    );
  }
}
