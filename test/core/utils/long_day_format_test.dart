import 'package:apply_uni_app/core/utils/long_day_format.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  test('English: day, month name, year', () {
    expect(
      formatLongDay(DateTime(2026, 10, 12), const Locale('en')),
      '12 October 2026',
    );
    expect(
      formatLongDay(DateTime(2026, 9, 3), const Locale('en')),
      '3 September 2026',
    );
  });

  test('Arabic: the Arabic month, with Western digits', () {
    final text = formatLongDay(DateTime(2026, 10, 12), const Locale('ar'));
    expect(text, '12 أكتوبر 2026');
    expect(text, isNot(matches(RegExp('[٠-٩۰-۹]'))));
  });

  test('only the calendar day counts, not the time', () {
    expect(
      formatLongDay(DateTime(2026, 10, 12, 23, 59), const Locale('en')),
      '12 October 2026',
    );
  });

  testWidgets("with the app's localizations loaded, Arabic digits stay "
      'Western', (tester) async {
    // Flutter's own date data for Arabic writes Arabic-Indic digits; the app
    // loads it, so the folding is checked under it.
    await tester.pumpApp(const SizedBox.shrink(), locale: const Locale('ar'));
    final text = formatLongDay(DateTime(2026, 10, 12), const Locale('ar'));
    expect(text, '12 أكتوبر 2026');
  });
}
