import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// Sign out and Delete account, each in a card of its own (PR.1).
///
/// Sign out asks first (A.12, spec 003); only a confirmation calls
/// [onSignOut], and a cancel or a dismissed sheet changes nothing. Delete
/// account is a Raspberry Deep action that opens the deletion flow.
class SessionActions extends StatelessWidget {
  /// Creates the actions.
  const SessionActions({
    required this.onSignOut,
    required this.onDeleteAccount,
    super.key,
  });

  /// Signs the student out, after they confirmed.
  final VoidCallback onSignOut;

  /// Opens "Delete account".
  final VoidCallback onDeleteAccount;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: l10n.signOutSheetTitle,
      body: l10n.signOutSheetBody,
      confirmLabel: l10n.signOutConfirm,
      cancelLabel: l10n.signOutCancel,
    );
    if (confirmed ?? false) onSignOut();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        AppListCard(
          rows: [
            AppListRow(
              title: l10n.profileSignOut,
              leading: const AppRowLeading.icon(AppIcons.logOut),
              trailing: AppRowTrailing.none,
              onTap: () => unawaited(_confirmSignOut(context)),
            ),
          ],
        ),
        AppListCard(
          rows: [
            AppListRow(
              title: l10n.deleteAccountTitle,
              leading: const AppRowLeading.icon(AppIcons.trash2),
              trailing: AppRowTrailing.chevron,
              accent: true,
              onTap: onDeleteAccount,
            ),
          ],
        ),
      ],
    );
  }
}
