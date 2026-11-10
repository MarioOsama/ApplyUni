import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// The gallery's "Account prompt" section: [AppAccountPromptSheet], the
/// sheet a guest sees when they tap Apply (spec 005, G.3).
class AccountPromptSection extends StatelessWidget {
  /// Creates the section.
  const AccountPromptSection({super.key});

  /// The section heading, shared with the gallery list and tests.
  static const String sectionTitle = 'Account prompt';

  // A long programme and a mixed-script university, as the catalogue
  // sends them.
  static const String _programme =
      'Computing, Technology & Games Development Programmes';
  static const String _university = 'جامعة APU';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = l10n.applyPromptMessage(_programme, _university);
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
