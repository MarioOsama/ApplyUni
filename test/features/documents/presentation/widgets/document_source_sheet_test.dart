// D.3, "Add your passport" / "Add an attachment" (spec 007, T043) against
// the page test standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/app_picker_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_source_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// What the last opened sheet returned, and whether it has returned.
class _Result {
  bool returned = false;
  PickSource? value;
}

Future<void> _open(
  WidgetTester tester,
  _Result result, {
  DocumentType type = DocumentType.passport,
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.smallSize,
  double textScale = ComponentLayout.largeTextScale,
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showDocumentSourceSheet(context, type: type);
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
      testWidgets('passport: title, limit hint, three sources with their '
          'icons and hints, no Attachment note', (tester) async {
        final l10n = _l10n(locale);
        await _open(tester, _Result(), locale: locale);
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsAddPassportTitle), findsOneWidget);
        expect(find.text(l10n.documentsSourceHint), findsOneWidget);
        expect(
          find.textContaining(l10n.documentsAttachmentNote(10)),
          findsNothing,
        );
        expect(find.textContaining(l10n.documentsSourceCamera), findsOneWidget);
        expect(
          find.textContaining(l10n.documentsSourceCameraPassportHint),
          findsOneWidget,
        );
        expect(find.textContaining(l10n.documentsSourcePhotos), findsWidgets);
        expect(
          find.textContaining(l10n.documentsSourcePhotosHint),
          findsOneWidget,
        );
        expect(find.textContaining(l10n.documentsSourceFile), findsWidgets);
        expect(
          find.textContaining(l10n.documentsSourceFileHint),
          findsOneWidget,
        );
        expect(find.byIcon(AppIcons.camera), findsOneWidget);
        expect(find.byIcon(AppIcons.image), findsOneWidget);
        expect(find.byIcon(AppIcons.folder), findsOneWidget);
        expect(find.byIcon(AppIcons.chevronRight), findsNWidgets(3));
      });

      testWidgets('attachment: its title, the limit hint with the note on a '
          'second line, and the attachment camera hint', (tester) async {
        final l10n = _l10n(locale);
        await _open(
          tester,
          _Result(),
          locale: locale,
          type: DocumentType.attachment,
        );
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsAddAttachmentTitle), findsOneWidget);
        expect(
          find.text(
            '${l10n.documentsSourceHint}\n${l10n.documentsAttachmentNote(10)}',
          ),
          findsOneWidget,
        );
        expect(
          find.textContaining(l10n.documentsSourceCameraAttachmentHint),
          findsOneWidget,
        );
        expect(
          find.textContaining(l10n.documentsSourceCameraPassportHint),
          findsNothing,
        );
      });
    });
  }

  testWidgets('each row returns its source at once', (tester) async {
    final expected = {
      AppIcons.camera: PickSource.camera,
      AppIcons.image: PickSource.photos,
      AppIcons.folder: PickSource.files,
    };
    for (final MapEntry(key: icon, value: source) in expected.entries) {
      final result = _Result();
      await _open(tester, result);
      await tester.tap(find.byIcon(icon));
      await tester.pumpAndSettle();
      expect(result.returned, isTrue);
      expect(result.value, source);
      expect(find.byType(AppPickerSheet<PickSource>), findsNothing);
    }
  });

  testWidgets('dismissing the sheet returns null', (tester) async {
    final result = _Result();
    await _open(tester, result, type: DocumentType.attachment);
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
        tester.getSemantics(find.text(l10n.documentsAddPassportTitle)),
        containsSemantics(isHeader: true),
      );
      expect(find.bySemanticsLabel(l10n.actionClose), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    semantics.dispose();
  });

  testWidgets('every row is a 48 x 48 target', (tester) async {
    await _open(tester, _Result(), type: DocumentType.attachment);
    expectMinTapTarget(tester, find.byType(AppListRow));
  });
}
