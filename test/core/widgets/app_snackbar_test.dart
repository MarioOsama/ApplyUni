import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/widgets/app_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/pump_app.dart';

const _messages = {'en': 'Password updated', 'ar': 'تم تحديث كلمة المرور'};

/// Far longer than one line, so the wrap at 360 × 640 @ 1.3 is checked.
const _long = {
  'en':
      'Password updated. You are still signed in on this device, and your '
      'other devices will ask for the new password next time.',
  'ar':
      'تم تحديث كلمة المرور. ما زلت مسجلاً الدخول على هذا الجهاز، وستطلب '
      'أجهزتك الأخرى كلمة المرور الجديدة في المرة القادمة.',
};

const _showKey = Key('show');

Widget _shower(String message) => Builder(
  builder: (context) => TextButton(
    key: _showKey,
    onPressed: () => showAppSnackbar(context, message: message),
    child: const Text('show'),
  ),
);

Future<void> _show(WidgetTester tester) async {
  await tester.tap(find.byKey(_showKey));
  // The entrance animation, then a settled frame.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  group('look', () {
    testWidgets('success: Success fill, white text and icon, card radius, '
        'flat, floating', (tester) async {
      await pumpComponent(tester, (_) => _shower(_messages['en']!));
      await _show(tester);

      final bar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(bar.backgroundColor, AppColors.success);
      expect(bar.behavior, SnackBarBehavior.floating);
      expect(bar.elevation, 0);
      expect(
        bar.shape,
        RoundedRectangleBorder(borderRadius: AppRadii.cardBorder),
      );
      expect(bar.margin, isA<EdgeInsetsDirectional>());
      expect(bar.padding, isA<EdgeInsetsDirectional>());

      final text = tester.widget<Text>(find.text(_messages['en']!));
      expect(text.style?.color, AppColors.white);
      final icon = tester.widget<Icon>(find.byIcon(AppIcons.circleCheck));
      expect(icon.color, AppColors.white);
    });

    testWidgets('a given icon replaces the tone icon', (tester) async {
      await pumpComponent(
        tester,
        (context) => Builder(
          builder: (context) => TextButton(
            key: _showKey,
            onPressed: () => showAppSnackbar(
              context,
              message: 'Saved',
              icon: AppIcons.check,
            ),
            child: const Text('show'),
          ),
        ),
      );
      await _show(tester);
      expect(find.byIcon(AppIcons.check), findsOneWidget);
      expect(find.byIcon(AppIcons.circleCheck), findsNothing);
    });

    testWidgets('short and long messages fit every layout', (tester) async {
      for (final messages in [_messages, _long]) {
        await forEachLayout(
          tester,
          (context) =>
              _shower(messages[Localizations.localeOf(context).languageCode]!),
          (layout) async {
            await _show(tester);
            expectNoOverflow(tester);
            final message = messages[layout.locale.languageCode]!;
            expect(find.text(message), findsOneWidget);
            // It stays inside the screen, with room at both sides.
            // The bar's Material, inside the snack bar's margin.
            final rect = tester.getRect(
              find
                  .descendant(
                    of: find.byType(SnackBar),
                    matching: find.byType(Material),
                  )
                  .first,
            );
            expect(rect.left, greaterThan(0));
            expect(rect.right, lessThan(layout.size.width));
          },
        );
      }
    });
  });

  group('screen readers', () {
    testWidgets('it reads as the message alone', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(tester, (_) => _shower(_messages['en']!));
      await _show(tester);
      expect(find.bySemanticsLabel(_messages['en']!), findsOneWidget);
      semantics.dispose();
    });

    for (final (platform, how) in [
      (TargetPlatform.iOS, 'it is announced'),
      (TargetPlatform.android, 'the live region reads it'),
    ]) {
      testWidgets(
        'on ${platform.name}, $how',
        (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          try {
            await pumpComponent(
              tester,
              (_) => _shower(_messages['ar']!),
              locale: const Locale('ar'),
            );
            tester.takeAnnouncements();
            await _show(tester);
            final announcements = tester.takeAnnouncements();
            if (platform == TargetPlatform.android) {
              expect(announcements, isEmpty);
            } else {
              expect(announcements, hasLength(1));
              expect(announcements.single.message, _messages['ar']);
              expect(announcements.single.textDirection, TextDirection.rtl);
            }
          } finally {
            debugDefaultTargetPlatformOverride = null;
          }
        },
      );
    }
  });

  group('timing', () {
    testWidgets('it leaves after 4 s', (tester) async {
      await pumpComponent(tester, (_) => _shower(_messages['en']!));
      await _show(tester);
      await tester.pump(const Duration(milliseconds: 3500));
      expect(find.text(_messages['en']!), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a new one replaces the one showing', (tester) async {
      var count = 0;
      await pumpComponent(
        tester,
        (context) => Builder(
          builder: (context) => TextButton(
            key: _showKey,
            onPressed: () =>
                showAppSnackbar(context, message: 'Note ${++count}'),
            child: const Text('show'),
          ),
        ),
      );
      await _show(tester);
      await _show(tester);
      await tester.pumpAndSettle();
      expect(find.text('Note 1'), findsNothing);
      expect(find.text('Note 2'), findsOneWidget);
    });
  });

  testWidgets('shown just before a pop, it stays on the page below '
      '(the root messenger)', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  body: TextButton(
                    key: _showKey,
                    onPressed: () {
                      showAppSnackbar(context, message: _messages['en']!);
                      Navigator.of(context).pop();
                    },
                    child: const Text('done'),
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(_showKey));
    await tester.pumpAndSettle();
    expect(find.text('done'), findsNothing);
    expect(find.text('open'), findsOneWidget);
    expect(find.text(_messages['en']!), findsOneWidget);
  });

  group('Ink tones and the action (spec 006, F.7, F.8, C.4, C.5)', () {
    Widget actionShower(
      AppSnackbarTone tone, {
      required VoidCallback onAction,
      String message = 'Saved to your programmes',
      String action = 'View',
    }) => Builder(
      builder: (context) => TextButton(
        key: _showKey,
        onPressed: () => showAppSnackbar(
          context,
          message: message,
          tone: tone,
          actionLabel: action,
          onAction: onAction,
        ),
        child: const Text('show'),
      ),
    );

    for (final (tone, glyph, color) in [
      (AppSnackbarTone.neutral, AppIcons.info, AppColors.white),
      (AppSnackbarTone.done, AppIcons.circleCheck, AppColors.successTint),
      (AppSnackbarTone.failed, AppIcons.circleAlert, AppColors.raspberryLight),
    ]) {
      testWidgets('${tone.name}: Ink fill, its icon, white text, a '
          'Raspberry Light action', (tester) async {
        await pumpComponent(tester, (_) => actionShower(tone, onAction: () {}));
        await _show(tester);

        final bar = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(bar.backgroundColor, AppColors.ink);
        expect(tester.widget<Icon>(find.byIcon(glyph)).color, color);
        final text = tester.widget<Text>(find.text('Saved to your programmes'));
        expect(text.style?.color, AppColors.white);
        final action = tester.widget<Text>(find.text('View'));
        expect(action.style?.color, AppColors.raspberryLight);
      });
    }

    testWidgets('the action hides the note and runs once, even tapped '
        'twice', (tester) async {
      var runs = 0;
      await pumpComponent(
        tester,
        (_) => actionShower(AppSnackbarTone.failed, onAction: () => runs++),
      );
      await _show(tester);

      await tester.tap(find.text('View'));
      await tester.pump();
      await tester.tap(find.text('View'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(runs, 1);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('the action is at least 48 tall and sits at the end, '
        'mirrored in Arabic', (tester) async {
      for (final (locale, endIsRight) in [
        (const Locale('en'), true),
        (const Locale('ar'), false),
      ]) {
        await pumpComponent(
          tester,
          (_) => actionShower(
            AppSnackbarTone.done,
            onAction: () {},
            message: 'تم الحفظ',
            action: 'عرض',
          ),
          locale: locale,
        );
        await _show(tester);

        final button = tester.getRect(find.byType(TextButton).last);
        final message = tester.getRect(find.text('تم الحفظ'));
        expect(button.height, greaterThanOrEqualTo(48));
        expect(
          endIsRight
              ? button.left >= message.right
              : button.right <= message.left,
          isTrue,
          reason: locale.languageCode,
        );
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('no action label or no callback: no button', (tester) async {
      await pumpComponent(
        tester,
        (_) => Builder(
          builder: (context) => TextButton(
            key: _showKey,
            onPressed: () => showAppSnackbar(
              context,
              message: 'Removed from Saved',
              tone: AppSnackbarTone.neutral,
              actionLabel: 'Undo',
            ),
            child: const Text('show'),
          ),
        ),
      );
      await _show(tester);
      expect(find.text('Undo'), findsNothing);
    });

    testWidgets('a long message with an action fits every layout', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => actionShower(
          AppSnackbarTone.failed,
          onAction: () {},
          message: _long[Localizations.localeOf(context).languageCode]!,
          action: 'Retry',
        ),
        (layout) async {
          await _show(tester);
          expectNoOverflow(tester);
          expect(find.text('Retry'), findsOneWidget);
        },
      );
    });
  });
}
