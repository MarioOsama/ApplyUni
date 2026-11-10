import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_state_layout.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_tile_grid.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/push_once.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// All fields (U.17; spec 005 FR-041), opened from Explore's "See all".
///
/// No Claude Design frame draws it; Maro approved one drawn from the
/// tokens on 2026-11-09, for review with the other drawn frames. U.2's
/// white header holds back, "Browse by field" and the level chips. Under
/// it: the offline banner while the phone is offline, then the
/// placeholders, Explore's offline or error state, an empty catalogue, or
/// the count line ("40 fields · 2,565 programmes", following the level:
/// FR-012) over every field in Explore's tile grid. A pull anywhere
/// reloads from the server; what was on screen stays if that fails.
///
/// It opens on Explore's level, and every way out closes with the chosen
/// level, so Explore shows it (FR-014): back and the app bar's back pop
/// with it, behind a `PopScope`. A field opens U.2 on this level, and the
/// level U.2 closes with shows here.
///
/// It reads the [ExploreCubit] its route provides (the overview comes
/// from the session cache Explore filled), and the shell's
/// `ConnectivityCubit`.
class AllFieldsPage extends StatefulWidget {
  /// Creates All fields.
  const AllFieldsPage({super.key});

  @override
  State<AllFieldsPage> createState() => _AllFieldsPageState();
}

class _AllFieldsPageState extends State<AllFieldsPage> with PushOnce {
  final _refresh = GlobalKey<RefreshIndicatorState>();

  // Pops with the level shown; system back comes here through PopScope.
  void _close() =>
      context.pop<int?>(context.read<ExploreCubit>().state.levelId);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ExploreCubit>();
    return BlocBuilder<ExploreCubit, ExploreState>(
      builder: (context, state) {
        final levels = state.overview?.levels ?? const [];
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
                  title: l10n.exploreBrowseByField,
                  onBack: _close,
                  bottomFullWidth: true,
                  bottom: levels.isEmpty
                      ? null
                      : LevelChipRow(
                          levels: levels,
                          selectedId: state.levelId,
                          onChanged: cubit.selectLevel,
                          inHeader: true,
                        ),
                ),
                CatalogueBanners(refreshFailure: state.refreshFailure),
                Expanded(
                  child: RefreshIndicator(
                    key: _refresh,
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

  Widget _body(BuildContext context, ExploreState state) {
    final l10n = context.l10n;
    final cubit = context.read<ExploreCubit>();
    final overview = state.overview;
    return switch (state.status) {
      CatalogueStatus.success when overview != null =>
        overview.fields.isEmpty
            ? CatalogueStateLayout(
                child: AppEmptyState(
                  icon: AppIcons.bookOpen,
                  title: l10n.allFieldsEmptyTitle,
                  body: l10n.universitiesEmptyBody,
                  primaryLabel: l10n.universitiesEmptyRefresh,
                  // The same reload as a pull, with its indicator.
                  onPrimary: () => unawaited(_refresh.currentState?.show()),
                ),
              )
            : _content(context, state, overview),
      // Explore's U.9 copy: the same catalogue, the same reasons.
      CatalogueStatus.offline => CatalogueStatusView.offline(
        title: l10n.exploreLoadErrorTitle,
        body: l10n.exploreLoadErrorBody,
        onRetry: cubit.load,
      ),
      CatalogueStatus.failure => CatalogueStatusView.failure(
        failure: state.failure ?? const Failure.unknown(),
        title: l10n.exploreLoadErrorTitle,
        body: l10n.exploreLoadErrorBody,
        onRetry: cubit.load,
      ),
      _ => const CatalogueStatusView.loading(skeleton: CatalogueSkeleton()),
    };
  }

  Widget _content(
    BuildContext context,
    ExploreState state,
    ExploreOverview overview,
  ) {
    final l10n = context.l10n;
    final cubit = context.read<ExploreCubit>();
    final programmes = overview.programmeCountFor(state.levelId);
    return ListView(
      // A short list still takes the pull.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s18,
        bottom: AppSpacing.sectionGap,
      ),
      children: [
        Text(
          l10n.allFieldsSummary(
            l10n.fieldsCount(overview.fields.length),
            l10n.programmeCount(
              programmes,
              CatalogueText.formatCount(programmes),
            ),
          ),
          style: context.appText.label.copyWith(
            color: AppColors.raspberryDeep,
          ),
        ),
        SizedBox(height: AppSpacing.s12),
        FieldTileGrid(
          fields: overview.fields,
          // U.2 closes with its level, which this screen then shows
          // (FR-014).
          onField: (id) => pushOnceForResult<int>(
            AppRoutes.fieldLocation(id, levelId: state.levelId),
            cubit.applyReturnedLevel,
          ),
        ),
      ],
    );
  }
}
