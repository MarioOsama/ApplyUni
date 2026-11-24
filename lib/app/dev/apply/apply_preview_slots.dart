import 'package:apply_uni_app/app/router/apply_routes.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/in_application_card.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Fills the apply half of [CatalogueSlots] around P.1 and U.7 (spec 006,
/// T079), as the app's slot builders do, over the entry's own cubits: P.1's
/// Apply, the selection bar while there is a selection, and U.7's "In your
/// application" card.
///
/// The heart and compare slots stay empty: they belong to the Saved and
/// Compare previews.
class ApplyPreviewSlots extends StatelessWidget {
  /// Creates the slots around [child].
  const ApplyPreviewSlots({required this.child, super.key});

  /// P.1 or U.7.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The bar's slot is filled only while there is a selection: a scaffold
    // with any bottom bar drops its body's bottom inset.
    return BlocBuilder<SelectionCubit, SelectionState>(
      buildWhen: (before, after) =>
          (before.selection == null) != (after.selection == null),
      builder: (_, state) => CatalogueSlots(
        onApply: startApplying,
        bottomOverlay: state.selection == null ? null : _bar,
        universityCard: _card,
        child: child,
      ),
    );
  }

  static Widget _bar(BuildContext context) =>
      const SelectionBar(onContinue: continueToApply);

  static Widget _card(BuildContext context, int universityId) =>
      InApplicationCard(universityId: universityId);
}
