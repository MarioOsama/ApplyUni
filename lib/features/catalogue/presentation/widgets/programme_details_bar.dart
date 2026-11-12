import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:flutter/material.dart';

/// P.1's bottom part (spec 005 US5; spec 006 slots): the slots' bottom
/// overlay (the selection bar) above the Apply bar, with the slots' leading
/// button (the heart) before Apply. [ProgrammeDetailsBar.loading] is P.5's
/// placeholder.
///
/// The page puts it in its scaffold's `bottomNavigationBar`, not in the
/// body: a floating snack bar (F.7, F.8, C.4) is then laid out above it by
/// the scaffold. The bar pads the bottom inset itself, so the overlay
/// doesn't again.
class ProgrammeDetailsBar extends StatelessWidget {
  /// The bar of [programme]; [onApply] runs on a tap of Apply.
  const ProgrammeDetailsBar({
    required Programme this.programme,
    required VoidCallback this.onApply,
    super.key,
  });

  /// P.5: the Apply button's placeholder, with the overlay above it.
  const ProgrammeDetailsBar.loading({super.key})
    : programme = null,
      onApply = null;

  /// The loaded programme; null while loading.
  final Programme? programme;

  /// Applies (the slots' `onApply`; spec 006).
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final programme = this.programme;
    final slots = CatalogueSlots.maybeOf(context);
    final overlay = switch (slots?.bottomOverlay?.call(context)) {
      null => null,
      final bar => MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: bar,
      ),
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ?overlay,
        if (programme == null)
          const _BarSkeleton()
        else
          AppActionBar.primary(
            label: context.l10n.programmeApply,
            onPressed: onApply,
            leading: slots?.programmeBarLeading?.call(context, programme),
            // AP.1 (spec 006) replaced 005's caption.
            caption: context.l10n.applyNextHint,
          ),
      ],
    );
  }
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
