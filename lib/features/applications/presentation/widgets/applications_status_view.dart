import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_state.dart';
import 'package:flutter/widgets.dart';

/// MA.3, MA.5 and MA.6: the Applications tab when there is nothing to list,
/// as the frames draw them. Empty invites the student to explore; error and
/// offline say what happened and offer Try again.
///
/// It scrolls, even when it fits, so a pull to refresh reaches it, and
/// scrolls instead of overflowing at large text scales. MA.6's offline bar
/// is the page's, above this.
class ApplicationsStatusView extends StatelessWidget {
  /// Creates the view for [state], which must be [ApplicationsEmpty],
  /// [ApplicationsFailure] or [ApplicationsOffline].
  const ApplicationsStatusView({
    required this.state,
    required this.onExplore,
    required this.onRetry,
    super.key,
  }) : assert(
         state is ApplicationsEmpty ||
             state is ApplicationsFailure ||
             state is ApplicationsOffline,
         'Only empty, failure and offline have a status view.',
       );

  /// Which state to draw.
  final ApplicationsState state;

  /// "Explore programmes" on MA.3.
  final VoidCallback onExplore;

  /// "Try again" on MA.5 and MA.6.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = switch (state) {
      ApplicationsOffline() => AppEmptyState(
        icon: AppIcons.cloudOff,
        tone: AppEmptyTone.neutral,
        title: l10n.applicationsOfflineTitle,
        body: l10n.applicationsOfflineBody,
        primaryLabel: l10n.applicationsTryAgain,
        onPrimary: onRetry,
      ),
      ApplicationsFailure() => AppEmptyState(
        icon: AppIcons.circleAlert,
        tone: AppEmptyTone.neutral,
        title: l10n.applicationsErrorTitle,
        body: l10n.applicationsErrorBody,
        primaryLabel: l10n.applicationsTryAgain,
        onPrimary: onRetry,
      ),
      _ => AppEmptyState(
        icon: AppIcons.fileText,
        title: l10n.applicationsEmptyTitle,
        body: l10n.applicationsEmptyBody,
        primaryLabel: l10n.applicationsEmptyAction,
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
