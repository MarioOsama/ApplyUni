import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_add_programme_button.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_needs_more_view.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_table_view.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/comparison_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The comparison (C.1 – C.3, C.6; spec 006 US8): "Only show differences",
/// the table of programmes side by side and the note about fees, or, with
/// fewer than two programmes, the screen asking for another.
///
/// It reads the [CompareCubit] the route provides. The programmes are on
/// screen from the first frame, offline too; the cubit refreshes them in
/// the background and may take one away with a notice (FR-034). A column or
/// a programme's name opens its details (FR-028); there is no Apply here.
///
/// [onOpenSaved] is the app layer's decision whether C.6 offers "Open
/// Saved": it passes one for a signed-in student and null for a guest, so
/// this page reads no session.
class ComparePage extends StatefulWidget {
  /// Creates the page.
  const ComparePage({this.onOpenSaved, super.key});

  /// What "Open Saved" does on C.6, or null to hide that button.
  final VoidCallback? onOpenSaved;

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  // Set between a tap and the next frame, when the opened screen covers
  // this one: a second tap in the same frame opens nothing.
  bool _opening = false;

  void _open(int programmeId) {
    if (_opening) return;
    _opening = true;
    // On the root navigator, over this page: back returns to the
    // comparison.
    unawaited(context.push<void>(AppRoutes.programmeLocation(programmeId)));
    WidgetsBinding.instance.addPostFrameCallback((_) => _opening = false);
  }

  void _toExplore() => context.go(AppRoutes.explorePath);

  // A cold link has nothing below it to go back to.
  void _back() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.explorePath);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<CompareCubit>();
    return BlocListener<CompareCubit, CompareState>(
      listenWhen: (before, after) =>
          after.effect != null && !identical(before.effect, after.effect),
      listener: (context, state) {
        if (state.effect case CompareLeftCatalogue(:final name)) {
          showAppSnackbar(
            context,
            message: l10n.leftCatalogueNotice(ltr(name)),
            tone: AppSnackbarTone.neutral,
          );
        }
      },
      child: BlocBuilder<CompareCubit, CompareState>(
        builder: (context, state) {
          final entries = state.entries;
          return AppScaffold(
            navBar: AppAppBar.modal(
              title: l10n.compareTitle(entries.length),
              onBack: _back,
            ),
            body: state.needsMore
                ? CompareNeedsMoreView(
                    remaining: entries,
                    onExplore: _toExplore,
                    onOpenSaved: widget.onOpenSaved,
                    onOpen: _open,
                    onRemove: (id) => unawaited(cubit.remove(id)),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: AppSpacing.s16),
                      AppSwitchRow(
                        label: l10n.compareOnlyDifferences,
                        value: state.onlyDifferences,
                        onChanged: (on) => cubit.setOnlyDifferences(value: on),
                      ),
                      SizedBox(height: AppSpacing.s12),
                      CompareTableView(
                        programmes: entries,
                        table: ComparisonTable(
                          programmes: [for (final e in entries) e.programme],
                          l10n: l10n,
                          locale: Localizations.localeOf(context),
                          levels: state.levels,
                          onlyDifferences: state.onlyDifferences,
                        ),
                        onOpen: _open,
                        onRemove: (id) => unawaited(cubit.remove(id)),
                      ),
                      SizedBox(height: AppSpacing.s12),
                      // C.3 draws the add box under the table; the note about
                      // fees follows it (Maro, 2026-11-12: it shows with two
                      // programmes too, where C.3 leaves it out).
                      if (entries.length == 2) ...[
                        CompareAddProgrammeButton(onPressed: _toExplore),
                        SizedBox(height: AppSpacing.s12),
                      ],
                      AppBanner.info(body: l10n.compareFeesNote),
                      SizedBox(height: AppSpacing.sectionGap),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
