import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/catalogue_slot_builders.dart';
import 'package:apply_uni_app/app/router/notifications_guest_page.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/all_fields_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/field_results_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_programmes_page.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/pages/notifications_page.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The catalogue's routes (spec 005, contracts/catalogue-routing.md §1).
///
/// The field results stay in the Explore branch, so the tab bar shows; every
/// other catalogue screen covers it on the root navigator, as the frames
/// draw. Their access comes from `accessOf`: guests may open all of them
/// (§2; P.6, the one account-only screen, went with spec 006). U.4, U.7,
/// P.2 and P.1 sit inside `CatalogueSlotBuilders.wrap` (spec 006,
/// routing-and-slots §2).
/// The comparison (spec 006 US8) is one more root-navigator route here, open
/// to guests; it is not wrapped in the slots.
abstract final class CatalogueRoutes {
  /// Explore (U.1), the Explore branch's root, with its [ExploreCubit].
  ///
  /// The cubit is created here, the getIt call site (CLAUDE.md §4), and
  /// starts loading at once. The branch keeps the page alive while other
  /// tabs show, so the cubit lives as long as the shell. [devEntry] builds
  /// the dev build's "Dev tools" entry; prod passes null.
  static Widget explorePage({WidgetBuilder? devEntry}) =>
      BlocProvider<ExploreCubit>(
        create: (_) {
          final cubit = sl<ExploreCubit>();
          unawaited(cubit.load());
          return cubit;
        },
        // Inside the slot that gives the bell its unread count (spec 008).
        child: CatalogueSlotBuilders.wrapExplore(
          ExplorePage(devEntry: devEntry),
        ),
      );

