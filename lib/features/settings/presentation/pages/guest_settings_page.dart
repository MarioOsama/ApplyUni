import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/guest_account_card.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/legal_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/preferences_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_section.dart';
import 'package:flutter/widgets.dart';

/// The Profile tab for a guest (ST.2; spec 009 US11, FR-058): "You're
/// browsing as a guest", the sign-in card, then Preferences (Language only),
/// Reach us, Legal and About.
///
/// A guest has no profile card, Account, Notifications, Sign out or Delete
/// account, so this page has no way to show them: it takes only what the
/// sections it keeps need. The app layer passes the values and actions, as
/// it does for the signed-in tab (it composes the features, CLAUDE.md §4),
/// and decides that Sign in and Create an account come back to Profile.
class GuestSettingsPage extends StatelessWidget {
  /// Creates the page.
  const GuestSettingsPage({
    required this.onSignIn,
    required this.onCreateAccount,
    required this.language,
    required this.onLanguage,
    required this.onContact,
    required this.onWhatsApp,
    required this.onCall,
    required this.onEmail,
    required this.onPrivacyPolicy,
    required this.onTermsOfUse,
    required this.showRate,
    required this.onRate,
    required this.version,
    super.key,
  });

  /// Opens Sign in.
  final VoidCallback onSignIn;

  /// Opens Create an account.
  final VoidCallback onCreateAccount;

  /// The app's language in its own name, as the Language row's value.
  final String language;

  /// Opens the language sheet.
  final VoidCallback onLanguage;

  /// Opens the Contact us form.
  final VoidCallback onContact;

  /// Opens the WhatsApp numbers.
  final VoidCallback onWhatsApp;

  /// Opens the phone numbers.
  final VoidCallback onCall;

  /// Opens the mail app.
  final VoidCallback onEmail;

  /// Opens the privacy policy.
  final VoidCallback onPrivacyPolicy;

  /// Opens the terms of use.
  final VoidCallback onTermsOfUse;

  /// Whether the store page is configured, so Rate shows.
  final bool showRate;

  /// Opens the store page.
  final VoidCallback onRate;

  /// The app's version and build, or null if unread.
  final String? version;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      navBar: AppAppBar.large(
        title: l10n.tabProfile,
        subtitle: l10n.guestPromptTitle,
      ),
      top: const OfflineBanner(),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sectionGap,
          children: [
            GuestAccountCard(
              onSignIn: onSignIn,
              onCreateAccount: onCreateAccount,
            ),
            PreferencesSection.languageOnly(
              language: language,
              onLanguage: onLanguage,
            ),
            ReachUsSection(
              onContact: onContact,
              onWhatsApp: onWhatsApp,
              onCall: onCall,
              onEmail: onEmail,
            ),
            LegalSection(
              onPrivacyPolicy: onPrivacyPolicy,
              onTermsOfUse: onTermsOfUse,
            ),
            AboutSection(showRate: showRate, onRate: onRate, version: version),
          ],
        ),
      ),
    );
  }
}
