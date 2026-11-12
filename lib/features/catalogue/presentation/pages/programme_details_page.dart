import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_bar.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/push_once.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// A programme's details (P.1, P.10, P.5 and not found; spec 005 US5).
///
/// While the programme loads: P.5's placeholders. With nothing shown and
/// no connection or a failed load: "Programme" in a plain bar over the
/// offline or error state, which a pull or "Try again" reloads. An id the
/// catalogue doesn't have: the not-found state with programme copy.
///
/// Apply runs the `CatalogueSlots`' `onApply` (spec 006); without one it
/// does nothing. The slots also hear once that the programme is on screen
/// (`onProgrammeOpened`). A listed
/// university's header opens U.7; "See every programme" opens P.2 on
/// [levelId], the level this page was opened with (catalogue-routing §1).
///
/// It reads the [ProgrammeDetailsCubit] and the `ConnectivityCubit` its
/// route provides.
class ProgrammeDetailsPage extends StatefulWidget {
  /// Creates the page, opened on [levelId] if any.
  const ProgrammeDetailsPage({this.levelId, super.key});

  /// The level the page was opened with, passed on to P.2 and U.7.
  final int? levelId;

  @override
  State<ProgrammeDetailsPage> createState() => _ProgrammeDetailsPageState();
}

class _ProgrammeDetailsPageState extends State<ProgrammeDetailsPage>
    with PushOnce {
  ProgrammeDetailsCubit get _cubit => context.read<ProgrammeDetailsCubit>();

  // True while the slots' Apply runs.
  bool _applying = false;

  // Whether onProgrammeOpened has been called.
  bool _announced = false;

  // Opened by a link, there may be nothing under it: back then goes to
  // Explore.
  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explorePath);
    }
  }

  void _openUniversity() {
    final university = _cubit.state.university;
    if (university == null) return;
    pushOnce(
      AppRoutes.universityLocation(university.id, levelId: widget.levelId),
    );
  }

  void _openEvery() {
    final programme = _cubit.state.programme;
    if (programme == null) return;
    pushOnce(
      AppRoutes.universityProgrammesLocation(
        programme.university.id,
        levelId: widget.levelId,
      ),
    );
  }

  // What Apply does comes from the slots (spec 006: AP.1 or AP.2); without
  // them it does nothing. The flag stops a double tap starting it twice.
  Future<void> _apply() async {
    final programme = _cubit.state.programme;
    final onApply = CatalogueSlots.maybeOf(context)?.onApply;
    if (programme == null || onApply == null || _applying) return;
    _applying = true;
    try {
      await onApply(context, programme);
    } finally {
      _applying = false;
    }
  }

  // Tells the slots once that the programme is on screen (spec 006: a
  // pending save from F.9 is carried out then).
  void _opened(Programme programme) {
    if (_announced) return;
    _announced = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      CatalogueSlots.maybeOf(
        context,
      )?.onProgrammeOpened?.call(context, programme);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      builder: (context, state) {
        final programme = state.programme;
        if (programme != null && state.status == CatalogueStatus.success) {
          _opened(programme);
          return Scaffold(
            backgroundColor: AppColors.white,
            body: ProgrammeDetailsView(
              state: state,
              onBack: _back,
              onRefresh: _cubit.refresh,
              onUniversity: _openUniversity,
              onSeeEvery: _openEvery,
            ),
            // Outside the body, so floating messages sit above it.
            bottomNavigationBar: ProgrammeDetailsBar(
              programme: programme,
              onApply: () => unawaited(_apply()),
            ),
          );
        }
        return switch (state.status) {
          CatalogueStatus.notFound => _framed(
            const NotFoundView(subject: NotFoundSubject.programme),
          ),
          CatalogueStatus.offline => _framed(
            RefreshIndicator(
              onRefresh: _cubit.refresh,
              child: CatalogueStatusView.offline(
                body: context.l10n.programmeOfflineBody,
                onRetry: () => unawaited(_cubit.retry()),
              ),
            ),
          ),
          CatalogueStatus.failure => _framed(
            RefreshIndicator(
              onRefresh: _cubit.refresh,
              child: CatalogueStatusView.failure(
                failure: state.failure ?? const Failure.unknown(),
                body: context.l10n.programmeLoadErrorBody,
                onRetry: () => unawaited(_cubit.retry()),
              ),
            ),
          ),
          // The view places the overlay above its bar's placeholder.
          _ => Scaffold(
            backgroundColor: AppColors.white,
            body: ProgrammeDetailsView.loading(onBack: _back),
            bottomNavigationBar: const ProgrammeDetailsBar.loading(),
          ),
        };
      },
    );
  }

  // Not found, error and offline: the name is unknown, so a plain
  // "Programme" bar.
  Widget _framed(Widget body) => Scaffold(
    backgroundColor: AppColors.ghost,
    bottomNavigationBar: CatalogueSlots.bottomOverlayOf(context),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppAppBar.modal(title: context.l10n.programmeLabel, onBack: _back),
        Expanded(child: body),
      ],
    ),
  );
}
