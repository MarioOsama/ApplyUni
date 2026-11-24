import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_list_state.dart';
import 'package:flutter/widgets.dart';

/// F.3, F.5 and F.6: the Saved tab when there is nothing to list, as the
/// frames draw them. Empty invites the student to explore; error and
/// offline say what happened and offer Try again.
///
/// It scrolls, even when it fits, so a pull to refresh reaches it, and
/// scrolls instead of overflowing at large text scales. F.6's offline bar
/// is the page's, above this.
class SavedStatusView extends StatelessWidget {
  /// Creates the view for [status], which must be [SavedListStatus.empty],
  /// [SavedListStatus.error] or [SavedListStatus.offline].
  const SavedStatusView({
    required this.status,
    required this.onExplore,
    required this.onRetry,
    super.key,
  }) : assert(
         status == SavedListStatus.empty ||
             status == SavedListStatus.error ||
             status == SavedListStatus.offline,
         'Only empty, error and offline have a status view.',
       );

  /// Which state to draw.
  final SavedListStatus status;

  /// "Explore programmes" on F.3.
  final VoidCallback onExplore;

  /// "Try again" on F.5 and F.6.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = switch (status) {
      SavedListStatus.offline => AppEmptyState(
        icon: AppIcons.cloudOff,
        tone: AppEmptyTone.neutral,
        title: l10n.savedOfflineTitle,
        body: l10n.savedOfflineBody,
        primaryLabel: l10n.savedTryAgain,
        onPrimary: onRetry,
      ),
      SavedListStatus.error => AppEmptyState(
        icon: AppIcons.circleAlert,
        tone: AppEmptyTone.neutral,
        title: l10n.savedErrorTitle,
        body: l10n.savedErrorBody,
        primaryLabel: l10n.savedTryAgain,
        onPrimary: onRetry,
      ),
      _ => AppEmptyState(
        icon: AppIcons.heart,
        title: l10n.savedEmptyTitle,
        body: l10n.savedEmptyBody,
        primaryLabel: l10n.savedExploreProgrammes,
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
              child: state,
            ),
          ),
        ),
      ),
    );
  }
}
