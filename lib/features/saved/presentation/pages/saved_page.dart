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
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_skeleton.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_status_view.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/show_saved_effect.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Saved tab for a signed-in student (F.1, F.3 – F.6; spec 006 US7).
///
/// A large "Saved" title with the count (or "Your saved programmes" while
/// there is no list), then the placeholders, the list, or the empty, error
/// or offline state. A pull reloads from the server from every state but
/// the placeholders; what is on screen stays if it fails. Removing a
/// programme, Undo and the failures show as snackbars through the root
/// messenger.
///
/// It reads the [SavedCubit] the tab provides, and the shell's
/// `ConnectivityCubit`: the offline bar shows while the phone is offline,
/// over the list too (spec Edge Cases).
class SavedPage extends StatefulWidget {
  /// Creates the page. [onCompare] starts picking programmes to compare
  /// (F.2); with none, F.1's Compare button shows disabled.
  const SavedPage({this.onCompare, super.key});

  /// What the Compare button does, or null while F.2 isn't wired.
  final VoidCallback? onCompare;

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
    final l10n = context.l10n;
    final cubit = context.read<SavedCubit>();
    // The phone's own connection, as every tab shows it.
    final deviceOffline = context.select<ConnectivityCubit, bool>(
      (cubit) => cubit.state.status == ConnectivityStatus.offline,
    );
    return BlocListener<SavedCubit, SavedListState>(
      listenWhen: (before, after) =>
          after.effect != null && !identical(before.effect, after.effect),
      listener: (context, state) {
        if (state.effect case final effect?) showSavedEffect(context, effect);
      },
      child: BlocBuilder<SavedCubit, SavedListState>(
        builder: (context, state) {
          final listed = state.status == SavedListStatus.loaded;
          return Scaffold(
            backgroundColor: AppColors.ghost,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppAppBar.large(
                  title: l10n.savedTitle,
                  subtitle: listed
                      ? l10n.savedCount(state.programmes.length)
                      : l10n.savedSubtitle,
                ),
                if (deviceOffline || state.status == SavedListStatus.offline)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSpacing.screenMargin,
                      end: AppSpacing.screenMargin,
                      top: AppSpacing.s12,
                    ),
                    // F.6 draws the bar with the offline state even once the
                    // phone is back online, until Try again loads.
                    child: deviceOffline
                        ? const OfflineBanner()
                        : AppBanner.offline(body: l10n.offlineBanner),
                  ),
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
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context, SavedListState state) {
    final cubit = context.read<SavedCubit>();
    return switch (state.status) {
      SavedListStatus.loaded => SavedListView(
        programmes: state.programmes,
        pending: state.pending,
        onOpen: _open,
        onRemove: (id) => unawaited(cubit.remove(id)),
        onCompare: widget.onCompare,
      ),
      _ => SavedStatusView(
        status: state.status,
        onExplore: () => context.go(AppRoutes.explorePath),
        onRetry: () => unawaited(cubit.retry()),
      ),
    };
  }
}
