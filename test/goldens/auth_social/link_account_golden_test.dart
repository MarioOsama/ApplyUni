/// Golden tests for Link account and Link your existing account (spec 009,
/// T044): A.19 with a password typed, A.20 after a wrong password, and A.23
/// with its empty fields. EN and AR at 402 x 874 @1.0 and 360 x 640 @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/social_outcomes.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_account_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/link_existing_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/link_account_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import 'auth_social_golden_helpers.dart';

/// Pumps Link account (or, for [existing], Link your existing account) over
/// [fake], on a quiet network.
Future<void> _pump(
  WidgetTester tester,
  FakeLinkAccount fake, {
  required bool existing,
  required Locale locale,
  required GoldenLayout layout,
}) async {
  final connectivity = MockConnectivityCubit();
  whenListen(
    connectivity,
    const Stream<ConnectivityState>.empty(),
    initialState: const ConnectivityState(),
  );
  final auth = testAuthBloc(const AuthState.unauthenticated());
  addTearDown(auth.close);
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
        if (existing)
          BlocProvider<LinkExistingCubit>(
            create: (_) {
              final cubit = fake.existingCubit();
              unawaited(cubit.init());
              return cubit;
            },
          )
        else
          BlocProvider<LinkAccountCubit>(
            create: (_) {
              final cubit = fake.accountCubit();
              unawaited(cubit.init());
              return cubit;
            },
          ),
      ],
      child: existing
          ? LinkExistingPage(
              onClose: () {},
              onForgotPassword: (_) {},
              onCompleteAccount: () {},
            )
          : LinkAccountPage(
              onClose: () {},
              onForgotPassword: (_) {},
              onCompleteAccount: () {},
            ),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
  );
  // The bundled mark otherwise paints nothing in the first frame.
  await tester.runAsync(
    () => precacheImage(
      AppProviderLinkLogos.mark,
      tester.element(find.byType(Scaffold).first),
    ),
  );
  await tester.pump();
}

void main() {
  setUpAll(initGolden);

  goldenMatrix('a19_link_account', (tester, locale, layout) async {
    await _pump(
      tester,
      FakeLinkAccount(),
      existing: false,
      locale: locale,
      layout: layout,
    );
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pumpAndSettle();
  });

  goldenMatrix('a20_link_wrong_password', (tester, locale, layout) async {
    final fake = FakeLinkAccount()..linkWith(const LinkWrongPassword());
    await _pump(tester, fake, existing: false, locale: locale, layout: layout);
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pump();
    final button = find.text(lookupAppLocalizations(locale).linkAccountButton);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  });

  goldenMatrix('a23_link_existing_account', (tester, locale, layout) async {
    await _pump(
      tester,
      FakeLinkAccount(),
      existing: true,
      locale: locale,
      layout: layout,
    );
  });
}
