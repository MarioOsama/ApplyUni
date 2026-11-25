// MA.2's programme card (spec 007 US2, T031) against the page test standard
// (tasks.md, PTS): en and ar, 360 x 640 at text scale 1.3, long names.
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_labels_text.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_programme_card.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../applications_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? _ar : _en;

String _date(Locale locale) =>
    locale.languageCode == 'ar' ? '12 أكتوبر 2026' : '12 October 2026';

void main() {
  Widget card({
    String? name = 'Diploma in Accounting',
    ApplicationLabels? labels = ApplicationsSamples.accounting,
  }) => ApplicationProgrammeCard(
    application: ApplicationsSamples.application(programmeName: name),
    labels: labels,
  );

  testWidgets('long name and labels do not overflow, in every layout', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (_) => card(
        name: ApplicationsSamples.longProgramme,
        labels: const ApplicationLabels(
          fieldName: ApplicationsSamples.longField,
          level: ApplicationsSamples.diploma,
        ),
      ),
      (layout) {
        expectNoOverflow(tester);
        final l10n = _l10n(layout.locale);
        expect(find.text(ltr(ApplicationsSamples.longProgramme)), findsOne);
        expect(
          find.text(l10n.applicationsDetailSentOn(_date(layout.locale))),
          findsOneWidget,
        );
      },
    );
  });

  for (final locale in ComponentLayout.locales) {
    final code = locale.languageCode;

    testWidgets('name, field and level, and date in $code', (tester) async {
      await pumpComponent(tester, (_) => card(), locale: locale);
      expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);
      expect(
        find.text(ApplicationsSamples.accounting.lineFor(locale)!),
        findsOneWidget,
      );
      expect(
        find.text(_l10n(locale).applicationsDetailSentOn(_date(locale))),
        findsOneWidget,
      );
      expect(find.byIcon(AppIcons.calendar), findsOneWidget);
    });

    testWidgets('no labels yet in $code: no second line and no gap', (
      tester,
    ) async {
      await pumpComponent(tester, (_) => card(labels: null), locale: locale);
      expect(find.textContaining('·'), findsNothing);
      final without = tester.getSize(find.byType(ApplicationProgrammeCard));
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpComponent(tester, (_) => card(), locale: locale);
      final withLine = tester.getSize(find.byType(ApplicationProgrammeCard));
      expect(without.height, lessThan(withLine.height));
    });

    testWidgets('a missing name reads Unavailable in $code', (tester) async {
      await pumpComponent(tester, (_) => card(name: null), locale: locale);
      expect(
        find.text(_l10n(locale).applicationsUnavailable),
        findsOneWidget,
      );
    });
  }

  testWidgets('a blank name reads Unavailable', (tester) async {
    await pumpComponent(tester, (_) => card(name: '  '));
    expect(find.text(_en.applicationsUnavailable), findsOneWidget);
  });

  testWidgets('labels that found nothing leave the line out', (tester) async {
    await pumpComponent(tester, (_) => card(labels: ApplicationLabels.none));
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('a screen reader hears one item, with no control marks', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, (_) => card());
    final line = ApplicationsSamples.accounting.lineFor(const Locale('en'))!;
    final spoken = [
      'Diploma in Accounting',
      line,
      _en.applicationsDetailSentOn('12 October 2026'),
    ].map(withoutIsolates).join('. ');
    expect(find.bySemanticsLabel(spoken), findsOneWidget);
    handle.dispose();
  });

  testWidgets('it is plain content: not tappable', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, (_) => card());
    final node = tester.getSemantics(find.byType(ApplicationProgrammeCard));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });
}
