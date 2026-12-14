/// Golden tests for Complete your account (spec 009, T038): A.17 with a
/// Google account and A.18 with an Apple one that shared no name and a
/// private relay address. EN and AR at 402 x 874 @1.0 and 360 x 640 @1.3.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/complete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/complete_account_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/complete_account_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import 'auth_social_golden_helpers.dart';

/// Pumps Complete your account over [pending], on a quiet network.
Future<void> _pump(
  WidgetTester tester,
  PendingSocialSignIn pending, {
  required Locale locale,
  required GoldenLayout layout,
}) async {
  final fake = FakeCompleteAccount(pending: pending);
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
        BlocProvider<CompleteAccountCubit>(
          create: (_) {
            final cubit = fake.cubit();
            unawaited(cubit.init());
            return cubit;
          },
        ),
      ],
      child: CompleteAccountPage(
        onClose: () {},
        onLink: () {},
        onLinkExisting: () {},
        openLink: (_) async => true,
      ),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
  );
}

void main() {
  setUpAll(initGolden);

  goldenMatrix('a17_complete_account', (tester, locale, layout) async {
    await _pump(
      tester,
      pendingNeedsAccount(),
      locale: locale,
      layout: layout,
    );
  });

  goldenMatrix('a18_complete_account_apple', (tester, locale, layout) async {
    await _pump(
      tester,
      pendingNeedsAccount(
        provider: SocialProvider.apple,
        hints: const ProviderHints(
          email: 'x7k2q9mt4p@privaterelay.appleid.com',
        ),
      ),
      locale: locale,
      layout: layout,
    );
  });
}
