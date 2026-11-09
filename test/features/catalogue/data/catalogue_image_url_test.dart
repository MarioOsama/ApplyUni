import 'package:apply_uni_app/features/catalogue/data/catalogue_image_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CatalogueImageUrl.resolve (R15)', () {
    test('null, empty and blank give null', () {
      expect(CatalogueImageUrl.resolve(null), isNull);
      expect(CatalogueImageUrl.resolve(''), isNull);
      expect(CatalogueImageUrl.resolve('   '), isNull);
    });

    test('a full address is kept as sent', () {
      const url = 'https://abeereducation.com/storage/universities/apu.png';
      expect(CatalogueImageUrl.resolve(url), Uri.parse(url));
      expect(
        CatalogueImageUrl.resolve('http://example.com/a.jpg'),
        Uri.parse('http://example.com/a.jpg'),
      );
    });

    test('a storage path is resolved under storage/', () {
      final expected = Uri.parse(
        'https://abeereducation.com/storage/programs_images/x.jpg',
      );
      expect(CatalogueImageUrl.resolve('programs_images/x.jpg'), expected);
      expect(CatalogueImageUrl.resolve('/programs_images/x.jpg'), expected);
    });

    test('the captured relative path of programme 1902 resolves', () {
      expect(
        CatalogueImageUrl.resolve(
          'programs_images/01K0F1M1A8PEQWKSBZJGQ8T4XQ.jpg',
        ).toString(),
        'https://abeereducation.com/storage/programs_images/'
        '01K0F1M1A8PEQWKSBZJGQ8T4XQ.jpg',
      );
    });

    test('a path with spaces is encoded', () {
      expect(
        CatalogueImageUrl.resolve('programs_images/my photo.jpg').toString(),
        'https://abeereducation.com/storage/programs_images/my%20photo.jpg',
      );
    });
  });
}
