import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_cubit.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_details_content.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_details_skeleton.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_details_status_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One application of the student (MA.2; spec 007 US2), and MA.7 when it
/// can't be found.
///
/// A back bar titled "Application", then, by state: the placeholders while
/// it loads, the programme card with the universities it went to and the
/// next-steps note, MA.7 for a missing or foreign application (its button
/// goes to Applications), or the error and offline states with Try again.
/// There is no status anywhere, and no "Your details" section: the reply
/// carries none.
///
/// It reads the [ApplicationDetailsCubit] the route provides, already
/// loading, and the route's `ConnectivityCubit` for the offline bar, which
/// shows while the phone is offline, over the content too. Only the content
/// scrolls.
class ApplicationDetailsPage extends StatelessWidget {
  /// Creates the page.
  ///
  /// [onOpenUniversity] gets a university's id when its row is tapped;
  /// [onGoToApplications] is MA.7's button, and what back does when there
  /// is nothing to go back to (a link opened cold).
  const ApplicationDetailsPage({
    required this.onOpenUniversity,
    required this.onGoToApplications,
    super.key,
  });

  /// Opens the university with this id.
  final ValueChanged<int> onOpenUniversity;

  /// Opens the Applications tab.
  final VoidCallback onGoToApplications;

  // Back returns to where the page was opened from; opened by a link there
  // is nothing under it, so it goes to Applications instead.
  void _back(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      onGoToApplications();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ApplicationDetailsCubit>();
    return BlocBuilder<ApplicationDetailsCubit, ApplicationDetailsState>(
      builder: (context, state) {
        final padding = EdgeInsetsDirectional.only(
          top: AppSpacing.s16,
          bottom: AppSpacing.sectionGap,
        );
        return AppScaffold(
          navBar: AppAppBar.back(
            title: context.l10n.applicationsDetailTitle,
            onBack: () => _back(context),
          ),
          top: const OfflineBanner(),
          // Only the content scrolls; the status views scroll themselves.
          scrollable:
              state is! ApplicationDetailsNotFound &&
              state is! ApplicationDetailsFailure &&
              state is! ApplicationDetailsOffline,
          body: switch (state) {
            ApplicationDetailsLoading() => Padding(
              padding: padding,
              child: const ApplicationDetailsSkeleton(),
            ),
            final ApplicationDetailsLoaded loaded => Padding(
              padding: padding,
              child: ApplicationDetailsContent(
                state: loaded,
                onOpenUniversity: onOpenUniversity,
              ),
            ),
            _ => ApplicationDetailsStatusView(
              state: state,
              onGoToApplications: onGoToApplications,
              onRetry: () => unawaited(cubit.retry()),
            ),
          },
        );
      },
    );
  }
}
