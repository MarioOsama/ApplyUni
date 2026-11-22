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

  test('homeCountryIso is part of the equality', () {
    expect(draft.homeCountryIso, isNull);
    expect(
      draft,
      isNot(
        const ApplicationDraft(
          ownerUserId: 'user-1',
          fullName: 'Layla Hassan',
          phoneDigits: '1001234567',
          homeCountryIso: 'SA',
        ),
      ),
    );
  });

  test("the effective country: the picked one, else the phone's", () {
    expect(draft.effectiveCountryIso, 'EG');
    const phoneInKuwait = ApplicationDraft(
      ownerUserId: 'user-1',
      fullName: 'Layla Hassan',
      phoneDigits: '1001234567',
      countryIso: 'KW',
    );
    expect(phoneInKuwait.effectiveCountryIso, 'KW');
    const picked = ApplicationDraft(
      ownerUserId: 'user-1',
      fullName: 'Layla Hassan',
      phoneDigits: '1001234567',
      countryIso: 'KW',
      homeCountryIso: 'SA',
    );
    expect(picked.effectiveCountryIso, 'SA');
  });

  test('toString names no value, the country included (FR-033)', () {
    const picked = ApplicationDraft(
      ownerUserId: 'user-1',
      fullName: 'Layla Hassan',
      phoneDigits: '1001234567',
      countryIso: 'KW',
      homeCountryIso: 'SA',
    );
    for (final text in ['$draft', '$picked']) {
      for (final value in [
        'user-1',
        'Layla',
        'Hassan',
        '1001234567',
        'EG',
        'KW',
        'SA',
      ]) {
        expect(text, isNot(contains(value)));
      }
    }
  });
}
