import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/apply_routes.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/in_application_card.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Builds the [CatalogueSlots] around the catalogue's pages (spec 006,
/// contracts/routing-and-slots.md §2).
///
/// The app layer is the only place that knows both the catalogue and the
/// features that fill its slots (apply, saved, compare; CLAUDE.md §4).
/// Each story adds here the `BlocProvider`s its slot widgets read (the
/// cubits come from `getIt`: this runs in the route builders) and its slot
/// builders, which only read those cubits from context.
///
/// Filled so far: P.1's Apply ([startApplying], US1), and the selection bar
/// (while there is a selection) and U.7's "In your application" card
/// (US2). The slot builders are top-level functions, so the slots stay
/// identical across rebuilds.
abstract final class CatalogueSlotBuilders {
  /// [page] inside the slots: U.4, U.7, P.2 and P.1.
  static Widget wrap(Widget page) => MultiBlocProvider(
    providers: [
      BlocProvider<ApplyStarterCubit>(
        // Lazy: only P.1's Apply reads it.
        create: (_) => sl<ApplyStarterCubit>(),
      ),
      BlocProvider<SelectionCubit>(create: (_) => sl<SelectionCubit>()),
    ],
    // The bar's slot is filled only while there is a selection: a scaffold
    // with any bottom bar, even an empty one, drops its body's bottom
    // inset. Changing the slot tells the pages under it to rebuild.
    child: BlocBuilder<SelectionCubit, SelectionState>(
      buildWhen: (before, after) =>
          (before.selection == null) != (after.selection == null),
      builder: (_, state) => CatalogueSlots(
        onApply: startApplying,
        bottomOverlay: state.selection == null ? null : selectionBar,
        universityCard: inApplicationCard,
        child: page,
      ),
    ),
  );
}

/// The selection bar (AP.5) at the bottom of U.4, U.7, P.2 and P.1, while
/// there is a selection. Its sheet's Continue opens the form for a
/// signed-in student (US4); a guest is asked to sign in first (US6).
Widget selectionBar(BuildContext context) =>
    const SelectionBar(onContinue: continueToApply);

/// U.7's "In your application" card for [universityId] (AP.5).
Widget inApplicationCard(BuildContext context, int universityId) =>
    InApplicationCard(universityId: universityId);
