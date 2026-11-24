import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/phone_prefill.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('splitAccountPhone (spec Assumptions, FR-011)', () {
    test('"+" and a known code: the code picks the country (research R1)', () {
      expect(splitAccountPhone('+201012345678'), (
        iso: 'EG',
        digits: '1012345678',
      ));
      expect(splitAccountPhone('+971501234567'), (
        iso: 'AE',
        digits: '501234567',
      ));
    });

    test('a code several countries share is told apart by the number, not '
        'guessed as the first country with that code', () {
      expect(splitAccountPhone('+16135550123').iso, 'CA');
      expect(splitAccountPhone('+12025550123').iso, 'US');
    });

    test('bare digits: Egypt, the leading 0 dropped as registration does', () {
      expect(splitAccountPhone('01012345678'), (
        iso: 'EG',
        digits: '1012345678',
      ));
      expect(splitAccountPhone('1012345678'), (
        iso: 'EG',
        digits: '1012345678',
      ));
    });

    test('spaces, dashes and Arabic-Indic digits: the Western digits', () {
      expect(splitAccountPhone(' 010-1234 5678 '), (
        iso: 'EG',
        digits: '1012345678',
      ));
      expect(splitAccountPhone('٠١٠١٢٣٤٥٦٧٨'), (
        iso: 'EG',
        digits: '1012345678',
      ));
    });

    test('no phone (a session stored before spec 006): an empty number on '
        'Egypt', () {
      expect(splitAccountPhone(null), (iso: 'EG', digits: ''));
      expect(splitAccountPhone('  '), (iso: 'EG', digits: ''));
    });

    test('a "+" with no known code falls back to the digits on Egypt', () {
      expect(splitAccountPhone('+').iso, 'EG');
    });
  });

  group('ApplicantPrefill', () {
    const prefill = ApplicantPrefill(
      ownerUserId: 'user-1',
      fullName: 'Layla Hassan',
      countryIso: 'EG',
      phoneDigits: '1012345678',
    );

    test('equal by every value', () {
      expect(
        prefill,
        const ApplicantPrefill(
          ownerUserId: 'user-1',
          fullName: 'Layla Hassan',
          countryIso: 'EG',
          phoneDigits: '1012345678',
        ),
      );
    });

    test('toString names no value (FR-033)', () {
      final text = '$prefill';
      for (final value in ['user-1', 'Layla', '1012345678']) {
        expect(text, isNot(contains(value)));
      }
    });
  });
}
