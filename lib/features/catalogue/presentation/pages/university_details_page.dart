import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/push_once.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_details_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// A university's details (U.7, U.10, U.14–U.16; spec 005 US4).
///
/// The header shows as soon as the cached catalogue has the university;
/// the programmes section loads under it on its own (U.7, US4 #1). With
/// nothing known yet: U.14's placeholders under the hero. With nothing
/// known and no connection or a failed load: "University" in a plain bar
/// over U.16's offline or U.15's error state, which a pull or "Try again"
/// reloads. An id the catalogue doesn't have: U.10.
///
/// A programme opens on the section's level; "See every programme" opens
/// P.2 on it too (catalogue-routing §1).
///
/// It reads the [UniversityDetailsCubit] and the `ConnectivityCubit` its
/// route provides.
class UniversityDetailsPage extends StatefulWidget {
  /// Creates the page.
  const UniversityDetailsPage({super.key});

  @override
  State<UniversityDetailsPage> createState() => _UniversityDetailsPageState();
}

class _UniversityDetailsPageState extends State<UniversityDetailsPage>
    with PushOnce {
  UniversityDetailsCubit get _cubit => context.read<UniversityDetailsCubit>();

  // Opened by a link, there may be nothing under it: back then goes to
  // Explore.
  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explorePath);
    }
  }

  void _openProgramme(int id) => pushOnce(
    AppRoutes.programmeLocation(id, levelId: _cubit.state.section.levelId),
  );

  void _openEvery() {
    final university = _cubit.state.university;
    if (university == null) return;
    pushOnce(
      AppRoutes.universityProgrammesLocation(
        university.id,
        levelId: _cubit.state.section.levelId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UniversityDetailsCubit, UniversityDetailsState>(
      builder: (context, state) {
        if (state.university != null) {
          return Scaffold(
            backgroundColor: AppColors.white,
            bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
            body: UniversityDetailsView(
              state: state,
              onBack: _back,
              onRefresh: _cubit.refresh,
              onLevel: (id) => unawaited(_cubit.selectLevel(id)),
              onProgramme: _openProgramme,
              onSeeEvery: _openEvery,
              onRetrySection: () => unawaited(_cubit.retry()),
            ),
          );
        }
        return switch (state.status) {
          CatalogueStatus.notFound => _framed(
            const NotFoundView(subject: NotFoundSubject.university),
          ),
          CatalogueStatus.offline => _framed(
            RefreshIndicator(
              onRefresh: _cubit.refresh,
              child: CatalogueStatusView.offline(
                body: context.l10n.universityOfflineBody,
                onRetry: () => unawaited(_cubit.retry()),
              ),
            ),
          ),
          CatalogueStatus.failure => _framed(
            RefreshIndicator(
              onRefresh: _cubit.refresh,
              child: CatalogueStatusView.failure(
                failure: state.failure ?? const Failure.unknown(),
                body: context.l10n.universityLoadErrorBody,
                onRetry: () => unawaited(_cubit.retry()),
              ),
            ),
          ),
          _ => Scaffold(
            backgroundColor: AppColors.white,
            bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
            body: UniversityDetailsView.loading(onBack: _back),
          ),
        };
      },
    );
  }

  // U.10, U.15, U.16: the name is unknown, so a plain "University" bar.
  Widget _framed(Widget body) => Scaffold(
    backgroundColor: AppColors.ghost,
    bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppAppBar.modal(title: context.l10n.universityLabel, onBack: _back),
        Expanded(child: body),
      ],
    ),
  );
}
