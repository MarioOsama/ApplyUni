import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/profile_sign_out_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:flutter/widgets.dart';

/// The Profile tab of a My documents entry (D.14; spec 007, T066), framed
/// as the shell frames it: the signed-in Profile over the tab bar, with the
/// "My documents" row after the account card, as the tab root builds it.
///
/// The row reads the entry's `DocumentsSummaryCubit` and its tap goes to
/// [onOpenDocuments]. Sign out and Change password do what the entry's own
/// session and router do: the app's session is never touched.
class DocumentsPreviewProfile extends StatelessWidget {
  /// Creates the Profile screen; [onOpenDocuments] opens My documents.
  const DocumentsPreviewProfile({required this.onOpenDocuments, super.key});

  /// Opens My documents, given the row's context.
  final void Function(BuildContext context) onOpenDocuments;

  static const Student _student = Student(
    firstName: 'Sample',
    lastName: 'Student',
    email: 'student@example.com',
  );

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
      child: ProfileSignOutPage(
        student: _student,
        flavor: Flavor.dev,
        errorReporter: const NoopErrorReporter(),
        // Change password is not part of the preview.
        onChangePassword: () {},
        documentsEntry: Builder(
          builder: (context) =>
              DocumentsEntryRow(onOpen: () => onOpenDocuments(context)),
        ),
      ),
    );
  }
}
