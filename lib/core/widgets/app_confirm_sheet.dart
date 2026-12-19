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
import 'package:apply_uni_app/core/widgets/src/emphasised_body.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';

/// What the student chose on an [AppConfirmSheet] that has a third action.
enum AppConfirmChoice {
  /// The primary button.
  confirm,

  /// The text-only third action, such as "Not now" (spec 007, D.7).
  secondary,

  /// The outline button.
  cancel,
}

/// Opens an [AppConfirmSheet] and returns `true` when the student confirms,
/// `false` when they cancel, and null when the sheet is dismissed (a tap on
/// the dimmed page, a drag down or back).
///
/// The texts are shown as passed; they usually come from `context.l10n`.
/// The dimmed page is announced with `actionClose`, so a screen reader can
/// dismiss the sheet from it. [emphasis] and [details] are as on
/// [AppConfirmSheet]. For a sheet with a third action, use
/// [showAppConfirmChoiceSheet].
///
/// A null [icon] leaves the bubble out. With [destructive] the primary
/// button is the solid Raspberry Deep one and Cancel is a text button, as
/// AD.2 draws it (spec 009).
Future<bool?> showAppConfirmSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  IconData? icon,
  String? emphasis,
  Widget? details,
  bool destructive = false,
}) async {
  final choice = await _show(
    context,
    icon: icon,
    title: title,
    body: body,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    emphasis: emphasis,
    details: details,
    destructive: destructive,
  );
  return switch (choice) {
    AppConfirmChoice.confirm => true,
    AppConfirmChoice.cancel => false,
    // Dismissed. A sheet without a secondary label never pops `secondary`.
    AppConfirmChoice.secondary || null => null,
  };
}

/// Opens an [AppConfirmSheet] with a third, text-only action and returns
/// which of the three the student chose, or null when the sheet is
/// dismissed (a tap on the dimmed page, a drag down or back).
///
/// [secondaryLabel] is the third action's text, such as "Not now". A null
/// [confirmLabel] leaves the primary button out (D.7 without "Open
/// Settings"). The other parameters are as on [showAppConfirmSheet].
Future<AppConfirmChoice?> showAppConfirmChoiceSheet(
  BuildContext context, {
  required String title,
  required String body,
  required String cancelLabel,
  required String secondaryLabel,
  IconData? icon,
  String? confirmLabel,
  String? emphasis,
  Widget? details,
}) => _show(
  context,
  icon: icon,
  title: title,
  body: body,
  confirmLabel: confirmLabel,
  cancelLabel: cancelLabel,
  secondaryLabel: secondaryLabel,
  emphasis: emphasis,
  details: details,
);

Future<AppConfirmChoice?> _show(
  BuildContext context, {
  required IconData? icon,
  required String title,
  required String body,
  required String? confirmLabel,
  required String cancelLabel,
  String? secondaryLabel,
  String? emphasis,
  Widget? details,
  bool destructive = false,
}) => showModalBottomSheet<AppConfirmChoice>(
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
    secondaryLabel: secondaryLabel,
    emphasis: emphasis,
    details: details,
    destructive: destructive,
  ),
);

/// A confirmation sheet (A.12, spec 003 shared-components): a grabber, a
/// blush icon bubble, the [title] and [body], then a primary confirm and
/// an outline cancel.
///
/// Confirm pops the sheet with [AppConfirmChoice.confirm] and cancel with
/// [AppConfirmChoice.cancel]; [showAppConfirmSheet] turns those into `true`
/// and `false`. The title is a header and the first thing a screen reader
/// reaches; the bubble and the grabber are decorative. Open it with
/// [showAppConfirmSheet], or [showAppConfirmChoiceSheet] with a
/// [secondaryLabel].
///
/// Spec 007's D.7 adds a third, text-only action under the cancel button,
/// [secondaryLabel] ("Not now"), which pops [AppConfirmChoice.secondary].
///
/// Spec 006's AP.2 adds two optional parts: [emphasis], a part of the body
/// set in bold Ink, and [details], a widget under the body, such as a list
/// of what confirming changes. The sheet scrolls when they don't fit.
class AppConfirmSheet extends StatelessWidget {
  /// Creates the sheet's content.
  const AppConfirmSheet({
    required this.title,
    required this.body,
    required this.cancelLabel,
    this.icon,
    this.confirmLabel,
    this.secondaryLabel,
    this.emphasis,
    this.details,
    this.destructive = false,
    super.key,
  });

  /// The glyph in the bubble, usually an `AppIcons` constant, or null for a
  /// sheet without a bubble (AD.2).
  final IconData? icon;

  /// Whether confirming can't be undone: the primary button is the solid
  /// Raspberry Deep one and Cancel is a text button (spec 009, AD.2).
  final bool destructive;

  /// The question, such as "Sign out?".
  final String title;

  /// What confirming means for the student.
  final String body;

  /// The primary button's label, or null for no primary button (spec 007's
  /// D.7 when the phone can't open Settings).
  final String? confirmLabel;

  /// The outline button's label.
  final String cancelLabel;

  /// The label of a third, text-only action under the cancel button, such
  /// as "Not now", or null for no third action.
  final String? secondaryLabel;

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
                  if (icon case final icon?) ...[
                    IconBubble(
                      icon: icon,
                      size: AppSizes.iconBubble,
                      iconSize: AppIconSizes.rowLarge,
                      background: AppColors.blush,
                      iconColor: AppColors.raspberryDeep,
                    ),
                    SizedBox(height: AppSpacing.s10),
                  ],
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
                  EmphasisedBody(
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
            if (confirmLabel case final label?) ...[
              if (destructive)
                AppButton.destructive(
                  label: label,
                  onPressed: () =>
                      Navigator.of(context).pop(AppConfirmChoice.confirm),
                )
              else
                AppButton.primary(
                  label: label,
                  onPressed: () =>
                      Navigator.of(context).pop(AppConfirmChoice.confirm),
                ),
              SizedBox(height: AppSpacing.s10),
            ],
            if (destructive)
              AppButton.text(
                label: cancelLabel,
                onPressed: () =>
                    Navigator.of(context).pop(AppConfirmChoice.cancel),
              )
            else
              AppButton.outline(
                label: cancelLabel,
                onPressed: () =>
                    Navigator.of(context).pop(AppConfirmChoice.cancel),
              ),
            if (secondaryLabel case final label?)
              AppButton.text(
                label: label,
                onPressed: () =>
                    Navigator.of(context).pop(AppConfirmChoice.secondary),
              ),
          ],
        ),
      ),
    );
  }
}
