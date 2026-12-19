import 'package:apply_uni_app/core/utils/arabic_folding.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('foldArabic', () {
    test('folds the alef forms, alef maqsura and taa marbuta', () {
      expect(foldArabic('أإآٱ'), 'اااا');
      expect(foldArabic('مستشفى'), 'مستشفي');
      expect(foldArabic('مدينة'), 'مدينه');
    });

    test('drops tatweel and diacritics', () {
      expect(foldArabic('مـصـر'), 'مصر');
      expect(foldArabic('مِصْرُ'), 'مصر');
    });

    test('leaves other text as it is', () {
      expect(foldArabic('Egypt +20'), 'Egypt +20');
    });

    test('an alef with hamza matches a plain alef', () {
      expect(foldArabic('الأردن'), foldArabic('الاردن'));
      expect(foldArabic('إسبانيا'), 'اسبانيا');
    });
  });

  group('sortKeyArabic', () {
    test('drops a leading article, then folds', () {
      expect(sortKeyArabic('الأردن'), 'اردن');
      expect(sortKeyArabic('الأرجنتين'), 'ارجنتين');
    });

    test('keeps an alef with hamza followed by lam', () {
      // ألبانيا isn't "ال" + بانيا: it sorts under أ, after أفغانستان.
      expect(sortKeyArabic('ألبانيا'), 'البانيا');
      expect(
        sortKeyArabic('أفغانستان').compareTo(sortKeyArabic('ألبانيا')),
        isNegative,
      );
    });

    test('keeps a name that is only the article', () {
      expect(sortKeyArabic('ال'), 'ال');
    });
  });
}
