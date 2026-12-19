/// Golden tests for D.2, "What are you uploading?" with the Attachment row
/// disabled at the limit (spec 007, T093): the note under the row says why.
/// EN and AR at text scale 1.0, and at 1.3 where long text shows first.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_type_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/component_harness.dart';
import 'golden_helpers.dart';

void main() {
  for (final (language, scale, name) in [
    ('en', 1.0, 'documents_type_sheet_limit_en'),
    ('ar', 1.0, 'documents_type_sheet_limit_ar'),
    ('en', 1.3, 'documents_type_sheet_limit_en_1_3'),
    ('ar', 1.3, 'documents_type_sheet_limit_ar_1_3'),
  ]) {
    testWidgets(
      'type sheet at the attachment limit golden ($language, text scale '
      '$scale)',
      (tester) async {
        await pumpComponent(
          tester,
          (context) => TextButton(
            onPressed: () => showDocumentTypeSheet(
              context,
              disabled: const {DocumentType.attachment},
            ),
            child: const Text('open'),
          ),
          locale: Locale(language),
          // Short, so the sheet's surface has little room above its content.
          size: Size(402, scale > 1 ? 440 : 340),
          textScale: scale,
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        await expectLater(
          // The sheet's own surface, not the screen the modal fills.
          find
              .descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(Material),
              )
              .first,
          matchesGoldenFile('goldens/$name.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
