import 'package:apply_uni_app/features/contact/presentation/widgets/contact_reach_directly.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_app.dart';

/// "Or reach us directly" (spec 009 US8, CT.1 to CT.9): the three buttons
/// never break a label inside a word, whatever the width or text scale.
void main() {
  for (final locale in const [Locale('en'), Locale('ar')]) {
    final l10n = lookupAppLocalizations(locale);
    for (final (size, scale) in const [
      (Size(402, 874), 1.0),
      (Size(360, 640), 1.3),
      (Size(600, 874), 1.0),
    ]) {
      testWidgets('${locale.languageCode} at ${size.width.toInt()} wide, '
          'text scale $scale: each label stays on one line', (tester) async {
        var taps = 0;
        await tester.pumpApp(
          Scaffold(
            body: ContactReachDirectly(
              onWhatsApp: () => taps += 1,
              onCall: () => taps += 10,
              onEmail: () => taps += 100,
            ),
          ),
          locale: locale,
          size: size,
          textScale: scale,
        );

        for (final label in [
          l10n.reachUsWhatsApp,
          l10n.contactDirectCall,
          l10n.contactDirectEmail,
        ]) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label),
          );
          // A wrapped label is narrower than its natural width.
          expect(
            paragraph.size.width,
            greaterThanOrEqualTo(
              paragraph.getMaxIntrinsicWidth(double.infinity) - 0.5,
            ),
            reason: label,
          );
          await tester.tap(find.text(label));
        }
        expect(taps, 111);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
