import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/apply_placeholder_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Apply placeholder (P.6; spec 005 FR-022, research R10), until spec
/// 007 builds the application form at this same location.
///
/// It shows the programme the student chose, read through the same
/// `ProgrammeDetailsCubit` as P.1: from the session cache when P.1 was
/// just open, loaded when P.6 is opened by its location alone. The card
/// names the programme's own university; the location's `university` is
/// for spec 007 and never overrides it. Not found, error and offline show
/// as on P.1, under the "Apply" bar.
///
/// "Back to programme" and the bar's back return to P.1: a pop, or a `go`
/// to [programmeId]'s P.1 when P.6 is the first page.
class ApplyPlaceholderPage extends StatelessWidget {
  /// Creates the page for programme [programmeId] (null: an id that isn't
  /// a number).
  const ApplyPlaceholderPage({required this.programmeId, super.key});

  /// The programme id from the location.
  final int? programmeId;

  void _back(BuildContext context) {
    final programmeId = this.programmeId;
    if (context.canPop()) {
      context.pop();
    } else if (programmeId != null) {
      context.go(AppRoutes.programmeLocation(programmeId));
    } else {
      context.go(AppRoutes.explorePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProgrammeDetailsCubit, ProgrammeDetailsState>(
      builder: (context, state) {
        final cubit = context.read<ProgrammeDetailsCubit>();
        final programme = state.programme;
        final Widget body;
        if (programme != null && state.status == CatalogueStatus.success) {
          body = ApplyPlaceholderView(
            programme: programme,
            university: state.university,
            levels: state.levels,
            onBackToProgramme: () => _back(context),
          );
        } else {
          body = switch (state.status) {
            CatalogueStatus.notFound => const NotFoundView(
              subject: NotFoundSubject.programme,
            ),
            CatalogueStatus.offline => CatalogueStatusView.offline(
              body: context.l10n.programmeOfflineBody,
              onRetry: () => unawaited(cubit.retry()),
            ),
            CatalogueStatus.failure => CatalogueStatusView.failure(
              failure: state.failure ?? const Failure.unknown(),
              body: context.l10n.programmeLoadErrorBody,
              onRetry: () => unawaited(cubit.retry()),
            ),
            _ => const CatalogueStatusView.loading(
              skeleton: AppSkeletonCard(rows: 1),
            ),
          };
        }
        return Scaffold(
          backgroundColor: AppColors.ghost,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppAppBar.modal(
                title: context.l10n.applyTitle,
                onBack: () => _back(context),
              ),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}
