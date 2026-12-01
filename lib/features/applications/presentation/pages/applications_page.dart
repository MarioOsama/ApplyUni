import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applications_list_view.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applications_skeleton.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applications_status_view.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/show_applications_effect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Applications tab for a signed-in student (MA.1, MA.3 – MA.6; spec
/// 007 US1).
///
/// A large "Applications" title with the count (or "Your applications"
/// while there is no list), then the placeholders, the cards, or the empty,
/// error or offline state. A pull reloads from the server from every state
/// but the placeholders; the cards stay if it fails, and a snackbar says
/// why. There is no status anywhere.
///
/// It reads the [ApplicationsCubit] the shell provides and asks it to
/// [ApplicationsCubit.load] once, when the page is first built: the shell
/// builds the page only for a signed-in student, so a student who has just
/// signed in always starts from their own list. It also reads the shell's
/// `ConnectivityCubit`: the offline bar shows while the phone is offline,
/// over the cards too.
class ApplicationsPage extends StatefulWidget {
  /// Creates the page.
  ///
  /// [onExplore] is MA.3's button; [onOpen] gets an application's id when
  /// its card is tapped.
  const ApplicationsPage({
    required this.onExplore,
    required this.onOpen,
    super.key,
  });

  /// Opens Explore.
  final VoidCallback onExplore;

  /// Opens the application with this id.
  final ValueChanged<int> onOpen;

  @override
  State<ApplicationsPage> createState() => _ApplicationsPageState();
}

class _ApplicationsPageState extends State<ApplicationsPage> {
  // Set between a card's tap and the next frame, when the opened screen
  // covers this one: a second tap in the same frame opens nothing.
  bool _opening = false;

  void _open(int id) {
    if (_opening) return;
    _opening = true;
    widget.onOpen(id);
    WidgetsBinding.instance.addPostFrameCallback((_) => _opening = false);
  }

  @override
  void initState() {
    super.initState();
    unawaited(context.read<ApplicationsCubit>().load());
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ApplicationsCubit>();
    return BlocListener<ApplicationsCubit, ApplicationsState>(
      // Each effect shows once, by identity (applications_effect.dart).
      listenWhen: (before, after) =>
          after is ApplicationsLoaded &&
          after.effect != null &&
          !identical(
            before is ApplicationsLoaded ? before.effect : null,
            after.effect,
          ),
      listener: (context, state) {
        if (state case ApplicationsLoaded(effect: final effect?)) {
          showApplicationsEffect(context, effect);
        }
      },
      child: BlocBuilder<ApplicationsCubit, ApplicationsState>(
        builder: (context, state) => Scaffold(
          backgroundColor: AppColors.ghost,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppAppBar.large(
                title: context.l10n.tabApplications,
                subtitle: switch (state) {
                  ApplicationsLoaded(:final items) =>
                    context.l10n.applicationsSentCount(items.length),
                  _ => context.l10n.applicationsSubtitle,
                },
              ),
              _offlineBar(context, state),
              Expanded(
                child: switch (state) {
                  ApplicationsLoading() => const SingleChildScrollView(
                    physics: NeverScrollableScrollPhysics(),
                    child: ApplicationsSkeleton(),
                  ),
                  _ => RefreshIndicator(
                    onRefresh: cubit.refresh,
                    child: _body(state, cubit),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // The phone's own connection, as every tab shows it, over the list too;
  // MA.6 draws the bar with the offline state even once the phone is back
  // online, until Try again loads.
  Widget _offlineBar(BuildContext context, ApplicationsState state) {
    final deviceOffline = context.select<ConnectivityCubit, bool>(
      (cubit) => cubit.state.status == ConnectivityStatus.offline,
    );
    if (!deviceOffline && state is! ApplicationsOffline) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s12,
      ),
      child: deviceOffline
          ? const OfflineBanner()
          : AppBanner.offline(body: context.l10n.offlineBanner),
    );
  }

  Widget _body(ApplicationsState state, ApplicationsCubit cubit) =>
      switch (state) {
        ApplicationsLoaded(:final items, :final labels) => ApplicationsListView(
          items: items,
          labels: labels,
          onOpen: _open,
        ),
        _ => ApplicationsStatusView(
          state: state,
          onExplore: widget.onExplore,
          onRetry: () => unawaited(cubit.load()),
        ),
      };
}
