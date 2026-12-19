import 'package:apply_uni_app/features/notifications/domain/notification_age.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 3, 12);

  NotificationAge age(Duration ago) => ageOf(now.subtract(ago), now);

  test('30 seconds is now', () {
    expect(age(const Duration(seconds: 30)), const AgeNow());
  });

  test('59 seconds is still now', () {
    expect(age(const Duration(seconds: 59)), const AgeNow());
  });

  test('the same instant is now', () {
    expect(age(Duration.zero), const AgeNow());
  });

  test('a time in the future is now', () {
    expect(age(const Duration(minutes: -5)), const AgeNow());
  });

  test('one minute is 1 minute', () {
    expect(age(const Duration(minutes: 1)), const AgeMinutes(1));
  });

  test('5 minutes', () {
    expect(age(const Duration(minutes: 5)), const AgeMinutes(5));
  });

  test('59 minutes 59 seconds is 59 minutes', () {
    expect(
      age(const Duration(minutes: 59, seconds: 59)),
      const AgeMinutes(59),
    );
  });

  test('60 minutes is 1 hour', () {
    expect(age(const Duration(minutes: 60)), const AgeHours(1));
  });

  test('3 hours', () {
    expect(age(const Duration(hours: 3)), const AgeHours(3));
  });

  test('23 hours 59 minutes is 23 hours', () {
    expect(age(const Duration(hours: 23, minutes: 59)), const AgeHours(23));
  });

  test('24 hours is a date in this year', () {
    final sent = now.subtract(const Duration(hours: 24));
    expect(ageOf(sent, now), AgeDate(sent, withYear: false));
  });

  test('30 hours is a date in this year', () {
    final sent = now.subtract(const Duration(hours: 30));
    expect(ageOf(sent, now), AgeDate(sent, withYear: false));
  });

  test('3 weeks ago is a date without the year', () {
    final sent = now.subtract(const Duration(days: 21));
    expect(ageOf(sent, now), AgeDate(sent, withYear: false));
  });

  test('last year is a date with the year', () {
    final sent = DateTime(2025, 10, 12, 9);
    expect(ageOf(sent, now), AgeDate(sent, withYear: true));
  });

  test('a day ago across New Year is a date with the year', () {
    final today = DateTime(2026, 1, 1, 8);
    final sent = DateTime(2025, 12, 31, 7);
    expect(ageOf(sent, today), AgeDate(sent, withYear: true));
  });
}
