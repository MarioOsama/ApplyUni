// AppUniversityHeader: P.1's university header (spec 005, Maro 2026-11-09).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _name = 'Asia Pacific University of Technology & Innovation';
const _place = 'Kuala Lumpur, Malaysia';

void main() {
  testWidgets('listed: the 48 logo, the name over the place, a chevron at '
      'the end edge in both languages', (tester) async {
    await forEachLayout(
      tester,
      (_) => AppUniversityHeader(
        name: _name,
        logo: null,
        place: _place,
        onTap: () {},
      ),
      (layout) {
        expectNoOverflow(tester);
        final logo = tester.getRect(find.byType(AppLogoTile));
        final name = tester.getRect(find.text(_name));
        final place = tester.getRect(find.text(_place));
        final chevron = tester.getRect(find.byIcon(AppIcons.chevronRight));
        expect(logo.width, moreOrLessEquals(AppSizes.logoProgramme));
        expect(logo.height, moreOrLessEquals(AppSizes.logoProgramme));
        expect(place.top, greaterThanOrEqualTo(name.bottom - 1));
        if (layout.locale.languageCode == 'ar') {
          expect(name.right, lessThan(logo.left));
          expect(chevron.right, lessThan(name.left));
        } else {
          expect(name.left, greaterThan(logo.right));
          expect(chevron.left, greaterThan(name.right));
        }
      },
    );
  });

  testWidgets('a tap opens the university', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (_) => AppUniversityHeader(
        name: _name,
        logo: null,
        place: _place,
        onTap: () => taps++,
      ),
    );
    await tester.tap(find.text(_name));
    expect(taps, 1);
  });

  testWidgets('unlisted: no chevron, nothing to tap, no place', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => const AppUniversityHeader(name: _name, logo: null),
    );
    expect(find.byIcon(AppIcons.chevronRight), findsNothing);
    expect(find.text(_place), findsNothing);
    expect(
      tester.getSemantics(find.text(_name)),
      containsSemantics(hasTapAction: false),
    );
    semantics.dispose();
  });

  testWidgets('listed: one tappable item that reads the name and place, '
      'not a button, with a 48 target', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => AppUniversityHeader(
        name: _name,
        logo: null,
        place: _place,
        onTap: () {},
      ),
    );
    final node = tester.getSemantics(find.text(_name));
    expect(node.label, contains(_name));
    expect(node.label, contains(_place));
    expect(node, containsSemantics(hasTapAction: true, isButton: false));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
