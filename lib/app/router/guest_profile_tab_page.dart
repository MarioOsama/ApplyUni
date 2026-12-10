import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/language_picker.dart';
import 'package:apply_uni_app/app/router/reach_us_actions.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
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
/// pick, so the student stays a guest. Rows whose stories come later (the
/// legal pages, Rate and the version) are laid out and do nothing yet, as in
/// `ProfileTabPage`.
class GuestProfileTabPage extends StatelessWidget {
  /// Creates the tab.
  const GuestProfileTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>(
      create: (context) =>
          SettingsCubit(localeCubit: context.read<LocaleCubit>()),
      child: Builder(builder: _page),
    );
  }

  Widget _page(BuildContext context) {
    final language = context.select<SettingsCubit, AppLanguage>(
      (cubit) => cubit.state.language,
    );
    void openToReturn(String path) => unawaited(
      context.push<void>(AppRoutes.withFrom(path, AppTab.profile.path)),
    );
    return GuestSettingsPage(
      onSignIn: () => openToReturn(AppRoutes.signInPath),
      onCreateAccount: () => openToReturn(AppRoutes.signUpPath),
      language: appLanguageName(context, language),
      onLanguage: () => unawaited(pickAppLanguage(context)),
      onContact: () => unawaited(context.push<void>(AppRoutes.contactPath)),
      onWhatsApp: () => unawaited(ReachUs.whatsApp(context)),
      onCall: () => unawaited(ReachUs.call(context)),
      onEmail: () => unawaited(ReachUs.email(context)),
      // TODO(T070): the in-app browser.
      onPrivacyPolicy: () {},
      onTermsOfUse: () {},
      // TODO(T071): the store page and the app version.
      showRate: false,
      onRate: () {},
      version: null,
    );
  }
}
