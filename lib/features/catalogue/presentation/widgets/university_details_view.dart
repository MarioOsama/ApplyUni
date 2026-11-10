import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programmes_section.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/read_more_text.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_details_skeleton.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_header.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/university_stat_tiles.dart';
import 'package:flutter/material.dart';

/// U.7's scrolling body, and U.14's while the university loads (spec 005
/// US4).
///
/// The hero scrolls with the page, as in the export: the photo (its
/// placeholder when missing) with back only, since saving and sharing
/// aren't in 005 (FR-018). Under it: the offline or failed-pull banner,
/// the header, the tiles, the description, and the programmes section.
/// A pull reloads; what is on screen stays if that fails. Once the hero
/// has scrolled away, `AppHeroStatusBand` keeps the status bar readable.
class UniversityDetailsView extends StatelessWidget {
  /// The loaded university [state].
  const UniversityDetailsView({
    required UniversityDetailsState this.state,
    required this.onBack,
    required Future<void> Function() this.onRefresh,
    required ValueChanged<int?> this.onLevel,
    required ValueChanged<int> this.onProgramme,
    required VoidCallback this.onSeeEvery,
    required VoidCallback this.onRetrySection,
    super.key,
  });

  /// U.14: the hero's placeholder, with back, over the skeleton.
  const UniversityDetailsView.loading({required this.onBack, super.key})
    : state = null,
      onRefresh = null,
      onLevel = null,
      onProgramme = null,
      onSeeEvery = null,
      onRetrySection = null;

  /// The page's state; null while loading.
  final UniversityDetailsState? state;

  /// Leaves the page.
  final VoidCallback onBack;

  /// Reloads the university and its section.
  final Future<void> Function()? onRefresh;

  /// Applies a level to the section ("All levels" is null).
  final ValueChanged<int?>? onLevel;

  /// Opens a programme.
  final ValueChanged<int>? onProgramme;

  /// Opens every programme (P.2).
  final VoidCallback? onSeeEvery;

  /// Loads the section again.
  final VoidCallback? onRetrySection;

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final university = state?.university;
    final onRefresh = this.onRefresh;
    if (state == null || university == null || onRefresh == null) {
      return ListView(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          AppAppBar.hero(onBack: onBack),
          Padding(
            padding: _contentPadding(context),
            child: const UniversityDetailsSkeleton(),
          ),
        ],
      );
    }
    return AppHeroStatusBand(
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          padding: EdgeInsets.zero,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AppAppBar.hero(
              photo: CatalogueImages.of(university.photoUrl),
              photoLabel: CatalogueImages.photoLabel(
                context,
                university.photoUrl,
                university.name,
              ),
              onBack: onBack,
            ),
            CatalogueBanners(refreshFailure: state.refreshFailure),
            Padding(
              padding: _contentPadding(context),
              child: _content(context, state, university),
            ),
          ],
        ),
      ),
    );
  }

  // The hero's own lip makes the gap above the header; 28 below the last
  // part, above the home indicator.
  EdgeInsetsDirectional _contentPadding(BuildContext context) =>
      EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        bottom:
            AppSpacing.sectionGap +
            AppSpacing.s4 +
            MediaQuery.paddingOf(context).bottom,
      );

  Widget _content(
    BuildContext context,
    UniversityDetailsState state,
    University university,
  ) {
    final description = university.description;
    // Another feature's card (spec 006, AP.5), under the stat tiles.
    final card = CatalogueSlots.maybeOf(
      context,
    )?.universityCard?.call(context, university.id);
    final section = state.section;
    // A university with no programmes at all has no section to show: no
    // level to name, nothing to switch to (US4 #4).
    final noProgrammes =
        section.status == CatalogueStatus.empty && section.levelId == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UniversityHeader(university: university),
        if (UniversityStatTiles.hasAny(university)) ...[
          SizedBox(height: AppSpacing.s16),
          UniversityStatTiles(university: university),
        ],
        // The card brings its own gap above it, so it can build to
        // nothing while the university isn't selected.
        ?card,
        if (description != null && description.trim().isNotEmpty) ...[
          SizedBox(height: AppSpacing.s16),
          ReadMoreText(
            text: description.trim(),
            previewLines: ReadMoreText.universityLines,
          ),
        ],
        if (!noProgrammes) ...[
          SizedBox(height: AppSpacing.s20),
          UniversityProgrammesSection(
            section: section,
            levels: state.levels,
            onLevel: (id) => onLevel?.call(id),
            onProgramme: (id) => onProgramme?.call(id),
            onSeeEvery: () => onSeeEvery?.call(),
            onRetry: () => onRetrySection?.call(),
          ),
        ],
      ],
    );
  }
}
