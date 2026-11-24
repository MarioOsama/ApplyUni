// The "already applied" notice on Review (spec 006 US5, FR-017) against the
// page test standard (tasks.md, PTS).
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/already_applied_notice.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../catalogue/catalogue_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

void main() {
  Future<void> pumpNotice(
    WidgetTester tester,
    List<String> names, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) => pumpComponent(
    tester,
    (_) => AlreadyAppliedNotice(universityNames: names),
    locale: locale,
    size: size,
    textScale: textScale,
  );

  testWidgets('one name, en: "You already applied to APU …", isolated', (
    tester,
  ) async {
    await pumpNotice(tester, ['APU']);
    expect(
      find.text(_en.applyAlreadyAppliedNotice(1, isolate('APU'))),
      findsOneWidget,
    );
    expect(find.byType(AppBanner), findsOneWidget);
  });

  testWidgets('two names, en: joined by the comma and a space, each '
      'isolated', (tester) async {
    await pumpNotice(tester, ['APU', 'MAHSA']);
    final joined = '${isolate('APU')}, ${isolate('MAHSA')}';
    expect(
      find.text(_en.applyAlreadyAppliedNotice(2, joined)),
      findsOneWidget,
    );
    expect(joined, contains(_en.listSeparator));
  });

  testWidgets('one name, ar', (tester) async {
    await pumpNotice(tester, ['APU'], locale: const Locale('ar'));
    expect(
      find.text(_ar.applyAlreadyAppliedNotice(1, isolate('APU'))),
      findsOneWidget,
    );
  });

  testWidgets('two names, ar: joined by the Arabic comma and a space', (
    tester,
  ) async {
    await pumpNotice(tester, ['APU', 'MAHSA'], locale: const Locale('ar'));
    final joined = '${isolate('APU')}، ${isolate('MAHSA')}';
    expect(_ar.listSeparator, '، ');
    expect(
      find.text(_ar.applyAlreadyAppliedNotice(2, joined)),
      findsOneWidget,
    );
  });

  group('PTS 1: 5 long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow in ${locale.languageCode}', (tester) async {
        await pumpNotice(
          tester,
          List.filled(5, CatalogueSamples.longestUniversityName),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        expect(find.byType(AppBanner), findsOneWidget);
      });
    }
  });
}
