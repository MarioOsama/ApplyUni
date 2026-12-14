import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/language_picker.dart';
import 'package:apply_uni_app/app/router/reach_us_actions.dart';
import 'package:apply_uni_app/app/router/settings_cubit_factory.dart';
import 'package:apply_uni_app/app/router/settings_links.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_state.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Profile tab for a guest (ST.2; spec 009 US11): the settings feature's
/// [GuestSettingsPage] with its actions wired by the app layer.
///
/// Sign in and Create an account are pushed with the Profile tab as the
/// location to come back to (FR-058), as the other guest tabs do. The
/// [SettingsCubit] follows the app's `LocaleCubit` and applies the language
/// pick, so the student stays a guest. A guest has no Notifications row, so
/// the cubit never reads the phone's permission.
class GuestProfileTabPage extends StatelessWidget {
  /// Creates the tab.
  const GuestProfileTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (context) => createSettingsCubit(
        context.read<LocaleCubit>(),
        withNotifications: false,
      ),
      child: Builder(builder: _page),
    );
  }

  Widget _page(BuildContext context) {
    final settings = context.select<SettingsCubit, SettingsState>(
      (cubit) => cubit.state,
    );
    final ratePage = context.read<SettingsCubit>().ratePage;
    void openToReturn(String path) => unawaited(
      context.push<void>(AppRoutes.withFrom(path, AppTab.profile.path)),
    );
    return GuestSettingsPage(
      onSignIn: () => openToReturn(AppRoutes.signInPath),
      onCreateAccount: () => openToReturn(AppRoutes.signUpPath),
      language: appLanguageName(context, settings.language),
      onLanguage: () => unawaited(pickAppLanguage(context)),
      onContact: () => unawaited(context.push<void>(AppRoutes.contactPath)),
      onWhatsApp: () => unawaited(ReachUs.whatsApp(context)),
      onCall: () => unawaited(ReachUs.call(context)),
      onEmail: () => unawaited(ReachUs.email(context)),
      onPrivacyPolicy: () => unawaited(SettingsLinks.privacyPolicy(context)),
      onTermsOfUse: () => unawaited(SettingsLinks.terms(context)),
      showRate: ratePage != null,
      onRate: () {
        if (ratePage != null) {
          unawaited(SettingsLinks.rate(context, ratePage));
        }
      },
      version: settings.version,
    );
  }
}
