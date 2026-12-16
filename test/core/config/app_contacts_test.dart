import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const contacts = AppContacts.standard;
  final all = [...contacts.whatsApp, ...contacts.phones];

  group('numbers', () {
    test('every number is valid for its own country (003 parser)', () {
      for (final point in all) {
        expect(
          PhoneRules.isValid(point.countryCode, point.e164),
          isTrue,
          reason: '${point.countryCode} ${point.e164}',
        );
      }
    });

    test('every number is already in E.164 form', () {
      for (final point in all) {
        expect(
          PhoneRules.toE164(point.countryCode, point.e164),
          point.e164,
          reason: point.e164,
        );
        expect(point.e164, matches(RegExp(r'^\+[1-9][0-9]{7,14}$')));
      }
    });

    test('country codes are upper-case ISO alpha-2 the parser knows', () {
      for (final point in all) {
        expect(point.countryCode, matches(RegExp(r'^[A-Z]{2}$')));
        expect(PhoneRules.dialCodeOf(point.countryCode), isNotEmpty);
        expect(
          point.e164.substring(1),
          startsWith(PhoneRules.dialCodeOf(point.countryCode)),
        );
      }
    });

    test('a display text spells the same digits as its number', () {
      for (final point in all) {
        final shown = point.display;
        if (shown == null) continue;
        expect(
          shown.replaceAll(RegExp(r'\D'), ''),
          point.e164.substring(1),
          reason: point.e164,
        );
      }
    });

    test('no number is listed twice within a list', () {
      for (final list in [contacts.whatsApp, contacts.phones]) {
        expect(list.map((p) => p.e164).toSet(), hasLength(list.length));
      }
    });
  });

  group('values of applyuni.com/contact (read 2026-12-08)', () {
    test('WhatsApp', () {
      expect(
        contacts.whatsApp.map((p) => '${p.countryCode} ${p.e164}'),
        [
          'SA +966535233261',
          'SA +966553051598',
          'AE +971586463589',
          'EG +201118555757',
          'SD +249967222335',
          'MY +601128008596',
          'MY +601127229537',
        ],
      );
    });

    test('call: the main line is first and the only one marked', () {
      expect(contacts.phones.first.e164, '+97145850528');
      expect(contacts.phones.first.isMain, isTrue);
      expect(contacts.phones.where((p) => p.isMain), hasLength(1));
      expect(
        contacts.phones.skip(1).map((p) => '${p.countryCode} ${p.e164}'),
        [
          'AE +971589983341',
          'EG +201118555757',
          'SA +966553051598',
          'SA +966539356061',
          'MY +601128008596',
          'SD +249967222335',
        ],
      );
    });

    test(
      'support email, the Play package and the still-empty App Store id',
      () {
        expect(contacts.supportEmail, 'contact@applyuni.com');
        // The App Store id waits on the App Store Connect record (spec 010).
        expect(contacts.appStoreId, isEmpty);
        expect(contacts.playPackage, 'com.abeereducation.applyuni');
      },
    );
  });

  group('injectable', () {
    test('a test can pass other values', () {
      const other = AppContacts(
        whatsApp: [ContactPoint(countryCode: 'EG', e164: '+201118555757')],
        phones: [],
        supportEmail: 'a@b.co',
        appStoreId: '123',
        playPackage: 'com.example',
      );

      expect(other.whatsApp, hasLength(1));
      expect(other.phones, isEmpty);
      expect(other.appStoreId, '123');
      expect(other.playPackage, 'com.example');
      expect(other, isNot(contacts));
      // The no-argument constructor is the real set.
      // ignore: use_named_constants
      expect(const AppContacts(), AppContacts.standard);
    });
  });
}
