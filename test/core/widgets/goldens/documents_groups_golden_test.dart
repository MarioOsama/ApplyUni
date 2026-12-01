/// Golden tests for My documents' groups (spec 007, T093): D.1's Passport
/// group with its "1 of 1" counter and the Attachments group with its
/// "{n} files" counter, stored rows first and the uploads under them. EN
/// and AR at text scale 1.0, and at 1.3 where long text shows first.
///
/// Linux only: font rasterization differs per OS, so baselines made on
/// Windows or macOS never match CI (research R16).
@Tags(['golden'])
library;

import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden_helpers.dart';

// Specimen names only; no real document is ever drawn.
const StoredDocument _passport = StoredDocument(
  id: 1,
  type: DocumentType.passport,
  fileName: 'passport-sample.png',
  kind: FileKind.png,
);

final List<StoredDocument> _attachments = [
  StoredDocument(
    id: 2,
    type: DocumentType.attachment,
    fileName: 'certificate-sample.pdf',
    kind: FileKind.pdf,
    uploadedOn: DateTime(2026, 11, 10),
  ),
  StoredDocument(
    id: 3,
    type: DocumentType.attachment,
    fileName: 'diploma-sample.png',
    kind: FileKind.png,
    uploadedOn: DateTime(2026, 11, 11),
  ),
  StoredDocument(
    id: 4,
    type: DocumentType.attachment,
    // A name with nowhere to break, ellipsised.
    fileName: '${'reference-letter-sample-' * 5}.pdf',
    kind: FileKind.pdf,
    uploadedOn: DateTime(2026, 11, 12),
  ),
];

const UploadJob _uploading = UploadJob(
  id: 10,
  type: DocumentType.attachment,
  fileName: 'transcript-sample.pdf',
  progress: 0.62,
  state: UploadJobUploading(),
);

const UploadJob _limit = UploadJob(
  id: 11,
  type: DocumentType.attachment,
  fileName: 'photo-sample.jpg',
  state: UploadJobFailed(UploadFailure.attachmentLimit),
);

List<Widget> _groups() {
  void ignore(int _) {}
  return [
    // The passport: one file, "1 of 1".
    DocumentGroup(
      type: DocumentType.passport,
      documents: const [_passport],
      onCancelUpload: ignore,
      onRetryUpload: ignore,
      onDismissUpload: ignore,
      onOpen: (_) {},
      onDelete: (_) {},
    ),
    // The attachments: "3 files", an upload under them and the limit
    // reason of a refused one.
    DocumentGroup(
      type: DocumentType.attachment,
      documents: _attachments,
      jobs: const [_uploading, _limit],
      onCancelUpload: ignore,
      onRetryUpload: ignore,
      onDismissUpload: ignore,
      onOpen: (_) {},
      onDelete: (_) {},
    ),
  ];
}

void main() {
  for (final (language, scale, name) in [
    ('en', 1.0, 'documents_groups_en'),
    ('ar', 1.0, 'documents_groups_ar'),
    ('en', 1.3, 'documents_groups_en_1_3'),
    ('ar', 1.3, 'documents_groups_ar_1_3'),
  ]) {
    testWidgets(
      'documents groups golden ($language, text scale $scale)',
      (tester) async {
        await pumpGolden(
          tester,
          locale: Locale(language),
          height: scale > 1 ? 900 : 640,
          textScale: scale,
          children: _groups(),
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/$name.png'),
        );
      },
      skip: goldenSkip,
    );
  }
}
