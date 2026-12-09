import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/account_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/session_actions.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Profile tab of a My documents entry (D.14; spec 007, T066), framed
/// as the shell frames it: the Profile over the tab bar, with the Account
/// section whose first row is "My documents", as the Profile tab builds it
/// (spec 009, PR.1). The rest of the tab is not part of the preview.
///
/// The row reads the entry's `DocumentsSummaryCubit` and its tap goes to
/// [onOpenDocuments]. Sign out acts on the entry's own session, and the
/// other rows do nothing: the app's session is never touched.
class DocumentsPreviewProfile extends StatelessWidget {
  /// Creates the Profile screen; [onOpenDocuments] opens My documents.
  const DocumentsPreviewProfile({required this.onOpenDocuments, super.key});

  /// Opens My documents, given the row's context.
  final void Function(BuildContext context) onOpenDocuments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppShellScaffold(
      currentIndex: AppTab.profile.index,
      // The other tabs are not part of the preview.
      onTabSelected: (_) {},
      tabs: [
        for (final tab in AppTab.values)
          AppTabItem(icon: tab.icon, label: tab.label(l10n)),
      ],
      child: AppScaffold(
        navBar: AppAppBar.large(title: l10n.tabProfile),
        body: Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s20),
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sectionGap,
              children: [
                AccountSection(
                  documentsEntry: DocumentsEntryRow(
                    inCard: true,
                    onOpen: () => onOpenDocuments(context),
                  ),
                  methods: const SignInMethods(),
                  onConnectedAccounts: () {},
                  onChangePassword: () {},
                ),
                SessionActions(
                  onSignOut: () => context.read<AuthBloc>().add(
                    const AuthEvent.signOutRequested(),
                  ),
                  onDeleteAccount: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
