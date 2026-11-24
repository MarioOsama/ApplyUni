import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_exit.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_repository.dart';
import 'package:apply_uni_app/app/dev/compare/compare_preview_kit.dart';
import 'package:apply_uni_app/app/dev/saved/saved_preview_kit.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_compare_screen.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_dead_end.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_programme_screen.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_saved_screen.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One Saved or Compare preview entry (spec 006, T079): the real screens
/// of Saved, P.1 and the comparison, in the state [scenario] sets up, over
/// a Saved list, a comparison and a catalogue of the entry's own.
///
/// The screens run under a router of the entry's own, so their links stay
/// in the entry: a row or a column opens P.1, "Compare" opens the
/// comparison, back closes the entry ([CataloguePreviewExit]), and a link
/// out shows where it would go ([PreviewDeadEnd]). Nothing is sent, the
/// student's own Saved list and comparison are never read, and the app's
/// session never changes: who the student is comes from the scenario.
class PreviewHost extends StatefulWidget {
  /// Creates the host for [scenario].
  const PreviewHost({required this.scenario, super.key});

  /// What to show and how the stub server answers.
  final PreviewScenario scenario;

  @override
  State<PreviewHost> createState() => _PreviewHostState();
}

class _PreviewHostState extends State<PreviewHost> {
  static const String _homePath = 'preview';

  late final SavedPreviewKit _saved = SavedPreviewKit(widget.scenario);
  late final ComparePreviewKit _compare = ComparePreviewKit(widget.scenario);
  late final ConnectivityCubit _connectivity = ConnectivityCubit(
    watchConnectivity: WatchConnectivityUseCase(
      PreviewCatalogueConnectivity(
        widget.scenario.deviceOffline
            ? ConnectivityStatus.offline
            : ConnectivityStatus.online,
      ),
    ),
  );
  late final ComparePicksCubit _picks = _compare.picksCubit();
  late final GoRouter _router;
  ScaffoldMessengerState? _messenger;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: '${AppRoutes.explorePath}/$_homePath',
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => const CataloguePreviewExit(),
          routes: [
            GoRoute(path: _homePath, builder: (_, _) => _home()),
            GoRoute(
              path: 'programme/:id',
              builder: (_, state) => PreviewProgrammeScreen(
                saved: _saved,
                compare: _compare,
                scenario: widget.scenario,
                programmeId:
                    int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
                action: PreviewAction.none,
              ),
            ),
            GoRoute(
              path: 'compare',
              builder: (_, _) => PreviewCompareScreen(
                compare: _compare,
                signedIn: widget.scenario.signedIn,
                action: PreviewAction.none,
              ),
            ),
          ],
        ),
      ],
      errorBuilder: (_, state) =>
          PreviewDeadEnd(location: state.uri.toString()),
    );
  }

  Widget _home() {
    final scenario = widget.scenario;
    return switch (scenario.home) {
      PreviewHome.saved => PreviewSavedScreen(
        saved: _saved,
        scenario: scenario,
      ),
      PreviewHome.programme => PreviewProgrammeScreen(
        saved: _saved,
        compare: _compare,
        scenario: scenario,
        programmeId: scenario.programmeId,
        action: scenario.action,
      ),
      PreviewHome.compare => PreviewCompareScreen(
        compare: _compare,
        signedIn: scenario.signedIn,
        action: scenario.action,
      ),
    };
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    // The app's messenger outlives the entry; its note should not.
    final messenger = _messenger;
    if (messenger != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (messenger.mounted) messenger.clearSnackBars();
      });
    }
    _router.dispose();
    _connectivity.close().ignore();
    _picks.close().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<ConnectivityCubit>.value(value: _connectivity),
      BlocProvider<ComparePicksCubit>.value(value: _picks),
    ],
    child: Router.withConfig(config: _router),
  );
}
