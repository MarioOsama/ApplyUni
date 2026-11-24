import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/how_it_works_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/how_it_works_steps.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_app.dart';
import 'auth_page_harness.dart';

/// How it works (T069, A.2).
void main() {
  late List<String> taps;

  setUp(() => taps = []);

  Widget page() => HowItWorksPage(
    onBack: () => taps.add('back'),
    onContinue: () => taps.add('continue'),
  );

  Finder continueButton(AppLocalizations l10n) =>
      find.widgetWithText(AppButton, l10n.howItWorksContinue);

  for (final lang in authLocales) {
    final l10n = lookupAppLocalizations(lang);
    group('HowItWorksPage (${lang.languageCode})', () {
      testWidgets('the step header at 2 / 3, the title, the four steps in '
          'order, the note and Continue', (tester) async {
        await tester.pumpApp(page(), locale: lang);

        final header = tester.widget<AppStepHeader>(
          find.byType(AppStepHeader),
        );
        expect((header.step, header.total), (2, 3));
        expect(find.text(l10n.stepCounterLtr(2, 3)), findsOneWidget);
        expect(find.text(l10n.howItWorksTitle), findsOneWidget);
        expect(find.text(l10n.howItWorksSubtitle), findsOneWidget);
        final steps = [
          (l10n.howItWorksStep1Title, l10n.howItWorksStep1Body),
          (l10n.howItWorksStep2Title, l10n.howItWorksStep2Body),
          (l10n.howItWorksStep3Title, l10n.howItWorksStep3Body),
          (l10n.howItWorksStep4Title, l10n.howItWorksStep4Body),
        ];
        for (final (index, (title, body)) in steps.indexed) {
          final number = find.descendant(
            of: find.byType(HowItWorksSteps),
            matching: find.text('${index + 1}'),
          );
          expect(number, findsOneWidget, reason: title);
          expect(find.text(title), findsOneWidget);
          expect(find.text(body), findsOneWidget);
          if (index > 0) {
            expect(
              tester.getRect(find.text(steps[index - 1].$1)).top,
              lessThan(tester.getRect(find.text(title)).top),
            );
          }
        }
        expect(find.text(l10n.howItWorksFootnote), findsOneWidget);
        expect(continueButton(l10n), findsOneWidget);
      });

      testWidgets('step 1 is white on Raspberry Deep, the others Navy on '
          'Ghost: the pairs contrast_test.dart audits (T071)', (tester) async {
        await tester.pumpApp(page(), locale: lang);

        for (final (number, fg, bg) in [
          ('1', AppColors.white, AppColors.raspberryDeep),
          ('2', AppColors.navy, AppColors.ghost),
          ('3', AppColors.navy, AppColors.ghost),
          ('4', AppColors.navy, AppColors.ghost),
        ]) {
          final digit = find.descendant(
            of: find.byType(HowItWorksSteps),
            matching: find.text(number),
          );
          expect(tester.widget<Text>(digit).style?.color, fg, reason: number);
          final circle = tester.widget<Container>(
            find.ancestor(of: digit, matching: find.byType(Container)).first,
          );
          expect(
            // The circle is drawn by its decoration, so it has one.
            (circle.decoration! as BoxDecoration).color,
            bg,
            reason: number,
          );
        }
      });

      testWidgets('at the design size, Continue sits at the bottom with '
          'no scrolling', (tester) async {
        await tester.pumpApp(page(), locale: lang);

        final scrollable = tester.state<ScrollableState>(
          find.byType(Scrollable),
        );
        expect(scrollable.position.maxScrollExtent, 0);
        final button = tester.getRect(continueButton(l10n));
        final note = tester.getRect(find.text(l10n.howItWorksFootnote));
        expect(button.top - note.bottom, greaterThan(40));
        expectVisible(tester, continueButton(l10n));
      });

      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3; the page scrolls '
          'to Continue', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(continueButton(l10n));
        await tester.pumpAndSettle();
        expectVisible(tester, continueButton(l10n));
        expect(tester.takeException(), isNull);
      });

      testWidgets('PTS 3: labelled 48 × 48 targets; each step reads as one '
          'item, number first', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await expectAccessibleTargets(tester);

        final handle = tester.ensureSemantics();
        expect(
          find.bySemanticsLabel(
            RegExp(
              '^1\\s+${RegExp.escape(l10n.howItWorksStep1Title)}\\s+'
              '${RegExp.escape(l10n.howItWorksStep1Body)}\$',
            ),
          ),
          findsOneWidget,
        );
        handle.dispose();
      });

      testWidgets('back and Continue call their callbacks', (tester) async {
        await tester.pumpApp(page(), locale: lang);

        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        await tester.tap(continueButton(l10n));

        expect(taps, ['back', 'continue']);
      });
    });
  }
}
