import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_effect.dart';
import 'package:flutter/widgets.dart';

/// Shows [effect] as the Applications tab's snackbar, through the root
/// messenger (MA.1; spec 007 US1).
void showApplicationsEffect(BuildContext context, ApplicationsEffect effect) {
  final l10n = context.l10n;
  switch (effect) {
    case ApplicationsRefreshFailedEffect(:final failure):
      showAppSnackbar(
        context,
        // No connection reads as the offline line every tab shows; the
        // cards on screen are unchanged either way.
        message: failure is NetworkFailure
            ? l10n.offlineBanner
            : failureMessage(failure, l10n),
        tone: failure is NetworkFailure
            ? AppSnackbarTone.neutral
            : AppSnackbarTone.failed,
      );
  }
}
