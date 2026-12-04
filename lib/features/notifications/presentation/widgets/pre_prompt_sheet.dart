import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// Opens the pre-prompt (N.6) over the whole screen and returns true for
/// "Turn on notifications", false for "Not now", and null for any other way
/// out: a swipe down, back, a tap on the dimmed page, or a banner tap that
/// closes the sheets above the router (decision 17).
///
/// It always uses the root navigator, like the account prompts (G.3, F.9): a
/// push banner's tap closes sheets there, and the sheet must be one of them,
/// not a layer under the list that opens. It only asks; the host does the
/// rest.
Future<bool?> showPrePromptSheet(BuildContext context) {
  final l10n = context.l10n;
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
    ),
    clipBehavior: Clip.antiAlias,
    barrierLabel: l10n.actionClose,
    builder: (_) => const PrePromptSheet(),
  );
}

/// The notifications pre-prompt (N.6; spec 008 US4), on A.12's sheet: a
/// grabber, a blush bell bubble, the question, a line of why, three short
/// lines of what the student will be told about, "Turn on notifications"
/// (primary) and "Not now" (text).
///
/// "Turn on notifications" pops true and "Not now" pops false; the sheet
/// opens the system's question itself in neither case. The title is a
/// header and the first thing a screen reader reaches; the bubble, the
/// grabber and the line icons are decorative, as the text beside them says
/// the same. Open it with [showPrePromptSheet].
class PrePromptSheet extends StatelessWidget {
  /// Creates the sheet's content.
  const PrePromptSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    final navigator = Navigator.of(context);
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: AppSpacing.s20),
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenMargin,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSheetHandle(),
            Padding(
              padding: EdgeInsetsDirectional.only(
                top: AppSpacing.s20,
                start: AppSpacing.s4,
                end: AppSpacing.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The frame draws a 72 bubble, larger than G.3's 44 (decision
                  // 25); both sizes are existing tokens.
                  // `IconBubble` is private to core/widgets, so the bubble is
                  // drawn here, decorative like it.
                  ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        color: AppColors.blush,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox.square(
                        dimension: AppSizes.successBubble,
                        child: Icon(
                          AppIcons.bellRing,
                          size: AppIconSizes.empty,
                          color: AppColors.raspberryDeep,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.s10),
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      l10n.notificationsPromptTitle,
                      style: text.title.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  SizedBox(height: AppSpacing.s10),
                  Text(
                    l10n.notificationsPromptBody,
                    style: text.body.copyWith(color: AppColors.navy),
                  ),
                  SizedBox(height: AppSpacing.s16),
                  _PromptLine(
                    icon: AppIcons.building2,
                    label: l10n.notificationsPromptReplies,
                  ),
                  SizedBox(height: AppSpacing.s12),
                  _PromptLine(
                    icon: AppIcons.fileUp,
                    label: l10n.notificationsPromptDocuments,
                  ),
                  SizedBox(height: AppSpacing.s12),
                  _PromptLine(
                    icon: AppIcons.messageCircle,
                    label: l10n.notificationsPromptCounsellor,
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.s24),
            AppButton.primary(
              label: l10n.notificationsPromptAllow,
              onPressed: () => navigator.pop(true),
            ),
            SizedBox(height: AppSpacing.s10),
            AppButton.text(
              label: l10n.notificationsPromptLater,
              onPressed: () => navigator.pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

// One of the three lines of what the student will be told about: a
// Raspberry Deep icon and the text, which wraps under a large text scale.
class _PromptLine extends StatelessWidget {
  const _PromptLine({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: AppIconSizes.rowLarge,
          color: AppColors.raspberryDeep,
        ),
        SizedBox(width: AppSpacing.s12),
        Expanded(
          child: Text(
            label,
            style: context.appText.body.copyWith(color: AppColors.navy),
          ),
        ),
      ],
    );
  }
}
