// Sent (AP.13; spec 006 US4, T048) against the page test standard
// (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/application_sent_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

SentApplication _sent({int count = 3, String? name, String? programme}) {
  final selection = sampleSelection(count: count, name: name);
  return SentApplication(
    programmeName: programme ?? selection.subject.name,
    universities: selection.universities,
  );
}

void main() {
  late int applications;
  late int explore;

  setUp(() {
    applications = 0;
    explore = 0;
  });

  Future<void> pumpSent(
    WidgetTester tester, {
    SentApplication? sent,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) => tester.pumpApp(
    ApplicationSentPage(
      sent: sent ?? _sent(),
      onApplications: () => applications++,
      onExplore: () => explore++,
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );

  // The body's spans, as one string.
  String bodyText(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((w) => w.text.toPlainText())
      .firstWhere((t) => t.contains('Diploma') || t.contains(longProgramme));

  testWidgets('"Sent to 3 universities", the programme in bold, each '
      'university with a green check, and both actions (FR-015)', (
    tester,
  ) async {
    await pumpSent(tester);
    expect(find.text(_en.applySentTitle(3)), findsOneWidget);
    expect(
      bodyText(tester),
      _en.applySentBody(ltr('Diploma in Accounting')),
    );
    final spans = <TextSpan>[];
    for (final w in tester.widgetList<RichText>(find.byType(RichText))) {
      w.text.visitChildren((span) {
        if (span is TextSpan) spans.add(span);
        return true;
      });
    }
    final bold = spans.firstWhere(
      (s) => s.text == ltr('Diploma in Accounting'),
    );
    expect(bold.style?.color, AppColors.ink);
    for (var id = 1; id <= 3; id++) {
      expect(find.text(isolate('University $id')), findsOneWidget);
    }
    expect(find.byIcon(AppIcons.circleCheck), findsNWidgets(3));
    expect(
      find.widgetWithText(AppButton, _en.applyGoToApplications),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(AppButton, _en.applyKeepExploring),
      findsOneWidget,
    );
    expectMinTapTarget(tester, find.bySemanticsLabel(_en.actionClose));
  });

  testWidgets('one university: "Sent to 1 university"', (tester) async {
    await pumpSent(tester, sent: _sent(count: 1));
    expect(find.text(_en.applySentTitle(1)), findsOneWidget);
  });

  testWidgets('"Go to Applications" opens Applications', (tester) async {
    await pumpSent(tester);
    await tester.tap(
      find.widgetWithText(AppButton, _en.applyGoToApplications),
    );
    expect(applications, 1);
    expect(explore, 0);
  });

  testWidgets('"Keep exploring", the × and the system back go to Explore', (
    tester,
  ) async {
    await pumpSent(tester);
    await tester.tap(find.widgetWithText(AppButton, _en.applyKeepExploring));
    await tester.tap(find.bySemanticsLabel(_en.actionClose));
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(explore, 3);
    expect(applications, 0);
  });

  group('PTS 1: 5 long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow, and both actions on screen in '
          '${locale.languageCode}', (tester) async {
        await pumpSent(
          tester,
          sent: _sent(
            count: 5,
            name: 'Management & Science University Shah Alam',
            programme: longProgramme,
          ),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        expectNoOverflow(tester);
        final keep = find.widgetWithText(AppButton, l10n.applyKeepExploring);
        expect(
          tester.getRect(keep).bottom,
          lessThanOrEqualTo(ComponentLayout.smallSize.height),
        );
        expectMinTapTarget(tester, keep);
      });
    }
  });

  testWidgets('ar: the × at the left, the bubble at the right', (
    tester,
  ) async {
    await pumpSent(tester, locale: const Locale('ar'));
    final close = tester.getCenter(find.bySemanticsLabel(_ar.actionClose)).dx;
    final bubble = tester.getCenter(find.byType(SuccessBubble)).dx;
    expect(close, lessThan(bubble));
  });
}
