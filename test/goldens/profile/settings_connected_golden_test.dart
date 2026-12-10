/// Golden tests for ST.4 to ST.8, Connected accounts and its password sheet
/// (spec 009, T068): EN and AR at 402 x 874 @1.0 and 360 x 640 @1.3.
///
/// ST.4, ST.6, ST.7 and ST.8 are the iPhone frames, so Apple is offered; the
/// phone's own record is faked, since a provider's email is only known while
/// the screen lives (spec 009 R4).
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
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/connected_accounts_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/profile/connected_accounts_test_setup.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import 'profile_golden_helpers.dart';

class _MockConnectedAccountsCubit extends MockCubit<ConnectedAccountsState>
    implements ConnectedAccountsCubit {}

/// ST.4's rows: password and Google connected, Apple to connect.
const ConnectedAccountsState _st4 = ConnectedAccountsState(
  methods: SignInMethods(google: true),
  offered: [SocialProvider.google, SocialProvider.apple],
  emails: {SocialProvider.google: 'layla.alsayed@gmail.com'},
);

MockConnectivityCubit _connectivity({bool online = true}) {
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

Widget _page(
  ConnectedAccountsCubit cubit, {
  required MockConnectivityCubit connectivity,
}) => MultiBlocProvider(
  providers: [
    BlocProvider<ConnectedAccountsCubit>.value(value: cubit),
    BlocProvider<ConnectivityCubit>.value(value: connectivity),
  ],
  child: ConnectedAccountsPage(student: laylaStudent, onBack: () {}),
);

/// Pumps the page over a mocked cubit that starts in [initial] and then
/// answers [later] (which is what makes the page react, as a real Connect
/// does).
Future<void> _pump(
  WidgetTester tester,
  Locale locale,
  GoldenLayout layout,
  ConnectedAccountsState initial, {
  Iterable<ConnectedAccountsState> later = const [],
  bool online = true,
}) async {
  final cubit = _MockConnectedAccountsCubit();
  whenListen(cubit, Stream.fromIterable(later), initialState: initial);
  await tester.pumpApp(
    _page(cubit, connectivity: _connectivity(online: online)),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
    settle: false,
  );
  await _frames(tester);
}

/// A spinner or the toast's timer never settles: pump the frames instead.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(initGolden);

  profileGoldenMatrix('st4_connected_accounts', (tester, locale, layout) async {
    await _pump(tester, locale, layout, _st4);
  });

  profileGoldenMatrix('st5_connect_password', (tester, locale, layout) async {
    // The real cubit over fakes: the page opens the sheet itself, and the
    // password is typed in the field, as the frame draws it.
    final fake = FakeConnectedAccounts(
      methods: const SignInMethods(google: true),
    );
    final cubit = fake.cubit();
    addTearDown(cubit.close);
    await cubit.load();
    await tester.pumpApp(
      _page(cubit, connectivity: _connectivity()),
      locale: locale,
      size: layout.$1,
      textScale: layout.$2,
    );
    await tester.tap(
      find.byWidgetPredicate(
        (w) =>
            w is AppProviderButton &&
            w.compact &&
            w.provider == SocialProvider.apple,
      ),
    );
    await _frames(tester);
    await tester.enterText(find.byType(EditableText), 'secret');
    await _frames(tester);
  });

  profileGoldenMatrix('st6_connected_done', (tester, locale, layout) async {
    const done = ConnectedAccountsState(
      methods: SignInMethods(google: true, apple: true),
      offered: [SocialProvider.google, SocialProvider.apple],
      emails: {
        SocialProvider.google: 'layla.alsayed@gmail.com',
        SocialProvider.apple: 'layla@icloud.com',
      },
      provider: SocialProvider.apple,
      justConnected: SocialProvider.apple,
    );
    await _pump(tester, locale, layout, _st4, later: [done]);
  });

  profileGoldenMatrix('st7_connect_failed', (tester, locale, layout) async {
    await _pump(
      tester,
      locale,
      layout,
      _st4.copyWith(
        provider: SocialProvider.apple,
        notice: ConnectedAccountsNotice.linkedElsewhere,
      ),
    );
  });

  profileGoldenMatrix('st8_connected_offline', (tester, locale, layout) async {
    await _pump(tester, locale, layout, _st4, online: false);
  });
}
