// D.2, "What are you uploading?" (spec 007, T043) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_type_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// What the last opened sheet returned, and whether it has returned.
class _Result {
  bool returned = false;
  DocumentType? value;
}

Future<void> _open(
  WidgetTester tester,
  _Result result, {
  Set<DocumentType> disabled = const {},
  int maxAttachments = 10,
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.smallSize,
  double textScale = ComponentLayout.largeTextScale,
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showDocumentTypeSheet(
          context,
          disabled: disabled,
          maxAttachments: maxAttachments,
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
      testWidgets('shows the title, both types with icon, hint and chevron, '
          'and nothing overflows', (tester) async {
        final l10n = _l10n(locale);
        await _open(tester, _Result(), locale: locale);
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsPickTypeTitle), findsOneWidget);
        expect(find.textContaining(l10n.documentsPassport), findsWidgets);
        expect(find.textContaining(l10n.documentsPassportHint), findsOneWidget);
        expect(
          find.textContaining(l10n.documentsAttachmentHint),
          findsOneWidget,
        );
        expect(find.byIcon(AppIcons.idCard), findsOneWidget);
        expect(find.byIcon(AppIcons.paperclip), findsOneWidget);
        expect(find.byIcon(AppIcons.chevronRight), findsNWidgets(2));
        // Nothing is selected: no check.
        expect(find.byIcon(AppIcons.check), findsNothing);
        expect(find.textContaining(l10n.documentsUploading), findsNothing);
      });

      testWidgets('a type that is uploading is disabled and says why; the '
          'other still works', (tester) async {
        final l10n = _l10n(locale);
        final result = _Result();
        await _open(
          tester,
          result,
          locale: locale,
          disabled: {DocumentType.passport},
        );
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsUploading), findsOneWidget);
        expect(find.textContaining(l10n.documentsPassportHint), findsNothing);
        // Tapping the disabled row does nothing: the sheet stays open.
        await tester.tap(find.byIcon(AppIcons.idCard));
        await tester.pumpAndSettle();
        expect(result.returned, isFalse);
        expect(find.byType(AppPickerSheet<DocumentType>), findsOneWidget);
        await tester.tap(find.byIcon(AppIcons.paperclip));
        await tester.pumpAndSettle();
        expect(result.value, DocumentType.attachment);
      });

      testWidgets('at the limit the Attachment row is disabled and names '
          'the limit; the passport still works', (tester) async {
        final l10n = _l10n(locale);
        final result = _Result();
        await _open(
          tester,
          result,
          locale: locale,
          disabled: {DocumentType.attachment},
        );
        expectNoOverflow(tester);
        expect(
          find.text(l10n.documentsAttachmentLimitNote(10)),
          findsOneWidget,
        );
        // The note replaces the hint, and "Uploading…" belongs to the
        // passport only.
        expect(find.text(l10n.documentsAttachmentHint), findsNothing);
        expect(find.text(l10n.documentsUploading), findsNothing);
        expect(find.text(l10n.documentsPassportHint), findsOneWidget);
        await tester.tap(find.byIcon(AppIcons.paperclip));
        await tester.pumpAndSettle();
        expect(result.returned, isFalse);
        expect(find.byType(AppPickerSheet<DocumentType>), findsOneWidget);
        await tester.tap(find.byIcon(AppIcons.idCard));
        await tester.pumpAndSettle();
        expect(result.value, DocumentType.passport);
      });

      testWidgets("the limit note carries the server's maximum", (
        tester,
      ) async {
        final l10n = _l10n(locale);
        await _open(
          tester,
          _Result(),
          locale: locale,
          disabled: {DocumentType.attachment},
          maxAttachments: 5,
        );
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsAttachmentLimitNote(5)), findsOneWidget);
        expect(find.text(l10n.documentsAttachmentLimitNote(10)), findsNothing);
      });
    });
  }

  testWidgets('English reads as the design note: "You can keep up to 10 '
      'attachments. Delete one to add another."', (tester) async {
    await _open(tester, _Result(), disabled: {DocumentType.attachment});
    expect(
      find.text(
        'You can keep up to 10 attachments. Delete one to add another.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('tapping a row returns its type at once', (tester) async {
    final result = _Result();
    await _open(tester, result);
    await tester.tap(find.byIcon(AppIcons.idCard));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, DocumentType.passport);
    expect(find.byType(AppPickerSheet<DocumentType>), findsNothing);
  });

  testWidgets('both types uploading: nothing can be picked', (tester) async {
    final result = _Result();
    await _open(tester, result, disabled: DocumentType.values.toSet());
    // The passport is uploading; the attachment is at its limit.
    expect(
      find.text(_l10n(const Locale('en')).documentsUploading),
      findsOneWidget,
    );
    expect(
      find.text(_l10n(const Locale('en')).documentsAttachmentLimitNote(10)),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(AppIcons.idCard));
    await tester.tap(find.byIcon(AppIcons.paperclip));
    await tester.pumpAndSettle();
    expect(result.returned, isFalse);
  });

  testWidgets('dismissing the sheet returns null', (tester) async {
    final result = _Result();
    await _open(tester, result);
    // A tap on the dimmed page, above the sheet.
    await tester.tapAt(const Offset(180, 20));
    await tester.pumpAndSettle();
    expect(result.returned, isTrue);
    expect(result.value, isNull);
    expect(find.byType(AppPickerSheet<DocumentType>), findsNothing);
  });

  testWidgets('semantics: the title is a header, the dimmed page is named '
      'Close, a disabled row is announced disabled', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final locale in ComponentLayout.locales) {
      final l10n = _l10n(locale);
      await _open(
        tester,
        _Result(),
        locale: locale,
        disabled: {DocumentType.attachment},
      );
      expect(
        tester.getSemantics(find.text(l10n.documentsPickTypeTitle)),
        containsSemantics(isHeader: true),
      );
      expect(find.bySemanticsLabel(l10n.actionClose), findsWidgets);
      // The disabled row is named by its text and why it is disabled.
      final disabled = find.bySemanticsLabel(
        RegExp(
          '${RegExp.escape(l10n.documentsAttachment)}\n'
          '${RegExp.escape(l10n.documentsAttachmentLimitNote(10))}',
        ),
      );
      expect(disabled, findsOneWidget);
      expect(
        tester.getSemantics(disabled),
        containsSemantics(hasEnabledState: true, isEnabled: false),
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
    semantics.dispose();
  });

  testWidgets('every row is a 48 x 48 target', (tester) async {
    await _open(tester, _Result());
    expectMinTapTarget(tester, find.byType(AppListRow));
  });
}
