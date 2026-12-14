/// The screens the whole-app audit (spec 002, US5) runs over, and how to
/// open each one.
///
/// The tap-target audit (T089) and the small-screen sweep (T092) share this
/// list so they can't drift apart: both cover the 17 gallery sections, the
/// four tab roots, a tab's sub-screen, the flow and the not-found page.
library;

import 'package:apply_uni_app/app/dev/dev_routes_factory.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_frame.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_sections.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_state.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/error_reporter.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_explore.dart';
import '../helpers/fake_profile.dart';
import '../helpers/fake_social_auth_service.dart';
import '../helpers/mocks.dart';
import '../helpers/no_documents.dart';
import '../helpers/pump_app.dart';

/// One size, text scale and language a screen is audited at.
typedef AuditLayout = ({Size size, double textScale, Locale locale});

/// A screen of the audit and how to open it.
class AuditScreen {
  /// Creates an [AuditScreen].
  const AuditScreen(this.name, this.open);

  /// Names the screen in test names, so a failure says which one.
  final String name;

  /// Pumps the screen at the given layout and leaves it ready to inspect.
  final Future<void> Function(WidgetTester tester, AuditLayout layout) open;
}

/// Registers the connectivity cubit the shell reads from the service
/// locator. Call it from `setUp`, with [unregisterAuditServices] in
/// `tearDown`.
void registerAuditServices() {
  final cubit = MockConnectivityCubit();
  whenListen(
    cubit,
    const Stream<ConnectivityState>.empty(),
    // Offline, so the banner is on screen and audited with the page.
    initialState: const ConnectivityState(status: ConnectivityStatus.offline),
  );
  sl.registerFactory<ConnectivityCubit>(() => cubit);
  registerFakeExplore();
  registerNoDocuments();
  registerFakeProfile();
}

/// Undoes [registerAuditServices].
Future<void> unregisterAuditServices() async {
  await sl.unregister<ConnectivityCubit>();
  await unregisterFakeExplore();
}

/// Opens [location] through the real dev router, as the dev app does.
Future<void> _openRoute(
  WidgetTester tester,
  AuditLayout layout,
  String? location,
) async {
  // One router per test: rootNavigatorKey is a static GlobalKey.
  final router = AppRouter.create(
    flavor: Flavor.dev,
    errorReporter: const NoopErrorReporter(),
    dev: createDevRoutes(
      DevServices(
        simulateSessionExpiry: () {},
        socialAuth: FakeSocialAuthService(),
      ),
    ),
  );
  addTearDown(router.dispose);
  await tester.pumpRouterApp(
    router,
    size: layout.size,
    textScale: layout.textScale,
    locale: layout.locale,
  );
  if (location != null) {
    router.go(location);
    await tester.pumpAndSettle();
  }
}

/// The `dev-sub` path inside [tab]'s branch.
String devSubPath(AppTab tab) => '${tab.path}/${AppRoutes.devTabSubPath}';

/// The four tab roots.
final List<AuditScreen> tabRootScreens = [
  for (final tab in AppTab.values)
    AuditScreen(
      '${tab.name} tab',
      (tester, layout) =>
          _openRoute(tester, layout, tab == AppTab.explore ? null : tab.path),
    ),
];

/// Each tab's sample sub-screen, on its list state.
final List<AuditScreen> subScreens = [
  for (final tab in AppTab.values)
    AuditScreen(
      '${tab.name} dev-sub',
      (tester, layout) => _openRoute(tester, layout, devSubPath(tab)),
    ),
];

/// The dev flow, which covers the tab bar.
final AuditScreen flowScreen = AuditScreen(
  'flow',
  (tester, layout) => _openRoute(tester, layout, AppRoutes.devFlowPath),
);

/// The not-found page, reached the way a bad link reaches it.
final AuditScreen notFoundScreen = AuditScreen(
  'not-found',
  (tester, layout) => _openRoute(tester, layout, '/no-such-page'),
);

/// Every gallery section, each pumped on its own inside `GalleryFrame`.
///
/// The gallery is a lazy list, so a section that is off screen is never
/// built; pumping it alone is the only way to audit it. The section sits in
/// a scroll view with a margin on all four sides, so no control touches the
/// scroll view's edge, where the tap-target guideline skips it.
final List<AuditScreen> gallerySectionScreens = [
  for (final section in gallerySections)
    AuditScreen('gallery: ${section.title}', (tester, layout) async {
      await tester.pumpApp(
        // A Builder so the margin is read after ScreenUtil is set up.
        Builder(
          builder: (_) => GalleryFrame(
            state: GalleryState(
              locale: layout.locale,
              textScale: layout.textScale,
            ),
            child: Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsetsDirectional.all(AppSpacing.screenMargin),
                child: section.build(),
              ),
            ),
          ),
        ),
        locale: layout.locale,
        size: layout.size,
        // Shimmers and spinners in a section never settle.
        settle: false,
      );
      await tester.pump(AppMotion.stateChange);
    }),
];

/// The dev-sub sample states, in chip order.
const List<String> sampleStates = [
  'List',
  'Loading',
  'Empty',
  'Error',
  'Offline',
];

/// Taps the sample-state chip [label] and lets the body switch. Pumps fixed
/// durations: the loading state's shimmer never settles.
Future<void> selectSampleState(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(AppChip, label));
  await tester.pump();
  await tester.pump(AppMotion.stateChange);
}
