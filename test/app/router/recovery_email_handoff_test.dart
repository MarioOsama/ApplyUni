import 'package:apply_uni_app/app/router/recovery_email_handoff.dart';
import 'package:flutter_test/flutter_test.dart';

/// Spec 004 contracts/recovery-routing.md §2.
void main() {
  test('starts empty', () {
    expect(RecoveryEmailHandoff().take(), isNull);
  });

  test('take returns what was put, once', () {
    final handoff = RecoveryEmailHandoff()..put('student@example.com');

    expect(handoff.take(), 'student@example.com');
    expect(handoff.take(), isNull);
  });

  test('a later put replaces an earlier one', () {
    final handoff = RecoveryEmailHandoff()
      ..put('first@example.com')
      ..put('second@example.com');

    expect(handoff.take(), 'second@example.com');
  });

  test('toString never shows the email (FR-032)', () {
    final handoff = RecoveryEmailHandoff()..put('student@example.com');

    expect(handoff.toString(), isNot(contains('example.com')));
  });
}
