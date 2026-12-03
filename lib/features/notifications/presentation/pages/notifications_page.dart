import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_list.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_skeleton.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_status_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The student's notifications (N.2, N.4, N.10 – N.12; spec 008 US1).
///
/// A back bar titled "Notifications", then, by view: the placeholders while
/// it loads, the rows in "New" and "Earlier", or the empty, error and
/// offline states. A pull reloads from the server from every view but the
/// placeholders; the rows stay if it fails. The offline view carries the
/// "You're offline" bar above it, as N.12 draws.
///
/// It reads the [NotificationsListCubit] the route provides, already
/// opened. The rows are on White, the status views on Ghost, as the frames
/// draw them; the rows run edge to edge, so the page is not an
/// `AppScaffold`, whose body is inset.
class NotificationsPage extends StatelessWidget {
  /// Creates the page.
  ///
  /// [onBack] is the bar's back; [onExplore] is N.4's button. [now] is the
  /// clock the rows' times are worked out from, so a test can fix it.
  const NotificationsPage({
    required this.onBack,
    required this.onExplore,
    this.now = DateTime.now,
    super.key,
  });

  /// Leaves the page: pops, or opens Explore when there is nothing below.
  final VoidCallback onBack;

  /// Opens Explore.
  final VoidCallback onExplore;

  /// The current time, for the rows' ages.
  final DateTime Function() now;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsListCubit>();
    return BlocBuilder<NotificationsListCubit, NotificationsListState>(
      builder: (context, state) {
        final onRows =
            state.view == NotificationsListView.content ||
            state.view == NotificationsListView.loading;
        return Scaffold(
          backgroundColor: onRows ? AppColors.white : AppColors.ghost,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppAppBar.modal(
                title: context.l10n.notificationsLabel,
                onBack: onBack,
              ),
              if (state.view == NotificationsListView.offline)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: AppSpacing.screenMargin,
                    end: AppSpacing.screenMargin,
                    top: AppSpacing.s12,
                  ),
                  child: AppBanner.offline(body: context.l10n.offlineBanner),
                ),
              Expanded(
                // Keeps the last row clear of the home indicator; the bar
                // above owns the top inset.
                child: SafeArea(
                  top: false,
                  child: switch (state.view) {
                    NotificationsListView.loading =>
                      const SingleChildScrollView(
                        physics: NeverScrollableScrollPhysics(),
                        child: NotificationsSkeleton(),
                      ),
                    _ => RefreshIndicator(
                      onRefresh: cubit.refresh,
                      child: _body(state, cubit),
                    ),
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _body(NotificationsListState state, NotificationsListCubit cubit) =>
      switch (state.view) {
        NotificationsListView.content => NotificationsList(
          newItems: state.newItems,
          earlierItems: state.earlierItems,
          now: now,
        ),
        _ => NotificationsStatusView(
          view: state.view,
          onExplore: onExplore,
          onRetry: () => unawaited(cubit.open()),
        ),
      };
}
