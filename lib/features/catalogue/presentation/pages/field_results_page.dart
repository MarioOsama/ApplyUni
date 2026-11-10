import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_state_layout.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_results_list.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/push_once.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// A field's results (U.2, U.3, U.8, U.12, U.13; spec 005 US3).
///
/// The white header holds back, the field's name and the level chips.
/// Under it: the offline banner while the phone is offline, then the
/// placeholders, the offline or error state, no results (U.3) or the
/// universities. A pull anywhere reloads from the server; what was on
/// screen stays if that fails. "Ask a counsellor" isn't shown (Contact Us
/// is spec 011).
///
/// Every way out closes with the chosen level, so Explore shows it
/// (FR-014): back, the app bar's back and "Keep {level}, change field"
/// all pop with it, behind a `PopScope` (catalogue-routing §1). A field
/// that isn't in the catalogue gives way to Explore.
///
/// It reads the [FieldResultsCubit] its route provides, and the shell's
/// `ConnectivityCubit`.
class FieldResultsPage extends StatefulWidget {
  /// Creates the field results.
  const FieldResultsPage({super.key});

  @override
  State<FieldResultsPage> createState() => _FieldResultsPageState();
}

class _FieldResultsPageState extends State<FieldResultsPage> with PushOnce {
  // Pops with the level shown; system back comes here through PopScope.
  void _close() =>
      context.pop<int?>(context.read<FieldResultsCubit>().state.levelId);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FieldResultsCubit>();
    return BlocConsumer<FieldResultsCubit, FieldResultsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == CatalogueStatus.notFound,
      // Fields aren't link targets: an unknown one goes back to Explore.
      listener: (context, _) => context.go(AppRoutes.explorePath),
      builder: (context, state) {
        final field = state.field;
        return PopScope<Object?>(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _close();
          },
          child: Scaffold(
            backgroundColor: AppColors.ghost,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppAppBar.back(
                  // The catalogue's English name in both languages.
                  title: field == null ? '' : isolate(field.displayName),
                  onBack: _close,
                  bottomFullWidth: true,
                  bottom: state.levels.isEmpty
                      ? null
                      : LevelChipRow(
                          levels: state.levels,
                          selectedId: state.levelId,
                          onChanged: (id) => unawaited(cubit.selectLevel(id)),
                          inHeader: true,
                        ),
                ),
                CatalogueBanners(refreshFailure: state.refreshFailure),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: cubit.refresh,
                    child: _body(context, state),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, FieldResultsState state) {
    final l10n = context.l10n;
    final cubit = context.read<FieldResultsCubit>();
    final results = state.results;
    final levelName = _levelName(context, state);
    final fieldName = isolate(state.field?.displayName ?? '');
    return switch (state.status) {
      CatalogueStatus.success when results != null => FieldResultsList(
        results: results,
        levelName: levelName,
        expanded: state.expanded,
        onUniversity: (id) => pushOnce(
          AppRoutes.universityLocation(id, levelId: state.levelId),
        ),
        onProgramme: (id) => pushOnce(
          AppRoutes.programmeLocation(id, levelId: state.levelId),
        ),
        onExpand: cubit.expand,
      ),
      // U.3: nothing at the chosen level.
      CatalogueStatus.empty when levelName != null => CatalogueStateLayout(
        child: AppEmptyState(
          icon: AppIcons.searchX,
          title: l10n.fieldNoResultsTitle(isolate(levelName)),
          body: l10n.fieldNoResultsBody,
          primaryLabel: l10n.fieldShowAll(fieldName),
          onPrimary: () => unawaited(cubit.selectLevel(null)),
          secondaryLabel: l10n.fieldKeepLevel(isolate(levelName)),
          onSecondary: _close,
        ),
      ),
      // No programmes at any level (data-model §5; no frame).
      CatalogueStatus.empty => CatalogueStateLayout(
        child: AppEmptyState(
          icon: AppIcons.searchX,
          title: l10n.fieldEmptyTitle(fieldName),
          body: l10n.fieldEmptyBody,
          primaryLabel: l10n.fieldChangeField,
          onPrimary: _close,
        ),
      ),
      CatalogueStatus.offline => CatalogueStatusView.offline(
        body: l10n.fieldOfflineBody,
        onRetry: () => unawaited(cubit.retry()),
      ),
      CatalogueStatus.failure => CatalogueStatusView.failure(
        failure: state.failure ?? const Failure.unknown(),
        body: l10n.fieldLoadErrorBody,
        onRetry: () => unawaited(cubit.retry()),
      ),
      // Explore takes over (the listener above).
      CatalogueStatus.notFound => const SizedBox.shrink(),
      _ => const CatalogueStatusView.loading(skeleton: CatalogueSkeleton()),
    };
  }

  static String? _levelName(BuildContext context, FieldResultsState state) {
    final locale = Localizations.localeOf(context);
    for (final level in state.levels) {
      if (level.id == state.levelId) {
        return CatalogueText.levelName(level, locale);
      }
    }
    return null;
  }
}
