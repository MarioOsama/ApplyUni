// The selection bar (AP.5; spec 006 US2, T034) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../apply_samples.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const _eastern = '٠١٢٣٤٥٦٧٨٩';

Finder get _bar => find.descendant(
  of: find.byType(SelectionBar),
  matching: find.byType(Material),
);

void main() {
  late SelectionHarness harness;

  setUp(() => harness = SelectionHarness());
  tearDown(() => harness.dispose());

  /// The bar as U.4 hosts it: its scaffold's bottom bar.
  Future<void> pumpBar(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    double bottomInset = 0,
  }) => harness.pump(
    tester,
    (_) => const Scaffold(
      body: SizedBox.expand(),
      bottomNavigationBar: SelectionBar(),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
    bottomInset: bottomInset,
  );

  testWidgets('no selection: nothing at all (US2 #5)', (tester) async {
    await pumpBar(tester);
    expect(_bar, findsNothing);
    expect(find.text(_en.applyReview), findsNothing);
  });

  testWidgets('a selection: the programme, "{n} of 5 universities" and '
      'Review (US2 #1)', (tester) async {
    harness.repository.start(sampleSelection());
    await pumpBar(tester);
    expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);
    expect(find.text(_en.applyBarCount(3)), findsOneWidget);
    expect(find.text(_en.applyReview), findsOneWidget);
    final bar = tester.getSize(_bar);
    expect(bar.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
    // It hugs its content: the 40 pill and the two lines, plus padding.
    expect(bar.height, lessThan(100));
  });

  testWidgets('follows the selection: a removal updates the count, the last '
      'one hides the bar (US2 #2)', (tester) async {
    harness.repository.start(sampleSelection());
    await pumpBar(tester);
    harness.repository.remove(3);
    await tester.pumpAndSettle();
    expect(find.text(_en.applyBarCount(2)), findsOneWidget);
    harness.repository
      ..remove(2)
      ..remove(1);
    await tester.pumpAndSettle();
    expect(_bar, findsNothing);
  });

  group('PTS 1: a long name at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow, two lines at most, in '
          '${locale.languageCode}', (tester) async {
        harness.repository.start(
          sampleSelection(
            programme: ApplySamples.programme(
              name: '$longProgramme and Management Studies (Top-up)',
            ),
          ),
        );
        await pumpBar(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        final name = tester.widget<Text>(
          find.textContaining(longProgramme),
        );
        expect(name.maxLines, 2);
        expect(name.overflow, TextOverflow.ellipsis);
      });
    }
  });

  testWidgets('ar: Western digits, the icon on the right and Review on the '
      'left', (tester) async {
    harness.repository.start(sampleSelection());
    await pumpBar(tester, locale: const Locale('ar'));
    final count = find.text(_ar.applyBarCount(3));
    expect(count, findsOneWidget);
    expect(_ar.applyBarCount(3), contains('3'));
    for (final digit in _eastern.split('')) {
      expect(_ar.applyBarCount(3), isNot(contains(digit)));
    }
    final review = tester.getCenter(find.text(_ar.applyReview)).dx;
    final name = tester.getCenter(find.text(ltr('Diploma in Accounting'))).dx;
    expect(review, lessThan(name));
  });

  testWidgets('one button for screen readers: the programme and the count, '
      'Review as its action', (tester) async {
    final handle = tester.ensureSemantics();
    harness.repository.start(sampleSelection());
    await pumpBar(tester);
    expect(
      tester.getSemantics(_bar),
      containsSemantics(
        label: _en.applyBarLabel(ltr('Diploma in Accounting'), 3),
        isButton: true,
        hasTapAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('a tap opens the selection sheet (AP.6)', (tester) async {
    harness.repository.start(sampleSelection());
    await pumpBar(tester);
    await tester.tap(find.text(_en.applyReview));
    await tester.pumpAndSettle();
    expect(find.text(_en.applyYourApplication), findsOneWidget);
  });

  testWidgets("as a page's bottom bar it pads the phone's inset itself", (
    tester,
  ) async {
    const inset = 34.0;
    harness.repository.start(sampleSelection());
    await pumpBar(tester, bottomInset: inset);
    final bar = tester.getRect(_bar);
    expect(
      bar.bottom,
      lessThanOrEqualTo(ComponentLayout.designSize.height - inset),
    );
    expect(bar.height, lessThan(100));
  });
}
