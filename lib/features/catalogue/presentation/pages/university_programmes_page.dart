import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_state_layout.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/level_chip_row.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/push_once.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_programmes_list.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_programmes_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Every programme at a university (P.2, P.3, P.7–P.9; spec 005 US4 #5–#7).
///
/// The white header: back, the university's logo, "Programmes" over its
/// name and programme count, then the level chips. Under it: the offline
/// or failed-pull banner, then P.7's placeholders, the list, P.3 when the
/// chosen level has none, or P.8 / P.9. The next page loads once the list
/// is within a screen of its end, with no "load more" button.
///
/// It reads the [UniversityProgrammesBloc] and the `ConnectivityCubit` its
/// route provides.
class UniversityProgrammesPage extends StatefulWidget {
  /// Creates the page.
  const UniversityProgrammesPage({super.key});

  @override
  State<UniversityProgrammesPage> createState() =>
      _UniversityProgrammesPageState();
}

class _UniversityProgrammesPageState extends State<UniversityProgrammesPage>
    with PushOnce {
  final _scroll = ScrollController();

  UniversityProgrammesBloc get _bloc =>
      context.read<UniversityProgrammesBloc>();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_checkEnd);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Within a screen of the end, with more to come and none loading or
  // failed: ask for the next page. It runs on each scroll, after each page
  // lands (a list still too short to scroll), and when layout corrects the
  // list's length: the programmes are one card, so until the end is laid
  // out the list only estimates how far it goes.
  void _checkEnd() {
    final state = _bloc.state;
    if (!state.hasMore || state.nextPageStatus != NextPageStatus.idle) return;
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.extentAfter < position.viewportDimension) {
      _bloc.add(const UniversityProgrammesEvent.nextPageRequested());
    }
  }

  Future<void> _reload() {
    final done = Completer<void>();
    _bloc.add(UniversityProgrammesEvent.refreshed(done: done));
    return done.future;
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explorePath);
    }
  }

  void _level(int? id) => _bloc.add(UniversityProgrammesEvent.levelChanged(id));

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UniversityProgrammesBloc, UniversityProgrammesState>(
      listenWhen: (previous, current) =>
          previous.items.length != current.items.length ||
          previous.lastPage != current.lastPage,
      listener: (_, _) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkEnd();
      }),
      builder: (context, state) => Scaffold(
        backgroundColor: AppColors.ghost,
        bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context, state),
            CatalogueBanners(refreshFailure: state.refreshFailure),
            Expanded(
              child: state.status == CatalogueStatus.notFound
                  ? const NotFoundView(subject: NotFoundSubject.university)
                  : RefreshIndicator(
                      onRefresh: _reload,
                      child: _body(context, state),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, UniversityProgrammesState state) {
    final l10n = context.l10n;
    final university = state.university;
    final count = university?.programmeCount;
    return AppAppBar.back(
      title: l10n.programmesLabel,
      onBack: _back,
      // The university's own total, as drawn: it doesn't follow the chips
      // (Maro, 2026-11-08).
      subtitle: university == null
          ? null
          : [
              isolate(university.name),
              if (count != null)
                l10n.programmeCount(count, CatalogueText.formatCount(count)),
            ].join(' · '),
      logo: university == null
          ? null
          : AppLogoTile.bar(
              image: CatalogueImages.of(university.logoUrl),
              semanticLabel: CatalogueImages.logoLabel(
                context,
                university.logoUrl,
                university.name,
              ),
            ),
      bottomFullWidth: true,
      bottom: state.levels.isEmpty || university == null
          ? null
          : LevelChipRow(
              levels: state.levels,
              selectedId: state.levelId,
              onChanged: _level,
              inHeader: true,
            ),
    );
  }

  Widget _body(BuildContext context, UniversityProgrammesState state) {
    final l10n = context.l10n;
    final level = _levelName(context, state);
    void retry() => _bloc.add(const UniversityProgrammesEvent.retried());
    return switch (state.status) {
      CatalogueStatus.success || CatalogueStatus.empty
          when state.items.isNotEmpty || state.levelId == null =>
        NotificationListener<ScrollMetricsNotification>(
          // It comes during layout: check once the frame is done.
          onNotification: (_) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _checkEnd();
            });
            return false;
          },
          child: UniversityProgrammesList(
            controller: _scroll,
            countLine: level == null
                ? l10n.programmeCount(
                    state.total,
                    CatalogueText.formatCount(state.total),
                  )
                : l10n.programmesAtLevelCount(state.total, isolate(level)),
            items: state.items,
            nextPageStatus: state.nextPageStatus,
            onProgramme: (id) => pushOnce(
              AppRoutes.programmeLocation(id, levelId: state.levelId),
            ),
            onRetryNextPage: () => _bloc.add(
              const UniversityProgrammesEvent.nextPageRequested(retry: true),
            ),
          ),
        ),
      // P.3: none at the chosen level. No counsellor button in 005.
      CatalogueStatus.success || CatalogueStatus.empty => CatalogueStateLayout(
        child: AppEmptyState(
          icon: AppIcons.graduationCap,
          title: l10n.programmesNoneAtLevelTitle(isolate(level ?? '')),
          body: l10n.programmesNoneAtLevelBody(isolate(level ?? '')),
          primaryLabel: l10n.programmesShowAll,
          onPrimary: () => _level(null),
        ),
      ),
      CatalogueStatus.offline => CatalogueStatusView.offline(
        body: l10n.programmesOfflineBody,
        onRetry: retry,
      ),
      CatalogueStatus.failure => CatalogueStatusView.failure(
        failure: state.failure ?? const Failure.unknown(),
        body: l10n.programmesLoadErrorBody,
        onRetry: retry,
      ),
      _ => CatalogueStatusView.loading(
        skeleton: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.screenMargin,
            end: AppSpacing.screenMargin,
            top: AppSpacing.s16,
          ),
          children: const [UniversityProgrammesSkeleton()],
        ),
      ),
    };
  }

  // The chosen level's name in the app's language; before the levels
  // load, the name its programmes carry. Null for every level.
  String? _levelName(BuildContext context, UniversityProgrammesState state) {
    final levelId = state.levelId;
    if (levelId == null) return null;
    final locale = Localizations.localeOf(context);
    for (final level in state.levels) {
      if (level.id == levelId) return CatalogueText.levelName(level, locale);
    }
    for (final programme in state.items) {
      if (programme.level.id == levelId) return programme.level.name;
    }
    return '';
  }
}
