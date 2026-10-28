import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// A reset step's error line, button and busy hint (A.6, A.8).
///
/// As on Sign in, the one error message sits above the button and is
/// announced when it appears. While a request runs the button shows its
/// spinner, and [busyHint], when given, shows under it from the first
/// frame: a hint that came later would tell a registered email from an
/// unknown one by how long the server took (research R4).
class RecoverySubmit extends StatelessWidget {
  /// Creates the error line, the button labelled [label] and the hint.
  const RecoverySubmit({
    required this.label,
    required this.isLoading,
    required this.onSubmit,
    this.error,
    this.busyHint,
    super.key,
  });

  /// The button's text.
  final String label;

  /// Whether a request runs.
  final bool isLoading;

  /// Sends the step.
  final VoidCallback onSubmit;

  /// The error to show above the button, or null.
  final String? error;

  /// The note under the button while [isLoading], or null.
  final String? busyHint;

  @override
  Widget build(BuildContext context) {
    final error = this.error;
    final busyHint = this.busyHint;
    final text = context.appText;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: text.message.copyWith(color: colors.error),
            ),
          ),
          SizedBox(height: AppSpacing.s10),
        ],
        AppButton.primary(
          label: label,
          isLoading: isLoading,
          onPressed: onSubmit,
        ),
        if (isLoading && busyHint != null) ...[
          SizedBox(height: AppSpacing.s10),
          Semantics(
            liveRegion: true,
            child: Text(
              busyHint,
              textAlign: TextAlign.center,
              style: text.message.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}
