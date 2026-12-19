import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_programmes_bloc.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_row.dart';
import 'package:flutter/material.dart';

/// P.2's list: the count line, the programmes in one card, the next
/// page's loader or its "Try again" row, then the note on fees (spec 005
/// US4 #5, #7).
///
/// [countLine] is the bold part of the count line ("3 Diploma
/// programmes"); "at this university" follows it.
class UniversityProgrammesList extends StatelessWidget {
  /// Creates the list.
  const UniversityProgrammesList({
    required this.countLine,
    required this.items,
    required this.nextPageStatus,
    required this.onProgramme,
    required this.onRetryNextPage,
    this.controller,
    super.key,
  });

  /// The bold part of the count line.
  final String countLine;

  /// Every programme loaded so far.
  final List<Programme> items;

  /// Where the next page stands.
  final NextPageStatus nextPageStatus;

  /// Opens a programme.
  final ValueChanged<int> onProgramme;

  /// The "Try again" row after a next page failed.
  final VoidCallback onRetryNextPage;

  /// The list's scroll controller, which the page watches for the end.
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s16,
        bottom: AppSpacing.sectionGap + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        _CountLine(count: countLine),
        if (items.isNotEmpty) ...[
          SizedBox(height: AppSpacing.s12),
          AppListCard(
            rows: [
              for (final programme in items)
                ProgrammeRow.withFee(
                  context,
                  programme,
                  key: ValueKey('programme-${programme.id}'),
                  onTap: () => onProgramme(programme.id),
                ),
            ],
          ),
        ],
        switch (nextPageStatus) {
          NextPageStatus.loading => const _NextPageLoader(),
          NextPageStatus.failure => _NextPageFailed(onRetry: onRetryNextPage),
          NextPageStatus.idle => const SizedBox.shrink(),
        },
        SizedBox(height: AppSpacing.s12),
        AppBanner.info(body: l10n.programmesFeesNote),
      ],
    );
  }
}

/// "**3 Diploma programmes** at this university".
class _CountLine extends StatelessWidget {
  const _CountLine({required this.count});

  final String count;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: count,
            style: text.label.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' ${context.l10n.programmesAtThisUniversity}'),
        ],
      ),
      style: text.label.copyWith(color: colors.textSecondary),
    );
  }
}

/// The next page on its way: a small spinner under the card, announced.
class _NextPageLoader extends StatelessWidget {
  const _NextPageLoader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: AppSpacing.s16),
      child: Semantics(
        label: context.l10n.loadingLabel,
        liveRegion: true,
        child: Center(
          child: SizedBox.square(
            dimension: AppStateTokens.loadingIndicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: AppStateTokens.loadingStroke,
              color: context.appColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}

/// A next page that failed: the line and "Try again", which is the only
/// thing that asks again (scrolling doesn't).
class _NextPageFailed extends StatelessWidget {
  const _NextPageFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsetsDirectional.only(top: AppSpacing.s16),
      child: Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.programmesLoadMoreFailed,
              textAlign: TextAlign.center,
              style: context.appText.body.copyWith(color: AppColors.navy),
            ),
          ),
          SizedBox(height: AppSpacing.s8),
          AppButton.outline(label: l10n.catalogueTryAgain, onPressed: onRetry),
        ],
      ),
    );
  }
}
