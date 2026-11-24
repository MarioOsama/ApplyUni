import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// F.2's "Compare {n} programmes" bar (spec 006 US8): the main button of
/// Saved's pick mode.
///
/// It is not part of `SavedPage`. F.2 draws no tab bar, so the app's shell
/// hosts this bar in place of the tab bar, where a snackbar ("Couldn't
/// compare", the offline note) floats above it instead of over the button.
/// It reads the same [SavedCubit] as the page, so the ticks the page's list
/// makes show here at once.
///
/// The button is off until [SavedCubit.minPicks] are ticked and loads while
/// the hand-off runs, which also blocks a second press. The bar owns the
/// bottom safe area, like every `AppActionBar`.
class SavedCompareBar extends StatelessWidget {
  /// Creates the bar over the [SavedCubit] in context.
  const SavedCompareBar({required this.onCompare, super.key});

  /// Opens the comparison with the ticked programmes in tick order and says
  /// whether it did (`SavedCubit.compare`'s hand-off). On false pick mode
  /// stays.
  final Future<bool> Function(List<SavedProgramme> picked) onCompare;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SavedCubit>();
    return BlocBuilder<SavedCubit, SavedListState>(
      buildWhen: (before, after) =>
          before.picked.length != after.picked.length ||
          before.comparing != after.comparing,
      builder: (context, state) {
        final ticked = state.picked.length;
        return AppActionBar.primary(
          label: context.l10n.savedCompareCount(ticked),
          icon: AppIcons.columns3,
          isLoading: state.comparing,
          onPressed: ticked >= SavedCubit.minPicks
              ? () => unawaited(cubit.compare(onCompare))
              : null,
        );
      },
    );
  }
}
