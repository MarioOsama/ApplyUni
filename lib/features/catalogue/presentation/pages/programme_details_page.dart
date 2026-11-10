import 'dart:async';

import 'package:apply_uni_app/app/router/account_prompt.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/require_account.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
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
/// Apply opens P.6 for a signed-in student. A guest gets G.3, "Sign in to
/// apply" naming the programme and its university (`requireAccount`), with
/// P.6 as where to come back to (FR-026, FR-027). A listed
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

  // True from an Apply tap until the next frame, so a double tap can't open
  // G.3 twice; once it is open, its barrier takes the taps (a signed-in
  // push is guarded by PushOnce).
  bool _applying = false;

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

  Future<void> _apply() async {
    final programme = _cubit.state.programme;
    if (programme == null || _applying) return;
    _applying = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _applying = false);
    final location = AppRoutes.applyLocation(
      programme.id,
      programme.university.id,
    );
    final l10n = context.l10n;
    final university =
        _cubit.state.university?.name ?? programme.university.name;
    final prompt = AccountPrompt(
      title: l10n.applyPromptTitle,
      message: l10n.applyPromptMessage(
        isolate(programme.name),
        isolate(university),
      ),
    );
    if (!await requireAccount(context, returnTo: location, prompt: prompt)) {
      return;
    }
    if (!mounted) return;
    pushOnce(location);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      builder: (context, state) {
        if (state.programme != null &&
            state.status == CatalogueStatus.success) {
          return Scaffold(
            backgroundColor: AppColors.white,
            body: ProgrammeDetailsView(
              state: state,
              onBack: _back,
              onRefresh: _cubit.refresh,
              onUniversity: _openUniversity,
              onSeeEvery: _openEvery,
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
          _ => Scaffold(
            backgroundColor: AppColors.white,
            body: ProgrammeDetailsView.loading(onBack: _back),
          ),
        };
      },
    );
  }

  // Not found, error and offline: the name is unknown, so a plain
  // "Programme" bar.
  Widget _framed(Widget body) => Scaffold(
    backgroundColor: AppColors.ghost,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppAppBar.modal(title: context.l10n.programmeLabel, onBack: _back),
        Expanded(child: body),
      ],
    ),
  );
}
