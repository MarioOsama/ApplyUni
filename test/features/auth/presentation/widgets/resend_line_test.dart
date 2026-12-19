import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/resend_line.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

void main() {
  group('format', () {
    test('m:ss, seconds rounded up', () {
      expect(ResendLine.format(const Duration(seconds: 60)), '1:00');
      // Just after a code was sent, the clock has moved a little.
      expect(
        ResendLine.format(const Duration(seconds: 59, milliseconds: 990)),
        '1:00',
      );
      expect(ResendLine.format(const Duration(seconds: 42)), '0:42');
      expect(ResendLine.format(const Duration(milliseconds: 300)), '0:01');
      expect(ResendLine.format(const Duration(seconds: 125)), '2:05');
    });
  });

  for (final (locale, AppLocalizations l10n) in [
    (const Locale('en'), AppLocalizationsEn()),
    (const Locale('ar'), AppLocalizationsAr()),
  ]) {
    group(locale.languageCode, () {
      testWidgets('counting: "Resend in 0:42" in Western digits, not '
          'tappable, read as not available yet', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpComponent(
          tester,
          (_) => ResendLine(
            remaining: const Duration(seconds: 42),
            isBusy: false,
            onResend: () => taps++,
          ),
          locale: locale,
        );

        final text = l10n.resetResendIn(ltr('0:42'));
        expect(find.text(text), findsOneWidget);
        expect(text, contains('0:42'));
        expect(find.byType(AppTextLink), findsNothing);
        await tester.tap(find.byType(ResendLine));
        expect(taps, 0);

        final data = tester
            .getSemantics(find.byType(ResendLine))
            .getSemanticsData();
        expect(data.label, l10n.resetResendUnavailable);
        expect(data.value, text);
        expect(data.flagsCollection.isButton, isFalse);
        handle.dispose();
      });

      testWidgets('open: the "Resend code" link, announced as it appears', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        await pumpComponent(
          tester,
          (_) => ResendLine(
            remaining: null,
            isBusy: false,
            onResend: () => taps++,
          ),
          locale: locale,
        );

        await tester.tap(find.text(l10n.resetResendCode));
        expect(taps, 1);
        expectMinTapTarget(tester, find.byType(AppTextLink));

        final live = find.bySemanticsLabel(l10n.resetResendCode);
        expect(live, findsOneWidget);
        final data = tester.getSemantics(live).getSemanticsData();
        expect(data.hint, l10n.resetResendAvailable);
        expect(data.flagsCollection.isLiveRegion, isTrue);
        handle.dispose();
      });

      testWidgets('busy: the link is faded and ignores taps', (tester) async {
        var taps = 0;
        await pumpComponent(
          tester,
          (_) => ResendLine(
            remaining: null,
            isBusy: true,
            onResend: () => taps++,
          ),
          locale: locale,
        );

        await tester.tap(find.text(l10n.resetResendCode), warnIfMissed: false);
        expect(taps, 0);
        final opacity = tester.widget<Opacity>(
          find.ancestor(
            of: find.byType(AppTextLink),
            matching: find.byType(Opacity),
          ),
        );
        expect(opacity.opacity, AppStateTokens.disabledOpacity);
      });
    });
  }

  testWidgets('no overflow at 360 × 640 × 1.3 in either state', (
    tester,
  ) async {
    for (final remaining in [const Duration(seconds: 42), null]) {
      await forEachLayout(
        tester,
        (_) => ResendLine(remaining: remaining, isBusy: false, onResend: () {}),
        (_) => expectNoOverflow(tester),
      );
    }
  });
}
