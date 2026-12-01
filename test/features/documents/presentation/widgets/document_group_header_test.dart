// The line over a group's card on My documents (D.1; spec 007, T087).
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group_header.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

final List<ComponentLayout> _smallest = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

AppLocalizations _l10n(ComponentLayout layout) =>
    lookupAppLocalizations(layout.locale);

void main() {
  testWidgets('the passport: "Passport" and "1 of 1", as the frame draws it', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) =>
          const DocumentGroupHeader(type: DocumentType.passport, count: 1),
      (layout) {
        final l10n = _l10n(layout);
        expect(find.text(l10n.documentsPassport), findsOneWidget);
        expect(find.text(l10n.documentsGroupCountOf(1, 1)), findsOneWidget);
      },
    );
  });

  testWidgets('the attachments: the plural label and "{n} files"', (
    tester,
  ) async {
    for (final count in [1, 2, 10]) {
      await forEachLayout(
        tester,
        (context) => DocumentGroupHeader(
          type: DocumentType.attachment,
          count: count,
        ),
        (layout) {
          final l10n = _l10n(layout);
          expect(find.text(l10n.documentsAttachmentsGroup), findsOneWidget);
          expect(find.text(l10n.documentsFilesCount(count)), findsOneWidget);
        },
      );
    }
  });

  testWidgets('no counter at zero files, so it never reads "0 files"', (
    tester,
  ) async {
    for (final type in DocumentType.values) {
      await forEachLayout(
        tester,
        (context) => DocumentGroupHeader(type: type, count: 0),
        (layout) {
          expect(find.byType(Text), findsOneWidget);
          expect(find.textContaining('0'), findsNothing);
        },
      );
    }
  });

  testWidgets('the label is announced as a header', (tester) async {
    await forEachLayout(
      tester,
      (context) =>
          const DocumentGroupHeader(type: DocumentType.attachment, count: 3),
      (layout) {
        final handle = tester.ensureSemantics();
        expect(
          tester.getSemantics(
            find.text(_l10n(layout).documentsAttachmentsGroup),
          ),
          matchesSemantics(
            label: _l10n(layout).documentsAttachmentsGroup,
            isHeader: true,
          ),
        );
        handle.dispose();
      },
    );
  });

  testWidgets('PTS: no overflow at 360 x 640 @1.3 in en and ar, with the '
      'longest counter', (tester) async {
    for (final type in DocumentType.values) {
      await forEachLayout(
        tester,
        (context) => DocumentGroupHeader(type: type, count: 10),
        (layout) => expectNoOverflow(tester),
        layouts: _smallest,
      );
    }
  });
}
