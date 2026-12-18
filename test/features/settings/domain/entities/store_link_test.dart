import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/features/settings/domain/entities/store_link.dart';
import 'package:flutter_test/flutter_test.dart';

/// Rate ApplyUni's page (spec 009 T071, research R14, FR-049).
void main() {
  const both = AppContacts(appStoreId: '1234567890', playPackage: 'com.x.app');

  test('the real set has the Play page and the App Store page (Apple ID '
      '6757854719, A-164)', () {
    expect(
      StoreLink.ratePage(AppContacts.standard, isIos: true),
      Uri.parse('https://apps.apple.com/app/id6757854719?action=write-review'),
    );
    expect(
      StoreLink.ratePage(AppContacts.standard, isIos: false),
      Uri.parse(
        'https://play.google.com/store/apps/details'
        '?id=com.abeereducation.applyuni',
      ),
    );
  });

  test('a blank id counts as empty', () {
    const blank = AppContacts(appStoreId: '  ', playPackage: ' ');
    expect(StoreLink.ratePage(blank, isIos: true), isNull);
    expect(StoreLink.ratePage(blank, isIos: false), isNull);
  });

  test('iPhone opens the App Store review page of the app id', () {
    expect(
      StoreLink.ratePage(both, isIos: true),
      Uri.parse('https://apps.apple.com/app/id1234567890?action=write-review'),
    );
  });

  test('Android opens the Google Play page of the package', () {
    expect(
      StoreLink.ratePage(both, isIos: false),
      Uri.parse('https://play.google.com/store/apps/details?id=com.x.app'),
    );
  });

  test('each platform reads only its own id', () {
    const iosOnly = AppContacts(appStoreId: '42', playPackage: '');
    const androidOnly = AppContacts(appStoreId: '', playPackage: 'com.x.app');
    expect(StoreLink.ratePage(iosOnly, isIos: true), isNotNull);
    expect(StoreLink.ratePage(iosOnly, isIos: false), isNull);
    expect(StoreLink.ratePage(androidOnly, isIos: false), isNotNull);
    expect(StoreLink.ratePage(androidOnly, isIos: true), isNull);
  });
}
