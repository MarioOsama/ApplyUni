import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/modal_bar_layout.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bar_frame.dart';
import 'package:apply_uni_app/core/widgets/src/nav_leading_button.dart';
import 'package:flutter/material.dart';

/// The body of `AppAppBar.modal` (S:NavBar `isModal`): back or close, a
/// centred title, and an optional action link or plain trailing text (a
/// step count), for flows and details.
///
/// The export fixes the action's slot at 44, so "Mark all read" spills
/// into the title. Instead (Maro, 2026-10-26) `ModalBarLayout` makes the
/// leading and trailing slots equally wide, so the title stays centred on
/// the bar, and caps them so the title keeps at least its longest word;
/// past that the action ellipsizes.
class AppBarModal extends StatelessWidget {
  /// See `AppAppBar.modal`.
  const AppBarModal({
    required this.title,
    this.onBack,
    this.close = false,
    this.actionLabel,
    this.onAction,
    this.trailing,
    super.key,
  });

  /// See `AppAppBar.title`.
  final String title;

  /// See `AppAppBar.onBack`.
  final VoidCallback? onBack;

  /// See `AppAppBar.close`.
  final bool close;

  /// See `AppAppBar.actionLabel`.
  final String? actionLabel;

  /// See `AppAppBar.onAction`.
  final VoidCallback? onAction;

  /// See `AppAppBar.trailing`.
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actionLabel = this.actionLabel;
    final trailing = this.trailing;
    final style = context.appText.navTitle.copyWith(
      color: context.appColors.textPrimary,
    );
    return NavBarFrame(
      top: AppSizes.navTopSub,
      horizontal: AppSpacing.s16,
      bottom: AppSpacing.s12,
      child: ModalBarLayout(
        leading: NavLeadingButton(
          icon: close ? AppIcons.x : AppIcons.chevronLeft,
          semanticLabel: close ? l10n.actionClose : l10n.actionBack,
          onTap: onBack,
        ),
        title: Semantics(
          header: true,
          child: ContentText(
            title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        titleSpan: TextSpan(text: title, style: style),
        trailing: switch ((actionLabel, trailing)) {
          (final String label, _) => _ActionLink(
            label: label,
            onTap: onAction,
          ),
          // Not a control: the secondary text of the step headers (A.2).
          (null, final String text) => ContentText(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.appText.navAction.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          (null, null) => const SizedBox.shrink(),
        },
      ),
    );
  }
}

/// The trailing Raspberry Deep text action, such as "Mark all read".
///
/// One line with an ellipsis; its hit area is at least
/// `AppSizes.minTapTarget` (FR-041), and without [onTap] it is disabled
/// (contract rule 3). The visible text is its screen-reader label.
class _ActionLink extends StatelessWidget {
  const _ActionLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.pillBorder),
      onTap: onTap,
      child: ContentText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.appText.navAction.copyWith(
          color: AppColors.raspberryDeep,
        ),
      ),
    );
  }
}
