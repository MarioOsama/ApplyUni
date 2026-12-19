import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/language_switch.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/explore_overview.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/explore_header.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/field_grid.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/push_once.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/universities_carousel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Explore, the first tab (U.1, U.8, U.9; spec 005 US1, US3).
///
/// The header scrolls with the content, as the frame's page does. Under
/// it: the offline banner while the phone is offline, then the
/// placeholders, the offline or error state, or the content: the level
/// chips, "Browse by field" and the universities, in the spec's order
/// (Maro, 2026-11-08: the fields, then the carousel; 2026-11-09: the
/// first 6 fields, with "See all" opening every field on U.17). A pull
/// anywhere reloads from the server (US1 #7); what was on screen stays if
/// that fails (spec Edge Cases).
///
/// It reads the [ExploreCubit] its route provides, and the shell's
/// `ConnectivityCubit`.
class ExplorePage extends StatefulWidget {
  /// Creates Explore. [devEntry] builds the dev build's "Dev tools" entry
  /// at the end of the scroll; prod passes null (RT §5).
  const ExplorePage({this.devEntry, super.key});

  /// Builds the "Dev tools" entry, or null for none.
  final WidgetBuilder? devEntry;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> with PushOnce {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ExploreCubit>();
    final devEntry = widget.devEntry;
    final prompts = CatalogueSlots.explorePromptsOf(context);
    return BlocBuilder<ExploreCubit, ExploreState>(
      builder: (context, state) => Scaffold(
        backgroundColor: AppColors.ghost,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Outside the scroll view, so scrolling never builds or drops it
            // (spec 008 N.6). It draws nothing and takes no touch.
            if (prompts != null)
              Positioned(width: 0, height: 0, child: prompts),
            RefreshIndicator(
              onRefresh: cubit.refresh,
              // Below the status bar, where the header starts its content.
              edgeOffset: MediaQuery.paddingOf(context).top,
              child: CustomScrollView(
                // A short page still takes the pull.
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    // The bell's count comes from the app layer (spec 008 US3);
                    // without it, or for a guest, there is no badge.
                    child: CatalogueSlots.bellBadgeOf(
                      context,
                      (count) => ExploreHeader(
                        unreadCount: count,
                        // EN ↔ AR for anyone (US10). The page and its cubit are
                        // kept, so the level and the loaded content stay.
                        onLanguage: () => LanguageSwitch.toggle(context),
                        // G.6 for a guest, the list signed in, over the tabs
                        // (US8).
                        onBell: () => pushOnce(AppRoutes.notificationsPath),
                        search: AppSearchField(
                          hint: l10n.universitySearchHint,
                          // The entry opens the list with its field focused
                          // (US2).
                          onTap: () => pushOnce(
                            AppRoutes.universitiesLocation(
                              focus: true,
                              levelId: state.levelId,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: CatalogueBanners(
                      refreshFailure: state.refreshFailure,
                    ),
                  ),
                  SliverToBoxAdapter(child: _body(context, state)),
                  if (devEntry != null)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: AppSpacing.screenMargin,
                          end: AppSpacing.screenMargin,
                          bottom: AppSpacing.sectionGap,
                        ),
                        child: devEntry(context),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // U.1 top to bottom: the level chips, "Browse by field", the
  // universities (spec 005 US1, US3). A part with nothing in it is left
  // out, with its gap.
  List<Widget> _sections(
    BuildContext context,
    ExploreState state,
    ExploreOverview overview,
  ) {
    final cubit = context.read<ExploreCubit>();
    final sections = <Widget>[
      if (overview.levels.isNotEmpty)
        LevelChipRow(
          levels: overview.levels,
          selectedId: state.levelId,
          onChanged: cubit.selectLevel,
        ),
      if (overview.fields.isNotEmpty)
        FieldGrid(
          fields: overview.fields,
          // U.2 and U.17 close with their level, which Explore then shows
          // (FR-014).
          onField: (id) => pushOnceForResult<int>(
            AppRoutes.fieldLocation(id, levelId: state.levelId),
            cubit.applyReturnedLevel,
          ),
          onSeeAll: () => pushOnceForResult<int>(
            AppRoutes.fieldsLocation(levelId: state.levelId),
            cubit.applyReturnedLevel,
          ),
        ),
      if (overview.universities.isNotEmpty)
        UniversitiesCarousel(
          universities: overview.universities,
          onSeeAll: () => pushOnce(
            AppRoutes.universitiesLocation(levelId: state.levelId),
          ),
          onUniversity: (id) => pushOnce(
            AppRoutes.universityLocation(id, levelId: state.levelId),
          ),
        ),
    ];
    return [
      for (final (i, section) in sections.indexed) ...[
        if (i > 0)
          SizedBox(
            height: section is UniversitiesCarousel
                ? AppSpacing.s20
                : AppSpacing.s22,
          ),
        section,
      ],
    ];
  }

  Widget _body(BuildContext context, ExploreState state) {
    final l10n = context.l10n;
    final cubit = context.read<ExploreCubit>();
    final overview = state.overview;
    return switch (state.status) {
      CatalogueStatus.success when overview != null => Padding(
        padding: EdgeInsetsDirectional.only(
          top: AppSpacing.s18,
          bottom: AppSpacing.sectionGap,
        ),
        // The chips and the carousel run to the screen edges and inset
        // themselves.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _sections(context, state, overview),
        ),
      ),
      // U.9 has one copy for both: the catalogue may be busy, or the phone
      // offline (FR-036: nothing about saved items).
      CatalogueStatus.offline => CatalogueStatusView.offline(
        title: l10n.exploreLoadErrorTitle,
        body: l10n.exploreLoadErrorBody,
        onRetry: cubit.load,
        embedded: true,
      ),
      CatalogueStatus.failure => CatalogueStatusView.failure(
        failure: state.failure ?? const Failure.unknown(),
        title: l10n.exploreLoadErrorTitle,
        body: l10n.exploreLoadErrorBody,
        onRetry: cubit.load,
        embedded: true,
      ),
      _ => const CatalogueStatusView.loading(skeleton: CatalogueSkeleton()),
    };
  }
}
