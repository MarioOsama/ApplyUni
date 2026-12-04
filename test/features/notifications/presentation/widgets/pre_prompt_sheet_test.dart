// N.6, the notifications pre-prompt (spec 008 US4, T050) against the page test
// standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// What the last opened sheet returned, and whether it has returned.
class _Result {
  bool returned = false;
  bool? value;
}

Future<void> _open(
  WidgetTester tester,
  _Result result, {
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.smallSize,
  double textScale = ComponentLayout.largeTextScale,
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showPrePromptSheet(context);
        result
          ..value = answer
          ..returned = true;
      },
      child: const Text('open'),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

void main() {
  for (final locale in ComponentLayout.locales) {
    group('PTS: ${locale.languageCode}', () {
      for (final (size, scale) in ComponentLayout.screens) {
        testWidgets('$size @$scale: the question, why, the three lines and '
            'both buttons, no overflow', (tester) async {
          final l10n = _l10n(locale);
          await _open(
            tester,
            _Result(),
            locale: locale,
            size: size,
            textScale: scale,
          );

          expectNoOverflow(tester);
          expect(find.text(l10n.notificationsPromptTitle), findsOneWidget);
          expect(find.text(l10n.notificationsPromptBody), findsOneWidget);
          expect(find.text(l10n.notificationsPromptReplies), findsOneWidget);
          expect(find.text(l10n.notificationsPromptDocuments), findsOneWidget);
          expect(
            find.text(l10n.notificationsPromptCounsellor),
            findsOneWidget,
          );
          expect(find.text(l10n.notificationsPromptAllow), findsOneWidget);
          expect(find.text(l10n.notificationsPromptLater), findsOneWidget);
          for (final icon in [
            AppIcons.bellRing,
            AppIcons.building2,
            AppIcons.fileUp,
            AppIcons.messageCircle,
          ]) {
            expect(find.byIcon(icon), findsOneWidget);
          }
        });
      }

      testWidgets('the screen reads the sheet in reading order, with the '
          'title as a header', (tester) async {
        final semantics = tester.ensureSemantics();
        final l10n = _l10n(locale);
        await _open(tester, _Result(), locale: locale);

        expect(
          tester.getSemantics(find.text(l10n.notificationsPromptTitle)),
          containsSemantics(isHeader: true),
        );
        expect(find.bySemanticsLabel(l10n.actionClose), findsWidgets);
        final title = tester.getTopLeft(
          find.text(l10n.notificationsPromptTitle),
        );
        final allow = tester.getTopLeft(
          find.text(l10n.notificationsPromptAllow),
        );
        expect(title.dy, lessThan(allow.dy));
        semantics.dispose();
      });
    });
  }

  group('what the sheet answers', () {
    final en = _l10n(const Locale('en'));

    testWidgets('"Turn on notifications" returns true', (tester) async {
      final result = _Result();
      await _open(tester, result);

      await tester.tap(find.text(en.notificationsPromptAllow));
      await tester.pumpAndSettle();

      expect(result.returned, isTrue);
      expect(result.value, isTrue);
      expect(find.byType(PrePromptSheet), findsNothing);
    });

    testWidgets('"Not now" returns false', (tester) async {
      final result = _Result();
      await _open(tester, result);

      await tester.tap(find.text(en.notificationsPromptLater));
      await tester.pumpAndSettle();

      expect(result.returned, isTrue);
      expect(result.value, isFalse);
    });

    testWidgets('a tap on the dimmed page returns null', (tester) async {
      final result = _Result();
      // At 360 x 640 @1.3 the sheet fills the screen; the design frame leaves
      // the page above it uncovered.
      await _open(
        tester,
        result,
        size: ComponentLayout.designSize,
        textScale: 1,
      );

      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();

      expect(result.returned, isTrue);
      expect(result.value, isNull);
    });

    testWidgets('back returns null', (tester) async {
      final result = _Result();
      await _open(tester, result);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(result.returned, isTrue);
      expect(result.value, isNull);
    });

    testWidgets('a swipe down returns null', (tester) async {
      final result = _Result();
      await _open(tester, result);

      await tester.fling(
        find.byType(PrePromptSheet),
        const Offset(0, 500),
        1000,
      );
      await tester.pumpAndSettle();

      expect(result.returned, isTrue);
      expect(result.value, isNull);
    });
  });

  testWidgets('both buttons are 48 x 48 targets', (tester) async {
    await _open(tester, _Result());

    expect(find.byType(AppButton), findsNWidgets(2));
    expectMinTapTarget(tester, find.byType(AppButton));
  });

  testWidgets('it opens on the root navigator, above a nested one '
      '(decision 17)', (tester) async {
    final root = GlobalKey<NavigatorState>();
    final nested = GlobalKey<NavigatorState>();
    BuildContext? inner;
    await pumpComponent(
      tester,
      (_) => Navigator(
        key: root,
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => Navigator(
            key: nested,
            onGenerateRoute: (_) => MaterialPageRoute<void>(
              builder: (context) {
                inner = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      ),
    );

    // `pumpComponent` has its own root Navigator (the MaterialApp's), above
    // both of these: the sheet must land there, not on `nested`.
    final appRoot = Navigator.of(inner!, rootNavigator: true);
    unawaited(showPrePromptSheet(inner!));
    await tester.pumpAndSettle();

    expect(find.byType(PrePromptSheet), findsOneWidget);
    expect(appRoot.canPop(), isTrue);
    expect(nested.currentState!.canPop(), isFalse);
    expect(root.currentState!.canPop(), isFalse);
  });
}
