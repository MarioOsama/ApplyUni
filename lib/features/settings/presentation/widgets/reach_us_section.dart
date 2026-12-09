import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:flutter/widgets.dart';

/// The Reach us section (PR.1): Contact us (the form), WhatsApp, Call us and
/// Email us. The last three leave the app.
class ReachUsSection extends StatelessWidget {
  /// Creates the section.
  const ReachUsSection({
    required this.onContact,
    required this.onWhatsApp,
    required this.onCall,
    required this.onEmail,
    super.key,
  });

  /// Opens the Contact us form.
  final VoidCallback onContact;

  /// Opens the WhatsApp numbers.
  final VoidCallback onWhatsApp;

  /// Opens the phone numbers.
  final VoidCallback onCall;

  /// Opens the mail app.
  final VoidCallback onEmail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsSection(
      title: l10n.settingsSectionReachUs,
      rows: [
        AppListRow(
          title: l10n.contactTitle,
          subtitle: l10n.settingsContactSubtitle,
          leading: const AppRowLeading.icon(AppIcons.messageSquareText),
          trailing: AppRowTrailing.chevron,
          onTap: onContact,
        ),
        AppListRow(
          title: l10n.reachUsWhatsApp,
          leading: const AppRowLeading.icon(AppIcons.messageCircle),
          trailing: AppRowTrailing.external,
          onTap: onWhatsApp,
        ),
        AppListRow(
          title: l10n.reachUsCallUs,
          leading: const AppRowLeading.icon(AppIcons.phone),
          trailing: AppRowTrailing.external,
          onTap: onCall,
        ),
        AppListRow(
          title: l10n.reachUsEmailUs,
          leading: const AppRowLeading.icon(AppIcons.mail),
          trailing: AppRowTrailing.external,
          onTap: onEmail,
        ),
      ],
    );
  }
}
