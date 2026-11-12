import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_list_view.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_pick_list.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_skeleton.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_status_view.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/show_saved_effect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Saved tab for a signed-in student (F.1, F.3 – F.6; spec 006 US7), and
/// F.2's pick mode (US8).
///
/// A large "Saved" title with the count (or "Your saved programmes" while
/// there is no list), then the placeholders, the list, or the empty, error
/// or offline state. A pull reloads from the server from every state but
/// the placeholders; what is on screen stays if it fails. Removing a
/// programme, Undo and the failures show as snackbars through the root
/// messenger.
///
/// F.1's Compare button (two or more saved) turns the page into pick mode:
/// "{n} of {total} selected" and Cancel in the header, and checkbox rows.
/// System back leaves pick mode before it leaves the tab.
///
/// F.2's "Compare {n} programmes" button is not here: F.2 draws no tab bar,
/// so the shell hides it and hosts the `SavedCompareBar` in its place, over
/// the same cubit. The page keeps no bottom bar, so the shell's bottom bar
/// (tabs or Compare) alone owns the inset and a snackbar floats above it.
///
/// It reads the [SavedCubit] the shell provides, and the shell's
/// `ConnectivityCubit`: the offline bar shows while the phone is offline,
/// over the list too (spec Edge Cases).
class SavedPage extends StatefulWidget {
  /// Creates the page.
  const SavedPage({super.key});

  @override
  State<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends State<SavedPage> {
  // Set between a row's tap and the next frame, when the opened screen
  // covers this one: a second tap in the same frame opens nothing.
  bool _opening = false;

  void _open(int programmeId) {
    if (_opening) return;
    _opening = true;
    // On the root navigator, over the tabs: back returns to Saved.
    unawaited(context.push<void>(AppRoutes.programmeLocation(programmeId)));
    WidgetsBinding.instance.addPostFrameCallback((_) => _opening = false);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SavedCubit>();
    return BlocListener<SavedCubit, SavedListState>(
      listenWhen: (before, after) =>
          after.effect != null && !identical(before.effect, after.effect),
      listener: (context, state) {
        if (state.effect case final effect?) showSavedEffect(context, effect);
      },
      child: BlocBuilder<SavedCubit, SavedListState>(
        builder: (context, state) => PopScope<Object?>(
          // Back leaves pick mode first; the shell sees it at the tab root
          // only once nothing is being picked.
          canPop: !state.picking,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cubit.cancelPicking();
          },
          child: Scaffold(
            backgroundColor: AppColors.ghost,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(context, state),
                _offlineBar(context, state),
                Expanded(
                  child: state.status == SavedListStatus.loading
                      ? const SingleChildScrollView(
                          physics: NeverScrollableScrollPhysics(),
                          child: SavedSkeleton(),
                        )
                      : RefreshIndicator(
                          onRefresh: cubit.refresh,
                          child: _body(context, state),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // F.1's title and count; in pick mode F.2's "{n} of {total} selected"
  // and Cancel, which waits while the hand-off runs.
  Widget _header(BuildContext context, SavedListState state) {
    final l10n = context.l10n;
    final total = state.programmes.length;
    if (state.picking) {
      return AppAppBar.large(
        title: l10n.savedTitle,
        subtitle: l10n.savedSelectedCount(state.picked.length, total),
        actionLabel: l10n.savedCancel,
        onAction: state.comparing
            ? null
            : context.read<SavedCubit>().cancelPicking,
      );
    }
    return AppAppBar.large(
      title: l10n.savedTitle,
      subtitle: state.status == SavedListStatus.loaded
          ? l10n.savedCount(total)
          : l10n.savedSubtitle,
    );
  }

  // The phone's own connection, as every tab shows it; over the list too.
  Widget _offlineBar(BuildContext context, SavedListState state) {
    final deviceOffline = context.select<ConnectivityCubit, bool>(
      (cubit) => cubit.state.status == ConnectivityStatus.offline,
    );
    if (!deviceOffline && state.status != SavedListStatus.offline) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s12,
      ),
      // F.6 draws the bar with the offline state even once the phone is
      // back online, until Try again loads.
      child: deviceOffline
          ? const OfflineBanner()
          : AppBanner.offline(body: context.l10n.offlineBanner),
    );
  }

  Widget _body(BuildContext context, SavedListState state) {
    final cubit = context.read<SavedCubit>();
    if (state.status != SavedListStatus.loaded) {
      return SavedStatusView(
        status: state.status,
        onExplore: () => context.go(AppRoutes.explorePath),
        onRetry: () => unawaited(cubit.retry()),
      );
    }
    if (state.picking) {
      return SavedPickList(
        programmes: state.programmes,
        picked: state.picked,
        limit: SavedCubit.maxPicks,
        enabled: !state.comparing,
        onToggle: cubit.togglePick,
      );
    }
    return SavedListView(
      programmes: state.programmes,
      pending: state.pending,
      onOpen: _open,
      onRemove: (id) => unawaited(cubit.remove(id)),
      onCompare: cubit.startPicking,
    );
  }
}
