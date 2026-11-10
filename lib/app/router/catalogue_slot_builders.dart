import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:flutter/widgets.dart';

/// Builds the [CatalogueSlots] around the catalogue's pages (spec 006,
/// contracts/routing-and-slots.md §2).
///
/// The app layer is the only place that knows both the catalogue and the
/// features that fill its slots (apply, saved, compare; CLAUDE.md §4).
/// Each story adds here the `BlocProvider`s its slot widgets read (the
/// cubits come from `getIt`: this runs in the route builders) and its slot
/// builders, which only read those cubits from context. Until then every
/// slot is empty and the pages behave as in spec 005.
abstract final class CatalogueSlotBuilders {
  /// [page] inside the slots: U.4, U.7, P.2 and P.1.
  static Widget wrap(Widget page) => CatalogueSlots(child: page);
}
