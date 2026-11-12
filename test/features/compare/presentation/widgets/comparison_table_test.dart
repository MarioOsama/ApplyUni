import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/comparison_table.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../catalogue/catalogue_samples.dart';

const _en = Locale('en');
const _ar = Locale('ar');

Programme _programme({
  int id = 1,
  String name = 'Diploma in Accounting',
  String? fee = '5800',
  ProgrammeDuration? duration = const DurationYears(2),
  String? studyMode = 'Full-time',
  String? intakes = 'Sep',
  Scholarship? scholarship,
  LevelRef level = const LevelRef(id: 6, name: 'Diploma'),
}) => Programme(
  id: id,
  name: name,
  university: UniversityRef(id: id, name: 'University $id'),
  level: level,
  departmentId: 1,
  departmentName: 'ACCOUNTING',
  fee: fee,
  duration: duration,
  studyMode: studyMode,
  intakes: intakes,
  scholarship: scholarship,
);

ComparisonTable _table(
  List<Programme> programmes, {
  Locale locale = _en,
  bool onlyDifferences = false,
  List<Level> levels = const [],
}) => ComparisonTable(
  programmes: programmes,
  l10n: locale == _en ? AppLocalizationsEn() : AppLocalizationsAr(),
  locale: locale,
  levels: levels,
  onlyDifferences: onlyDifferences,
);

ComparisonRow _row(ComparisonTable table, ComparisonRowKind kind) =>
    table.rows.firstWhere((row) => row.kind == kind);

List<ComparisonRowKind> _kinds(List<ComparisonRow> rows) => [
  for (final row in rows) row.kind,
];

