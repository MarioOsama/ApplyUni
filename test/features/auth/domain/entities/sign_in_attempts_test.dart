import 'package:apply_uni_app/features/auth/domain/entities/sign_in_attempts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 10, 26, 12);

  test('the limits are 5 failures and a 30 s wait (FR-044)', () {
    expect(SignInAttempts.maxFailures, 5);
    expect(SignInAttempts.wait, const Duration(seconds: 30));
  });

  test('none: no failures, not waiting', () {
    expect(SignInAttempts.none.failures, 0);
    expect(SignInAttempts.none.waitUntil, isNull);
    expect(SignInAttempts.none.isWaiting(now), isFalse);
    expect(SignInAttempts.none.remaining(now), Duration.zero);
  });

  test('a wait in the future: remaining counts down, waiting', () {
    final attempts = SignInAttempts(
      waitUntil: now.add(const Duration(seconds: 12)),
    );
    expect(attempts.remaining(now), const Duration(seconds: 12));
    expect(attempts.isWaiting(now), isTrue);
  });

  test('a wait that ended: zero remaining, not waiting', () {
    final attempts = SignInAttempts(waitUntil: now);
    expect(attempts.remaining(now), Duration.zero);
    expect(attempts.isWaiting(now), isFalse);
    expect(
      attempts.isWaiting(now.add(const Duration(seconds: 1))),
      isFalse,
    );
  });

  test('equal by value', () {
    expect(
      const SignInAttempts(failures: 2),
      const SignInAttempts(failures: 2),
    );
    expect(
      SignInAttempts(waitUntil: now),
      isNot(SignInAttempts(waitUntil: now.add(const Duration(seconds: 1)))),
    );
  });
}
