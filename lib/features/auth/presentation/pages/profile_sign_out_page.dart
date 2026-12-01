import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Profile tab while signed in, until spec 010 builds the real one
/// (A.11, research R16): who is signed in, a "Change password" row (spec
/// 004, drawn from the tokens) and a "Sign out" row, with the optional
/// [documentsEntry] after the account card (spec 007, D.14).
///
/// "Sign out" asks first (A.12, FR-023); confirming sends
/// `AuthEvent.signOutRequested`, and the guard then leaves the shell.
/// Spec 001's [TestErrorButton] lives here, on prod debug builds only, so
/// it stays reachable (FR-038).
class ProfileSignOutPage extends StatelessWidget {
  /// Creates the page for [student] in the running [flavor].
  ///
  /// [isRelease] defaults to [kReleaseMode]; tests pass it to cover both
  /// build modes, since `flutter test` always runs in debug.
  const ProfileSignOutPage({
    required this.student,
    required this.flavor,
    required this.errorReporter,
    required this.onChangePassword,
    this.documentsEntry,
    this.isRelease = kReleaseMode,
    super.key,
  });

  /// Who is signed in.
  final Student student;

  /// The running flavor, passed in by the route so no widget reads the
  /// service locator.
  final Flavor flavor;

  /// Where [TestErrorButton] sends its fake errors.
  final ErrorReporter errorReporter;

  /// Opens Change password (A.15).
  final VoidCallback onChangePassword;

  /// A card of its own shown directly after the account card, above the
  /// Change password and Sign out card, or null for none.
  ///
  /// The app layer passes spec 007's "My documents" row, so auth stays
  /// unaware of documents. It is a whole card (D.14 draws it apart), and the
  /// page adds the gap after it.
  final Widget? documentsEntry;

  /// Whether this is a release build.
  final bool isRelease;

  // Only prod sends to Sentry, so only there is the button useful; release
  // builds never show it, so it never reaches the stores.
  bool get _showsTestErrorButton => flavor == Flavor.prod && !isRelease;

  Future<void> _confirmSignOut(BuildContext context) async {
    final l10n = context.l10n;
    final authBloc = context.read<AuthBloc>();
    final confirmed = await showAppConfirmSheet(
      context,
      icon: AppIcons.logOut,
      title: l10n.signOutSheetTitle,
      body: l10n.signOutSheetBody,
      confirmLabel: l10n.signOutConfirm,
      cancelLabel: l10n.signOutCancel,
    );
    // Cancel and a dismissed sheet change nothing (US6 #2).
    if (confirmed ?? false) {
      authBloc.add(const AuthEvent.signOutRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final identity = _identity(context);

    return AppScaffold(
      navBar: AppAppBar.large(
        title: l10n.tabProfile,
        subtitle: l10n.profileComingSoon,
      ),
      top: const OfflineBanner(),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (identity != null) ...[
              AppListCard(rows: [identity]),
              SizedBox(height: AppSpacing.s12),
            ],
            if (documentsEntry case final entry?) ...[
              entry,
              SizedBox(height: AppSpacing.s12),
            ],
            AppListCard(
              rows: [
                AppListRow(
                  title: l10n.profileChangePassword,
                  leading: const AppRowLeading.icon(AppIcons.lock),
                  trailing: AppRowTrailing.chevron,
                  onTap: onChangePassword,
                ),
                AppListRow(
                  title: l10n.profileSignOut,
                  leading: const AppRowLeading.icon(AppIcons.logOut),
                  trailing: AppRowTrailing.none,
                  accent: true,
                  onTap: () => _confirmSignOut(context),
                ),
              ],
            ),
            if (_showsTestErrorButton) ...[
              SizedBox(height: AppSpacing.sectionGap),
              Center(child: TestErrorButton(reporter: errorReporter)),
            ],
          ],
        ),
      ),
    );
  }

  /// The student's name over "Signed in as" and the email, which reads
  /// left to right in Arabic too. Details that couldn't be read leave an
  /// empty student (data-model §6): then the email alone, or no card.
  AppListRow? _identity(BuildContext context) {
    final name = '${student.firstName} ${student.lastName}'.trim();
    final email = student.email;
    if (name.isEmpty && email.isEmpty) return null;
    return AppListRow(
      title: name.isEmpty ? email : name,
      subtitle: name.isEmpty || email.isEmpty
          ? null
          : '${context.l10n.profileSignedInAs} ${ltr(email)}',
      leading: const AppRowLeading.bubble(AppIcons.circleUser),
      trailing: AppRowTrailing.none,
    );
  }
}
