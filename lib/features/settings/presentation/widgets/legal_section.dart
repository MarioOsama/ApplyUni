import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:flutter/widgets.dart';

/// The Legal section (PR.1): Privacy policy and Terms of use, which open in
/// the in-app browser.
class LegalSection extends StatelessWidget {
  /// Creates the section.
  const LegalSection({
    required this.onPrivacyPolicy,
    required this.onTermsOfUse,
    super.key,
  });

  /// Opens the privacy policy.
  final VoidCallback onPrivacyPolicy;

  /// Opens the terms of use.
  final VoidCallback onTermsOfUse;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSection(
      title: l10n.settingsSectionLegal,
      rows: [
        AppListRow(
          title: l10n.settingsPrivacyPolicy,
          leading: const AppRowLeading.icon(AppIcons.shieldCheck),
          trailing: AppRowTrailing.inAppBrowser,
          onTap: onPrivacyPolicy,
        ),
        AppListRow(
          title: l10n.settingsTermsOfUse,
          leading: const AppRowLeading.icon(AppIcons.scrollText),
          trailing: AppRowTrailing.inAppBrowser,
          onTap: onTermsOfUse,
        ),
      ],
    );
  }
}
