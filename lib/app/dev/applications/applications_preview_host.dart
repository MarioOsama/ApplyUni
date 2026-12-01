import 'dart:async';

import 'package:apply_uni_app/app/dev/applications/applications_preview_entry.dart';
import 'package:apply_uni_app/app/dev/applications/applications_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/applications/applications_preview_kit.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_trigger.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_dead_end.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_exit.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/applications_page.dart';
import 'package:flutter/material.dart'
    show ScaffoldMessenger, ScaffoldMessengerState;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One Applications screens entry (spec 007, T066): the real Applications
/// tab or application page, in the state [entry] names, over an
/// [ApplicationsPreviewKit].
///
/// The screen runs under a router of the entry's own, wired as
/// `ApplicationsRoutes` and the tab root wire the app's (a card opens the
/// application, "Go to Applications" returns to the list), so its links stay
/// in the entry: back closes it ([CataloguePreviewExit]), and a link out,
/// such as a university or Explore, shows where it would go
/// ([CataloguePreviewDeadEnd]). The entry's stubs are its own: nothing is
/// sent and the app's session never changes.
class ApplicationsPreviewHost extends StatefulWidget {
  /// Creates the host for [entry].
  const ApplicationsPreviewHost({required this.entry, super.key});

  /// The screen and state to show.
  final ApplicationsPreviewEntry entry;

  @override
  State<ApplicationsPreviewHost> createState() =>
      _ApplicationsPreviewHostState();
}

class _ApplicationsPreviewHostState extends State<ApplicationsPreviewHost> {
  static const String _listPath = 'preview';
  static const String _detailsPath = 'applications';

  late final ApplicationsPreviewKit _kit = ApplicationsPreviewKit(
    widget.entry,
  );
  late final ConnectivityCubit _connectivity = _kit.connectivityCubit();
  late final GoRouter _router;
  ScaffoldMessengerState? _messenger;

  ApplicationsPreviewEntry get _entry => widget.entry;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: _entry.screen == ApplicationsPreviewScreen.list
          ? '${AppRoutes.explorePath}/$_listPath'
          : '${AppRoutes.explorePath}/$_detailsPath/${_entry.rawId}',
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => const CataloguePreviewExit(),
          routes: [
            GoRoute(path: _listPath, builder: (_, _) => _list()),
            GoRoute(
              path: '$_detailsPath/:${AppRoutes.applicationIdParam}',
              builder: (_, state) => _details(
                state.pathParameters[AppRoutes.applicationIdParam],
              ),
            ),
          ],
        ),
      ],
      errorBuilder: (_, state) =>
          CataloguePreviewDeadEnd(location: state.uri.toString()),
    );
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
    unawaited(_connectivity.close());
    unawaited(_kit.close());
    super.dispose();
  }

  // The Applications tab, framed as the shell frames it: over the tab bar.
  Widget _list() => BlocProvider<ApplicationsCubit>(
    create: (_) => _kit.applicationsCubit(),
    child: ApplyPreviewTrigger(
      run: _openList,
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          return AppShellScaffold(
            currentIndex: AppTab.applications.index,
            // The other tabs are not part of the preview.
            onTabSelected: (_) {},
            tabs: [
              for (final tab in AppTab.values)
                AppTabItem(icon: tab.icon, label: tab.label(l10n)),
            ],
            child: ApplicationsPage(
              onExplore: () => context.go(AppRoutes.explorePath),
              onOpen: (id) => unawaited(
                context.push<void>(
                  '${AppRoutes.explorePath}/$_detailsPath/$id',
                ),
              ),
            ),
          );
        },
      ),
    ),
  );

  // MA.2 / MA.7, as the app's route builds them: the cubit loads at once
  // with the path's text.
  Widget _details(String? rawId) => BlocProvider<ApplicationDetailsCubit>(
    create: (_) {
      final cubit = _kit.detailsCubit();
      unawaited(cubit.load(rawId));
      return cubit;
    },
    child: Builder(
      builder: (context) => ApplicationDetailsPage(
        // The university's page is not in the preview: the dead end shows
        // where it goes.
        onOpenUniversity: (id) => unawaited(
          context.push<void>(AppRoutes.universityLocation(id)),
        ),
        onGoToApplications: () =>
            context.go('${AppRoutes.explorePath}/$_listPath'),
      ),
    ),
  );

  // What the entry does once the list has loaded: a message shown earlier
  // would be missed by the page.
  Future<void> _openList(BuildContext context) async {
    if (_entry.opening == ApplicationsPreviewOpening.none) return;
    final cubit = context.read<ApplicationsCubit>();
    if (cubit.state is! ApplicationsLoaded) {
      await cubit.stream.firstWhere((state) => state is ApplicationsLoaded);
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    switch (_entry.opening) {
      case ApplicationsPreviewOpening.refreshFails:
        unawaited(cubit.refresh());
      case ApplicationsPreviewOpening.goOffline:
        _kit.connectivity.goOffline();
      case ApplicationsPreviewOpening.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider<ConnectivityCubit>.value(
    value: _connectivity,
    child: Router.withConfig(config: _router),
  );
}
