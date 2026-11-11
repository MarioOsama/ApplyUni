import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/review_section.dart';
import 'package:flutter/widgets.dart';

/// Review's Universities section (AP.9): each picked university with its
/// logo and "{fee} / year"; Edit opens Pick universities (AP.3).
class ReviewUniversitiesSection extends StatelessWidget {
  /// Creates the section for [universities].
  const ReviewUniversitiesSection({
    required this.universities,
    required this.onEdit,
    this.alreadyApplied = const {},
    super.key,
  });

  /// The picked universities, in the order picked.
  final List<Offering> universities;

  /// Edit; null while sending.
  final VoidCallback? onEdit;

  /// The ids of the universities the student already applied to for this
  /// programme; each row shows the tag (FR-017).
  final Set<int> alreadyApplied;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReviewSection(
      title: l10n.applyUniversitiesCount(universities.length),
      onEdit: onEdit,
      child: AppListCard(
        rows: [
          for (final offering in universities)
            AppListRow(
              key: ValueKey(offering.universityId),
              title: offering.universityName,
              subtitle: switch (offering.programme.fee) {
                final fee? => l10n.programmeFeePerYear(ltr(fee)),
                null => null,
              },
              leading: universityLogo(context, offering),
              trailing: alreadyApplied.contains(offering.universityId)
                  ? AppRowTrailing.badge(l10n.applyAlreadyAppliedTag)
                  : AppRowTrailing.none,
            ),
        ],
      ),
    );
  }
}

/// [offering]'s university logo for a list row, labelled with its name.
AppRowLeading universityLogo(BuildContext context, Offering offering) {
  final logo = offering.logoUrl;
  return AppRowLeading.logo(
    logo == null ? null : NetworkImage(logo.toString()),
    semanticLabel: logo == null
        ? null
        : context.l10n.universityLogoLabel(isolate(offering.universityName)),
  );
}
