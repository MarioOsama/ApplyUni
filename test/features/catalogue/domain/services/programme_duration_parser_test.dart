import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/programme_duration_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const cases = <String?, ProgrammeDuration?>{
    '3': DurationYears(3),
    '1.5': DurationYears(1.5),
    ' 2.5 ': DurationYears(2.5),
    '١': DurationYears(1),
    '٤': DurationYears(4),
    '10': DurationYears(10),
    '5200': null,
    '11': null,
    '0': null,
    '3 years': DurationText('3 years'),
    'Full time: 1 year | Part time: 2 years': DurationText(
      'Full time: 1 year | Part time: 2 years',
    ),
    '  2 Years. ': DurationText('2 Years.'),
    null: null,
    '': null,
    '   ': null,
  };

  for (final MapEntry(:key, :value) in cases.entries) {
    test('"$key" → $value', () {
      expect(ProgrammeDurationParser.parse(key), value);
    });
  }
}
