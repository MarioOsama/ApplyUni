import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/programme_tiles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

const _studyMode = 'Full-time';
const _intakes = 'January, May, September';

Programme _programme({
  ProgrammeDuration? duration,
  String? studyMode,
  String? intakes,
}) => Programme(
  id: 23,
  name: 'Diploma in Accounting',
  university: const UniversityRef(id: 1, name: 'جامعة APU'),
  level: const LevelRef(id: 6, name: 'Diploma'),
  departmentId: 1,
  departmentName: 'ACCOUNTING, BANKING, FINANCE',
  duration: duration,
  studyMode: studyMode,
  intakes: intakes,
);

Future<void> _pump(
  WidgetTester tester,
  Programme programme, {
  Locale locale = const Locale('en'),
}) => pumpComponent(
  tester,
  // The page gives the tiles the full content width.
  (_) => SizedBox(
    width: 354,
    child: ProgrammeTiles(programme: programme),
  ),
  locale: locale,
);

Rect _tile(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(AppStatTile)),
);

void main() {
  group('shows', () {
    test('with any of the three values; not with none', () {
      expect(ProgrammeTiles.shows(_programme()), isFalse);
      expect(
        ProgrammeTiles.shows(_programme(duration: const DurationYears(2))),
        isTrue,
      );
      expect(ProgrammeTiles.shows(_programme(studyMode: _studyMode)), isTrue);
      expect(ProgrammeTiles.shows(_programme(intakes: _intakes)), isTrue);
    });
  });

  group('every combination of the three tiles', () {
    testWidgets('all three (P.10): Duration and Study mode share a row, '
        'Intakes takes the full row under them', (tester) async {
      await _pump(
        tester,
        _programme(
          duration: const DurationYears(2),
          studyMode: _studyMode,
          intakes: _intakes,
        ),
      );
      expect(find.byType(AppStatTile), findsNWidgets(3));
      final duration = _tile(tester, 'Duration');
      final mode = _tile(tester, 'Study mode');
      final intakes = _tile(tester, 'Intakes');
      expect(duration.top, mode.top);
      expect(duration.width, moreOrLessEquals(mode.width));
      expect(mode.left, greaterThan(duration.right));
      expect(intakes.top, greaterThan(duration.bottom));
      expect(intakes.width, moreOrLessEquals(354));
      expect(find.text(ltr(_studyMode)), findsOneWidget);
      expect(find.text(ltr(_intakes)), findsOneWidget);
    });

    testWidgets('Duration and Intakes (P.1): side by side', (tester) async {
      await _pump(
        tester,
        _programme(duration: const DurationYears(2), intakes: _intakes),
      );
      expect(find.byType(AppStatTile), findsNWidgets(2));
      final duration = _tile(tester, 'Duration');
      final intakes = _tile(tester, 'Intakes');
      expect(duration.top, intakes.top);
      expect(duration.width, moreOrLessEquals(intakes.width));
    });

    testWidgets('Duration and Study mode: side by side', (tester) async {
      await _pump(
        tester,
        _programme(duration: const DurationYears(2), studyMode: _studyMode),
      );
      expect(find.byType(AppStatTile), findsNWidgets(2));
      expect(_tile(tester, 'Duration').top, _tile(tester, 'Study mode').top);
    });

    testWidgets('Study mode and Intakes: Study mode keeps its half, Intakes '
        'the full row under it', (tester) async {
      await _pump(
        tester,
        _programme(studyMode: _studyMode, intakes: _intakes),
      );
      final mode = _tile(tester, 'Study mode');
      final intakes = _tile(tester, 'Intakes');
      expect(mode.width, lessThan(354 / 2));
      expect(intakes.top, greaterThan(mode.bottom));
      expect(intakes.width, moreOrLessEquals(354));
    });

    for (final (name, programme, label) in [
      ('Duration', _programme(duration: const DurationYears(2)), 'Duration'),
      ('Study mode', _programme(studyMode: _studyMode), 'Study mode'),
    ]) {
      testWidgets('$name alone: half the row, from the start edge', (
        tester,
      ) async {
        for (final locale in const [Locale('en'), Locale('ar')]) {
          await _pump(tester, programme, locale: locale);
          final tiles = find.byType(AppStatTile);
          expect(tiles, findsOneWidget);
          final tile = tester.getRect(tiles);
          final row = tester.getRect(find.byType(ProgrammeTiles));
          expect(tile.width, lessThan(row.width / 2));
          if (locale.languageCode == 'en') {
            expect(tile.left, moreOrLessEquals(row.left));
          } else {
            expect(tile.right, moreOrLessEquals(row.right));
          }
        }
        expect(label, isNotEmpty);
      });
    }

    testWidgets('Intakes alone: the full row', (tester) async {
      await _pump(tester, _programme(intakes: _intakes));
      expect(find.byType(AppStatTile), findsOneWidget);
      expect(_tile(tester, 'Intakes').width, moreOrLessEquals(354));
    });

    testWidgets('none: nothing drawn', (tester) async {
      await _pump(tester, _programme());
      expect(find.byType(AppStatTile), findsNothing);
    });
  });

  testWidgets("tiles in a row share the tallest one's height", (
    tester,
  ) async {
    await _pump(
      tester,
      _programme(
        duration: const DurationText('3 years (full-time), 5 years part-time'),
        intakes: 'Jan',
      ),
    );
    final duration = _tile(tester, 'Duration');
    final intakes = _tile(tester, 'Intakes');
    expect(duration.height, intakes.height);
  });

  group('Arabic durations', () {
    for (final (years, text) in [
      (1.0, 'سنة واحدة'),
      (2.0, 'سنتان'),
      (3.0, '3 سنوات'),
      (11.0, '11 سنة'),
    ]) {
      testWidgets('$years years: "$text"', (tester) async {
        await _pump(
          tester,
          _programme(duration: DurationYears(years)),
          locale: const Locale('ar'),
        );
        expect(find.text(text), findsOneWidget);
        expect(find.text('Duration'), findsNothing);
      });
    }

    testWidgets('a fraction of a year: "{n} سنة"', (tester) async {
      await _pump(
        tester,
        _programme(duration: const DurationYears(1.5)),
        locale: const Locale('ar'),
      );
      expect(find.textContaining('1.5'), findsOneWidget);
      expect(find.textContaining('سنة'), findsOneWidget);
    });

    testWidgets('a duration sent as text prints as sent, LTR', (
      tester,
    ) async {
      await _pump(
        tester,
        _programme(duration: const DurationText('18 months')),
        locale: const Locale('ar'),
      );
      expect(find.text(ltr('18 months')), findsOneWidget);
    });
  });

  testWidgets('all three with long values at 1.3 in en and ar: no overflow', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (_) => ProgrammeTiles(
        programme: _programme(
          duration: const DurationText('3 years full-time, 5 years part-time'),
          studyMode: 'Full-time, part-time, online and blended',
          intakes: 'January, February, March, May, July, September, October',
        ),
      ),
      (_) => expectNoOverflow(tester),
    );
  });
}
