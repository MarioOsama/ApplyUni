import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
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
/// The Apply bar stays at the bottom, outside the scroll, so it never
/// covers the last part (FR-021); the slots' leading button (the heart)
/// sits before Apply, and their bottom overlay above the bar. A pull
/// reloads; what is on screen stays if that fails. Once the hero has
/// scrolled away, `AppHeroStatusBand` keeps the status bar readable.
class ProgrammeDetailsView extends StatelessWidget {
  /// The loaded programme [state].
  const ProgrammeDetailsView({
    required ProgrammeDetailsState this.state,
    required this.onBack,
    required Future<void> Function() this.onRefresh,
    required VoidCallback this.onUniversity,
    required VoidCallback this.onSeeEvery,
    required VoidCallback this.onApply,
    super.key,
  });

  /// P.5: the hero's placeholder, with back, over the skeleton, and the
  /// bar's placeholder.
  const ProgrammeDetailsView.loading({required this.onBack, super.key})
    : state = null,
      onRefresh = null,
      onUniversity = null,
      onSeeEvery = null,
      onApply = null;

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

  /// Applies (the slots' `onApply`; spec 006).
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final state = this.state;
    final programme = state?.programme;
    final onRefresh = this.onRefresh;
    final slots = CatalogueSlots.maybeOf(context);
    // P.1's action bar below it pads the bottom inset, so the overlay
    // mustn't again.
    final overlay = switch (slots?.bottomOverlay?.call(context)) {
      null => null,
      final bar => MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: bar,
      ),
    };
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
          ?overlay,
          const _BarSkeleton(),
        ],
      );
    }
    final university = state.university;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          // The bar below owns the bottom inset.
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
        ?overlay,
        AppActionBar.primary(
          label: context.l10n.programmeApply,
          onPressed: onApply,
          leading: slots?.programmeBarLeading?.call(context, programme),
          caption: context.l10n.programmeApplyHint,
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

/// P.5's bar: the Apply button's placeholder over the bar's white and
/// hairline. The frame's heart circle isn't drawn, as the real bar hides
/// it in 005.
class _BarSkeleton extends StatelessWidget {
  const _BarSkeleton();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
        ),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.screenMargin,
          end: AppSpacing.screenMargin,
          top: AppStrokes.hairline + AppSpacing.s12,
          bottom: math.max(
            MediaQuery.paddingOf(context).bottom,
            AppSpacing.s12,
          ),
        ),
        child: ExcludeSemantics(
          child: AppShimmer(
            child: SizedBox(
              height: AppSizes.buttonHeight,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.line,
                  borderRadius: AppRadii.pillBorder,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
