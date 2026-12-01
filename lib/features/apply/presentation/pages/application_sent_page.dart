import 'dart:math' as math;

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/review_universities_section.dart';
import 'package:flutter/material.dart';

/// Sent (AP.13; spec 006 US4, FR-015): "Sent to {n} universities", the
/// programme in bold, each university with a green check, then "Go to
/// Applications" and "Keep exploring".
///
/// The selection is already cleared, so it shows [sent], what went out.
/// Navigation is passed in: [onApplications] opens the Applications tab
/// (MA.1, spec 007 US3), which already has the new application: the send
/// marked the list stale, so it reads it again when it opens, or reloads
/// by itself when it was loaded earlier. [onExplore] is "Keep exploring",
/// the × and the system back, since Review is no longer there to go back
/// to.
class ApplicationSentPage extends StatelessWidget {
  /// Creates the page for [sent].
  const ApplicationSentPage({
    required this.sent,
    required this.onApplications,
    required this.onExplore,
    super.key,
  });

  /// What was sent.
  final SentApplication sent;

  /// "Go to Applications".
  final VoidCallback onApplications;

  /// "Keep exploring", the × and back.
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onExplore();
      },
      child: AppScaffold(
        background: AppColors.white,
        actionBar: _SentActions(
          onApplications: onApplications,
          onExplore: onExplore,
        ),
        body: Padding(
          padding: EdgeInsetsDirectional.only(
            top: AppSpacing.s12,
            bottom: AppSpacing.sectionGap,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppIconButton.floating(
                  icon: AppIcons.x,
                  semanticLabel: l10n.actionClose,
                  onPressed: onExplore,
                ),
              ),
              SizedBox(height: AppSpacing.s8),
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: SuccessBubble(icon: AppIcons.check),
              ),
              SizedBox(height: AppSpacing.s20),
              Semantics(
                header: true,
                child: Text(
                  l10n.applySentTitle(sent.universities.length),
                  style: text.hero.copyWith(
                    color: context.appColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.s6),
              _SentBody(programme: sent.programmeName),
              SizedBox(height: AppSpacing.s20),
              AppListCard(
                rows: [
                  for (final offering in sent.universities)
                    AppListRow(
                      key: ValueKey(offering.universityId),
                      title: offering.universityName,
                      leading: universityLogo(context, offering),
                      trailing: AppRowTrailing.done,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// "Your application for {programme} is on its way…", with the programme in
// bold wherever the language puts it.
class _SentBody extends StatelessWidget {
  const _SentBody({required this.programme});

  final String programme;

  // Stands in for the programme while the sentence is split around it; no
  // translation contains it.
  static const String _slot = '\u0000';

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final style = text.body.copyWith(color: AppColors.navy);
    final parts = context.l10n.applySentBody(_slot).split(_slot);
    // The style goes on the Text, not the span, so the phone's bold-text
    // setting still applies to it.
    return Text.rich(
      style: style,
      TextSpan(
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (i > 0)
              TextSpan(
                text: ltr(programme),
                style: text.bodyStrong.copyWith(color: AppColors.ink),
              ),
            TextSpan(text: parts[i]),
          ],
        ],
      ),
    );
  }
}

// "Go to Applications" over the quiet "Keep exploring", as AP.13 draws them:
// no hairline above, unlike the action bar.
class _SentActions extends StatelessWidget {
  const _SentActions({required this.onApplications, required this.onExplore});

  final VoidCallback onApplications;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ColoredBox(
      color: AppColors.white,
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.screenMargin,
          end: AppSpacing.screenMargin,
          top: AppSpacing.s12,
          bottom: math.max(
            MediaQuery.paddingOf(context).bottom,
            AppSpacing.s12,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            AppButton.primary(
              label: l10n.applyGoToApplications,
              onPressed: onApplications,
            ),
            AppButton.text(
              label: l10n.applyKeepExploring,
              onPressed: onExplore,
            ),
          ],
        ),
      ),
    );
  }
}
