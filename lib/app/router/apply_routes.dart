import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The apply flow's routes (spec 006, contracts/routing-and-slots.md §1).
///
/// Pick universities sits under `/explore`, so guests may open it (rule 3
/// of `accessOf`), on the root navigator so it covers the tab bar. It
/// needs a selection: opened without one (a cold link, or one cleared
/// since) it goes to Explore.
abstract final class ApplyRoutes {
  /// The sub-routes of the Explore branch's root route (`/explore`).
  static List<RouteBase> exploreChildren() => [
    GoRoute(
      path: AppRoutes.pickUniversitiesPath.substring(
        AppRoutes.explorePath.length + 1,
      ),
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      redirect: (_, _) => sl<WatchSelectionUseCase>().current == null
          ? AppRoutes.explorePath
          : null,
      // Its own ConnectivityCubit for the offline banner, as the other
      // root-navigator catalogue screens have.
      builder: (_, _) => MultiBlocProvider(
        providers: [
          BlocProvider<PickUniversitiesCubit>(
            create: (_) {
              final cubit = sl<PickUniversitiesCubit>();
              unawaited(cubit.load());
              return cubit;
            },
          ),
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        child: const PickUniversitiesPage(),
      ),
    ),
  ];
}
