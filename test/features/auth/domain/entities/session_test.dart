import 'package:apply_uni_app/features/auth/domain/entities/session.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_samples.dart';

void main() {
  Session withExpiry(DateTime? expiresAt) => Session(
    token: sampleSession.token,
    userId: sampleUserId,
    expiresAt: expiresAt,
    student: sampleStudent,
  );

  group('isExpiredAt', () {
    final expiry = DateTime.utc(2026, 11, 2, 16, 49);

    test('before the expiry → not expired', () {
      expect(
        withExpiry(expiry).isExpiredAt(
          expiry.subtract(const Duration(milliseconds: 1)),
        ),
        isFalse,
      );
    });

    test('at the expiry → expired', () {
      expect(withExpiry(expiry).isExpiredAt(expiry), isTrue);
    });

    test('after the expiry → expired', () {
      expect(
        withExpiry(expiry).isExpiredAt(expiry.add(const Duration(days: 1))),
        isTrue,
      );
    });

    test('no known expiry → never expires on the device (FR-021)', () {
      expect(withExpiry(null).isExpiredAt(DateTime.utc(9999)), isFalse);
    });
  });

  test('equal by value', () {
    expect(withExpiry(sampleExpiresAt), sampleSession);
    expect(withExpiry(null), isNot(sampleSession));
  });

  test('toString prints neither the token nor the student (FR-037)', () {
    final text = sampleSession.toString();
    expect(text, isNot(contains(sampleSession.token)));
    expect(text, isNot(contains(sampleUserId)));
    expect(text, isNot(contains('example.com')));
    expect(text, isNot(contains('Test')));
  });
}
