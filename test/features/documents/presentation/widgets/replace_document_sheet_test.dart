// D.9, "Replace your passport?" (spec 007, T043, T088: the passport only, an
// attachment adds a file and never asks) against the page test standard
// (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/replace_document_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

/// What the last opened sheet returned, and whether it has returned.
class _Result {
  bool returned = false;
  bool? value;
}

Future<void> _open(
  WidgetTester tester,
  _Result result, {
  String name = 'passport.jpg',
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.smallSize,
  double textScale = ComponentLayout.largeTextScale,
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showReplaceDocumentSheet(
          context,
          currentName: name,
        );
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
    group('PTS: ${locale.languageCode} at 360 x 640 @1.3', () {
      testWidgets('passport: title, body naming the file, both buttons and '
          'the passport icon', (tester) async {
        final l10n = _l10n(locale);
        await _open(tester, _Result(), locale: locale);
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsReplacePassportTitle), findsOneWidget);
        expect(
          find.text(l10n.documentsReplacePassportBody(ltr('passport.jpg'))),
          findsOneWidget,
        );
        expect(find.text(l10n.documentsReplace), findsOneWidget);
        expect(find.text(l10n.documentsKeepCurrent), findsOneWidget);
        expect(find.byIcon(AppIcons.idCard), findsOneWidget);
      });

      testWidgets('there is no attachment variant: the sheet is the '
          "passport's, whatever the file", (tester) async {
        final l10n = _l10n(locale);
        await _open(
          tester,
          _Result(),
          locale: locale,
          name: 'high-school-transcript.pdf',
        );
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsReplacePassportTitle), findsOneWidget);
        expect(find.byIcon(AppIcons.paperclip), findsNothing);
        expect(find.byIcon(AppIcons.idCard), findsOneWidget);
      });

      testWidgets('a 120-character file name does not overflow', (
        tester,
      ) async {
        await _open(tester, _Result(), locale: locale, name: _longName);
        expectNoOverflow(tester);
        expect(find.textContaining(_longName), findsOneWidget);
      });
    });
  }

  testWidgets('Replace returns true', (tester) async {
    final result = _Result();
    await _open(tester, result);
    await tester.tap(find.text(_l10n(const Locale('en')).documentsReplace));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, isTrue);
    expect(find.byType(AppConfirmSheet), findsNothing);
  });

  testWidgets('Keep the current one returns false', (tester) async {
    final result = _Result();
    await _open(tester, result);
    await tester.tap(
      find.text(_l10n(const Locale('en')).documentsKeepCurrent),
    );
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, isFalse);
  });

  testWidgets('dismissing the sheet returns null', (tester) async {
    final result = _Result();
    await _open(tester, result);
    await tester.tapAt(const Offset(180, 20));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, isNull);
  });

  testWidgets('semantics: the title is a header and the dimmed page is '
      'named Close, in both languages', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final locale in ComponentLayout.locales) {
      final l10n = _l10n(locale);
      await _open(tester, _Result(), locale: locale);
      expect(
        tester.getSemantics(find.text(l10n.documentsReplacePassportTitle)),
        containsSemantics(isHeader: true),
      );
      expect(find.bySemanticsLabel(l10n.actionClose), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    semantics.dispose();
  });

  testWidgets('both buttons are 48 x 48 targets', (tester) async {
    await _open(tester, _Result());
    expectMinTapTarget(tester, find.byType(AppButton));
  });
}
