import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ApplyCountry is equal by code and server name', () {
    expect(
      const ApplyCountry(code: 'EG', serverName: 'EGYPT'),
      const ApplyCountry(code: 'EG', serverName: 'EGYPT'),
    );
    expect(
      const ApplyCountry(code: 'EG', serverName: 'EGYPT'),
      isNot(const ApplyCountry(code: 'SA', serverName: 'EGYPT')),
    );
  });

  test('ApplyParams carries the country code in its equality', () {
    ApplyParams params(String code) => ApplyParams(
      fullName: 'A',
      phoneE164: '+201012345678',
      departmentId: 1,
      countryCode: code,
      items: const [],
    );
    expect(params('EG'), params('EG'));
    expect(params('EG'), isNot(params('SA')));
  });

  test('ApplyParams.toString names no country, name or phone', () {
    final text = ApplyParams(
      fullName: 'Layla Hassan',
      phoneE164: '+201012345678',
      departmentId: 1,
      countryCode: 'EG',
      items: const [],
    ).toString();
    for (final value in ['Layla', '+2010', 'EG']) {
      expect(text, isNot(contains(value)));
    }
  });
}