  /// The sub-routes of the Explore branch's root route (`/explore`).
  static List<RouteBase> exploreChildren() => [
    GoRoute(
      name: AppRoutes.exploreFields,
      path: _relativeToExplore(AppRoutes.exploreFieldsPath),
      // In the Explore branch, under the shell's ConnectivityCubit. Its own
      // ExploreCubit reads the overview Explore has cached, starting on
      // the level Explore passed (FR-041).
      builder: (_, state) => BlocProvider<ExploreCubit>(
        create: (_) {
          final cubit = sl<ExploreCubit>();
          unawaited(cubit.load(levelId: _level(state)));
          return cubit;
        },
        child: const AllFieldsPage(),
      ),
    ),
    GoRoute(
      name: AppRoutes.exploreField,
      path: _relativeToExplore(AppRoutes.exploreFieldPath),
      // In the Explore branch, under the shell's ConnectivityCubit. The
      // cubit loads at once; a path id that isn't a positive integer reads
      // as no field, which gives way to Explore (§1, Ids).
      builder: (_, state) => BlocProvider<FieldResultsCubit>(
        create: (_) {
          final cubit = sl<FieldResultsCubit>();
          unawaited(
            cubit.load(_id(state, AppRoutes.fieldIdParam) ?? 0, _level(state)),
          );
          return cubit;
        },
        child: const FieldResultsPage(),
      ),
    ),
    GoRoute(
      name: AppRoutes.universities,
      path: _relativeToExplore(AppRoutes.universitiesPath),
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      // On the root navigator, outside the shell: it needs its own
      // ConnectivityCubit for the offline banner, as the auth routes do.
      builder: (_, state) => MultiBlocProvider(
        providers: [
          BlocProvider<UniversitiesBloc>(
            create: (_) =>
                sl<UniversitiesBloc>()..add(const UniversitiesEvent.started()),
          ),
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        child: CatalogueSlotBuilders.wrap(
          UniversitiesPage(
            levelId: _level(state),
            focus: state.uri.queryParameters[AppRoutes.focusQuery] == '1',
          ),
        ),
      ),
    ),
    GoRoute(
      name: AppRoutes.university,
      path: _relativeToExplore(AppRoutes.universityPath),
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      // On the root navigator too, with its own ConnectivityCubit. The
      // cubit loads at once; an id that isn't a positive integer reads as
      // none, which shows U.10 (§1, Ids).
      builder: (_, state) => MultiBlocProvider(
        providers: [
          BlocProvider<UniversityDetailsCubit>(
            create: (_) {
              final cubit = sl<UniversityDetailsCubit>();
              unawaited(
                cubit.load(
                  _id(state, AppRoutes.universityIdParam),
                  _level(state),
                ),
              );
              return cubit;
            },
          ),
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        child: CatalogueSlotBuilders.wrap(const UniversityDetailsPage()),
      ),
      routes: [
        GoRoute(
          name: AppRoutes.universityProgrammes,
          path: _relativeTo(
            AppRoutes.universityPath,
            AppRoutes.universityProgrammesPath,
          ),
          parentNavigatorKey: AppRouter.rootNavigatorKey,
          builder: (_, state) => MultiBlocProvider(
            providers: [
              BlocProvider<UniversityProgrammesBloc>(
                create: (_) => sl<UniversityProgrammesBloc>()
                  ..add(
                    UniversityProgrammesEvent.started(
                      universityId: _id(state, AppRoutes.universityIdParam),
                      levelId: _level(state),
                    ),
                  ),
              ),
              BlocProvider<ConnectivityCubit>(
                create: (_) => sl<ConnectivityCubit>(),
              ),
            ],
            child: CatalogueSlotBuilders.wrap(
              const UniversityProgrammesPage(),
            ),
          ),
        ),
      ],
    ),
    GoRoute(
      name: AppRoutes.programme,
      path: _relativeToExplore(AppRoutes.programmePath),
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      // P.1: the cubit loads at once; an id that isn't a positive integer
      // reads as none, which shows not found (§1, Ids).
      builder: (_, state) => MultiBlocProvider(
        providers: [
          BlocProvider<ProgrammeDetailsCubit>(
            create: (_) {
              final cubit = sl<ProgrammeDetailsCubit>();
              unawaited(cubit.load(_id(state, AppRoutes.programmeIdParam)));
              return cubit;
            },
          ),
          // The heart's cubit (spec 006 US7) is lazy: only a signed-in
          // student's heart and pending save read it. A guest's page never
          // makes it, so nothing of a guest's asks `Wishlist`, which answers
          // 401 without a session.
          BlocProvider<HeartCubit>(
            create: (_) {
              final cubit = sl<HeartCubit>(
                param1: _id(state, AppRoutes.programmeIdParam) ?? 0,
              );
              unawaited(cubit.init());
              return cubit;
            },
          ),
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        child: CatalogueSlotBuilders.wrap(
          ProgrammeDetailsPage(levelId: _level(state)),
        ),
      ),
    ),
    GoRoute(
      path: _relativeToExplore(AppRoutes.comparePath),
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      // The comparison (spec 006 US8, routing-and-slots §1): on the root
      // navigator, over the tabs, open to guests. The cubit shows the
      // stored programmes at once and refreshes them in the background.
      builder: (_, _) => BlocProvider<CompareCubit>(
        create: (_) {
          final cubit = sl<CompareCubit>();
          unawaited(cubit.refresh());
          return cubit;
        },
        // C.6's "Open Saved" is for signed-in students only: the app layer
        // decides it from the session, as the heart does, and the page
        // reads no session.
        child: BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (before, after) => before.isSignedIn != after.isSignedIn,
          builder: (context, auth) => ComparePage(
            onOpenSaved: auth.isSignedIn
                ? () => context.go(AppRoutes.savedPath)
                : null,
          ),
        ),
      ),
    ),
  ];

  /// The top-level routes: notifications, on the root navigator (the
  /// student's list when signed in, G.6 for a guest).
  static List<RouteBase> rootRoutes() => [
    GoRoute(
      name: AppRoutes.notifications,
      path: AppRoutes.notificationsPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, state) => _notifications(AppRoutes.highlightOf(state)),
    ),
  ];

  // Follows the session, so a student who signs out on the page lands on G.6
  // and a guest who signs in lands on their list. The cubit is created here,
  // the getIt call site (CLAUDE.md §4), and reads the list at once; it is
  // closed when the student signs out, as the provider leaves the tree.
  static Widget _notifications(int? highlight) =>
      BlocBuilder<AuthBloc, AuthState>(
        buildWhen: (before, after) => before.isSignedIn != after.isSignedIn,
        builder: (context, auth) {
          if (!auth.isSignedIn) return const NotificationsGuestPage();
          final router = GoRouter.of(context);
          return BlocProvider<NotificationsListCubit>(
            create: (_) {
              final cubit = sl<NotificationsListCubit>();
              unawaited(cubit.open(highlight: highlight));
              return cubit;
            },
            child: NotificationsPage(
              onBack: () => _leaveNotifications(router),
              onExplore: () => router.go(AppRoutes.explorePath),
              // A status notification opens its application (spec 009
              // FR-059); back returns to the list.
              onOpenApplication: (id) => unawaited(
                router.push<void>(AppRoutes.applicationDetailsPath(id)),
              ),
            ),
          );
        },
      );

  // Back pops, or opens Explore when the page is the first one (a cold
  // start at this location).
  static void _leaveNotifications(GoRouter router) {
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.explorePath);
    }
  }

  static String _relativeToExplore(String path) =>
      _relativeTo(AppRoutes.explorePath, path);

  static String _relativeTo(String parent, String path) {
    assert(path.startsWith('$parent/'), '$path is not under $parent');
    return path.substring(parent.length + 1);
  }

  // A path id that isn't a positive integer is null: the page then shows
  // its not-found state instead of the app's not-found page (§1, Ids).
  static int? _id(GoRouterState state, String param) =>
      _positiveInt(state.pathParameters[param]);

  // An unknown or hidden level reads as no level; the page decides that
  // against the levels it knows, so only the shape is checked here.
  static int? _level(GoRouterState state) =>
      _positiveInt(state.uri.queryParameters[AppRoutes.levelQuery]);

  static int? _positiveInt(String? raw) {
    final value = raw == null ? null : int.tryParse(raw);
    return value != null && value > 0 ? value : null;
  }
}
