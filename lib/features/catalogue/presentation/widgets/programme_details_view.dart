import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_images.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_content.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_details_skeleton.dart';
import 'package:flutter/material.dart';

/// P.1 / P.10's body, and P.5's while the programme loads (spec 005 US5).
///
/// The hero scrolls with the page, as on U.7: the programme's image, else
/// its university's photo, else the placeholder, with back and, from
/// [CatalogueSlots], another feature's hero action (compare, spec 006).
/// The Apply bar is not part of this body: the page puts
/// `ProgrammeDetailsBar` in its scaffold's bottom bar, outside the scroll,
/// so it never covers the last part (FR-021) and floating messages (F.7,
/// F.8) sit above it. A pull reloads; what is on screen stays if that
/// fails. Once the hero has scrolled away, `AppHeroStatusBand` keeps the
/// status bar readable.
class ProgrammeDetailsView extends StatelessWidget {
  /// The loaded programme [state].
  const ProgrammeDetailsView({
    required ProgrammeDetailsState this.state,
    required this.onBack,
    required Future<void> Function() this.onRefresh,
    required VoidCallback this.onUniversity,
    required VoidCallback this.onSeeEvery,
    super.key,
  });

  /// P.5: the hero's placeholder, with back, over the skeleton, and the
  /// bar's placeholder.
  const ProgrammeDetailsView.loading({required this.onBack, super.key})
    : state = null,
      onRefresh = null,
      onUniversity = null,
      onSeeEvery = null;

  /// The page's state; null while loading.
  final ProgrammeDetailsState? state;

  /// Leaves the page.
  final VoidCallback onBack;

  /// Reloads the programme.
  final Future<void> Function()? onRefresh;

  /// Opens the university (U.7).
  final VoidCallback? onUniversity;

  /// Opens every programme at the university (P.2).
  final VoidCallback? onSeeEvery;

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final programme = state?.programme;
    final onRefresh = this.onRefresh;
    final slots = CatalogueSlots.maybeOf(context);
    if (state == null || programme == null || onRefresh == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                AppAppBar.hero(onBack: onBack),
                Padding(
                  padding: _contentPadding,
                  child: const ProgrammeDetailsSkeleton(),
                ),
              ],
            ),
          ),
        ],
      );
    }
    final university = state.university;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // The page's bottom bar owns the bottom inset.
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: AppHeroStatusBand(
              child: RefreshIndicator(
                onRefresh: onRefresh,
                child: ListView(
                  padding: EdgeInsets.zero,
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    AppAppBar.hero(
                      photo: CatalogueImages.of(
                        programme.imageUrl ?? university?.photoUrl,
                      ),
                      // The programme's own image, else its university's
                      // photo, each announced for what it is.
                      photoLabel:
                          CatalogueImages.programmeImageLabel(
                            context,
                            programme.imageUrl,
                            programme.name,
                          ) ??
                          (university == null
                              ? null
                              : CatalogueImages.photoLabel(
                                  context,
                                  university.photoUrl,
                                  university.name,
                                )),
                      onBack: onBack,
                      heroAction: slots?.programmeHeroAction?.call(
                        context,
                        programme,
                      ),
                    ),
                    CatalogueBanners(refreshFailure: state.refreshFailure),
                    Padding(
                      padding: _contentPadding,
                      child: ProgrammeDetailsContent(
                        programme: programme,
                        university: university,
                        levels: state.levels,
                        fields: state.fields,
                        onUniversity: () => onUniversity?.call(),
                        onSeeEvery: () => onSeeEvery?.call(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // The hero's own lip makes the gap above the header; a section gap
  // below the last part, above the bar.
  EdgeInsetsDirectional get _contentPadding => EdgeInsetsDirectional.only(
    start: AppSpacing.screenMargin,
    end: AppSpacing.screenMargin,
    bottom: AppSpacing.sectionGap,
  );
}
