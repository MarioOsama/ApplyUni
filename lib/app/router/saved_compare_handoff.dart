import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison_pick.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_cubit.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Saved's "Compare {n} programmes" (F.2; spec 006 US8): replaces the
/// comparison with [picked] and opens it. Returns whether it did, which
/// ends pick mode.
///
/// The Saved feature cannot import compare, so the app layer joins them:
/// the picks go to the [ComparePicksCubit] the shell provides, in pick
/// order, and the answer is shown here.
///
/// - Replaced: a notice for each pick the catalogue no longer has (the last
///   stays on screen), then the comparison opens whatever it now holds;
///   under two programmes it shows C.6.
/// - Failed: the comparison is unchanged and nothing opens. A lost
///   connection reads as the offline note, anything else as its failure
///   message, and pick mode stays so the student can try again.
///
/// [context] must sit under the shell's providers (the Compare bar's does).
Future<bool> handOffToCompare(
  BuildContext context,
  List<SavedProgramme> picked,
) async {
  final cubit = context.read<ComparePicksCubit>();
  final l10n = context.l10n;
  final router = GoRouter.of(context);
  await cubit.replace([
    for (final programme in picked)
      ComparisonPick(programme.programmeId, programme.name),
  ]);
  if (!context.mounted) return false;
  switch (cubit.state) {
    case ComparePicksReplaced(:final outcome):
      for (final name in outcome.goneNames) {
        showAppSnackbar(
          context,
          message: l10n.leftCatalogueNotice(ltr(name)),
          tone: AppSnackbarTone.neutral,
        );
      }
      unawaited(router.push<void>(AppRoutes.comparePath));
      return true;
    case ComparePicksFailed(:final failure):
      showAppSnackbar(
        context,
        message: failure is NetworkFailure
            ? l10n.offlineBanner
            : failureMessage(failure, l10n),
        tone: failure is NetworkFailure
            ? AppSnackbarTone.neutral
            : AppSnackbarTone.failed,
      );
      return false;
    // Idle or running: the cubit closed before it answered.
    case ComparePicksIdle() || ComparePicksRunning():
      return false;
  }
}
