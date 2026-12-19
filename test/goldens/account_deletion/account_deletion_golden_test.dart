/// Golden tests for the account-deletion frames (spec 009, T055): AD.1
/// Delete account, AD.2 its confirmation sheet, AD.3 the password, AD.4 a
/// wrong password, AD.5 a Google account, AD.5b "One more step", AD.6
/// deleting, AD.7 a failure and AD.9 offline. EN and AR at 402 x 874 @1.0
/// and 360 x 640 @1.3. AD.8 is Welcome's toast, drawn by spec 003's page and
/// covered by the flow test.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/required_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/confirm_identity_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/delete_account_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import '../auth_social/auth_social_golden_helpers.dart';

MockConnectivityCubit _connectivity(bool online) {
  final cubit = MockConnectivityCubit();
  whenListen(
    cubit,
    const Stream<ConnectivityState>.empty(),
    initialState: ConnectivityState(
      status: online ? ConnectivityStatus.online : ConnectivityStatus.offline,
    ),
  );
  return cubit;
}

Future<void> _pumpDelete(
  WidgetTester tester,
  Locale locale,
  GoldenLayout layout, {
  bool online = true,
}) async {
  await tester.pumpApp(
    BlocProvider<ConnectivityCubit>.value(
      value: _connectivity(online),
      child: DeleteAccountPage(onContinue: () {}, onLeave: () {}),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
  );
}

Future<void> _pumpConfirm(
  WidgetTester tester,
  Locale locale,
  GoldenLayout layout,
  DeleteAccountState state, {
  bool online = true,
}) async {
  final cubit = MockDeleteAccountCubit();
  whenListen(
    cubit,
    const Stream<DeleteAccountState>.empty(),
    initialState: state,
  );
  final auth = MockAuthBloc();
  whenListen(
    auth,
    const Stream<AuthState>.empty(),
    initialState: const AuthState.unauthenticated(),
  );
  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ConnectivityCubit>.value(value: _connectivity(online)),
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<DeleteAccountCubit>.value(value: cubit),
      ],
      child: ConfirmIdentityPage(
        email: 'layla@example.com',
        onBack: () {},
        onCancel: () {},
      ),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
    // A spinner never settles.
    settle: !state.isBusy,
  );
  if (state.isBusy) await tester.pump(const Duration(milliseconds: 300));
}

const _password = DeleteAccountState(mode: DeleteAccountMode.password);

void main() {
  setUpAll(initGolden);

  goldenMatrix('ad1_delete_account', (tester, locale, layout) async {
    await _pumpDelete(tester, locale, layout);
  });

  goldenMatrix('ad2_confirm_sheet', (tester, locale, layout) async {
    await _pumpDelete(tester, locale, layout);
    await tester.tap(find.byType(AppButton).first);
    await tester.pumpAndSettle();
  });

  goldenMatrix('ad9_delete_account_offline', (tester, locale, layout) async {
    await _pumpDelete(tester, locale, layout, online: false);
  });

  goldenMatrix('ad3_confirm_password', (tester, locale, layout) async {
    await _pumpConfirm(tester, locale, layout, _password);
  });

  goldenMatrix('ad4_wrong_password', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      _password.copyWith(
        error: DeleteAccountError.wrongPassword,
        status: FormzSubmissionStatus.failure,
      ),
    );
  });

  goldenMatrix('ad4_empty_password', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      _password.copyWith(
        passwordTouched: true,
        password: const RequiredPasswordInput.dirty(),
      ),
    );
  });

  goldenMatrix('ad4_wait', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      _password.copyWith(
        error: DeleteAccountError.wrongPassword,
        status: FormzSubmissionStatus.failure,
        waitRemaining: const Duration(seconds: 24),
      ),
    );
  });

  goldenMatrix('ad5_confirm_google', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      const DeleteAccountState(
        mode: DeleteAccountMode.provider,
        provider: SocialProvider.google,
      ),
    );
  });

  goldenMatrix('ad5_wrong_account', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      const DeleteAccountState(
        mode: DeleteAccountMode.provider,
        provider: SocialProvider.google,
        error: DeleteAccountError.wrongAccount,
        status: FormzSubmissionStatus.failure,
      ),
    );
  });

  goldenMatrix('ad5b_one_more_step', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      const DeleteAccountState(
        mode: DeleteAccountMode.passwordAndApple,
        provider: SocialProvider.apple,
        appleStep: true,
      ),
    );
  });

  goldenMatrix('ad6_deleting', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      _password.copyWith(status: FormzSubmissionStatus.inProgress),
    );
  });

  goldenMatrix('ad7_failed', (tester, locale, layout) async {
    await _pumpConfirm(
      tester,
      locale,
      layout,
      _password.copyWith(
        error: DeleteAccountError.failed,
        status: FormzSubmissionStatus.failure,
      ),
    );
  });

  goldenMatrix('ad9_confirm_offline', (tester, locale, layout) async {
    await _pumpConfirm(tester, locale, layout, _password, online: false);
  });
}
