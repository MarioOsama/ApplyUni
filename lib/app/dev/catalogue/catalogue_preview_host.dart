import 'dart:async';

import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_dead_end.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_entry.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_exit.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_kit.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_sheet.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/explore_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/field_results_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/universities_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/all_fields_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/apply_placeholder_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/field_results_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/universities_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_programmes_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One Catalogue screens entry (spec 005, T074): the real page, in the
/// state [entry] names, over a [CataloguePreviewKit].
///
/// The page runs under a router of the entry's own, so its links stay in
/// the entry: back closes it ([CataloguePreviewExit]), and a link out
/// shows where it would go ([CataloguePreviewDeadEnd]). Nothing is sent
/// and the app's session never changes.
class CataloguePreviewHost extends StatefulWidget {
  /// Creates the host for [entry].
  const CataloguePreviewHost({required this.entry, super.key});

  /// The screen and state to show.
  final CataloguePreviewEntry entry;

  @override
  State<CataloguePreviewHost> createState() => _CataloguePreviewHostState();
}

class _CataloguePreviewHostState extends State<CataloguePreviewHost> {
  static const String _screenPath = 'preview';

  late final CataloguePreviewKit _kit = CataloguePreviewKit(widget.entry);
  late final ConnectivityCubit _connectivity = _kit.connectivityCubit();
  late final BlocBase<Object?> _bloc = _kit.screenBloc();
  AuthBloc? _guest;
  late final GoRouter _router;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    if (widget.entry.sheet == PreviewSheet.account) {
      _guest = _kit.guestAuthBloc();
    }
    _router = GoRouter(
      initialLocation: '${AppRoutes.explorePath}/$_screenPath',
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => const CataloguePreviewExit(),
          routes: [
            GoRoute(path: _screenPath, builder: (_, _) => _screen()),
          ],
        ),
      ],
      errorBuilder: (_, state) =>
          CataloguePreviewDeadEnd(location: state.uri.toString()),
    );
    unawaited(_prepare());
  }

  @override
  void dispose() {
    _router.dispose();
    unawaited(_bloc.close());
    unawaited(_connectivity.close());
    unawaited(_guest?.close());
    super.dispose();
  }

  /// U.5 and U.6 open with their search typed: the list's field takes the
  /// bloc's query when it is built, so the search runs first. P.3 opens
  /// with its level picked once P.2 has loaded.
  Future<void> _prepare() async {
    final query = widget.entry.query;
    final picked = widget.entry.pickedLevelId;
    final bloc = _bloc;
    if (query != null && bloc is UniversitiesBloc) {
      await bloc.stream.firstWhere(
        (state) => state.status != CatalogueStatus.loading,
      );
      bloc.add(UniversitiesEvent.queryChanged(query));
      await bloc.stream.firstWhere((state) => state.query == query);
    }
    if (picked != null && bloc is UniversityProgrammesBloc) {
      await bloc.stream.firstWhere(
        (state) => state.status != CatalogueStatus.loading,
      );
      bloc.add(UniversityProgrammesEvent.levelChanged(picked));
      await bloc.stream.firstWhere(
        (state) =>
            state.levelId == picked && state.status != CatalogueStatus.loading,
      );
    }
    if (mounted) setState(() => _ready = true);
  }

  Widget _screen() {
    final bloc = _bloc;
    final entry = widget.entry;
    return switch (bloc) {
      ExploreCubit() => BlocProvider.value(
        value: bloc,
        child: entry.screen == PreviewScreen.fields
            ? const AllFieldsPage()
            : const ExplorePage(),
      ),
      FieldResultsCubit() => BlocProvider.value(
        value: bloc,
        child: const FieldResultsPage(),
      ),
      UniversitiesBloc() => BlocProvider.value(
        value: bloc,
        child: const UniversitiesPage(),
      ),
      UniversityDetailsCubit() => BlocProvider.value(
        value: bloc,
        child: entry.sheet == PreviewSheet.level
            ? CataloguePreviewSheet.level(
                cubit: bloc,
                child: const UniversityDetailsPage(),
              )
            : const UniversityDetailsPage(),
      ),
      UniversityProgrammesBloc() => BlocProvider.value(
        value: bloc,
        child: const UniversityProgrammesPage(),
      ),
      ProgrammeDetailsCubit() => BlocProvider.value(
        value: bloc,
        child: switch (entry.sheet) {
          _ when entry.screen == PreviewScreen.apply => ApplyPlaceholderPage(
            programmeId: entry.id,
          ),
          PreviewSheet.account => CataloguePreviewSheet.account(
            cubit: bloc,
            child: const ProgrammeDetailsPage(),
          ),
          _ => const ProgrammeDetailsPage(),
        },
      ),
      _ => throw StateError('No page for ${bloc.runtimeType}'),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const ColoredBox(color: AppColors.white);
    final guest = _guest;
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>.value(value: _connectivity),
        if (guest != null) BlocProvider<AuthBloc>.value(value: guest),
      ],
      child: Router.withConfig(config: _router),
    );
  }
}
