// D.8, "Delete this document?" (spec 007, T060) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/delete_document_sheet.dart';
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
  String name = 'high-school-transcript.pdf',
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.smallSize,
  double textScale = ComponentLayout.largeTextScale,
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showDeleteDocumentSheet(context, name: name);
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

/// The sheet's body text: the name, a line break, the explanation.
String _body(AppLocalizations l10n, String name) =>
    '${ltr(name)}\n${l10n.documentsDeleteBody}';

void main() {
  for (final locale in ComponentLayout.locales) {
    group('PTS: ${locale.languageCode} at 360 x 640 @1.3', () {
      testWidgets('title, the name shown left to right, both buttons and the '
          'trash icon', (tester) async {
        final l10n = _l10n(locale);
        await _open(tester, _Result(), locale: locale);
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsDeleteTitle), findsOneWidget);
        expect(
          find.text(_body(l10n, 'high-school-transcript.pdf')),
          findsOneWidget,
        );
        expect(find.text(l10n.documentsDelete), findsOneWidget);
        expect(find.text(l10n.documentsDeleteCancel), findsOneWidget);
        expect(find.byIcon(AppIcons.trash2), findsOneWidget);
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

  testWidgets('the name is the bold part of the body', (tester) async {
    await _open(tester, _Result());
    final text = tester.widget<Text>(
      find.text(_body(_l10n(const Locale('en')), 'high-school-transcript.pdf')),
    );
    final spans = (text.textSpan! as TextSpan).children!.cast<TextSpan>();
    expect(
      spans.where((s) => s.style != null).map((s) => s.text),
      [ltr('high-school-transcript.pdf')],
    );
  });

  testWidgets('Delete returns true', (tester) async {
    final result = _Result();
    await _open(tester, result);
    await tester.tap(find.text(_l10n(const Locale('en')).documentsDelete));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, isTrue);
    expect(find.byType(AppConfirmSheet), findsNothing);
  });

  testWidgets('Cancel returns false', (tester) async {
    final result = _Result();
    await _open(tester, result);
    await tester.tap(
      find.text(_l10n(const Locale('en')).documentsDeleteCancel),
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

  testWidgets('semantics: the title is a header', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final locale in ComponentLayout.locales) {
      final l10n = _l10n(locale);
      await _open(tester, _Result(), locale: locale);
      expect(
        tester.getSemantics(find.text(l10n.documentsDeleteTitle)),
        containsSemantics(isHeader: true),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
    semantics.dispose();
  });

  testWidgets('both buttons are 48 x 48 targets', (tester) async {
    await _open(tester, _Result());
    expectMinTapTarget(tester, find.byType(AppButton));
  });
}
