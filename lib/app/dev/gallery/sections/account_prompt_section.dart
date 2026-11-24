import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Account prompt" section: [AppAccountPromptSheet], the
/// sheet a guest sees when they tap Continue in the application sheet
/// (G.3; spec 005, with spec 006's AP.6 copy), and the heart's version (F.9;
/// spec 006: the heart bubble, the programme in bold, "Not now").
class AccountPromptSection extends StatelessWidget {
  /// Creates the section.
  const AccountPromptSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Account prompt';

  // A long programme, as the catalogue sends it.
  static const String _programme =
      'Computing, Technology & Games Development Programmes';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = l10n.applySignInMessage(_programme);
    return GallerySection(
      title: sectionTitle,
      children: [
        GallerySpecimen(
          label: 'Sign in to apply (G.3, preview)',
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
                child: ColoredBox(
                  color: AppColors.white,
                  child: AppAccountPromptSheet(
                    title: l10n.applyPromptTitle,
                    message: message,
                    signInLabel: l10n.guestPromptSignIn,
                    createAccountLabel: l10n.accountPromptCreateAccount,
                    stayLabel: l10n.accountPromptStay,
                  ),
                ),
              ),
            ),
          ),
        ),
        GallerySpecimen(
          label: 'Sign in to save (F.9, preview)',
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
                child: ColoredBox(
                  color: AppColors.white,
                  child: AppAccountPromptSheet(
                    title: l10n.savedPromptTitle,
                    message: l10n.savedPromptMessage(_programme),
                    signInLabel: l10n.guestPromptSignIn,
                    createAccountLabel: l10n.accountPromptCreateAccount,
                    stayLabel: l10n.savedPromptNotNow,
                    icon: AppIcons.heart,
                    emphasis: _programme,
                  ),
                ),
              ),
            ),
          ),
        ),
        GallerySpecimen(
          label: 'as a modal (returns the choice, or null for Stay)',
          child: AppButton.outline(
            label: 'Open the account sheet',
            onPressed: () => showAppAccountPromptSheet(
              context,
              title: l10n.applyPromptTitle,
              message: message,
              signInLabel: l10n.guestPromptSignIn,
              createAccountLabel: l10n.accountPromptCreateAccount,
              stayLabel: l10n.accountPromptStay,
              closeLabel: l10n.actionClose,
            ),
          ),
        ),
      ],
    );
  }
}
