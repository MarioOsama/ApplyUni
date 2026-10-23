import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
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
  });

  Future<void> pumpSwitch(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.en,
    Locale locale = const Locale('en'),
  }) {
    whenListen(
      localeCubit,
      const Stream<LocaleState>.empty(),
      initialState: LocaleState(language: language),
    );
    return tester.pumpApp(
      BlocProvider<LocaleCubit>.value(
        value: localeCubit,
        child: const Scaffold(body: DevLanguageSwitch()),
      ),
      locale: locale,
    );
  }

  Set<AppLanguage> selected(WidgetTester tester) => tester
      .widget<SegmentedButton<AppLanguage>>(
        find.byType(SegmentedButton<AppLanguage>),
      )
      .selected;

  group('DevLanguageSwitch', () {
    testWidgets('names each language in its own script, in both locales', (
      tester,
    ) async {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        await pumpSwitch(tester, locale: locale);

        expect(find.text('English'), findsOneWidget, reason: '$locale');
        expect(find.text('العربية'), findsOneWidget, reason: '$locale');
      }
    });

    testWidgets('selects the current language', (tester) async {
      await pumpSwitch(tester, language: AppLanguage.ar);

      expect(selected(tester), {AppLanguage.ar});
    });

    testWidgets('tapping English switches the language to English', (
      tester,
    ) async {
      when(
        () => localeCubit.setLanguage(AppLanguage.en),
      ).thenAnswer((_) async {});
      await pumpSwitch(tester, language: AppLanguage.ar);

      await tester.tap(find.text('English'));
      await tester.pump();

      verify(() => localeCubit.setLanguage(AppLanguage.en)).called(1);
    });

    testWidgets('is at least 48 logical pixels tall', (tester) async {
      await pumpSwitch(tester);

      expect(
        tester.getSize(find.byType(SegmentedButton<AppLanguage>)).height,
        greaterThanOrEqualTo(kMinInteractiveDimension),
      );
    });

    testWidgets('has a localized semantics label', (tester) async {
      final semantics = tester.ensureSemantics();

      await pumpSwitch(tester);

      expect(find.bySemanticsLabel('App language'), findsOneWidget);
      // Disposed in the body: the handle check runs before tear-downs.
      semantics.dispose();
    });
  });
}
