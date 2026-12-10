import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/notifications/domain/entities/notification_target.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_list.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/notifications_off_banner.dart';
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
/// While the phone doesn't let the app show notifications, N.7's banner shows
/// above the rows (and above the empty state), with "Turn on". The page asks
/// the cubit to read the setting again when the app returns from the
/// background, so coming back from Settings shows or hides it (FR-020).
///
/// An unread row can be tapped: it turns read at once, and if the server
/// refuses or the phone is offline it goes back and a note with Retry shows
/// (N.13), once.
///
/// It reads the [NotificationsListCubit] the route provides, already
/// opened. The rows are on White, the status views on Ghost, as the frames
/// draw them; the rows run edge to edge, so the page is not an
/// `AppScaffold`, whose body is inset.
class NotificationsPage extends StatefulWidget {
  /// Creates the page.
  ///
  /// [onBack] is the bar's back; [onExplore] is N.4's button. [now] is the
  /// clock the rows' times are worked out from, so a test can fix it.
  const NotificationsPage({
    required this.onBack,
    required this.onExplore,
    required this.onOpenApplication,
    this.now = DateTime.now,
    super.key,
  });

  /// Leaves the page: pops, or opens Explore when there is nothing below.
  final VoidCallback onBack;

  /// Opens Explore.
  final VoidCallback onExplore;

  /// Opens the details of an application (spec 007's AL.2), pushed over the
  /// list: a tap on a status notification (spec 009 FR-059, PROVISIONAL).
  final ValueChanged<int> onOpenApplication;

  /// The current time, for the rows' ages.
  final DateTime Function() now;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // The N.13 note this page showed, while it is on screen. The note floats on
  // the root messenger, so it would outlive the page with a Retry that does
  // nothing; the page closes its own note, never another page's.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _note;

  // Returning from Settings (or from the background) re-reads the permission.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(
        context.read<NotificationsListCubit>().refreshPermission(),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _note?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<NotificationsListCubit>();
    return BlocListener<NotificationsListCubit, NotificationsListState>(
      // The note is one-shot: it shows when the cubit sets it, and the cubit
      // clears it so a rebuild never shows it twice.
      listenWhen: (previous, current) =>
          previous.message != current.message &&
          current.message is! NotificationsMessageNone,
      listener: _showMessage,
      child: BlocBuilder<NotificationsListCubit, NotificationsListState>(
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
                  onBack: widget.onBack,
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
                // N.7: only where a list shows, the rows or the empty state.
                if (state.notificationsOff &&
                    (state.view == NotificationsListView.content ||
                        state.view == NotificationsListView.empty))
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: AppSpacing.screenMargin,
                      end: AppSpacing.screenMargin,
                      top: AppSpacing.s12,
                      bottom: AppSpacing.s8,
                    ),
                    child: NotificationsOffBanner(
                      onTurnOn: () => unawaited(cubit.turnOn()),
                    ),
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
      ),
    );
  }

  // N.13: the note with Retry. The cubit already rolled the row back; the
  // note is cleared right away so it cannot show again.
  void _showMessage(BuildContext context, NotificationsListState state) {
    final cubit = context.read<NotificationsListCubit>();
    final l10n = context.l10n;
    final (text, id) = switch (state.message) {
      NotificationsMarkReadFailed(:final id) => (
        l10n.notificationsMarkReadFailed,
        id,
      ),
      NotificationsMarkReadOffline(:final id) => (
        l10n.notificationsMarkReadOffline,
        id,
      ),
      NotificationsMessageNone() => (null, 0),
    };
    if (text == null) return;
    final note = showAppSnackbar(
      context,
      message: text,
      tone: AppSnackbarTone.failed,
      actionLabel: l10n.notificationsMarkReadRetry,
      onAction: () => unawaited(cubit.retry(id)),
    );
    _note = note;
    // `closed` completes once the note is gone, however it went (timeout,
    // Retry, another page's note), so only a note still showing is closed.
    unawaited(
      note.closed.then((_) {
        if (_note == note) _note = null;
      }),
    );
    cubit.messageShown();
  }

  // 008's mark-read first (it shows the read look at once; the request goes on
  // in the background), then, for a status notification, the application's
  // details. PROVISIONAL (spec 009 R16).
  void _onTapRow(
    NotificationsListCubit cubit,
    NotificationsListState state,
    int id,
  ) {
    unawaited(cubit.tapRow(id));
    final target = state.targetOf(id);
    if (target is ApplicationStatusTarget) widget.onOpenApplication(target.id);
  }

  Widget _body(NotificationsListState state, NotificationsListCubit cubit) =>
      switch (state.view) {
        NotificationsListView.content => NotificationsList(
          newItems: state.newItems,
          earlierItems: state.earlierItems,
          readDuringVisit: state.readDuringVisit,
          highlightId: state.highlightId,
          onTap: (id) => _onTapRow(cubit, state, id),
          now: widget.now,
        ),
        _ => NotificationsStatusView(
          view: state.view,
          onExplore: widget.onExplore,
          onRetry: () => unawaited(cubit.tryAgain()),
        ),
      };
}
