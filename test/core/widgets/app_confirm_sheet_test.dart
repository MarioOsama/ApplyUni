import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:apply_uni_app/core/widgets/app_sheet_handle.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// The sign-out sheet's real texts, the longest the app passes.
AppConfirmSheet _sheet(AppLocalizations l10n) => AppConfirmSheet(
  icon: AppIcons.logOut,
  title: l10n.signOutSheetTitle,
  body: l10n.signOutSheetBody,
  confirmLabel: l10n.signOutConfirm,
  cancelLabel: l10n.signOutCancel,
);

AppLocalizations _l10nOf(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? AppLocalizationsAr()
    : AppLocalizationsEn();

void main() {
  final en = AppLocalizationsEn();

  testWidgets('A.12: a blush bubble, the title, the body, then confirm over '
      'cancel', (tester) async {
    await pumpComponent(tester, (_) => _sheet(en), gutter: false);

    final bubble = tester.widget<IconBubble>(find.byType(IconBubble));
    expect(bubble.icon, AppIcons.logOut);
    expect(bubble.size, AppSizes.iconBubble);
    expect(bubble.iconSize, AppIconSizes.rowLarge);
    expect(bubble.background, AppColors.blush);
    expect(bubble.iconColor, AppColors.raspberryDeep);
    expect(bubble.borderRadius, isNull, reason: 'a circle');

    final context = tester.element(find.byType(AppConfirmSheet));
    final title = tester.widget<Text>(find.text(en.signOutSheetTitle));
    expect(title.style?.fontSize, context.appText.title.fontSize);
    expect(title.style?.fontWeight, context.appText.title.fontWeight);
    final body = tester.widget<Text>(find.text(en.signOutSheetBody));
    expect(body.style?.fontSize, context.appText.body.fontSize);
    expect(body.style?.color, AppColors.navy);

    final confirm = find.widgetWithText(AppButton, en.signOutConfirm);
    final cancel = find.widgetWithText(AppButton, en.signOutCancel);
    expect(tester.getSize(confirm).height, AppSizes.buttonHeight);
    expect(tester.getSize(cancel).height, AppSizes.buttonSecondaryHeight);
    expect(
      tester.getTopLeft(cancel).dy - tester.getBottomLeft(confirm).dy,
      AppSpacing.s10,
    );
    expect(
      tester.getTopLeft(find.byType(IconBubble)).dy,
      lessThan(tester.getTopLeft(find.text(en.signOutSheetTitle)).dy),
    );
    expect(
      tester.getTopLeft(find.text(en.signOutSheetBody)).dy,
      lessThan(tester.getTopLeft(confirm).dy),
    );
  });

  testWidgets('the title is a header and the first thing read', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, (_) => _sheet(en), gutter: false);

    final title = tester
        .getSemantics(find.text(en.signOutSheetTitle))
        .getSemanticsData();
    expect(title.flagsCollection.isHeader, isTrue);
    // Reading order follows the layout. Only the bubble and the grabber
    // sit above the title, and neither is announced, so the title is read
    // first.
    for (final decorative in [
      find.byType(IconBubble),
      find.byType(AppSheetHandle),
    ]) {
      expect(
        find.descendant(
          of: decorative,
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
    }
    handle.dispose();
  });

  testWidgets('the log-out glyph mirrors in Arabic', (tester) async {
    await pumpComponent(
      tester,
      (context) => _sheet(_l10nOf(context)),
      locale: const Locale('ar'),
      gutter: false,
    );
    final glyph = tester.widget<Icon>(
      find.descendant(
        of: find.byType(IconBubble),
        matching: find.byType(Icon),
      ),
    );
    expect(glyph.icon?.matchTextDirection, isTrue);
    expect(
      Directionality.of(tester.element(find.byType(IconBubble))),
      TextDirection.rtl,
    );
  });

  group('showAppConfirmSheet', () {
    // Pumps a button that opens the sheet and opens it. The returned
    // result fills in when the sheet closes.
    Future<_Result> show(WidgetTester tester) async {
      final result = _Result();
      await pumpComponent(
        tester,
        (context) => TextButton(
          onPressed: () async {
            result.outcome = (
              await showAppConfirmSheet(
                context,
                icon: AppIcons.logOut,
                title: en.signOutSheetTitle,
                body: en.signOutSheetBody,
                confirmLabel: en.signOutConfirm,
                cancelLabel: en.signOutCancel,
              ),
            );
          },
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(AppConfirmSheet), findsOneWidget);
      return result;
    }

    testWidgets('confirm returns true', (tester) async {
      final result = await show(tester);
      await tester.tap(find.widgetWithText(AppButton, en.signOutConfirm));
      await tester.pumpAndSettle();
      expect(result.outcome, (true,));
      expect(find.byType(AppConfirmSheet), findsNothing);
    });

    testWidgets('cancel returns false', (tester) async {
      final result = await show(tester);
      await tester.tap(find.widgetWithText(AppButton, en.signOutCancel));
      await tester.pumpAndSettle();
      expect(result.outcome, (false,));
      expect(find.byType(AppConfirmSheet), findsNothing);
    });

    testWidgets('a tap on the dimmed page returns null', (tester) async {
      final result = await show(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(result.outcome, (null,));
      expect(find.byType(AppConfirmSheet), findsNothing);
    });

    testWidgets('back returns null', (tester) async {
      final result = await show(tester);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(result.outcome, (null,));
    });

    testWidgets('the dimmed page is the scrim, labelled Close', (
      tester,
    ) async {
      await show(tester);
      final barrier = tester.widget<ModalBarrier>(
        find.byWidgetPredicate(
          (w) => w is ModalBarrier && w.semanticsLabel != null,
        ),
      );
      expect(barrier.semanticsLabel, en.actionClose);
      expect(barrier.color, AppColors.scrim);
    });
  });

  group('spec 006 (AP.2): emphasis and details', () {
    AppConfirmSheet withExtras({String? emphasis, Widget? details}) =>
        AppConfirmSheet(
          icon: AppIcons.repeat,
          title: 'Switch to B?',
          body: 'Your application is for A at 3. 2 of them don’t offer A2.',
          confirmLabel: 'Switch',
          cancelLabel: 'Keep A',
          emphasis: emphasis,
          details: details,
        );

    List<TextSpan> spansOf(WidgetTester tester) {
      final spans = <TextSpan>[];
      tester
          .widget<RichText>(
            find.textContaining('Your application', findRichText: true),
          )
          .text
          .visitChildren((span) {
            if (span is TextSpan && span.text != null) spans.add(span);
            return true;
          });
      return spans;
    }

    testWidgets("the emphasis's first occurrence is bold Ink, at the body's "
        'size; the rest stays Navy', (tester) async {
      await pumpComponent(
        tester,
        (_) => withExtras(emphasis: 'A'),
        gutter: false,
      );
      final spans = spansOf(tester);
      expect(spans.map((s) => s.text).join(), contains('for A at 3'));
      final bold = spans.singleWhere((s) => s.style?.color == AppColors.ink);
      expect(bold.text, 'A');
      final context = tester.element(find.byType(AppConfirmSheet));
      expect(bold.style?.fontWeight, context.appText.rowTitle.fontWeight);
      final body = tester.widget<RichText>(
        find.textContaining('Your application', findRichText: true),
      );
      expect(body.text.style?.fontSize, context.appText.body.fontSize);
      expect(body.text.style?.color, AppColors.navy);
    });

    testWidgets('the bold-text setting bolds the whole body', (tester) async {
      await pumpComponent(
        tester,
        (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(boldText: true),
          child: withExtras(emphasis: 'A'),
        ),
        gutter: false,
      );
      final body = tester.widget<RichText>(
        find.textContaining('Your application', findRichText: true),
      );
      expect(body.text.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('an emphasis the body lacks bolds nothing', (tester) async {
      await pumpComponent(
        tester,
        (_) => withExtras(emphasis: 'Z'),
        gutter: false,
      );
      expect(
        find.text(
          'Your application is for A at 3. 2 of them don’t offer A2.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('details sit between the body and the buttons', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => withExtras(details: const Text('the list')),
        gutter: false,
      );
      final details = tester.getRect(find.text('the list'));
      expect(
        details.top,
        greaterThan(
          tester.getRect(find.textContaining('Your application')).bottom,
        ),
      );
      expect(
        details.bottom,
        lessThan(
          tester.getRect(find.widgetWithText(AppButton, 'Switch')).top,
        ),
      );
    });
  });

  group('spec 007 (D.7): the third action', () {
    // D.7's real texts: "Open Settings", "Choose a file instead", "Not now".
    AppConfirmSheet threeActions(AppLocalizations l10n) => AppConfirmSheet(
      icon: AppIcons.logOut,
      title: l10n.documentsCameraOffTitle,
      body: l10n.documentsCameraOffPassportBody,
      confirmLabel: l10n.documentsOpenSettings,
      cancelLabel: l10n.documentsChooseFileInstead,
      secondaryLabel: l10n.documentsNotNow,
    );

    testWidgets('a text-only button sits under the cancel button', (
      tester,
    ) async {
      await pumpComponent(tester, (_) => threeActions(en), gutter: false);
      final cancel = find.widgetWithText(
        AppButton,
        en.documentsChooseFileInstead,
      );
      final secondary = find.widgetWithText(AppButton, en.documentsNotNow);
      expect(secondary, findsOneWidget);
      expect(
        tester.getTopLeft(secondary).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(cancel).dy),
      );
      // Text-only: nothing in it is filled, gradient-filled or outlined.
      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(of: secondary, matching: find.byType(DecoratedBox)),
      );
      expect(boxes, isNotEmpty);
      for (final box in boxes) {
        final decoration = box.decoration as ShapeDecoration;
        expect(decoration.color, isNull);
        expect(decoration.gradient, isNull);
        expect(
          (decoration.shape as OutlinedBorder).side,
          BorderSide.none,
        );
      }
    });

    testWidgets('without a secondaryLabel there is no third action', (
      tester,
    ) async {
      await pumpComponent(tester, (_) => _sheet(en), gutter: false);
      expect(find.byType(AppButton), findsNWidgets(2));
    });

    testWidgets('without a confirmLabel there is no primary button', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => AppConfirmSheet(
          icon: AppIcons.logOut,
          title: en.documentsCameraOffTitle,
          body: en.documentsCameraOffPassportBody,
          cancelLabel: en.documentsChooseFileInstead,
          secondaryLabel: en.documentsNotNow,
        ),
        gutter: false,
      );
      expect(find.byType(AppButton), findsNWidgets(2));
      expect(
        find.widgetWithText(AppButton, en.documentsChooseFileInstead),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(AppButton, en.documentsNotNow),
        findsOneWidget,
      );
    });

    Future<_ChoiceResult> showChoice(WidgetTester tester) async {
      final result = _ChoiceResult();
      await pumpComponent(
        tester,
        (context) => TextButton(
          onPressed: () async {
            result.outcome = (
              await showAppConfirmChoiceSheet(
                context,
                icon: AppIcons.logOut,
                title: en.documentsCameraOffTitle,
                body: en.documentsCameraOffPassportBody,
                confirmLabel: en.documentsOpenSettings,
                cancelLabel: en.documentsChooseFileInstead,
                secondaryLabel: en.documentsNotNow,
              ),
            );
          },
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(AppConfirmSheet), findsOneWidget);
      return result;
    }

    for (final (label, choice) in [
      ('documentsOpenSettings', AppConfirmChoice.confirm),
      ('documentsChooseFileInstead', AppConfirmChoice.cancel),
      ('documentsNotNow', AppConfirmChoice.secondary),
    ]) {
      testWidgets('the $label button returns ${choice.name}', (tester) async {
        final result = await showChoice(tester);
        final text = switch (choice) {
          AppConfirmChoice.confirm => en.documentsOpenSettings,
          AppConfirmChoice.cancel => en.documentsChooseFileInstead,
          AppConfirmChoice.secondary => en.documentsNotNow,
        };
        await tester.tap(find.widgetWithText(AppButton, text));
        await tester.pumpAndSettle();
        expect(result.outcome, (choice,));
        expect(find.byType(AppConfirmSheet), findsNothing);
      });
    }

    testWidgets('a tap on the dimmed page returns null', (tester) async {
      final result = await showChoice(tester);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(result.outcome, (null,));
    });

    testWidgets('a drag down returns null', (tester) async {
      final result = await showChoice(tester);
      await tester.fling(
        find.text(en.documentsCameraOffTitle),
        const Offset(0, 600),
        2000,
      );
      await tester.pumpAndSettle();
      expect(result.outcome, (null,));
    });

    testWidgets('back returns null', (tester) async {
      final result = await showChoice(tester);
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(result.outcome, (null,));
    });

    testWidgets('showAppConfirmSheet is unchanged: true, false, null and no '
        'third action', (tester) async {
      Future<(bool?,)> openAndTap(String? buttonText) async {
        (bool?,)? outcome;
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpComponent(
          tester,
          (context) => TextButton(
            onPressed: () async {
              outcome = (
                await showAppConfirmSheet(
                  context,
                  icon: AppIcons.logOut,
                  title: en.signOutSheetTitle,
                  body: en.signOutSheetBody,
                  confirmLabel: en.signOutConfirm,
                  cancelLabel: en.signOutCancel,
                ),
              );
            },
            child: const Text('open'),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        expect(find.byType(AppButton), findsNWidgets(2));
        if (buttonText == null) {
          await tester.tapAt(const Offset(10, 10));
        } else {
          await tester.tap(find.widgetWithText(AppButton, buttonText));
        }
        await tester.pumpAndSettle();
        // Safe: the sheet has closed, so the callback has run.
        return outcome!;
      }

      expect(await openAndTap(en.signOutConfirm), (true,));
      expect(await openAndTap(en.signOutCancel), (false,));
      expect(await openAndTap(null), (null,));
    });

    testWidgets('CTS: no overflow, 48 targets, every layout, both '
        'languages', (tester) {
      return forEachLayout(
        tester,
        (context) => threeActions(_l10nOf(context)),
        gutter: false,
        (layout) {
          expectNoOverflow(tester);
          expect(find.byType(AppButton), findsNWidgets(3));
          expectMinTapTarget(
            tester,
            find.descendant(
              of: find.byType(AppButton),
              matching: find.byType(InteractiveSurface),
            ),
          );
        },
      );
    });

    testWidgets('the third action is announced as a button named by its '
        'label', (tester) async {
      final handle = tester.ensureSemantics();
      await forEachLayout(
        tester,
        (context) => threeActions(_l10nOf(context)),
        gutter: false,
        (layout) {
          expectLocalizedLabel(
            tester,
            find
                .ancestor(
                  of: find.text(
                    layout.locale.languageCode == 'ar'
                        ? AppLocalizationsAr().documentsNotNow
                        : en.documentsNotNow,
                  ),
                  matching: find.byType(AppButton),
                )
                .first,
            en: en.documentsNotNow,
            ar: AppLocalizationsAr().documentsNotNow,
          );
        },
      );
      handle.dispose();
    });
  });

  testWidgets('CTS: no overflow, 48 targets, every layout', (tester) {
    return forEachLayout(
      tester,
      (context) => _sheet(_l10nOf(context)),
      gutter: false,
      (layout) {
        expectNoOverflow(tester);
        expectMinTapTarget(
          tester,
          find.descendant(
            of: find.byType(AppButton),
            matching: find.byType(InteractiveSurface),
          ),
        );
      },
    );
  });

  testWidgets('CTS: the start padding mirrors in Arabic', (tester) async {
    double startInset(WidgetTester tester, {required bool rtl}) {
      final sheet = tester.getRect(find.byType(AppConfirmSheet));
      final bubble = tester.getRect(find.byType(IconBubble));
      return rtl ? sheet.right - bubble.right : bubble.left - sheet.left;
    }

    await pumpComponent(tester, (_) => _sheet(en), gutter: false);
    final ltrInset = startInset(tester, rtl: false);
    await pumpComponent(
      tester,
      (context) => _sheet(_l10nOf(context)),
      locale: const Locale('ar'),
      gutter: false,
    );
    expect(startInset(tester, rtl: true), ltrInset);
    expect(ltrInset, AppSpacing.screenMargin + AppSpacing.s4);
  });
}

/// What `showAppConfirmSheet` returned: null while the sheet is open.
class _Result {
  (bool?,)? outcome;
}

/// What `showAppConfirmChoiceSheet` returned: null while the sheet is open.
class _ChoiceResult {
  (AppConfirmChoice?,)? outcome;
}
