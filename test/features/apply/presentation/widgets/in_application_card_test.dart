// U.7's "In your application" card (AP.5; spec 006 US2, T035) against the
// page test standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/in_application_card.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../apply_samples.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late SelectionHarness harness;

  setUp(() => harness = SelectionHarness());
  tearDown(() => harness.dispose());

  Future<void> pumpCard(
    WidgetTester tester,
    int universityId, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) => harness.pump(
    tester,
    (_) => Scaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(key: Key('tiles'), height: 80),
          InApplicationCard(universityId: universityId),
          const SizedBox(key: Key('after'), height: 40),
        ],
      ),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );

  testWidgets('a selected university: the programme, "In your application" '
      'and Remove, 16 under what is above it', (tester) async {
    harness.repository.start(sampleSelection());
    await pumpCard(tester, 2);
    expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);
    expect(find.text(_en.applyInApplication), findsOneWidget);
    expect(find.text(_en.applyRemove), findsOneWidget);
    expectMinTapTarget(tester, find.byType(AppTextLink));
    final above = tester.getRect(find.byKey(const Key('tiles')));
    final card = tester.getRect(
      find.descendant(
        of: find.byType(InApplicationCard),
        matching: find.byType(Container),
      ),
    );
    expect(card.top - above.bottom, moreOrLessEquals(16));
  });

  testWidgets('a university not in the selection, or no selection: nothing, '
      'and no gap (US2 #5)', (tester) async {
    harness.repository.start(sampleSelection());
    await pumpCard(tester, 9);
    expect(find.text(_en.applyInApplication), findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('after'))).top,
      tester.getRect(find.byKey(const Key('tiles'))).bottom,
    );
  });

  testWidgets('with no selection: nothing', (tester) async {
    await pumpCard(tester, 1);
    expect(find.text(_en.applyInApplication), findsNothing);
  });

  testWidgets('Remove takes the university out; the card goes, the others '
      'stay (US2 #3)', (tester) async {
    harness.repository.start(sampleSelection());
    await pumpCard(tester, 2);
    await tester.tap(find.text(_en.applyRemove));
    await tester.pumpAndSettle();
    expect(find.text(_en.applyInApplication), findsNothing);
    expect(
      [
        for (final o in harness.repository.current!.universities)
          o.universityId,
      ],
      [1, 3],
    );
  });

  testWidgets('a removal elsewhere (the sheet) takes the card away too', (
    tester,
  ) async {
    harness.repository.start(sampleSelection());
    await pumpCard(tester, 1);
    harness.repository.remove(1);
    await tester.pumpAndSettle();
    expect(find.text(_en.applyInApplication), findsNothing);
  });

  group('PTS 1: a long name at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow in ${locale.languageCode}', (tester) async {
        harness.repository.start(
          sampleSelection(
            programme: ApplySamples.programme(name: longProgramme),
          ),
        );
        await pumpCard(
          tester,
          1,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        expect(find.text(ltr(longProgramme)), findsOneWidget);
        expect(
          tester.getSize(find.byType(AppTextLink)).height,
          greaterThanOrEqualTo(AppSizes.minTapTarget),
        );
      });
    }
  });

  testWidgets('ar: the check on the right, Remove on the left', (
    tester,
  ) async {
    harness.repository.start(sampleSelection());
    await pumpCard(tester, 1, locale: const Locale('ar'));
    final remove = tester.getCenter(find.byType(AppTextLink)).dx;
    final name = tester.getCenter(find.text(ltr('Diploma in Accounting'))).dx;
    expect(remove, lessThan(name));
  });
}
