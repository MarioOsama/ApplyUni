import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/language_picker.dart';
import 'package:apply_uni_app/app/router/reach_us_actions.dart';
import 'package:apply_uni_app/app/router/settings_cubit_factory.dart';
import 'package:apply_uni_app/app/router/settings_links.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_state.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/account_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/legal_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/preferences_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/session_actions.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Profile tab for a signed-in student (spec 009 US5, PR.1): the
/// profile feature's [ProfilePage] over its [ProfileCubit], with the
/// settings sections built from `features/settings` (the app layer composes
/// the features, CLAUDE.md §4).
///
/// The cubit is made here, keyed by the student so a student who signs in
/// after another one never sees the earlier details.
class ProfileTabPage extends StatelessWidget {
  /// Creates the tab for [student], in the running [flavor].
  const ProfileTabPage({
    required this.student,
    required this.flavor,
    required this.errorReporter,
    super.key,
  });

  /// Who is signed in.
  final Student student;

  /// The running flavor, for the test error button.
  final Flavor flavor;

  /// Where the test error button reports.
  final ErrorReporter errorReporter;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      key: ValueKey(student),
      providers: [
        BlocProvider<ProfileCubit>(
          create: (_) {
            final cubit = sl<ProfileCubit>();
            unawaited(cubit.load());
            return cubit;
          },
        ),
        // Follows the app's LocaleCubit and applies the language pick
        // (T057), and reads the notification status and the version; it
        // takes the app's cubit, so it isn't registered in get_it.
        BlocProvider<SettingsCubit>(
          create: (context) => createSettingsCubit(
            context.read<LocaleCubit>(),
            withNotifications: true,
          ),
        ),
      ],
      child: ProfilePage(
        flavor: flavor,
        errorReporter: errorReporter,
        onOpenDetails: () =>
            unawaited(context.push<void>(AppRoutes.profileDetailsPath)),
        sectionsBuilder: _sections,
      ),
    );
  }

  List<Widget> _sections(
    BuildContext context,
    Student student,
    SignInMethods methods,
  ) {
    final settings = context.select<SettingsCubit, SettingsState>(
      (cubit) => cubit.state,
    );
    final ratePage = context.read<SettingsCubit>().ratePage;
    void open(String path) => unawaited(context.push<void>(path));
    return [
      AccountSection(
        // Its cubit is the shell's (app_router.dart); the row loads it when
        // it first builds, so only a signed-in Profile asks.
        documentsEntry: DocumentsEntryRow(
          inCard: true,
          onOpen: () => open(AppRoutes.documentsPath),
        ),
        methods: methods,
        onConnectedAccounts: () => unawaited(_connectedAccounts(context)),
        onChangePassword: () => unawaited(_changePassword(context)),
      ),
      PreferencesSection(
        language: appLanguageName(context, settings.language),
        onLanguage: () => unawaited(pickAppLanguage(context)),
        notificationsOn: settings.notificationsOn,
        onNotifications: () => unawaited(
          context.read<SettingsCubit>().openNotificationSettings(),
        ),
        onResume: () =>
            unawaited(context.read<SettingsCubit>().refreshNotifications()),
      ),
      ReachUsSection(
        onContact: () => open(AppRoutes.contactPath),
        onWhatsApp: () => unawaited(ReachUs.whatsApp(context)),
        onCall: () => unawaited(ReachUs.call(context)),
        onEmail: () => unawaited(ReachUs.email(context)),
      ),
      LegalSection(
        onPrivacyPolicy: () => unawaited(SettingsLinks.privacyPolicy(context)),
        onTermsOfUse: () => unawaited(SettingsLinks.terms(context)),
      ),
      AboutSection(
        showRate: ratePage != null,
        onRate: () {
          if (ratePage != null) {
            unawaited(SettingsLinks.rate(context, ratePage));
          }
        },
        version: settings.version,
      ),
      SessionActions(
        onSignOut: () =>
            context.read<AuthBloc>().add(const AuthEvent.signOutRequested()),
        onDeleteAccount: () => open(AppRoutes.deleteAccountPath),
      ),
    ];
  }

  /// Opens Connected accounts and reads the chips again when it comes back,
  /// since a Connect there changes them (spec 009 US9, P6-1: the cubit reads
  /// once).
  Future<void> _connectedAccounts(BuildContext context) async {
    final profile = context.read<ProfileCubit>();
    await GoRouter.of(context).push<void>(AppRoutes.connectedAccountsPath);
    if (!profile.isClosed) await profile.load();
  }

  /// Opens A.15 and shows "Password updated" when it comes back with a
  /// change (spec 004).
  Future<void> _changePassword(BuildContext context) async {
    final message = context.l10n.passwordUpdatedSnackbar;
    final changed = await GoRouter.of(
      context,
    ).push<bool>(AppRoutes.changePasswordPath);
    if ((changed ?? false) && context.mounted) {
      showAppSnackbar(context, message: message);
    }
  }
}
