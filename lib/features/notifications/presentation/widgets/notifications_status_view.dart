import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/notifications_list_state.dart';
import 'package:flutter/widgets.dart';

/// N.4, N.11 and N.12: the Notifications screen when there is nothing to
/// list, as the frames draw them. Empty sends the student back to Explore;
/// error and offline say what happened and offer Try again.
///
/// It scrolls, even when it fits, so a pull to refresh reaches it, and
/// scrolls instead of overflowing at large text scales. N.12's offline bar
/// is the page's, above this.
class NotificationsStatusView extends StatelessWidget {
  /// Creates the view for [view], which must be
  /// [NotificationsListView.empty], [NotificationsListView.error] or
  /// [NotificationsListView.offline].
  const NotificationsStatusView({
    required this.view,
    required this.onExplore,
    required this.onRetry,
    super.key,
  }) : assert(
         view == NotificationsListView.empty ||
             view == NotificationsListView.error ||
             view == NotificationsListView.offline,
         'Only empty, error and offline have a status view.',
       );

  /// Which view to draw.
  final NotificationsListView view;

  /// "Back to Explore" on N.4.
  final VoidCallback onExplore;

  /// "Try again" on N.11 and N.12.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = switch (view) {
      NotificationsListView.offline => AppEmptyState(
        icon: AppIcons.cloudOff,
        tone: AppEmptyTone.neutral,
        title: l10n.notificationsOfflineTitle,
        body: l10n.notificationsOfflineBody,
        primaryLabel: l10n.catalogueTryAgain,
        onPrimary: onRetry,
      ),
      NotificationsListView.error => AppEmptyState(
        icon: AppIcons.circleAlert,
        tone: AppEmptyTone.neutral,
        title: l10n.catalogueErrorTitle,
        body: l10n.notificationsLoadErrorBody,
        primaryLabel: l10n.catalogueTryAgain,
        onPrimary: onRetry,
      ),
      _ => AppEmptyState(
        icon: AppIcons.bell,
        title: l10n.notificationsEmptyTitle,
        body: l10n.notificationsEmptyBody,
        primaryLabel: l10n.catalogueBackToExplore,
        onPrimary: onExplore,
      ),
    };
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          // At least the visible height, so a pull on a short body works.
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screenMargin,
                vertical: AppSpacing.sectionGap,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
