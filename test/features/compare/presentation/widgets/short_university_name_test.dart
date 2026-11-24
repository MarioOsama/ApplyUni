import 'package:apply_uni_app/features/compare/presentation/widgets/short_university_name.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../catalogue/catalogue_samples.dart';

void main() {
  group('shortUniversityName', () {
    test('drops a trailing "University"', () {
      expect(shortUniversityName('Asia Pacific University'), 'Asia Pacific');
    });

    test('drops a leading "University of"', () {
      expect(shortUniversityName('University of Malaya'), 'Malaya');
    });

    test('drops a leading "جامعة"', () {
      expect(shortUniversityName('جامعة APU'), 'APU');
    });

    test('drops both ends when a name has both', () {
      expect(
        shortUniversityName('University of Technology University'),
        'Technology',
      );
    });

    test('matches without regard to case', () {
      expect(shortUniversityName('UNIVERSITY OF MALAYA'), 'MALAYA');
      expect(shortUniversityName('city university'), 'city');
    });

    test('never returns an empty string', () {
      expect(shortUniversityName('University'), 'University');
      expect(shortUniversityName('university'), 'university');
      expect(shortUniversityName('University of'), 'University of');
      expect(shortUniversityName('جامعة'), 'جامعة');
      expect(shortUniversityName(''), '');
      expect(shortUniversityName('   '), '');
    });

    test('trims and collapses extra spaces', () {
      expect(shortUniversityName('  University   of   Malaya  '), 'Malaya');
      expect(
        shortUniversityName(' Asia   Pacific   University '),
        'Asia Pacific',
      );
      expect(shortUniversityName('  IMU '), 'IMU');
    });

    test('keeps a name that has none of the words', () {
      expect(shortUniversityName('MAHSA'), 'MAHSA');
      expect(
        shortUniversityName(CatalogueSamples.longestUniversityName),
        CatalogueSamples.longestUniversityName,
      );
    });

    test('keeps "University" inside a word or in the middle', () {
      expect(shortUniversityName('Universiti Malaya'), 'Universiti Malaya');
      expect(
        shortUniversityName('Open University Malaysia'),
        'Open University Malaysia',
      );
    });
  });
}
