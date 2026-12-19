import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_sheet_handle.dart';
import 'package:apply_uni_app/core/widgets/src/emphasised_body.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';

/// What a guest chose in an [AppAccountPromptSheet]. "Stay as a guest" and
/// a dismissal return null instead.
enum AccountPromptChoice {
  /// "Sign in".
  signIn,

  /// "Create an account".
  createAccount,
}

/// Opens an [AppAccountPromptSheet] and returns the guest's choice, or null
/// for "Stay as a guest", a tap on the dimmed page, a drag down or back.
///
/// The sheet only asks: the caller (`requireAccount` in `app/router/`) does
/// the navigation. [closeLabel] announces the dimmed page, so a screen
/// reader can dismiss the sheet from it. Every text is shown as passed.
/// [icon] and [emphasis] are as on [AppAccountPromptSheet].
Future<AccountPromptChoice?> showAppAccountPromptSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String signInLabel,
  required String createAccountLabel,
  required String stayLabel,
  required String closeLabel,
  IconData icon = AppIcons.logIn,
  String? emphasis,
}) => showModalBottomSheet<AccountPromptChoice>(
  context: context,
  // Over the whole screen, Apply bar and tab bar included, as G.3 draws it.
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppColors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
  ),
  clipBehavior: Clip.antiAlias,
  barrierLabel: closeLabel,
  builder: (_) => AppAccountPromptSheet(
    title: title,
    message: message,
    signInLabel: signInLabel,
    createAccountLabel: createAccountLabel,
    stayLabel: stayLabel,
    icon: icon,
    emphasis: emphasis,
  ),
);

/// The "needs an account" sheet (spec 005 G.3, on A.12's sheet): a grabber,
/// a blush bubble with the sign-in glyph, the [title] and [message], then
/// Sign in (primary), Create an account (outline) and Stay as a guest
/// (text).
///
/// Sign in pops with [AccountPromptChoice.signIn], Create an account with
/// [AccountPromptChoice.createAccount], and Stay as a guest with null. The
/// title is a header and the first thing a screen reader reaches; the
/// bubble and the grabber are decorative. Open it with
/// [showAppAccountPromptSheet].
///
/// Spec 006's F.9 ("Sign in to save") draws two more parts: the bubble's
/// [icon] (a heart) and an [emphasis] in the message (the programme's
/// name, in bold Ink). Its last button reads "Not now" through [stayLabel].
class AppAccountPromptSheet extends StatelessWidget {
  /// Creates the sheet's content.
  const AppAccountPromptSheet({
    required this.title,
    required this.message,
    required this.signInLabel,
    required this.createAccountLabel,
    required this.stayLabel,
    this.icon = AppIcons.logIn,
    this.emphasis,
    super.key,
  });

  /// The question, such as "Sign in to apply".
  final String title;

  /// Why an account is needed; for Apply it names the programme and the
  /// university.
  final String message;

  /// The primary button's label.
  final String signInLabel;

  /// The outline button's label.
  final String createAccountLabel;

  /// The text button's label, which closes the sheet.
  final String stayLabel;

  /// The glyph in the bubble: the sign-in glyph unless the caller says
  /// what the sheet is for.
  final IconData icon;

  /// A part of [message] set in bold Ink, such as a programme's name, or
  /// null for none. Its first occurrence is bolded; a part [message]
  /// doesn't contain bolds nothing.
  final String? emphasis;

  @override
  Widget build(BuildContext context) {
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
                  EmphasisedBody(
                    body: message,
                    emphasis: emphasis,
                    style: text.body.copyWith(color: AppColors.navy),
                    // The body's size and line height in the row title's
                    // weight, as the confirmation sheet's emphasis.
                    emphasisStyle: text.body.copyWith(
                      color: colors.textPrimary,
                      fontWeight: text.rowTitle.fontWeight,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppSpacing.s24),
            AppButton.primary(
              label: signInLabel,
              onPressed: () => navigator.pop(AccountPromptChoice.signIn),
            ),
            SizedBox(height: AppSpacing.s10),
            AppButton.outline(
              label: createAccountLabel,
              onPressed: () => navigator.pop(AccountPromptChoice.createAccount),
            ),
            SizedBox(height: AppSpacing.s10),
            // Navy, as G.3 draws it: a quiet way out, not a link.
            AppButton.text(label: stayLabel, onPressed: navigator.pop),
          ],
        ),
      ),
    );
  }
}
