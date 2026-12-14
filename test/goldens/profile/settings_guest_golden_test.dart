/// Golden tests for ST.2, a guest's Profile tab (spec 009, T058): the
/// sign-in card, then Language, Reach us, Legal and About, over the tab bar.
/// EN and AR at 402 x 1170 @1.0 (the frame is full length) and 360 x 640
/// @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/pages/guest_settings_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import 'profile_golden_helpers.dart';

void main() {
  setUpAll(initGolden);

  profileGoldenMatrix(
    'st2_settings_guest',
    (tester, locale, layout) async {
      final connectivity = MockConnectivityCubit();
      whenListen(
        connectivity,
        const Stream<ConnectivityState>.empty(),
        initialState: const ConnectivityState(),
      );
      await tester.pumpApp(
        BlocProvider<ConnectivityCubit>.value(
          value: connectivity,
          child: Builder(
            builder: (context) {
              final l10n = context.l10n;
              return AppShellScaffold(
                currentIndex: AppTab.profile.index,
                onTabSelected: (_) {},
                tabs: [
                  for (final tab in AppTab.values)
                    AppTabItem(icon: tab.icon, label: tab.label(l10n)),
                ],
                child: GuestSettingsPage(
                  onSignIn: () {},
                  onCreateAccount: () {},
                  language: locale.languageCode == 'ar'
                      ? l10n.languageArabic
                      : ltr(l10n.languageEnglish),
                  onLanguage: () {},
                  onContact: () {},
                  onWhatsApp: () {},
                  onCall: () {},
                  onEmail: () {},
                  onPrivacyPolicy: () {},
                  onTermsOfUse: () {},
                  showRate: true,
                  onRate: () {},
                  version: '1.0.0 (12)',
                ),
              );
            },
          ),
        ),
        locale: locale,
        size: layout.$1,
        textScale: layout.$2,
      );
    },
    designSize: const Size(402, 1170),
    designSuffix: '402x1170_1_0',
  );
}
