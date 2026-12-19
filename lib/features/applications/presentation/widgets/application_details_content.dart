import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/application_details_state.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_programme_card.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applied_university_row.dart';
import 'package:flutter/widgets.dart';

/// MA.2's content for a loaded application: the programme card, "Sent to
/// {n} universities" over the universities' card, and the next-steps note
/// (spec 007 US2).
///
/// An application with no universities shows neither the heading nor the
/// card. There is no "Your details" section (the reply carries none) and no
/// status.
class ApplicationDetailsContent extends StatelessWidget {
  /// Creates the content for [state]; each university row opens its
  /// university through [onOpenUniversity].
  const ApplicationDetailsContent({
    required this.state,
    required this.onOpenUniversity,
    super.key,
  });

  /// The loaded application, with the labels and rows that have arrived.
  final ApplicationDetailsLoaded state;

  /// Opens the university with this id.
  final ValueChanged<int> onOpenUniversity;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = state.details.summary;
    final universities = summary.universities;
    final rows = state.rows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApplicationProgrammeCard(
          application: summary,
          labels: state.labels,
        ),
        if (universities.isNotEmpty) ...[
          SizedBox(height: AppSpacing.sectionGap),
          Semantics(
            header: true,
            child: Text(
              l10n.applicationsSentTo(universities.length),
              style: context.appText.heading.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.s12),
          AppListCard(
            rows: [
              for (var i = 0; i < universities.length; i++)
                AppliedUniversityRow(
                  // The index too: two items may share a university.
                  key: ValueKey((i, universities[i].universityId)),
                  university: universities[i],
                  // The rows are one per item, in order; a short list (it
                  // never is) leaves the rest as the application names them.
                  info: rows != null && i < rows.length ? rows[i] : null,
                  onOpen: onOpenUniversity,
                ),
            ],
          ),
        ],
        SizedBox(height: AppSpacing.sectionGap),
        AppBanner.info(body: l10n.applicationsNextSteps),
      ],
    );
  }
}
