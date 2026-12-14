import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:flutter/widgets.dart';

/// The Account section (PR.1, FR-036): My documents, Connected accounts and
/// Change password.
///
/// Change password shows only for an account with a password; an account
/// made with Google or Apple has none to change. My documents is spec 007's
/// row, passed in by the app layer so settings stays unaware of documents
/// (it is built as a row of this card: `DocumentsEntryRow(inCard: true)`).
/// Connected accounts shows the providers known for the account as its
/// value, such as "Google".
class AccountSection extends StatelessWidget {
  /// Creates the section.
  const AccountSection({
    required this.documentsEntry,
    required this.methods,
    required this.onConnectedAccounts,
    required this.onChangePassword,
    super.key,
  });

  /// The My documents row.
  final AppListCardRow documentsEntry;

  /// How the account signs in: [SignInMethods.password] decides whether
  /// Change password shows, and the providers are Connected accounts' value.
  final SignInMethods methods;

  /// Opens Connected accounts.
  final VoidCallback onConnectedAccounts;

  /// Opens Change password.
  final VoidCallback onChangePassword;

  /// The known providers' brand names, which read the same in every language
  /// ("Google", "Apple"), or null when none is known.
  static String? connectedValue(SignInMethods methods) {
    final names = [
      if (methods.google) 'Google',
      if (methods.apple) 'Apple',
    ];
    return names.isEmpty ? null : names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final connected = connectedValue(methods);
    return SettingsSection(
      title: l10n.settingsSectionAccount,
      rows: [
        documentsEntry,
        AppListRow(
          title: l10n.connectedTitle,
          leading: const AppRowLeading.icon(AppIcons.link2),
          trailing: connected == null
              ? AppRowTrailing.chevron
              : AppRowTrailing.value(connected),
          onTap: onConnectedAccounts,
        ),
        if (methods.password)
          AppListRow(
            title: l10n.profileChangePassword,
            leading: const AppRowLeading.icon(AppIcons.keyRound),
            trailing: AppRowTrailing.chevron,
            onTap: onChangePassword,
          ),
      ],
    );
  }
}
