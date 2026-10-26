import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_banner.dart';
import 'package:apply_uni_app/core/widgets/app_scaffold.dart';
import 'package:apply_uni_app/core/widgets/offline_banner.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

void main() {
  late MockConnectivityCubit cubit;

  final enText = AppLocalizationsEn().offlineBanner;
  final arText = AppLocalizationsAr().offlineBanner;

  setUp(() {
    cubit = MockConnectivityCubit();
  });

  Future<void> pumpBanner(
    WidgetTester tester, {
    required ConnectivityStatus status,
    Stream<ConnectivityState> changes = const Stream.empty(),
    Locale locale = const Locale('en'),
    Size size = const Size(402, 874),
    double textScale = 1.0,
  }) {
    whenListen(
      cubit,
      changes,
      initialState: ConnectivityState(status: status),
    );
    // Hosted in the app scaffold's top slot, where pages put it.
    return tester.pumpApp(
      BlocProvider<ConnectivityCubit>.value(
        value: cubit,
        child: const AppScaffold(top: OfflineBanner(), body: SizedBox()),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
  }

  /// The design-system banner inside the [OfflineBanner].
  Finder appBanner() => find.descendant(
    of: find.byType(OfflineBanner),
    matching: find.byType(AppBanner),
  );

  testWidgets('offline shows the localized strip with a live-region label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBanner(tester, status: ConnectivityStatus.offline);

    expect(find.text(enText), findsOneWidget);
    // The designed offline tone (C:Banner, FR-020), not a strip of its own.
    expect(appBanner(), findsOneWidget);
    final banner = tester.widget<AppBanner>(appBanner());
    expect(banner.body, enText);
    expect(banner.icon, AppIcons.wifiOff);
    expect(banner.title, isNull);
    expect(
      tester.getSemantics(find.bySemanticsLabel(enText)),
      containsSemantics(label: enText, isLiveRegion: true),
    );
    // Announced once: the text is the live region's label, not a second
    // node.
    expect(find.bySemanticsLabel(enText), findsOneWidget);

    semantics.dispose();
  });

  testWidgets('online renders nothing', (tester) async {
    await pumpBanner(tester, status: ConnectivityStatus.online);

    expect(appBanner(), findsNothing);
    expect(find.byType(OfflineBanner), findsOneWidget);
    expect(find.text(enText), findsNothing);
    expect(
      find.descendant(
        of: find.byType(OfflineBanner),
        matching: find.byType(SizedBox),
      ),
      findsOneWidget,
    );
    expect(tester.getSize(find.byType(OfflineBanner)).height, 0);
  });

  testWidgets('appears when the cubit goes offline', (tester) async {
    await pumpBanner(
      tester,
      status: ConnectivityStatus.online,
      changes: Stream.value(
        const ConnectivityState(status: ConnectivityStatus.offline),
      ),
    );
    expect(find.text(enText), findsOneWidget);
  });

  testWidgets('hides when the cubit comes back online', (tester) async {
    await pumpBanner(
      tester,
      status: ConnectivityStatus.offline,
      changes: Stream.value(const ConnectivityState()),
    );
    expect(find.text(enText), findsNothing);
  });

  testWidgets('in Arabic, the strip is laid out RTL', (tester) async {
    await pumpBanner(
      tester,
      status: ConnectivityStatus.offline,
      locale: const Locale('ar'),
    );

    expect(find.text(arText), findsOneWidget);
    expect(tester.widget<AppBanner>(appBanner()).body, arText);
    expect(
      Directionality.of(tester.element(find.text(arText))),
      TextDirection.rtl,
    );
    // The icon leads on the right in Arabic.
    final icon = tester.getRect(
      find.descendant(of: appBanner(), matching: find.byType(Icon)),
    );
    expect(icon.left, greaterThan(tester.getRect(find.text(arText)).right));
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('no overflow at text scale 1.3 on a 320-wide screen '
        '(${locale.languageCode})', (tester) async {
      await pumpBanner(
        tester,
        status: ConnectivityStatus.offline,
        locale: locale,
        size: const Size(320, 568),
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(OfflineBanner), findsOneWidget);
    });
  }
}
