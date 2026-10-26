import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts as seeded', () {
    expect(OnboardingStatus(seen: true).seen, isTrue);
    expect(OnboardingStatus(seen: false).seen, isFalse);
  });

  test('markSeen sets it, and it stays set', () {
    final status = OnboardingStatus(seen: false)..markSeen();
    expect(status.seen, isTrue);

    status.markSeen();
    expect(status.seen, isTrue);
  });
}
