import 'package:apply_uni_app/features/contact/presentation/widgets/contact_needs_account_card.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_app.dart';

/// Whether [label] is laid out on a single line.
bool _oneLine(WidgetTester tester, String label) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(label));
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
  )..layout(maxWidth: paragraph.size.width);
  final lines = painter.computeLineMetrics().length;
  painter.dispose();
  return lines == 1;
}

void main() {
  const layouts = <(String, Locale, Size, double)>[
    ('EN 402 × 874', Locale('en'), Size(402, 874), 1.0),
    ('AR 402 × 874', Locale('ar'), Size(402, 874), 1.0),
    ('EN 360 × 640 × 1.3', Locale('en'), Size(360, 640), 1.3),
    ('AR 360 × 640 × 1.3', Locale('ar'), Size(360, 640), 1.3),
  ];

  for (final (name, locale, size, scale) in layouts) {
    testWidgets('$name: no label wraps, and the buttons are side by side '
        'or one under the other, Sign in first', (tester) async {
      var signIns = 0;
      var creates = 0;
      await tester.pumpApp(
        Padding(
          padding: const EdgeInsets.all(20),
          child: ContactNeedsAccountCard(
            onSignIn: () => signIns++,
            onCreateAccount: () => creates++,
          ),
        ),
        locale: locale,
        size: size,
        textScale: scale,
      );
      final l10n = lookupAppLocalizations(locale);

      expect(tester.takeException(), isNull);
      expect(_oneLine(tester, l10n.guestPromptSignIn), isTrue);
      expect(_oneLine(tester, l10n.accountPromptCreateAccount), isTrue);
      final signIn = tester.getRect(find.text(l10n.guestPromptSignIn));
      final create = tester.getRect(
        find.text(l10n.accountPromptCreateAccount),
      );
      // One row, or Sign in above Create an account.
      expect(
        (signIn.center.dy - create.center.dy).abs() < 1 ||
            signIn.center.dy < create.center.dy,
        isTrue,
      );

      await tester.tap(find.text(l10n.guestPromptSignIn));
      await tester.tap(find.text(l10n.accountPromptCreateAccount));
      expect((signIns, creates), (1, 1));
    });
  }

  // The frame draws them side by side, but "Create an account" does not fit
  // on one line in half the card at 402 points, nor at any text scale
  // above 1. They sit side by side only where both labels fit, such as on
  // a very wide window.
  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('${locale.languageCode} wide window: the buttons sit side by '
        'side', (tester) async {
      await tester.pumpApp(
        Padding(
          padding: const EdgeInsets.all(20),
          child: ContactNeedsAccountCard(
            onSignIn: () {},
            onCreateAccount: () {},
          ),
        ),
        locale: locale,
        size: const Size(2000, 874),
      );
      final l10n = lookupAppLocalizations(locale);

      expect(_oneLine(tester, l10n.guestPromptSignIn), isTrue);
      expect(_oneLine(tester, l10n.accountPromptCreateAccount), isTrue);
      final signIn = tester.getRect(find.text(l10n.guestPromptSignIn));
      final create = tester.getRect(find.text(l10n.accountPromptCreateAccount));
      expect((signIn.center.dy - create.center.dy).abs(), lessThan(1));
      expect(signIn.center.dx, isNot(closeTo(create.center.dx, 1)));
    });
  }

  for (final (name, locale, size, scale) in layouts) {
    testWidgets('$name: the buttons are stacked at the full width, Sign in '
        'first', (tester) async {
      await tester.pumpApp(
        Padding(
          padding: const EdgeInsets.all(20),
          child: ContactNeedsAccountCard(
            onSignIn: () {},
            onCreateAccount: () {},
          ),
        ),
        locale: locale,
        size: size,
        textScale: scale,
      );
      final l10n = lookupAppLocalizations(locale);

      final signIn = tester.getRect(find.text(l10n.guestPromptSignIn));
      final create = tester.getRect(find.text(l10n.accountPromptCreateAccount));
      expect(signIn.center.dy, lessThan(create.center.dy));
      expect(signIn.center.dx, closeTo(create.center.dx, 1));
    });
  }
}
