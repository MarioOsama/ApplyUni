import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The compare button in P.1's hero (spec 006 US8, FR-025, C.4 and C.5):
/// filled while the programme is in the comparison.
///
/// It reads the [CompareButtonCubit] above it: a tap adds the programme or
/// takes it out, and the cubit's messages are shown here through the root
/// messenger, so they outlive the page. "View" in C.4 and C.5 calls
/// [onViewComparison]. It works for guests: nothing here depends on an
/// account.
///
/// Screen readers hear "Add {programme} to compare" or "Remove {programme}
/// at {university} from compare", and the button is a toggle.
class CompareButton extends StatelessWidget {
  /// The compare button of [programme], driven by the cubit above it.
  const CompareButton({
    required this.programme,
    required this.onViewComparison,
    super.key,
  });

  /// The programme the button is for: its name labels the button, and the
  /// comparison's entry is built from it.
  final Programme programme;

  /// C.4's and C.5's "View": opens the comparison.
  final VoidCallback onViewComparison;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = ltr(programme.name);
    final university = isolate(programme.university.name);
    return BlocConsumer<CompareButtonCubit, CompareButtonState>(
      listenWhen: (before, after) =>
          after.effect != null && !identical(before.effect, after.effect),
      listener: (context, state) {
        if (state.effect case final effect?) _show(context, effect);
      },
      builder: (context, state) {
        final inComparison = state.contains(programme.id);
        return AppIconButton.floating(
          icon: AppIcons.columns3,
          // The hero's other buttons draw their glyph at 20, as the export
          // does.
          iconSize: AppIconSizes.row,
          selected: inComparison,
          semanticLabel: inComparison
              ? l10n.compareRemove(name, university)
              : l10n.compareAdd(name),
          onPressed: () =>
              unawaited(context.read<CompareButtonCubit>().toggle(programme)),
        );
      },
    );
  }

  void _show(BuildContext context, CompareButtonEffect effect) {
    final l10n = context.l10n;
    switch (effect) {
      case CompareAdded(:final count):
        showAppSnackbar(
          context,
          message: l10n.compareAdded(count),
          tone: AppSnackbarTone.done,
          actionLabel: l10n.compareView,
          onAction: onViewComparison,
        );
      case CompareFull():
        showAppSnackbar(
          context,
          message: l10n.compareFull,
          tone: AppSnackbarTone.neutral,
          actionLabel: l10n.compareView,
          onAction: onViewComparison,
        );
      case CompareRemoved():
        // No frame draws it; the same tone as Saved's removal note.
        showAppSnackbar(
          context,
          message: l10n.compareRemoved,
          tone: AppSnackbarTone.done,
        );
    }
  }
}
