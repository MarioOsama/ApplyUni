import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../catalogue_samples.dart';

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  group('formatCount', () {
    test('Western digits and a comma, whatever the language', () {
      expect(CatalogueText.formatCount(2565), '2,565');
      expect(CatalogueText.formatCount(7), '7');
      expect(CatalogueText.formatCount(1000000), '1,000,000');
    });
  });

  group('durationText', () {
    test('whole years use the plural', () {
      expect(CatalogueText.durationText(en, const DurationYears(1)), '1 year');
      expect(CatalogueText.durationText(en, const DurationYears(3)), '3 years');
      expect(
        CatalogueText.durationText(en, const DurationYears(2.0)),
        '2 years',
      );
      expect(
        CatalogueText.durationText(ar, const DurationYears(1)),
        'سنة واحدة',
      );
      expect(CatalogueText.durationText(ar, const DurationYears(2)), 'سنتان');
      expect(CatalogueText.durationText(ar, const DurationYears(3)), '3 سنوات');
    });

    test('a decimal keeps it, in Western digits', () {
      expect(
        CatalogueText.durationText(en, const DurationYears(1.5)),
        '1.5 years',
      );
      expect(
        CatalogueText.durationText(ar, const DurationYears(1.5)),
        '1.5 سنة',
      );
    });

    test('text is shown as sent, left to right', () {
      const text = DurationText('Full time: 1 year');
      expect(CatalogueText.durationText(en, text), ltr('Full time: 1 year'));
      expect(CatalogueText.durationText(ar, text), ltr('Full time: 1 year'));
    });
  });

  group('fees', () {
    test('a programme fee, as sent, isolated', () {
      expect(CatalogueText.feeText(en, r'5800$'), '${ltr(r'5800$')} / year');
      expect(CatalogueText.feeText(ar, 'USD7,600'), '${ltr('USD7,600')} / سنة');
    });

    test('a university fee from', () {
      expect(
        CatalogueText.feeFromText(en, '7000'),
        'from ${ltr('7000')} / year',
      );
      expect(
        CatalogueText.feeFromText(ar, '7000'),
        'تبدأ من ${ltr('7000')} / سنة',
      );
    });
  });

  group('levelName', () {
    test('English in English, Arabic in Arabic', () {
      const diploma = CatalogueSamples.diploma;
      expect(CatalogueText.levelName(diploma, const Locale('en')), 'Diploma');
      expect(CatalogueText.levelName(diploma, const Locale('ar')), 'دبلومه');
    });

    test('no Arabic name falls back to English', () {
      expect(
        CatalogueText.levelName(
          const Level(id: 9, nameEn: 'Pathway'),
          const Locale('ar'),
        ),
        'Pathway',
      );
    });
  });

  group('scholarshipText', () {
    test('the text when there is one, isolated', () {
      const scholarship = Scholarship(
        text: r'10% discount, $2,350 after discount per year.',
        percentage: 30,
      );
      expect(
        CatalogueText.scholarshipText(en, scholarship),
        isolate(r'10% discount, $2,350 after discount per year.'),
      );
    });

    test('else the percentage', () {
      expect(
        CatalogueText.scholarshipText(en, const Scholarship(percentage: 30)),
        '30% scholarship',
      );
      expect(
        CatalogueText.scholarshipText(ar, const Scholarship(percentage: 12.5)),
        'منحة 12.5%',
      );
    });
  });
}
