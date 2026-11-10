import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/material.dart';

/// The body of the Universities list (U.4) and of its search results
/// (U.5): the count line, the first university as a featured card, then
/// the rest as rows, in catalogue order (spec 005 US1, US2, FR-002).
///
/// While searching, [universities] are the matches and [searchLine] is
/// "{n} results for “{text}”"; the [others] follow under "Other
/// universities", as rows (Maro, 2026-11-08: like U.4).
///
/// The featured card shows the photo, logo, name, where it is, and the
/// fees-from, students and programmes tiles; each row the logo, name and
/// "{location} · from {fee} / year". A value the catalogue doesn't send is
/// left out (FR-003). It always scrolls, so the page's pull to refresh
/// works however short the list is.
class UniversitiesListView extends StatelessWidget {
  /// Lists [universities] (at least one), opening one with
  /// [onUniversity].
  const UniversitiesListView({
    required this.universities,
    required this.onUniversity,
    this.others = const [],
    this.searchLine,
    super.key,
  }) : assert(universities.length > 0, 'U.6 and U.11 show no list');

  /// The universities (or the matches), in catalogue order.
  final List<University> universities;

  /// While searching, the universities that don't match, in catalogue
  /// order; empty otherwise.
  final List<University> others;

  /// The line over the list while searching; null shows the count line.
  final String? searchLine;

  /// Opens the university with this id (U.7).
  final ValueChanged<int> onUniversity;

  @override
  Widget build(BuildContext context) {
    final featured = universities.first;
    final rest = universities.skip(1).toList();
    return ListView(
      // Keeps the scroll offset while a university is open over the list.
      key: const PageStorageKey<String>('universities-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenMargin,
        AppSpacing.s16,
        AppSpacing.screenMargin,
        AppSpacing.sectionGap,
      ),
      children: [
        Text(
          searchLine ?? _countLine(context),
          style: context.appText.label.copyWith(
            fontWeight: AppFontWeights.regular,
            color: context.appColors.textSecondary,
          ),
        ),
        SizedBox(height: AppSpacing.s12),
        AppUniversityCard.full(
          key: ValueKey('university-${featured.id}'),
          name: featured.name,
          country: _place(featured),
          stats: _stats(context, featured),
          photo: CatalogueImages.of(featured.photoUrl),
          logo: CatalogueImages.of(featured.logoUrl),
          photoLabel: CatalogueImages.photoLabel(
            context,
            featured.photoUrl,
            featured.name,
          ),
          logoLabel: CatalogueImages.logoLabel(
            context,
            featured.logoUrl,
            featured.name,
          ),
          onTap: () => onUniversity(featured.id),
        ),
        if (rest.isNotEmpty) ...[
          SizedBox(height: AppSpacing.s12),
          _rows(context, rest),
        ],
        if (others.isNotEmpty) ...[
          SizedBox(height: AppSpacing.s22),
          Semantics(
            header: true,
            child: Text(
              context.l10n.searchOtherUniversities,
              style: context.appText.rowTitle.copyWith(
                color: context.appColors.textPrimary,
              ),
            ),
          ),
          SizedBox(height: AppSpacing.s12),
          _rows(context, others),
        ],
      ],
    );
  }

  Widget _rows(BuildContext context, List<University> universities) =>
      AppListCard(
        rows: [
          for (final university in universities)
            AppListRow(
              key: ValueKey('university-${university.id}'),
              title: university.name,
              leading: AppRowLeading.logo(
                CatalogueImages.of(university.logoUrl),
                semanticLabel: CatalogueImages.logoLabel(
                  context,
                  university.logoUrl,
                  university.name,
                ),
              ),
              subtitleName: _place(university),
              subtitle: switch (university.feeFrom) {
                final fee? => CatalogueText.feeFromText(context.l10n, fee),
                null => null,
              },
              trailing: AppRowTrailing.chevron,
              onTap: () => onUniversity(university.id),
            ),
        ],
      );

  /// "28 universities in Malaysia" when they all share one country, else
  /// "28 universities" (research R11).
  String _countLine(BuildContext context) {
    final l10n = context.l10n;
    final countries = universities.map((u) => u.country).toSet();
    final country = countries.length == 1 ? countries.single : null;
    return country == null
        ? l10n.universitiesCount(universities.length)
        : l10n.universitiesCountIn(universities.length, isolate(country));
  }

  /// Where the university is, as sent; its country when the catalogue
  /// gives no location.
  static String? _place(University university) =>
      university.location ?? university.country;

  static List<AppUniversityStat> _stats(
    BuildContext context,
    University university,
  ) {
    final l10n = context.l10n;
    final fee = university.feeFrom;
    final students = university.studentCount;
    final programmes = university.programmeCount;
    return [
      if (fee != null) (label: l10n.universityFeesFrom, value: fee),
      if (students != null)
        (
          label: l10n.universityStudents,
          value: CatalogueText.formatCount(students),
        ),
      if (programmes != null)
        (
          label: l10n.programmesLabel,
          value: CatalogueText.formatCount(programmes),
        ),
    ];
  }
}
