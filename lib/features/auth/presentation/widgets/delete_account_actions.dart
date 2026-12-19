import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:flutter/material.dart';

/// The bottom of the account-deletion screens (spec 009, AD.1 to AD.9): the
/// solid destructive button over a text button, on the page's own colour.
///
/// Either may be left out: the provider steps (AD.5, AD.5b) have their own
/// button in the body and show only the text button. The bar pads the
/// bottom inset itself, as `AppScaffold`'s action slot expects.
class DeleteAccountActions extends StatelessWidget {
  /// Creates the bar.
  const DeleteAccountActions({
    required this.secondaryLabel,
    required this.onSecondary,
    this.primaryLabel,
    this.onPrimary,
    this.isLoading = false,
    this.busyLabel,
    super.key,
  });

  /// The destructive button's label, or null to leave it out.
  final String? primaryLabel;

  /// Called on a tap; null disables the button (offline, waiting).
  final VoidCallback? onPrimary;

  /// Whether the request runs: the button shows [busyLabel] with a spinner.
  final bool isLoading;

  /// What the button says while [isLoading] ("Deleting…").
  final String? busyLabel;

  /// The text button's label ("Keep my account", "Cancel").
  final String secondaryLabel;

  /// Called on a tap; null disables the button while a request runs.
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final primaryLabel = this.primaryLabel;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s8,
        bottom: math.max(MediaQuery.paddingOf(context).bottom, AppSpacing.s12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s6,
        children: [
          if (primaryLabel != null)
            AppButton.destructive(
              label: primaryLabel,
              onPressed: onPrimary,
              isLoading: isLoading,
              busyLabel: busyLabel,
            ),
          AppButton.text(label: secondaryLabel, onPressed: onSecondary),
        ],
      ),
    );
  }
}
