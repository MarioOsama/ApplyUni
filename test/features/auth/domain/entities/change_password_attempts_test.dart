import 'package:apply_uni_app/features/auth/domain/entities/change_password_attempts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 10, 28, 12);

  test('the limits are 5 failures and a 30 s wait (FR-024a)', () {
    expect(ChangePasswordAttempts.maxFailures, 5);
    expect(ChangePasswordAttempts.wait, const Duration(seconds: 30));
  });

  test('none: no failures, not waiting', () {
    expect(ChangePasswordAttempts.none.failures, 0);
    expect(ChangePasswordAttempts.none.waitUntil, isNull);
    expect(ChangePasswordAttempts.none.isWaiting(now), isFalse);
    expect(ChangePasswordAttempts.none.remaining(now), Duration.zero);
  });

  test('a wait in the future: remaining counts down, waiting', () {
    final attempts = ChangePasswordAttempts(
      waitUntil: now.add(const Duration(seconds: 12)),
    );
    expect(attempts.remaining(now), const Duration(seconds: 12));
    expect(attempts.isWaiting(now), isTrue);
  });

  test('a wait that ended: zero remaining, not waiting', () {
    final attempts = ChangePasswordAttempts(waitUntil: now);
    expect(attempts.remaining(now), Duration.zero);
    expect(attempts.isWaiting(now), isFalse);
    expect(
      attempts.isWaiting(now.add(const Duration(seconds: 1))),
      isFalse,
    );
  });

  test('equal by value', () {
    expect(
      const ChangePasswordAttempts(failures: 2),
      const ChangePasswordAttempts(failures: 2),
    );
    expect(
      ChangePasswordAttempts(waitUntil: now),
      isNot(
        ChangePasswordAttempts(waitUntil: now.add(const Duration(seconds: 1))),
      ),
    );
  });
}
