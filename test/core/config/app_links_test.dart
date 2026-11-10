import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('catalogueStorage', () {
    test('is https and ends with a slash', () {
      expect(AppLinks.catalogueStorage.scheme, 'https');
      expect(AppLinks.catalogueStorage.path, endsWith('/'));
    });

    test('resolves a relative image path under storage', () {
      expect(
        AppLinks.catalogueStorage.resolve('programs_images/x.jpg').toString(),
        'https://abeereducation.com/storage/programs_images/x.jpg',
      );
    });
  });

  test('the consent pages are https', () {
    expect(AppLinks.terms.scheme, 'https');
    expect(AppLinks.privacyPolicy.scheme, 'https');
  });
}
