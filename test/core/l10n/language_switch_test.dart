import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/language_switch.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

void main() {
  late MockLocaleCubit cubit;

  setUp(() {
    cubit = MockLocaleCubit();
    when(() => cubit.setLanguage(any())).thenAnswer((_) async {});
  });

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  /// Pumps a button whose text is [LanguageSwitch.label] and whose tap is
  /// [LanguageSwitch.toggle], with the app in [language].
  Future<void> pumpSwitch(WidgetTester tester, AppLanguage language) async {
    when(() => cubit.state).thenReturn(LocaleState(language: language));
    await tester.pumpApp(
      BlocProvider<LocaleCubit>.value(
        value: cubit,
        child: Builder(
          builder: (context) => TextButton(
            onPressed: () => LanguageSwitch.toggle(context),
            child: Text(LanguageSwitch.label(context)),
          ),
        ),
      ),
      locale: Locale(language.name),
    );
  }

  testWidgets('in English it offers العربية and switches to Arabic', (
    tester,
  ) async {
    await pumpSwitch(tester, AppLanguage.en);
    expect(find.text('العربية'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    verify(() => cubit.setLanguage(AppLanguage.ar)).called(1);
  });

  testWidgets('in Arabic it offers English and switches to English', (
    tester,
  ) async {
    await pumpSwitch(tester, AppLanguage.ar);
    expect(find.text('English'), findsOneWidget);
    await tester.tap(find.byType(TextButton));
    verify(() => cubit.setLanguage(AppLanguage.en)).called(1);
  });
}
