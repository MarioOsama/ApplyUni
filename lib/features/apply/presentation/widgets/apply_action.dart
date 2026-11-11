import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/switch_programme_sheet.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// What P.1's "Apply for this programme" does (AP.1; spec 006 US1 #1, #5,
/// US3): the catalogue's `onApply` slot.
///
/// It reads the [ApplyStarterCubit] above [context]. Started, added or
/// already picked: Pick universities opens. At 5 it opens too, where AP.4's
/// note says why nothing was added.
///
/// Another programme already selected asks first (AP.2): "Switch
/// programme" switches, says how many universities went, and opens Pick
/// universities for the new programme; "Keep" or a dismissal changes
/// nothing. When the universities offering the new programme can't be
/// found, a message says so and nothing changes.
///
/// The future ends when Pick universities or AP.2 closes, so the cubit, and
/// P.1 itself, ignore taps until then.
Future<void> startApplying(BuildContext context, Programme programme) =>
    context.read<ApplyStarterCubit>().apply(programme, (outcome) async {
      if (!context.mounted) return;
      switch (outcome) {
        case StartOutcome.started ||
            StartOutcome.added ||
            StartOutcome.alreadyIn ||
            StartOutcome.limitReached:
          await context.push<void>(AppRoutes.pickUniversitiesPath);
        case StartOutcome.differentProgramme:
          await _askToSwitch(context, programme);
      }
    });

Future<void> _askToSwitch(BuildContext context, Programme programme) async {
  final starter = context.read<ApplyStarterCubit>();
  final found = await starter.previewSwitch(programme);
  if (!context.mounted) return;
  final l10n = context.l10n;
  final preview = found.fold((failure) {
    showAppSnackbar(
      context,
      message: failure is NetworkFailure
          ? l10n.applyOfferingsOfflineBody
          : l10n.applyOfferingsErrorBody,
      tone: AppSnackbarTone.failed,
    );
    return null;
  }, (preview) => preview);
  final current = starter.selection;
  // Null: the selection went or changed programme during the search.
  if (preview == null || current == null) return;

  final switchTo = await showSwitchProgrammeSheet(
    context,
    current: current,
    preview: preview,
  );
  if (switchTo != true || !context.mounted) return;
  final removed = starter.switchProgramme(preview);
  // Through the root messenger, so it shows over Pick universities.
  showAppSnackbar(
    context,
    message: l10n.applySwitchedNotice(removed),
    tone: AppSnackbarTone.neutral,
  );
  await context.push<void>(AppRoutes.pickUniversitiesPath);
}
