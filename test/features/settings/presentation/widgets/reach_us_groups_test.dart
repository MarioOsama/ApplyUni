import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_groups.dart';
import 'package:flutter_test/flutter_test.dart';

String _name(String iso) => 'name $iso';

List<ReachUsGroup> _group(List<ContactPoint> points) => groupContactPoints(
  points,
  mainOfficeLabel: 'Main office',
  countryName: _name,
);

void main() {
  test('WhatsApp: Saudi Arabia (2), the UAE, Egypt, Sudan, Malaysia (2), '
      'in the order AppContacts lists them (FR-054)', () {
    final groups = _group(AppContacts.defaultWhatsApp);

    expect(
      [for (final g in groups) (g.label, g.points.length)],
      [
        ('name SA', 2),
        ('name AE', 1),
        ('name EG', 1),
        ('name SD', 1),
        ('name MY', 2),
      ],
    );
  });

  test('Call: the main line stands alone, apart from the UAE office', () {
    final groups = _group(AppContacts.defaultPhones);

    expect(
      [for (final g in groups) (g.label, g.points.length)],
      [
        ('Main office', 1),
        ('name AE', 1),
        ('name EG', 1),
        ('name SA', 2),
        ('name MY', 1),
        ('name SD', 1),
      ],
    );
    expect(groups.first.points.single.e164, '+97145850528');
    expect(groups[1].points.single.e164, '+971589983341');
  });

  test('a country listed apart still lands in one group', () {
    final groups = _group(const [
      ContactPoint(countryCode: 'SA', e164: '+966535233261'),
      ContactPoint(countryCode: 'EG', e164: '+201118555757'),
      ContactPoint(countryCode: 'SA', e164: '+966553051598'),
    ]);

    expect(groups.map((g) => g.label), ['name SA', 'name EG']);
    expect(groups.first.points, hasLength(2));
  });

  test('every standard number reads in groups, never as a bare E.164', () {
    for (final point in [
      ...AppContacts.defaultWhatsApp,
      ...AppContacts.defaultPhones,
    ]) {
      final label = contactNumberLabel(point);
      expect(
        label,
        isNot(ltr(point.e164)),
        reason: '${point.e164} should be grouped by the phone parser',
      );
    }
  });

  test('numbers are grouped as the frames write them, always left to '
      'right', () {
    expect(
      contactNumberLabel(AppContacts.defaultWhatsApp.first),
      ltr('+966 53 523 3261'),
    );
    // Where the parser's grouping reads badly, AppContacts says how.
    expect(
      contactNumberLabel(AppContacts.defaultPhones.first),
      ltr('+971 4 585 0528'),
    );
    expect(
      contactNumberLabel(AppContacts.defaultWhatsApp[3]),
      ltr('+20 111 855 5757'),
    );
  });

  test('a number the parser rejects is shown as given', () {
    expect(
      contactNumberLabel(
        const ContactPoint(countryCode: 'SA', e164: '+9665'),
      ),
      ltr('+9665'),
    );
  });
}
