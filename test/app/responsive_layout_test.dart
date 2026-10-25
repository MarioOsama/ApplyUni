import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/features/home/presentation/pages/home_page.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/dev_language_switch.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/test_error_button.dart';
import 'package:apply_uni_app/features/not_found/presentation/pages/not_found_page.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mocks.dart';
import '../helpers/pump_app.dart';

/// A placeholder screen under test, and how to build it.
class _PageCase {
  const _PageCase(this.name, this.build, this.shows);

  final String name;
  final Widget Function(MockLocaleCubit, MockConnectivityCubit) build;

  /// Controls that must be on screen, so a case can't pass by checking a
  /// page that silently stopped rendering them.
  final List<Finder> Function() shows;
}

// The offline banner's icon; the banner itself is in the tree even online.
Finder _banner() => find.byIcon(AppIcons.wifiOff);

// A small phone, the Claude Design frame and a large phone (SC-009).
const _sizes = [Size(360, 780), Size(402, 874), Size(430, 932)];
const _textScales = [1.0, 1.3];
const _locales = [Locale('en'), Locale('ar')];

Widget _home(
  Flavor flavor,
  MockLocaleCubit localeCubit,
  MockConnectivityCubit connectivityCubit,
) {
  return MultiBlocProvider(
    providers: [
      BlocProvider<LocaleCubit>.value(value: localeCubit),
      BlocProvider<ConnectivityCubit>.value(value: connectivityCubit),
    ],
    // isRelease defaults to kReleaseMode, which is false under flutter
    // test, so prod shows the test error button: between the two flavors
    // every optional home control is rendered.
    child: HomePage(flavor: flavor, errorReporter: MockErrorReporter()),
  );
}

final _pages = [
  _PageCase(
    'HomePage dev',
    (l, c) => _home(Flavor.dev, l, c),
    () => [_banner(), find.byType(DevLanguageSwitch)],
  ),
  _PageCase(
    'HomePage prod (debug)',
    (l, c) => _home(Flavor.prod, l, c),
    () => [_banner(), find.byType(TestErrorButton)],
  ),
  // NotFoundPage has no offline banner, so the cubits are unused.
  _PageCase(
    'NotFoundPage',
    (_, _) => const NotFoundPage(),
    () => [find.byType(FilledButton)],
  ),
];

void main() {
  late MockLocaleCubit localeCubit;
  late MockConnectivityCubit connectivityCubit;

  setUp(() {
    localeCubit = MockLocaleCubit();
    connectivityCubit = MockConnectivityCubit();
    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    // Offline, so the banner is visible and is checked with the page.
    whenListen(
      connectivityCubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(
        status: ConnectivityStatus.offline,
      ),
    );
  });

  group('responsive layout and accessibility (SC-009, FR-035, FR-036)', () {
    for (final page in _pages) {
      for (final size in _sizes) {
        for (final textScale in _textScales) {
          for (final locale in _locales) {
            final name =
                '${page.name} at ${size.width.toInt()}x'
                '${size.height.toInt()}, text scale $textScale, '
                '${locale.languageCode}';

            testWidgets(name, (tester) async {
              final semantics = tester.ensureSemantics();
              // Disposed in finally so a failed expectation doesn't also
              // report a leaked semantics handle.
              try {
                await tester.pumpApp(
                  page.build(localeCubit, connectivityCubit),
                  size: size,
                  textScale: textScale,
                  locale: locale,
                );

                expect(tester.takeException(), isNull, reason: 'overflow');
                for (final finder in page.shows()) {
                  expect(finder, findsOneWidget);
                }
                await expectLater(
                  tester,
                  meetsGuideline(androidTapTargetGuideline),
                );
                await expectLater(
                  tester,
                  meetsGuideline(labeledTapTargetGuideline),
                );
                await expectLater(
                  tester,
                  meetsGuideline(textContrastGuideline),
                );
              } finally {
                semantics.dispose();
              }
            });
          }
        }
      }
    }
  });
}
