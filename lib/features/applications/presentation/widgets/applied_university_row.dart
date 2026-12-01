import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/network/image_url.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:flutter/widgets.dart';

/// One university of an application, a row of MA.2's card (spec 007 US2):
/// its logo, its name, "{fee} / year" when the fee is known, and a chevron
/// when the row opens the university.
///
/// [info] is what the catalogue added and is null until it answers. Until
/// then the row shows the name the application carries, leaves out the fee,
/// and is plain content: no chevron and no tap. Once it answers, the row
/// opens the university ([onOpen] with its id) only when
/// [UniversityRowInfo.opensDetails], that is, when the catalogue still has
/// it. A name that neither knows reads "Unavailable". It sits in an
/// `AppListCard`, which hands it the divider.
class AppliedUniversityRow extends StatelessWidget implements AppListCardRow {
  /// Creates the row for [university].
  const AppliedUniversityRow({
    required this.university,
    required this.onOpen,
    this.info,
    this.divider = false,
    super.key,
  });

  /// The university as the application carries it.
  final AppliedUniversity university;

  /// What the catalogue added, or null while it has not answered.
  final UniversityRowInfo? info;

  /// Opens the university with this id.
  final ValueChanged<int> onOpen;

  /// Whether a Line hairline runs across the top of the row.
  final bool divider;

  /// A copy with [divider] replaced: how `AppListCard` adds its dividers.
  @override
  AppliedUniversityRow copyWith({bool? divider}) => AppliedUniversityRow(
    key: key,
    university: university,
    info: info,
    onOpen: onOpen,
    divider: divider ?? this.divider,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final info = this.info;
    final name = _present(info == null ? university.universityName : info.name);
    final fee = _present(info?.fee);
    final opens = info != null && info.opensDetails;
    final title = name ?? l10n.applicationsUnavailable;
    final feeLine = fee == null ? null : l10n.programmeFeePerYear(ltr(fee));
    final logo = CatalogueImageUrl.resolve(university.logoUrl);

    final row = AppListRow(
      title: title,
      subtitle: feeLine,
      divider: divider,
      // Decorative: the title names the university.
      leading: AppRowLeading.logo(
        logo == null ? null : NetworkImage(logo.toString()),
      ),
      trailing: opens ? AppRowTrailing.chevron : AppRowTrailing.none,
      onTap: opens ? () => onOpen(university.universityId) : null,
    );
    if (!opens) return row;
    return Semantics(
      container: true,
      button: true,
      label: l10n.applicationsOpenUniversity(withoutIsolates(title)),
      value: feeLine == null ? null : withoutIsolates(feeLine),
      onTap: () => onOpen(university.universityId),
      excludeSemantics: true,
      child: row,
    );
  }

  // A blank name or fee is a missing one: nothing empty is drawn.
  static String? _present(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
