import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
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
/// Filled so far: P.1's Apply ([startApplying], US1). The slot builders are
/// top-level functions, so the slots stay identical across rebuilds.
abstract final class CatalogueSlotBuilders {
  /// [page] inside the slots: U.4, U.7, P.2 and P.1.
  static Widget wrap(Widget page) => BlocProvider<ApplyStarterCubit>(
    // Lazy: only P.1's Apply reads it.
    create: (_) => sl<ApplyStarterCubit>(),
    child: CatalogueSlots(onApply: startApplying, child: page),
  );
}
