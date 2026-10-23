import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/home/presentation/pages/home_page.dart';
import 'package:apply_uni_app/features/home/presentation/widgets/dev_language_switch.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  late MockLocaleCubit localeCubit;

  setUp(() {
    localeCubit = MockLocaleCubit();
    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    required Flavor flavor,
    Locale locale = const Locale('en'),
    double textScale = 1.0,
  }) {
    return tester.pumpApp(
      BlocProvider<LocaleCubit>.value(
        value: localeCubit,
        child: HomePage(flavor: flavor),
      ),
      locale: locale,
      textScale: textScale,
    );
  }

  group('HomePage', () {
    testWidgets('dev shows the language switch', (tester) async {
      await pumpHome(tester, flavor: Flavor.dev);

      expect(find.byType(DevLanguageSwitch), findsOneWidget);
    });

    testWidgets('tapping العربية switches the language to Arabic', (
      tester,
    ) async {
      when(
        () => localeCubit.setLanguage(AppLanguage.ar),
      ).thenAnswer((_) async {});
      await pumpHome(tester, flavor: Flavor.dev);

      await tester.tap(find.text('العربية'));
      await tester.pump();

      verify(() => localeCubit.setLanguage(AppLanguage.ar)).called(1);
    });

    testWidgets('prod shows no language switch', (tester) async {
      await pumpHome(tester, flavor: Flavor.prod);

      expect(find.byType(DevLanguageSwitch), findsNothing);
    });

    testWidgets('shows the English title and text', (tester) async {
      await pumpHome(tester, flavor: Flavor.prod);

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('The app foundation is ready.'), findsOneWidget);
    });

    testWidgets('shows the Arabic title and text', (tester) async {
      await pumpHome(
        tester,
        flavor: Flavor.prod,
        locale: const Locale('ar'),
      );

      expect(find.text('الرئيسية'), findsOneWidget);
      expect(find.text('أساس التطبيق جاهز.'), findsOneWidget);
    });

    testWidgets('does not overflow at text scale 1.3 in either language', (
      tester,
    ) async {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        await pumpHome(
          tester,
          flavor: Flavor.dev,
          locale: locale,
          textScale: 1.3,
        );

        expect(tester.takeException(), isNull, reason: '$locale');
      }
    });
  });
}
