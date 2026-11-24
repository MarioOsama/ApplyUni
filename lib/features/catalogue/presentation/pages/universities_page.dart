import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_state_layout.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/push_once.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/universities_list_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Universities list and its search (U.4–U.6, U.8, U.9, U.11; spec 005
/// US1, US2).
///
/// The white header stays put: back, "Universities" and the count, then
/// the search field. Under it: the offline banner while the phone is
/// offline, then the placeholders, the offline or error state, the empty
/// catalogue (U.11), the list, the search results (U.5) or no match (U.6).
/// A pull anywhere reloads from the server (US1 #6, #7); what was on screen
/// stays if that fails, and the search stays applied.
///
/// The text, the results and the scroll survive opening a university and
/// coming back: the bloc lives with the route, and this page with it.
///
/// It reads the [UniversitiesBloc] its route provides, and the shell's
/// `ConnectivityCubit`.
class UniversitiesPage extends StatefulWidget {
  /// Creates the list. [levelId] is the level it was opened with, passed
  /// on to a university (catalogue-routing §1). With [focus] the search
  /// field takes the focus once, as when opened from Explore's entry.
  const UniversitiesPage({this.levelId, this.focus = false, super.key});

  /// The level chosen on Explore, or null.
  final int? levelId;

  /// Whether the search field starts focused.
  final bool focus;

  @override
  State<UniversitiesPage> createState() => _UniversitiesPageState();
}

class _UniversitiesPageState extends State<UniversitiesPage> with PushOnce {
  final _refresh = GlobalKey<RefreshIndicatorState>();
  late final TextEditingController _search = TextEditingController(
    text: context.read<UniversitiesBloc>().state.query,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  // An emptied field (backspace or the ×) shows everyone at once; any
  // other text waits for the debounce in the bloc.
  void _onSearch(String text) => context.read<UniversitiesBloc>().add(
    text.trim().isEmpty
        ? const UniversitiesEvent.cleared()
        : UniversitiesEvent.queryChanged(text),
  );

  // U.6's "Clear search": the field empties too.
  void _clearSearch() {
    _search.clear();
    context.read<UniversitiesBloc>().add(const UniversitiesEvent.cleared());
  }

  Future<void> _reload() {
    final done = Completer<void>();
    context.read<UniversitiesBloc>().add(
      UniversitiesEvent.refreshed(done: done),
    );
    return done.future;
  }

  void _retry() =>
      context.read<UniversitiesBloc>().add(const UniversitiesEvent.started());

  // Opened by a link, there may be nothing under it: back then goes to
  // Explore, the list's parent.
  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explorePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<UniversitiesBloc, UniversitiesState>(
      builder: (context, state) {
        final loaded =
            state.status == CatalogueStatus.success ||
            state.status == CatalogueStatus.empty;
        return Scaffold(
          backgroundColor: AppColors.ghost,
          bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppAppBar.back(
                title: l10n.universitiesTitle,
                onBack: _back,
                trailing: loaded
                    ? CatalogueText.formatCount(state.all.length)
                    : null,
                bottom: AppSearchField(
                  hint: l10n.universitySearchHint,
                  controller: _search,
                  autofocus: widget.focus,
                  clearLabel: l10n.searchClear,
                  onChanged: _onSearch,
                ),
              ),
              CatalogueBanners(refreshFailure: state.refreshFailure),
              Expanded(
                child: RefreshIndicator(
                  key: _refresh,
                  onRefresh: _reload,
                  child: _body(context, state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, UniversitiesState state) {
    final l10n = context.l10n;
    final searching = state.query.trim().isNotEmpty;
    return switch (state.status) {
      CatalogueStatus.success when state.matches.isNotEmpty =>
        UniversitiesListView(
          universities: state.matches,
          others: state.others,
          // The text keeps its own direction inside the sentence (Maro,
          // 2026-11-08).
          searchLine: searching
              ? l10n.searchResultCount(
                  state.matches.length,
                  isolate(state.query.trim()),
                )
              : null,
          onUniversity: (id) => pushOnce(
            AppRoutes.universityLocation(id, levelId: widget.levelId),
          ),
        ),
      // U.6: nothing matches the text.
      CatalogueStatus.success when searching => CatalogueStateLayout(
        child: AppEmptyState(
          icon: AppIcons.searchX,
          title: l10n.searchNoResultsTitle(isolate(state.query.trim())),
          body: l10n.searchNoResultsBody,
          primaryLabel: l10n.searchClear,
          onPrimary: _clearSearch,
          // Explore holds the field tiles (Maro, 2026-11-08).
          secondaryLabel: l10n.exploreBrowseByField,
          onSecondary: () => context.go(AppRoutes.explorePath),
        ),
      ),
      CatalogueStatus.success || CatalogueStatus.empty => CatalogueStateLayout(
        child: AppEmptyState(
          icon: AppIcons.building2,
          title: l10n.universitiesEmptyTitle,
          body: l10n.universitiesEmptyBody,
          primaryLabel: l10n.universitiesEmptyRefresh,
          // The same reload as a pull, with its indicator.
          onPrimary: () => unawaited(_refresh.currentState?.show()),
        ),
      ),
      // U.4 has no error frame: it follows U.9, one copy for both.
      CatalogueStatus.offline => CatalogueStatusView.offline(
        title: l10n.universitiesLoadErrorTitle,
        body: l10n.exploreLoadErrorBody,
        onRetry: _retry,
      ),
      CatalogueStatus.failure => CatalogueStatusView.failure(
        failure: state.failure ?? const Failure.unknown(),
        title: l10n.universitiesLoadErrorTitle,
        body: l10n.exploreLoadErrorBody,
        onRetry: _retry,
      ),
      _ => const CatalogueStatusView.loading(skeleton: CatalogueSkeleton()),
    };
  }
}
