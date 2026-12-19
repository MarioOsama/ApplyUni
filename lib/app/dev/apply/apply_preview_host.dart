import 'dart:async';

import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kit.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_openings.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_slots.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_trigger.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_dead_end.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_exit.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/application_sent_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/pick_universities_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/university_details_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One Apply screens entry (spec 006, T079): the real screen, in the state
/// [entry] names, over an [ApplyPreviewKit].
///
/// The screen runs under a router of the entry's own, with the apply
/// flow's own paths, so its links stay in the entry: back closes it
/// ([CataloguePreviewExit]), the flow's next screens open as in the app
/// (Pick universities, the form, Review, Sent), and a link out shows where
/// it would go ([CataloguePreviewDeadEnd]). The entry's session, selection
/// and catalogue are its own: nothing is sent and the app's session never
/// changes.
class ApplyPreviewHost extends StatefulWidget {
  /// Creates the host for [entry].
  const ApplyPreviewHost({required this.entry, super.key});

  /// The screen and state to show.
  final ApplyPreviewEntry entry;

  @override
  State<ApplyPreviewHost> createState() => _ApplyPreviewHostState();
}

class _ApplyPreviewHostState extends State<ApplyPreviewHost> {
  static const String _previewPath = 'preview';

  late final ApplyPreviewKit _kit = ApplyPreviewKit(widget.entry);
  late final ConnectivityCubit _connectivity = _kit.connectivityCubit();
  late final AuthBloc _auth = _kit.authBloc();
  late final SelectionCubit _selection = _kit.selectionCubit();
  late final ApplyStarterCubit _starter = _kit.starterCubit();
  late final GoRouter _router;

  ApplyPreviewEntry get _entry => widget.entry;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: _initialLocation,
      initialExtra: _entry.screen == ApplyPreviewScreen.sent ? _kit.sent : null,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => const CataloguePreviewExit(),
          routes: [
            GoRoute(path: _previewPath, builder: (_, _) => _catalogueScreen()),
            GoRoute(
              path: AppRoutes.pickUniversitiesPath.substring(
                AppRoutes.explorePath.length + 1,
              ),
              builder: (_, _) => _pickScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.applyFormPath,
          builder: (_, _) => _formScreen(),
          routes: [
            GoRoute(
              path: AppRoutes.applyReviewPath.substring(
                AppRoutes.applyFormPath.length + 1,
              ),
              builder: (_, _) => _reviewScreen(),
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.applySentPath,
          builder: (_, state) => ApplicationSentPage(
            sent: switch (state.extra) {
              final SentApplication sent => sent,
              _ => _kit.sent,
            },
            onApplications: () =>
                unawaited(_router.push(AppRoutes.applicationsPath)),
            onExplore: () => _router.go(AppRoutes.explorePath),
          ),
        ),
      ],
      errorBuilder: (_, state) =>
          CataloguePreviewDeadEnd(location: state.uri.toString()),
    );
  }

  @override
  void dispose() {
    _router.dispose();
    unawaited(_starter.close());
    unawaited(_selection.close());
    unawaited(_auth.close());
    unawaited(_connectivity.close());
    super.dispose();
  }

  String get _initialLocation => switch (_entry.screen) {
    ApplyPreviewScreen.programme ||
    ApplyPreviewScreen.university => '${AppRoutes.explorePath}/$_previewPath',
    ApplyPreviewScreen.pick => AppRoutes.pickUniversitiesPath,
    ApplyPreviewScreen.form => AppRoutes.applyFormPath,
    // The form under Review, as the app pushes it.
    ApplyPreviewScreen.review => AppRoutes.applyReviewPath,
    ApplyPreviewScreen.sent => AppRoutes.applySentPath,
  };

  // P.1 or U.7, inside the apply half of the slots.
  Widget _catalogueScreen() {
    final isProgramme = _entry.screen == ApplyPreviewScreen.programme;
    final page = ApplyPreviewTrigger(
      run: (context) => runApplyPreviewOpening(context, _entry),
      child: isProgramme
          ? const ProgrammeDetailsPage()
          : const UniversityDetailsPage(),
    );
    return isProgramme
        ? BlocProvider<ProgrammeDetailsCubit>(
            create: (_) => _kit.programmeCubit(),
            child: ApplyPreviewSlots(child: page),
          )
        : BlocProvider<UniversityDetailsCubit>(
            create: (_) => _kit.universityCubit(),
            child: ApplyPreviewSlots(child: page),
          );
  }

  Widget _pickScreen() => BlocProvider<PickUniversitiesCubit>(
    create: (_) {
      final cubit = _kit.pickCubit();
      unawaited(cubit.load());
      return cubit;
    },
    child: const PickUniversitiesPage(),
  );

  Widget _formScreen() => BlocProvider<ApplyFormCubit>(
    create: (_) {
      final cubit = _kit.formCubit();
      unawaited(cubit.init());
      return cubit;
    },
    child: Builder(
      builder: (context) {
        final page = ApplyFormPage(
          onClose: () => _popOrExplore(context),
          onReview: () =>
              context.push<Set<ApplyField>>(AppRoutes.applyReviewPath),
        );
        return _entry.screen == ApplyPreviewScreen.form
            ? ApplyPreviewTrigger(
                run: (context) => runApplyPreviewOpening(context, _entry),
                child: page,
              )
            : page;
      },
    ),
  );

  Widget _reviewScreen() => BlocProvider<ReviewCubit>(
    create: (_) {
      final cubit = _kit.reviewCubit();
      // Without Send tapped, init is all the app's route does.
      if (_entry.opening != ApplyPreviewOpening.send) unawaited(cubit.init());
      return cubit;
    },
    child: Builder(
      builder: (context) => ApplyPreviewTrigger(
        run: (context) => runApplyPreviewOpening(context, _entry),
        child: ReviewPage(
          onToForm: (rejected) => context.canPop()
              ? context.pop(rejected)
              : context.go(AppRoutes.applyFormPath),
          onEditUniversities: () =>
              unawaited(context.push(AppRoutes.pickUniversitiesPath)),
          onSent: (sent) => context.go(AppRoutes.applySentPath, extra: sent),
          onSelectionGone: () => context.go(AppRoutes.explorePath),
          // The route is not in the preview: the dead end shows where it goes.
          onOpenDocuments: () => context.push<void>(AppRoutes.documentsPath),
        ),
      ),
    ),
  );

  void _popOrExplore(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explorePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>.value(value: _connectivity),
        BlocProvider<AuthBloc>.value(value: _auth),
        BlocProvider<SelectionCubit>.value(value: _selection),
        BlocProvider<ApplyStarterCubit>.value(value: _starter),
      ],
      child: Router.withConfig(config: _router),
    );
  }
}
