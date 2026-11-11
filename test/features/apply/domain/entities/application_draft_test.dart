import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const draft = ApplicationDraft(
    ownerUserId: 'user-1',
    fullName: 'Layla Hassan',
    phoneDigits: '1001234567',
  );

  test('starts on Egypt, +20 (Maro, 2026-11-10)', () {
    expect(draft.countryIso, 'EG');
    expect(ApplicationDraft.defaultCountryIso, 'EG');
  });

  test('equal by every value', () {
    expect(
      draft,
      const ApplicationDraft(
        ownerUserId: 'user-1',
        fullName: 'Layla Hassan',
        phoneDigits: '1001234567',
      ),
    );
    expect(
      draft,
      isNot(
        const ApplicationDraft(
          ownerUserId: 'user-2',
          fullName: 'Layla Hassan',
          phoneDigits: '1001234567',
        ),
      ),
    );
  });

  test('toString names no value (FR-033)', () {
    final text = '$draft';
    for (final value in ['user-1', 'Layla', 'Hassan', '1001234567', 'EG']) {
      expect(text, isNot(contains(value)));
    }
  });
}
