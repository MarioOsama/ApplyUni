import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_actions.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_header.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_list.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_offline_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Delete account (AD.1, spec 009 US4): what gets deleted, the note about
/// applications already sent, and Continue, which opens the confirmation
/// sheet (AD.2) before the identity step. "Keep my account" and back leave.
///
/// It reads `ConnectivityCubit` from its route. Offline, Continue is
/// disabled under the offline bar (AD.9, FR-031). Navigation is passed in by
/// the route.
class DeleteAccountPage extends StatelessWidget {
  /// Creates the page.
  const DeleteAccountPage({
    required this.onContinue,
    required this.onLeave,
    super.key,
  });

  /// Opens Confirm it's you, after the student confirms the sheet.
  final VoidCallback onContinue;

  /// Leaves with nothing deleted: back, or "Keep my account".
  final VoidCallback onLeave;

  Future<void> _confirm(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmSheet(
      context,
      destructive: true,
      title: l10n.deleteAccountSheetTitle,
      body: l10n.deleteAccountSheetBody,
      confirmLabel: l10n.deleteAccountSheetConfirm,
      cancelLabel: l10n.actionCancel,
    );
    if (confirmed ?? false) onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online =
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online;
    return AppScaffold(
      navBar: AppAppBar.back(title: l10n.deleteAccountTitle, onBack: onLeave),
      top: online ? null : const DeleteAccountOfflineBanner(),
      actionBar: DeleteAccountActions(
        primaryLabel: l10n.deleteAccountContinue,
        onPrimary: online ? () => _confirm(context) : null,
        secondaryLabel: l10n.deleteAccountKeep,
        onSecondary: onLeave,
      ),
      body: Padding(
        padding: EdgeInsetsDirectional.only(
          top: AppSpacing.s20,
          bottom: AppSpacing.s12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            DeleteAccountHeader(
              warning: true,
              icon: AppIcons.trash2,
              title: l10n.deleteAccountHeading,
              body: l10n.deleteAccountIntro,
            ),
            const DeleteAccountList(),
          ],
        ),
      ),
    );
  }
}
