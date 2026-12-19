import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/pages/application_details_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Applications tab's routes (spec 007 US2, contracts/routing-and-slots.md
/// §1).
///
/// One application's details (MA.2, and MA.7 for an id that is missing or
/// isn't the student's) is a child of the Applications branch's root route
/// (`/applications`), on the root navigator so it covers the tab bar, as the
/// MA.2 frame draws. It is account-only: `accessOf` treats everything outside
/// the tab roots, the auth screens and the catalogue as account-only, so a
/// guest who opens `/applications/25` lands on Sign in and returns here
/// after signing in.
abstract final class ApplicationsRoutes {
  /// The sub-routes of the Applications branch's root route
  /// (`/applications`).
  static List<RouteBase> applicationsChildren() => [
    GoRoute(
      name: AppRoutes.applicationDetails,
      path: ':${AppRoutes.applicationIdParam}',
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      // On the root navigator, outside the shell, so it makes its own
      // cubits: the shell's don't reach it. The cubit loads at once; an id
      // that isn't plain digits reads as not found with no request (§1).
      builder: (_, state) => MultiBlocProvider(
        providers: [
          BlocProvider<ApplicationDetailsCubit>(
            create: (_) {
              final cubit = sl<ApplicationDetailsCubit>();
              unawaited(
                cubit.load(state.pathParameters[AppRoutes.applicationIdParam]),
              );
              return cubit;
            },
          ),
          // For the offline bar, as the other root-navigator screens do.
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        // A Builder, so the callbacks reach the router from below it.
        child: Builder(
          builder: (context) => ApplicationDetailsPage(
            // A university's row opens U.7 over this page; back returns here.
            onOpenUniversity: (id) => unawaited(
              context.push<void>(AppRoutes.universityLocation(id)),
            ),
            onGoToApplications: () => context.go(AppRoutes.applicationsPath),
          ),
        ),
      ),
    ),
  ];
}
