import 'dart:async';

import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shows [effect] as the Saved tab's snackbar, through the root messenger
/// (F.1, F.8; spec 006 FR-021a, FR-023).
///
/// The actions call the [SavedCubit] above [context], which is read now,
/// not when the snackbar's button is tapped.
void showSavedEffect(BuildContext context, SavedEffect effect) {
  final l10n = context.l10n;
  final cubit = context.read<SavedCubit>();
  switch (effect) {
    case SavedRemovedEffect(:final row, :final index):
      showAppSnackbar(
        context,
        message: l10n.savedRemoved,
        tone: AppSnackbarTone.done,
        actionLabel: l10n.savedUndo,
        onAction: () => unawaited(cubit.undo(row, index)),
      );
    case SavedRemoveFailedEffect(:final programmeId):
      showAppSnackbar(
        context,
        message: l10n.savedRemoveFailed,
        tone: AppSnackbarTone.failed,
        actionLabel: l10n.savedRetry,
        onAction: () => unawaited(cubit.remove(programmeId)),
      );
    case SavedSaveFailedEffect(:final row, :final index):
      showAppSnackbar(
        context,
        message: l10n.savedSaveFailed,
        tone: AppSnackbarTone.failed,
        actionLabel: l10n.savedRetry,
        onAction: () => unawaited(cubit.undo(row, index)),
      );
    case SavedOfflineEffect():
      // The same line the heart on P.1 shows; nothing was changed.
      showAppSnackbar(
        context,
        message: l10n.offlineBanner,
        tone: AppSnackbarTone.neutral,
      );
    case SavedProgrammeGoneEffect(:final name):
      showAppSnackbar(
        context,
        message: l10n.leftCatalogueNotice(ltr(name)),
        tone: AppSnackbarTone.neutral,
      );
    case SavedLeftCatalogueEffect(:final names):
      // One notice for each; the last stays on screen.
      for (final name in names) {
        showAppSnackbar(
          context,
          message: l10n.leftCatalogueNotice(ltr(name)),
          tone: AppSnackbarTone.neutral,
        );
      }
    case SavedRefreshFailedEffect(:final failure):
      showAppSnackbar(
        context,
        message: failureMessage(failure, l10n),
        tone: AppSnackbarTone.failed,
      );
  }
}
