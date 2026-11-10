import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// What P.1's "Apply for this programme" does (AP.1; spec 006 US1 #1, #5):
/// the catalogue's `onApply` slot.
///
/// It reads the [ApplyStarterCubit] above [context]. Started, added or
/// already picked: Pick universities opens. At 5 it opens too, where AP.4's
/// note says why nothing was added. The future ends when Pick universities
/// closes, so the cubit, and P.1 itself, ignore taps until then.
///
/// Another programme already selected asks first (AP.2): User Story 3
/// adds that sheet; until then such a tap does nothing.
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
          break;
      }
    });