void main() {
  // The frames' three programmes: C.1.
  final three = [
    _programme(
      intakes: 'Mar, Jul, Sep, Nov',
    ),
    _programme(
      id: 2,
      name: 'Diploma in Accountancy',
      fee: '2550',
      duration: const DurationYears(2.5),
    ),
    _programme(
      id: 3,
      fee: '1900',
      studyMode: 'Part-time',
      intakes: null,
    ),
  ];

  group('rows', () {
    test('come in the frames order, with no scholarship row by default', () {
      expect(_kinds(_table(three).rows), [
        ComparisonRowKind.programme,
        ComparisonRowKind.fee,
        ComparisonRowKind.duration,
        ComparisonRowKind.level,
        ComparisonRowKind.studyMode,
        ComparisonRowKind.intakes,
      ]);
    });

    test('hold one value per programme, in order, 3 programmes', () {
      final table = _table(three);
      expect(_row(table, ComparisonRowKind.fee).values, [
        ltr('5800'),
        ltr('2550'),
        ltr('1900'),
      ]);
      expect(_row(table, ComparisonRowKind.duration).values, [
        '2 years',
        '2.5 years',
        '2 years',
      ]);
    });

    test('hold one value per programme, 2 programmes', () {
      final table = _table(three.take(2).toList());
      for (final row in table.rows) {
        expect(row.values, hasLength(2), reason: '${row.kind}');
      }
    });

    test('are labelled in the app language', () {
      expect(_table(three).rows.map((row) => row.label), [
        'Programme',
        'Fee / year',
        'Duration',
        'Level',
        'Study mode',
        'Intakes',
      ]);
      expect(
        _table(three, locale: _ar).rows.map((row) => row.label),
        [
          'البرنامج',
          'الرسوم / سنة',
          'المدة',
          'المرحلة',
          'نظام الدراسة',
          'أشهر القبول',
        ],
      );
    });

    test('print values in Arabic with Western digits', () {
      final table = _table(three, locale: _ar);
      expect(_row(table, ComparisonRowKind.duration).values, [
        'سنتان',
        '2.5 سنة',
        'سنتان',
      ]);
      expect(
        _row(table, ComparisonRowKind.fee).values.first,
        ltr('5800'),
      );
    });

    test('name the level in the app language from the levels', () {
      const levels = [CatalogueSamples.diploma];
      final programme = [_programme()];
      expect(
        _row(_table(programme, levels: levels), ComparisonRowKind.level).values,
        ['Diploma'],
      );
      expect(
        _row(
          _table(programme, locale: _ar, levels: levels),
          ComparisonRowKind.level,
        ).values,
        ['دبلومه'],
      );
      // Before the overview arrives: the programme's own English name.
      expect(
        _row(_table(programme, locale: _ar), ComparisonRowKind.level).values,
        ['Diploma'],
      );
    });
  });

  group('missing values', () {
    test('are null, for the view to print "Not listed"', () {
      final intakes = _row(_table(three), ComparisonRowKind.intakes);
      expect(intakes.values, [ltr('Mar, Jul, Sep, Nov'), ltr('Sep'), null]);
      expect(AppLocalizationsEn().compareNotListed, 'Not listed');
      expect(AppLocalizationsAr().compareNotListed, 'غير مذكور');
    });

    test('a blank value counts as missing', () {
      final table = _table([_programme(studyMode: ' '), _programme(id: 2)]);
      expect(
        _row(table, ComparisonRowKind.studyMode).values,
        [null, ltr('Full-time')],
      );
    });

    test('one missing is not allMissing and not allSame', () {
      final row = _row(_table(three), ComparisonRowKind.intakes);
      expect(row.allMissing, isFalse);
      expect(row.allSame, isFalse);
    });

    test('one missing among equal values is still not allSame', () {
      final table = _table([
        _programme(),
        _programme(id: 2, intakes: null),
      ]);
      final row = _row(table, ComparisonRowKind.intakes);
      expect(row.allSame, isFalse);
      expect(row.allMissing, isFalse);
    });

    test('every value missing: allMissing, not allSame, and hidden', () {
      final programmes = [
        _programme(intakes: null),
        _programme(id: 2, intakes: null),
      ];
      for (final onlyDifferences in [false, true]) {
        final table = _table(programmes, onlyDifferences: onlyDifferences);
        final row = _row(table, ComparisonRowKind.intakes);
        expect(row.allMissing, isTrue);
        expect(row.allSame, isFalse);
        expect(_kinds(table.visibleRows), isNot(contains(row.kind)));
      }
    });
  });

  group('same for all', () {
    test(
      'equal values are allSame, shown in full and hidden by the switch',
      () {
        final programmes = [_programme(), _programme(id: 2, fee: '2550')];
        final level = _row(_table(programmes), ComparisonRowKind.level);
        expect(level.allSame, isTrue);
        expect(
          _kinds(_table(programmes).visibleRows),
          contains(ComparisonRowKind.level),
        );
        expect(
          _kinds(_table(programmes, onlyDifferences: true).visibleRows),
          isNot(contains(ComparisonRowKind.level)),
        );
      },
    );

    test('only differences hides the rows that are the same for all', () {
      // C.2: name, fee, duration, study mode and intakes differ; level
      // is the same.
      final differences = _table(three, onlyDifferences: true);
      expect(_kinds(differences.visibleRows), [
        ComparisonRowKind.programme,
        ComparisonRowKind.fee,
        ComparisonRowKind.duration,
        ComparisonRowKind.studyMode,
        ComparisonRowKind.intakes,
      ]);
      expect(_kinds(_table(three).visibleRows), hasLength(6));
    });

    test('the programme row hides too when every name is the same', () {
      final programmes = [_programme(), _programme(id: 2, fee: '1')];
      final table = _table(programmes, onlyDifferences: true);
      expect(_row(table, ComparisonRowKind.programme).allSame, isTrue);
      expect(_kinds(table.visibleRows), [ComparisonRowKind.fee]);
    });

    test('equality ignores case and surrounding space', () {
      final table = _table([
        _programme(),
        _programme(id: 2, studyMode: ' FULL-TIME '),
        _programme(id: 3, studyMode: 'full-time'),
      ]);
      expect(_row(table, ComparisonRowKind.studyMode).allSame, isTrue);
    });

    test('different values are not the same', () {
      final row = _row(_table(three), ComparisonRowKind.fee);
      expect(row.allSame, isFalse);
    });

    test('a single programme has nothing to be the same as', () {
      final table = _table([_programme()]);
      expect(_row(table, ComparisonRowKind.fee).allSame, isFalse);
      expect(
        _table([_programme()], onlyDifferences: true).visibleRows,
        hasLength(6),
      );
    });
  });

  group('scholarship row', () {
    test('is absent when no programme has a scholarship', () {
      expect(
        _kinds(_table(three).rows),
        isNot(contains(ComparisonRowKind.scholarship)),
      );
    });

    test('is there when some programme has one; others read as missing', () {
      final table = _table([
        _programme(
          scholarship: const Scholarship(text: '10% discount'),
        ),
        _programme(id: 2),
        _programme(id: 3, scholarship: const Scholarship(percentage: 30)),
      ]);
      final row = _row(table, ComparisonRowKind.scholarship);
      expect(row.label, 'Scholarship');
      expect(row.values, [isolate('10% discount'), null, '30% scholarship']);
      expect(row.allMissing, isFalse);
      expect(row.allSame, isFalse);
      expect(_kinds(table.visibleRows), contains(row.kind));
    });

    test('prints in Arabic', () {
      final table = _table(
        [
          _programme(scholarship: const Scholarship(percentage: 12.5)),
          _programme(id: 2),
        ],
        locale: _ar,
      );
      expect(
        _row(table, ComparisonRowKind.scholarship).values,
        ['منحة 12.5%', null],
      );
    });

    test('is last', () {
      final table = _table([
        _programme(scholarship: const Scholarship(percentage: 10)),
        _programme(id: 2),
      ]);
      expect(table.rows.last.kind, ComparisonRowKind.scholarship);
    });
  });

  test('an empty comparison has only hidden rows', () {
    expect(_table(const []).visibleRows, isEmpty);
  });
}
