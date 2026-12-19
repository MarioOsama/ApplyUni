import 'package:apply_uni_app/features/notifications/domain/notification_age.dart';
import 'package:apply_uni_app/features/notifications/presentation/notification_time_text.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));
  final arabicIndic = RegExp('[٠-٩۰-۹]');

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  String inEn(NotificationAge age) => formatNotificationTime(age, en, 'en');
  String inAr(NotificationAge age) => formatNotificationTime(age, ar, 'ar');

  group('English', () {
    test('now, minutes and hours', () {
      expect(inEn(const AgeNow()), 'Now');
      expect(inEn(const AgeMinutes(5)), '5m');
      expect(inEn(const AgeMinutes(59)), '59m');
      expect(inEn(const AgeHours(3)), '3h');
      expect(inEn(const AgeHours(23)), '23h');
    });

    test('date this year has no year, other years have it', () {
      expect(
        inEn(AgeDate(DateTime(2026, 10, 12), withYear: false)),
        '12 Oct',
      );
      expect(
        inEn(AgeDate(DateTime(2025, 10, 12), withYear: true)),
        '12 Oct 2025',
      );
    });
  });

  group('Arabic', () {
    test('now, minutes and hours with Western digits', () {
      expect(inAr(const AgeNow()), 'الآن');
      expect(inAr(const AgeMinutes(5)), '5 د');
      expect(inAr(const AgeMinutes(59)), '59 د');
      expect(inAr(const AgeHours(3)), '3 س');
      expect(inAr(const AgeHours(23)), '23 س');
      for (final age in [
        const AgeMinutes(5),
        const AgeMinutes(59),
        const AgeHours(3),
        const AgeHours(23),
      ]) {
        expect(inAr(age), isNot(matches(arabicIndic)));
      }
    });

    test('date uses the Arabic month name and Western digits', () {
      final thisYear = inAr(AgeDate(DateTime(2026, 10, 12), withYear: false));
      final otherYear = inAr(AgeDate(DateTime(2025, 10, 12), withYear: true));
      expect(thisYear, '12 أكتوبر');
      expect(otherYear, '12 أكتوبر 2025');
      expect(thisYear, isNot(matches(arabicIndic)));
      expect(otherYear, isNot(matches(arabicIndic)));
    });
  });
}
