import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_sheet_handle.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';

/// Opens an [AppConfirmSheet] and returns `true` when the student confirms,
/// `false` when they cancel, and null when the sheet is dismissed (a tap on
/// the dimmed page, a drag down or back).
///
/// The texts are shown as passed; they usually come from `context.l10n`.
/// The dimmed page is announced with `actionClose`, so a screen reader can
/// dismiss the sheet from it. [emphasis] and [details] are as on
/// [AppConfirmSheet].
Future<bool?> showAppConfirmSheet(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  String? emphasis,
  Widget? details,
}) => showModalBottomSheet<bool>(
  context: context,
  // Over the whole screen, tab bar included, as A.12 draws it. From a tab
  // page, the nearest navigator is the tab's, which ends above the bar.
  useRootNavigator: true,
  // Scroll-controlled, so a large text scale can scroll the sheet instead
  // of being cut at the default half-screen height.
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppColors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
  ),
  clipBehavior: Clip.antiAlias,
  barrierLabel: context.l10n.actionClose,
  builder: (_) => AppConfirmSheet(
    icon: icon,
    title: title,
    body: body,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    emphasis: emphasis,
    details: details,
  ),
);

/// A confirmation sheet (A.12, spec 003 shared-components): a grabber, a
/// blush icon bubble, the [title] and [body], then a primary confirm and
/// an outline cancel.
///
/// Confirm pops the sheet with `true`, cancel with `false`. The title is a
/// header and the first thing a screen reader reaches; the bubble and the
/// grabber are decorative. Open it with [showAppConfirmSheet].
///
/// Spec 006's AP.2 adds two optional parts: [emphasis], a part of the body
/// set in bold Ink, and [details], a widget under the body, such as a list
/// of what confirming changes. The sheet scrolls when they don't fit.
class AppConfirmSheet extends StatelessWidget {
  /// Creates the sheet's content.
  const AppConfirmSheet({
    required this.icon,
    required this.title,
    required this.body,
    required this.confirmLabel,
    required this.cancelLabel,
    this.emphasis,
    this.details,
    super.key,
  });

  /// The glyph in the bubble, usually an `AppIcons` constant.
  final IconData icon;

  /// The question, such as "Sign out?".
  final String title;

  /// What confirming means for the student.
  final String body;

  /// The primary button's label.
  final String confirmLabel;

  /// The outline button's label.
  final String cancelLabel;

  /// A part of [body] set in bold Ink, such as a programme's name, or null
  /// for none. Its first occurrence is bolded; a part [body] doesn't
  /// contain bolds nothing.
  final String? emphasis;

  /// Shown under [body], before the buttons; null for nothing.
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    return SafeArea(
      top: false,
      // The frame's 34 below the buttons is the home indicator; where the
      // system leaves less, the buttons still keep this much.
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
                  IconBubble(
                    icon: icon,
                    size: AppSizes.iconBubble,
                    iconSize: AppIconSizes.rowLarge,
                    background: AppColors.blush,
                    iconColor: AppColors.raspberryDeep,
                  ),
                  SizedBox(height: AppSpacing.s10),
                  // Its own node, so the header role marks the title alone.
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      title,
                      style: text.title.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  SizedBox(height: AppSpacing.s10),
                  _Body(
                    body: body,
                    emphasis: emphasis,
                    style: text.body.copyWith(color: AppColors.navy),
                    // The body's size and line height, in the row title's
                    // weight: the frame's inline <b>.
                    emphasisStyle: text.body.copyWith(
                      color: colors.textPrimary,
                      fontWeight: text.rowTitle.fontWeight,
                    ),
                  ),
                  if (details case final details?) ...[
                    SizedBox(height: AppSpacing.s16),
                    details,
                  ],
                ],
              ),
            ),
            SizedBox(height: AppSpacing.s24),
            AppButton.primary(
              label: confirmLabel,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            SizedBox(height: AppSpacing.s10),
            AppButton.outline(
              label: cancelLabel,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

// The body, with its first [emphasis] in [emphasisStyle].
class _Body extends StatelessWidget {
  const _Body({
    required this.body,
    required this.emphasis,
    required this.style,
    required this.emphasisStyle,
  });

  final String body;
  final String? emphasis;
  final TextStyle style;
  final TextStyle emphasisStyle;

  @override
  Widget build(BuildContext context) {
    final emphasis = this.emphasis;
    final at = emphasis == null || emphasis.isEmpty
        ? -1
        : body.indexOf(emphasis);
    if (emphasis == null || at < 0) return Text(body, style: style);
    final end = at + emphasis.length;
    // The style goes on the Text, not the span, so the phone's bold-text
    // setting still applies to it.
    return Text.rich(
      style: style,
      TextSpan(
        children: [
          TextSpan(text: body.substring(0, at)),
          TextSpan(text: emphasis, style: emphasisStyle),
          TextSpan(text: body.substring(end)),
        ],
      ),
    );
  }
}
