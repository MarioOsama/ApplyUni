/// Golden tests for the file row (spec 007, T010): stored, uploading and
/// failed, stacked in one list card, EN and AR.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/core/widgets/app_file_row.dart';
import 'package:apply_uni_app/core/widgets/app_list_card.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

/// One card with the three states, as D.1, D.4 and D.5 stack them.
List<Widget> _rows(String language) {
  final l10n = lookupAppLocalizations(Locale(language));
  const passport = 'passport.jpg';
  const transcript = 'high-school-transcript.pdf';
  const letter = 'university-reference-letter.pdf';
  return [
    AppListCard(
      rows: [
        AppFileRow.stored(
          name: passport,
          kind: AppFileKind.image,
          meta: language == 'en'
              ? 'JPG · 8 October 2026'
              : 'JPG · 8 أكتوبر 2026',
          onTap: () {},
          onDelete: () {},
          deleteLabel: l10n.documentsDeleteLabel(passport),
        ),
        AppFileRow.stored(
          name: transcript,
          kind: AppFileKind.pdf,
          meta: language == 'en'
              ? 'PDF · 8 October 2026'
              : 'PDF · 8 أكتوبر 2026',
          onTap: () {},
          // Offline: the trash is drawn dimmed.
          deleteLabel: l10n.documentsDeleteLabel(transcript),
        ),
        AppFileRow.uploading(
          name: letter,
          kind: AppFileKind.pdf,
          progress: 0.62,
          progressLabel:
              '${l10n.documentsUploading} ${l10n.documentsProgress(62)}',
          onCancel: () {},
          cancelLabel: l10n.documentsCancelUploadLabel(letter),
        ),
        AppFileRow.failed(
          name: letter,
          kind: AppFileKind.pdf,
          message: l10n.documentsFailedNetwork,
          progress: 0.45,
          onRetry: () {},
          retryLabel: l10n.documentsRetryLabel(letter),
          retryText: l10n.documentsRetry,
          onDismiss: () {},
          dismissLabel: l10n.documentsCloseFailedLabel(letter),
        ),
      ],
    ),
    // A name with nowhere to break, ellipsised, and a file of no known kind.
    AppListCard(
      rows: [
        AppFileRow.stored(
          name: '${'long-file-name-' * 8}.pdf',
          kind: AppFileKind.unknown,
          meta: 'PDF',
          onTap: () {},
          onDelete: () {},
          deleteLabel: l10n.documentsDeleteLabel(passport),
        ),
      ],
    ),
  ];
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets(
      'file rows golden ($language)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: 520,
          children: _rows(language),
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/file_rows_$language.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
