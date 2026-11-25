import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_state.dart';
import 'package:flutter/widgets.dart';

/// MA.7 and the error and offline states of one application's details
/// (spec 007 US2): [AppEmptyState] centred under the bar.
///
/// Not found (MA.7) is the application that is missing or isn't the
/// student's, with "Go to Applications". Error and offline are not MA.7:
/// they say the application could not be loaded and offer Try again. It
/// scrolls instead of overflowing at large text scales.
class ApplicationDetailsStatusView extends StatelessWidget {
  /// Creates the view for [state], which must be [ApplicationDetailsNotFound],
  /// [ApplicationDetailsFailure] or [ApplicationDetailsOffline].
  const ApplicationDetailsStatusView({
    required this.state,
    required this.onGoToApplications,
    required this.onRetry,
    super.key,
  }) : assert(
         state is ApplicationDetailsNotFound ||
             state is ApplicationDetailsFailure ||
             state is ApplicationDetailsOffline,
         'Only not found, failure and offline have a status view.',
       );

  /// Which state to draw.
  final ApplicationDetailsState state;

  /// "Go to Applications" on MA.7.
  final VoidCallback onGoToApplications;

  /// "Try again" on the error and offline states.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = switch (state) {
      ApplicationDetailsOffline() => AppEmptyState(
        icon: AppIcons.cloudOff,
        tone: AppEmptyTone.neutral,
        title: l10n.applicationsOfflineTitle,
        body: l10n.applicationsOfflineBody,
        primaryLabel: l10n.applicationsTryAgain,
        onPrimary: onRetry,
      ),
      ApplicationDetailsFailure() => AppEmptyState(
        icon: AppIcons.circleAlert,
        tone: AppEmptyTone.neutral,
        title: l10n.applicationsErrorTitle,
        body: l10n.applicationsErrorBody,
        primaryLabel: l10n.applicationsTryAgain,
        onPrimary: onRetry,
      ),
      _ => AppEmptyState(
        icon: AppIcons.fileSearch,
        title: l10n.applicationsNotFoundTitle,
        body: l10n.applicationsNotFoundBody,
        primaryLabel: l10n.applicationsGoToApplications,
        onPrimary: onGoToApplications,
      ),
    };
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          // At least the visible height, so a short body sits at the top
          // and a tall one scrolls.
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: Padding(
              // The screen margin is the scaffold's.
              padding: EdgeInsetsDirectional.symmetric(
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
