import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_banners.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The line over a catalogue list: offline, a failed refresh, or nothing
/// (spec 005 Edge Cases; T080).
void main() {
  Future<void> pumpBanners(
    WidgetTester tester, {
    Failure? refreshFailure,
    ConnectivityStatus status = ConnectivityStatus.online,
  }) async {
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );
    await pumpComponent(
      tester,
      (_) => BlocProvider<ConnectivityCubit>.value(
        value: connectivity,
        child: CatalogueBanners(refreshFailure: refreshFailure),
      ),
    );
  }

  String? bannerBody(WidgetTester tester) {
    final banners = find.byType(AppBanner);
    return banners.evaluate().isEmpty
        ? null
        : tester.widget<AppBanner>(banners).body;
  }

  testWidgets("a 401 refresh (a guest's) shows the generic error, never the "
      'session-expired text', (tester) async {
    await pumpBanners(tester, refreshFailure: const Failure.unauthorized());
    expect(bannerBody(tester), _en.errorUnknown);
    expect(find.text(_en.errorUnauthorized), findsNothing);
  });

  for (final failure in const <Failure>[
    Failure.network(),
    Failure.timeout(),
    Failure.server(statusCode: 500),
    Failure.server(statusCode: 404),
    Failure.unknown(),
  ]) {
    testWidgets('$failure keeps its own message', (tester) async {
      await pumpBanners(tester, refreshFailure: failure);
      expect(bannerBody(tester), failureMessage(failure, _en));
    });
  }

  testWidgets('offline shows the offline banner, over a failed refresh too', (
    tester,
  ) async {
    await pumpBanners(
      tester,
      refreshFailure: const Failure.unauthorized(),
      status: ConnectivityStatus.offline,
    );
    expect(find.byType(OfflineBanner), findsOneWidget);
    // The offline banner's own AppBanner, and no error one.
    expect(find.byType(AppBanner), findsOneWidget);
    expect(find.text(_en.errorUnknown), findsNothing);
  });

  testWidgets('online with nothing failed shows nothing', (tester) async {
    await pumpBanners(tester);
    expect(find.byType(AppBanner), findsNothing);
    expect(find.byType(OfflineBanner), findsNothing);
  });
}
