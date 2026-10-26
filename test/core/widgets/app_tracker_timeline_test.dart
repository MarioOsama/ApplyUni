import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_tracker_step.dart';
import 'package:apply_uni_app/core/widgets/app_tracker_timeline.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

void main() {
  const ar = Locale('ar');
  const note = 'We’ve sent your application to the university.';
  const steps = [
    AppTrackerStep(label: 'Received', date: '12 Oct'),
    AppTrackerStep(label: 'Applied to university', date: '16 Oct'),
    AppTrackerStep(label: 'Visa fee paid', date: '20 Oct'),
    AppTrackerStep(label: 'Enrolled'),
  ];
  const stepsAr = [
    AppTrackerStep(label: 'تم الاستلام', date: '12 أكتوبر'),
    AppTrackerStep(label: 'تم التقديم إلى الجامعة', date: '16 أكتوبر'),
    AppTrackerStep(label: 'تم دفع رسوم التأشيرة'),
    AppTrackerStep(label: 'تم التسجيل'),
  ];

  final timeline = find.byType(AppTrackerTimeline);

  Finder decorated(bool Function(BoxDecoration d) test) => find.descendant(
    of: timeline,
    matching: find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          test(w.decoration as BoxDecoration),
    ),
  );

  // Dots are the only circles; connectors are the only gradient- or
  // Line-filled rectangles narrower than a dot.
  final dots = decorated((d) => d.shape == BoxShape.circle);

  BoxDecoration decorationOf(WidgetTester tester, Finder finder) =>
      tester.widget<DecoratedBox>(finder).decoration as BoxDecoration;

  BuildContext contextOf(WidgetTester tester) => tester.element(timeline);

  Finder connectors(WidgetTester tester) => find.descendant(
    of: timeline,
    matching: find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).shape == BoxShape.rectangle &&
          (w.decoration as BoxDecoration).borderRadius == null,
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    List<AppTrackerStep> list = steps,
    int current = 1,
    String? withNote = note,
    Locale locale = const Locale('en'),
  }) => pumpComponent(
    tester,
    (_) => AppTrackerTimeline(steps: list, current: current, note: withNote),
    locale: locale,
  );

  group('step states', () {
    for (final locale in const [Locale('en'), ar]) {
      testWidgets('${locale.languageCode}: done, current, upcoming', (
        tester,
      ) async {
        await pump(tester, locale: locale);
        final colors = contextOf(tester).appColors;
        final plumage = colors.plumage;

        expect(dots, findsNWidgets(steps.length));
        for (var i = 0; i < steps.length; i++) {
          expect(
            tester.getSize(dots.at(i)),
            Size.square(AppSizes.timelineDot),
          );
        }

        // Done: a white check on its plumage colour.
        final done = decorationOf(tester, dots.at(0));
        expect(done.color, plumage[0]);
        expect(done.border, isNull);
        expect(find.byIcon(AppIcons.check), findsOneWidget);
        final check = tester.widget<Icon>(find.byIcon(AppIcons.check));
        expect(check.size, AppIconSizes.inlineSmall);
        expect(check.color, AppColors.white);

        // Current: a solid dot with an outside halo, never a shadow.
        final current = decorationOf(tester, dots.at(1));
        expect(current.color, plumage[1]);
        expect(current.boxShadow, isNull);
        final halo = (current.border! as Border).top;
        expect(halo.width, AppSizes.timelineHalo);
        expect(halo.color, colors.warningSurface);
        expect(halo.strokeAlign, BorderSide.strokeAlignOutside);

        // Upcoming: an empty Control Soft ring.
        for (final i in [2, 3]) {
          final ring = decorationOf(tester, dots.at(i));
          expect(ring.color, AppColors.white);
          final side = (ring.border! as Border).top;
          expect(side.color, AppColors.controlSoft);
          expect(side.width, AppStrokes.checkbox);
          expect(side.strokeAlign, BorderSide.strokeAlignInside);
        }
      });
    }
  });

  group('semantics: each step reads its state, then its date', () {
    for (final (locale, list, l10n)
        in <(Locale, List<AppTrackerStep>, AppLocalizations)>[
          (const Locale('en'), steps, AppLocalizationsEn()),
          (ar, stepsAr, AppLocalizationsAr()),
        ]) {
      testWidgets(locale.languageCode, (tester) async {
        final handle = tester.ensureSemantics();
        await pump(tester, list: list, locale: locale);

        String labelOf(String text) =>
            tester.getSemantics(find.text(text)).getSemanticsData().label;

        // Done and current: the state label, then the date (and, for the
        // current step, the note) in the same node.
        expect(
          labelOf(list[0].label),
          '${l10n.timelineStepDoneLabel(list[0].label)}\n${list[0].date}',
        );
        expect(labelOf(list[0].date!), labelOf(list[0].label));
        expect(
          labelOf(list[1].label),
          '${l10n.timelineStepCurrentLabel(list[1].label)}\n'
          '${list[1].date}\n$note',
        );
        expect(labelOf(note), labelOf(list[1].label));
        // Upcoming: no date is shown, so only the state label.
        for (final i in [2, 3]) {
          expect(
            labelOf(list[i].label),
            l10n.timelineStepUpcomingLabel(list[i].label),
          );
        }
        handle.dispose();
      });
    }

    testWidgets('a done step without a date reads only its state', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, current: 99);
      final l10n = AppLocalizationsEn();
      String labelOf(String text) =>
          tester.getSemantics(find.text(text)).getSemanticsData().label;
      expect(labelOf('Enrolled'), l10n.timelineStepDoneLabel('Enrolled'));
      // A step that was upcoming before reads its date once it is done.
      expect(
        labelOf('Visa fee paid'),
        '${l10n.timelineStepDoneLabel('Visa fee paid')}\n20 Oct',
      );
      handle.dispose();
    });
  });

  testWidgets('connectors: gradient after done steps, Line otherwise', (
    tester,
  ) async {
    await pump(tester);
    final plumage = contextOf(tester).appColors.plumage;
    final lines = connectors(tester);

    expect(lines, findsNWidgets(steps.length - 1));
    final gradient = decorationOf(tester, lines.at(0)).gradient;
    if (gradient is! LinearGradient) {
      fail('the done connector has no linear gradient: $gradient');
    }
    expect(gradient.colors, [plumage[0], plumage[1]]);
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);
    for (final i in [1, 2]) {
      expect(decorationOf(tester, lines.at(i)).color, AppColors.line);
    }
    for (var i = 0; i < steps.length - 1; i++) {
      final size = tester.getSize(lines.at(i));
      expect(size.width, AppSizes.timelineConnector);
      expect(size.height, greaterThanOrEqualTo(AppSizes.timelineConnectorMin));
    }
  });

  testWidgets('labels, dates and the note use their styles', (tester) async {
    await pump(tester);
    final context = contextOf(tester);
    final text = context.appText;
    final slate = context.appColors.textSecondary;

    TextStyle? styleOf(String s) => tester.widget<Text>(find.text(s)).style;

    expect(styleOf('Received'), text.timelineStepDone);
    expect(styleOf('Applied to university'), text.timelineStepCurrent);
    expect(styleOf('Visa fee paid'), text.timelineStep.copyWith(color: slate));
    expect(styleOf('12 Oct'), text.caption.copyWith(color: slate));
    expect(styleOf('16 Oct'), text.caption.copyWith(color: slate));
    // Upcoming steps never show a date, even when one is passed.
    expect(find.text('20 Oct'), findsNothing);

    expect(styleOf(note), text.bodyNote.copyWith(color: AppColors.navy));
    final noteBox = find.ancestor(
      of: find.text(note),
      matching: find.byType(DecoratedBox),
    );
    final noteDecoration = decorationOf(tester, noteBox.first);
    expect(noteDecoration.color, context.appColors.warningSurface);
    expect(noteDecoration.borderRadius, AppRadii.bubbleBorder);
    final padding = tester.widget<Padding>(
      find.ancestor(of: find.text(note), matching: find.byType(Padding)).first,
    );
    expect(
      padding.padding,
      EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s14,
        vertical: AppSpacing.s12,
      ),
    );
    // The note sits s8 under the current step's label row.
    final labelRow = tester.getRect(
      find
          .ancestor(
            of: find.text('Applied to university'),
            matching: find.byType(ConstrainedBox),
          )
          .first,
    );
    expect(
      tester.getRect(noteBox.first).top - labelRow.bottom,
      moreOrLessEquals(AppSpacing.s8),
    );
  });

  testWidgets('container: white, Line hairline, r18, 18 / 16 / 6 padding', (
    tester,
  ) async {
    await pump(tester);
    final container = tester.widget<Container>(
      find.descendant(of: timeline, matching: find.byType(Container)).first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.white);
    expect(decoration.borderRadius, AppRadii.cardLargeBorder);
    final side = (decoration.border! as Border).top;
    expect(side.color, AppColors.line);
    expect(side.width, AppStrokes.hairline);
    expect(
      container.padding,
      EdgeInsetsDirectional.only(
        top: AppSpacing.s18,
        start: AppSpacing.s16,
        end: AppSpacing.s16,
        bottom: AppSpacing.s6,
      ),
    );

    // A step is as tall as the taller of its two sides, as in the export's
    // flex row: the content plus the s18 step gap, or the dot plus the
    // minimum connector.
    final labelRow = tester.getRect(
      find
          .ancestor(of: find.text('Received'), matching: find.byType(Row))
          .first,
    );
    final contentSide = labelRow.height + AppSpacing.s18;
    final dotSide = AppSizes.timelineDot + AppSizes.timelineConnectorMin;
    expect(
      tester.getTopLeft(dots.at(1)).dy - tester.getTopLeft(dots.at(0)).dy,
      moreOrLessEquals(contentSide > dotSide ? contentSide : dotSide),
    );
  });

  testWidgets('label rows are at least a dot tall, centred on the dot', (
    tester,
  ) async {
    await pump(tester);
    for (final label in ['Received', '12 Oct', 'Enrolled']) {
      final box = tester.widget<ConstrainedBox>(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byType(ConstrainedBox),
            )
            .first,
      );
      expect(box.constraints.minHeight, AppSizes.timelineDot, reason: label);
    }
    // At 1.0 the date line is shorter than the dot, so it centres on it.
    expect(
      tester.getCenter(find.text('12 Oct')).dy,
      moreOrLessEquals(tester.getCenter(dots.at(0)).dy),
    );
  });

  group('edge cases', () {
    testWidgets('no note: nothing under the current step', (tester) async {
      await pump(tester, withNote: null);
      expect(find.text(note), findsNothing);
      await pump(tester, withNote: '');
      expect(
        decorated(
          (d) => d.color == contextOf(tester).appColors.warningSurface,
        ),
        findsNothing,
      );
    });

    testWidgets('current below 0 clamps to the first step', (tester) async {
      await pump(tester, current: -3);
      expect(find.byIcon(AppIcons.check), findsNothing);
      final first = decorationOf(tester, dots.at(0));
      expect((first.border! as Border).top.width, AppSizes.timelineHalo);
      expect(find.text(note), findsOneWidget);
    });

    testWidgets('current past the end: every step done, no note', (
      tester,
    ) async {
      await pump(tester, current: 99);
      expect(find.byIcon(AppIcons.check), findsNWidgets(steps.length));
      expect(find.text(note), findsNothing);
      expect(find.text('20 Oct'), findsOneWidget);
    });

    testWidgets('more than five steps reuse the plumage in order', (
      tester,
    ) async {
      final many = [
        for (var i = 0; i < 7; i++) AppTrackerStep(label: 'Step $i'),
      ];
      await pump(tester, list: many, current: 7);
      final plumage = contextOf(tester).appColors.plumage;
      for (var i = 0; i < many.length; i++) {
        expect(decorationOf(tester, dots.at(i)).color, plumage[i % 5]);
      }
      // The fifth connector runs from the last colour back to the first.
      final gradient =
          decorationOf(tester, connectors(tester).at(4)).gradient!
              as LinearGradient;
      expect(gradient.colors, [plumage[4], plumage[0]]);
    });

    testWidgets('a const timeline compiles and builds', (tester) async {
      // Regression: the constructor's assert must stay const-evaluable, so
      // the gallery and the barrel test can build it as a const.
      await pumpComponent(
        tester,
        (_) => const AppTrackerTimeline(
          steps: [AppTrackerStep(label: 'Received')],
          current: 0,
        ),
      );
      expect(dots, findsOneWidget);
      expect(connectors(tester), findsNothing);
    });

    testWidgets('an empty step list is rejected', (tester) async {
      await pumpComponent(
        tester,
        (_) => AppTrackerTimeline(steps: List.empty(), current: 0),
      );
      expect(tester.takeException(), isAssertionError);
    });
  });

  testWidgets('no overflow with long labels, dates and note', (tester) async {
    await forEachLayout(tester, (context) {
      final isAr = Localizations.localeOf(context) == ar;
      // Pages host the timeline in a scroll view; at 360 x 640 @1.3 this
      // long sample is taller than the screen. Overflow inside the card
      // (its rows and columns) is still reported.
      return SingleChildScrollView(
        child: AppTrackerTimeline(
          steps: [
            for (final s in isAr ? stepsAr : steps)
              AppTrackerStep(
                label: '${s.label} ${s.label} ${s.label}',
                date: isAr ? '16 أكتوبر 2026' : '16 October 2026',
              ),
          ],
          current: 2,
          note: isAr
              ? 'أرسلنا طلبك إلى الجامعة. تستغرق العروض عادة من أسبوعين إلى '
                    'أربعة أسابيع، وسنخبرك فور وصول الرد.'
              : '$note Offers usually take 2–4 weeks, and we will tell you '
                    'as soon as the reply arrives.',
        ),
      );
    }, (_) => expectNoOverflow(tester));
  });

  testWidgets('RTL: dots on the start side, dates on the end side', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => AppTrackerTimeline(
        steps: Localizations.localeOf(context) == ar ? stepsAr : steps,
        current: 1,
      ),
      (layout) {
        final isAr = layout.locale == ar;
        final card = tester.getRect(timeline);
        final dot = tester.getRect(dots.at(0));
        final label = tester.getRect(
          find.text(isAr ? 'تم الاستلام' : 'Received'),
        );
        final date = tester.getRect(find.text(isAr ? '12 أكتوبر' : '12 Oct'));
        final inset = AppStrokes.hairline + AppSpacing.s16;
        if (isAr) {
          expect(dot.right, moreOrLessEquals(card.right - inset));
          expect(dot.left - label.right, moreOrLessEquals(AppSpacing.s14));
          expect(date.left, moreOrLessEquals(card.left + inset));
        } else {
          expect(dot.left, moreOrLessEquals(card.left + inset));
          expect(label.left - dot.right, moreOrLessEquals(AppSpacing.s14));
          expect(date.right, moreOrLessEquals(card.right - inset));
        }
      },
    );
  });
}
