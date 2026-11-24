import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/pick_universities_list.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/pick_universities_loading.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/pick_universities_state_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Pick universities (AP.3 / AP.4; spec 006 US1): every university offering
/// the selection's programme, up to 5 ticked, and "Done · {n} of 5
/// selected".
///
/// It reads the [PickUniversitiesCubit] and the `ConnectivityCubit` its
/// route provides. Each tick changes the selection at once (the cubit), so
/// back and Done both keep what is ticked; with nothing ticked the
/// selection is gone (US1 #6).
class PickUniversitiesPage extends StatelessWidget {
  /// Creates the page.
  const PickUniversitiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PickUniversitiesCubit, PickUniversitiesState>(
      builder: (context, state) => Scaffold(
        backgroundColor: AppColors.ghost,
        bottomNavigationBar: AppActionBar.navy(
          label: l10n.applyDoneSelected(state.picked.length),
          onPressed: () => _leave(context),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppAppBar.back(
              title: l10n.applyPickTitle,
              onBack: () => _leave(context),
            ),
            const OfflineBanner(),
            Expanded(child: _body(context, state)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, PickUniversitiesState state) {
    final cubit = context.read<PickUniversitiesCubit>();
    return switch (state.status) {
      PickUniversitiesStatus.success => PickUniversitiesList(
        state: state,
        onToggle: cubit.toggle,
        onShowMore: cubit.showMore,
      ),
      PickUniversitiesStatus.loading => PickUniversitiesLoading(
        subject: state.subject,
      ),
      PickUniversitiesStatus.offline => PickUniversitiesStateLayout(
        child: AppOfflineState(
          title: context.l10n.catalogueOfflineTitle,
          body: context.l10n.applyOfferingsOfflineBody,
          onRetry: cubit.retry,
          retryLabel: context.l10n.catalogueTryAgain,
        ),
      ),
      PickUniversitiesStatus.failure => PickUniversitiesStateLayout(
        child: AppErrorState(
          title: context.l10n.applyOfferingsErrorTitle,
          body: context.l10n.applyOfferingsErrorBody,
          onRetry: cubit.retry,
          retryLabel: context.l10n.catalogueTryAgain,
        ),
      ),
    };
  }

  // Done and back: the ticks are already in the selection; with none the
  // selection is cleared. Opened with nothing under it (a link), it leaves
  // to Explore.
  void _leave(BuildContext context) {
    context.read<PickUniversitiesCubit>().done();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.explorePath);
    }
  }
}
