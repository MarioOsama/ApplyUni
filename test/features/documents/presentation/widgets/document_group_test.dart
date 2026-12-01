// One slot of My documents (D.1; spec 007, T034) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

final DateTime _day = DateTime(2026, 10, 8);

StoredDocument _doc({
  String name = 'high-school-transcript.pdf',
  FileKind kind = FileKind.pdf,
  DateTime? uploadedOn,
  DocumentType type = DocumentType.attachment,
  bool noDate = false,
  int? id,
}) => StoredDocument(
  id: id ?? (type == DocumentType.passport ? 1 : 2),
  type: type,
  fileName: name,
  kind: kind,
  uploadedOn: noDate ? null : (uploadedOn ?? _day),
);

final List<ComponentLayout> _smallest = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

String _date(ComponentLayout layout) =>
    layout.locale.languageCode == 'ar' ? '8 أكتوبر 2026' : '8 October 2026';

AppLocalizations _l10n(ComponentLayout layout) =>
    lookupAppLocalizations(layout.locale);

Finder get _trash => find.byIcon(AppIcons.trash2);

Finder get _disabledTrash => find.byWidgetPredicate(
  (widget) =>
      widget is AppBareIconButton &&
      widget.icon == AppIcons.trash2 &&
      widget.onPressed == null,
);

/// A group with the upload callbacks recorded in [calls] as "cancel:1" (the
/// job's id) and so on.
Widget _group({
  required DocumentType type,
  StoredDocument? document,
  UploadJob? job,
  List<UploadJob> jobs = const [],
  ValueChanged<StoredDocument>? onOpen,
  ValueChanged<StoredDocument>? onDelete,
  List<String>? calls,
  bool offline = false,
  List<StoredDocument> documents = const [],
}) => DocumentGroup(
  type: type,
  documents: [?document, ...documents],
  jobs: [?job, ...jobs],
  onOpen: onOpen,
  onDelete: onDelete,
  offline: offline,
  onCancelUpload: (id) => calls?.add('cancel:$id'),
  onRetryUpload: (id) => calls?.add('retry:$id'),
  onDismissUpload: (id) => calls?.add('dismiss:$id'),
);

UploadJob _job(
  UploadJobState state, {
  String name = 'new-transcript.pdf',
  double? progress,
  DocumentType type = DocumentType.attachment,
  int id = 1,
}) => UploadJob(
  id: id,
  type: type,
  fileName: name,
  state: state,
  progress: progress,
);

void main() {
  group('PTS: a 120-character name at 360 x 640 @1.3', () {
    testWidgets('no overflow, in en and ar, with every control', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(name: _longName),
          onOpen: (_) {},
          onDelete: (_) {},
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(find.text(ltr(_longName)), findsOneWidget);
          expect(_trash, findsOneWidget);
        },
        layouts: _smallest,
      );
    });

    testWidgets('no overflow with the trash disabled and no handlers', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          document: _doc(name: _longName, kind: FileKind.jpg),
          onDelete: (_) {},
          offline: true,
        ),
        (layout) => expectNoOverflow(tester),
        layouts: _smallest,
      );
    });

    testWidgets('the row and the trash take 48 x 48', (tester) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(),
          onOpen: (_) {},
          onDelete: (_) {},
        ),
        (layout) {
          expectMinTapTarget(tester, find.byType(AppBareIconButton));
          expectMinTapTarget(tester, find.byType(AppFileRow));
        },
        layouts: _smallest,
      );
    });
  });

  group('the group', () {
    testWidgets('is labelled by its type, as a header', (tester) async {
      for (final (type, label) in [
        (DocumentType.passport, (AppLocalizations l) => l.documentsPassport),
        (
          DocumentType.attachment,
          // The group says "Attachments"; "Attachment" is the type's name.
          (AppLocalizations l) => l.documentsAttachmentsGroup,
        ),
      ]) {
        await forEachLayout(
          tester,
          (context) => _group(
            type: type,
            document: _doc(type: type),
            onOpen: (_) {},
          ),
          (layout) {
            expect(find.text(label(_l10n(layout))), findsOneWidget);
            // The counter is on the header, never a size on the row.
            expect(find.textContaining('MB'), findsNothing);
            expect(find.byType(AppFileRow), findsOneWidget);
          },
        );
      }
    });

    testWidgets('shows the name, kind icon and "{kind} · {date}"', (
      tester,
    ) async {
      for (final (kind, icon, label) in [
        (FileKind.pdf, AppIcons.fileText, 'PDF'),
        (FileKind.jpg, AppIcons.image, 'JPG'),
        (FileKind.png, AppIcons.image, 'PNG'),
      ]) {
        await forEachLayout(
          tester,
          (context) => _group(
            type: DocumentType.attachment,
            document: _doc(name: 'file.${label.toLowerCase()}', kind: kind),
            onOpen: (_) {},
          ),
          (layout) {
            expect(
              find.text(ltr('file.${label.toLowerCase()}')),
              findsOneWidget,
            );
            expect(
              find.text(
                _l10n(layout).documentsRowMeta(ltr(label), _date(layout)),
              ),
              findsOneWidget,
            );
            expect(find.byIcon(icon), findsOneWidget);
          },
        );
      }
    });

    testWidgets('an unknown kind: the generic icon and the date only', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(name: 'scan', kind: FileKind.unknown),
        ),
        (layout) {
          expect(find.byIcon(AppIcons.file), findsOneWidget);
          expect(find.text(_date(layout)), findsOneWidget);
          expect(find.textContaining('·'), findsNothing);
        },
      );
    });

    testWidgets('no date: the kind only', (tester) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          document: _doc(name: 'p.jpg', kind: FileKind.jpg, noDate: true),
        ),
        (layout) {
          expect(find.text(ltr('JPG')), findsOneWidget);
          expect(find.textContaining('·'), findsNothing);
        },
      );
    });

    testWidgets('neither: no meta line', (tester) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          document: _doc(name: 'scan', kind: FileKind.unknown, noDate: true),
        ),
        (layout) {
          // The label, its counter, the name, and nothing else.
          final texts = tester
              .widgetList<Text>(find.byType(Text))
              .map((text) => text.data)
              .toList();
          expect(texts, [
            _l10n(layout).documentsPassport,
            _l10n(layout).documentsGroupCountOf(1, 1),
            ltr('scan'),
          ]);
        },
      );
    });
  });

  group('the callbacks', () {
    testWidgets('trash is absent when onDelete is null', (tester) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(),
          onOpen: (_) {},
        ),
        (layout) {
          expect(_trash, findsNothing);
          expect(find.byType(AppBareIconButton), findsNothing);
        },
      );
    });

    testWidgets('trash is absent when onDelete is null, even offline', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(),
          offline: true,
        ),
        (layout) => expect(_trash, findsNothing),
      );
    });

    testWidgets('trash is drawn disabled offline, and takes no taps', (
      tester,
    ) async {
      final deleted = <StoredDocument>[];
      final opened = <StoredDocument>[];
      final document = _doc();
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: document,
          onOpen: opened.add,
          onDelete: deleted.add,
          offline: true,
        ),
        (layout) async {
          expect(_disabledTrash, findsOneWidget);
          await tester.tap(_trash);
          await tester.pump();
          expect(deleted, isEmpty);
          // The dimmed trash swallows the tap: no preview opens either.
          expect(opened, isEmpty);
          // The row itself still opens offline.
          await tester.tap(find.byType(AppFileRow));
          expect(opened, [document]);
          opened.clear();
        },
      );
    });

    testWidgets('trash calls onDelete with the file', (tester) async {
      final deleted = <StoredDocument>[];
      final passport = _doc(type: DocumentType.passport);
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          document: passport,
          onOpen: (_) {},
          onDelete: deleted.add,
        ),
        (layout) async {
          expect(_disabledTrash, findsNothing);
          await tester.tap(_trash);
          expect(deleted, [passport]);
          deleted.clear();
        },
      );
    });

    testWidgets('several attachments: one row and one trash each, and the '
        'trash of the second deletes the second', (tester) async {
      final deleted = <StoredDocument>[];
      final first = _doc(name: 'first.pdf', id: 11);
      final second = _doc(name: 'second.pdf', id: 12);
      await pumpComponent(
        tester,
        (context) => DocumentGroup(
          type: DocumentType.attachment,
          documents: [first, second],
          onOpen: (_) {},
          onDelete: deleted.add,
          onCancelUpload: (_) {},
          onRetryUpload: (_) {},
          onDismissUpload: (_) {},
        ),
      );

      expect(_trash, findsNWidgets(2));
      await tester.tap(_trash.last);
      expect(deleted, [second]);
    });

    testWidgets('a tap on the row calls onOpen with that file', (tester) async {
      final opened = <StoredDocument>[];
      final passport = _doc(type: DocumentType.passport);
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          document: passport,
          onOpen: opened.add,
          onDelete: (_) {},
        ),
        (layout) async {
          await tester.tap(find.text(ltr('high-school-transcript.pdf')));
          expect(opened, [passport]);
          opened.clear();
        },
      );
    });

    testWidgets('several attachments: a tap opens the file tapped', (
      tester,
    ) async {
      final opened = <StoredDocument>[];
      final files = [
        _doc(name: 'first.pdf', id: 11),
        _doc(name: 'second.pdf', id: 12),
        _doc(name: 'third.pdf', id: 13),
      ];
      await pumpComponent(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          documents: files,
          onOpen: opened.add,
        ),
      );
      await tester.tap(find.text(ltr('second.pdf')));
      await tester.tap(find.text(ltr('third.pdf')));
      expect(opened, [files[1], files[2]]);
    });

    testWidgets('with no onOpen the row is not tappable', (tester) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          document: _doc(type: DocumentType.passport),
          onDelete: (_) {},
        ),
        (layout) {
          final row = tester.widget<AppFileRow>(find.byType(AppFileRow));
          expect(row.onTap, isNull);
          expect(row.semanticLabel, isNull);
        },
      );
    });
  });

  group('the header', () {
    testWidgets('the passport counts "1 of 1", the attachments "{n} files"', (
      tester,
    ) async {
      for (final (type, count) in [
        (DocumentType.passport, 1),
        (DocumentType.attachment, 1),
        (DocumentType.attachment, 2),
        (DocumentType.attachment, 10),
      ]) {
        await forEachLayout(
          tester,
          // Ten rows are taller than the small screen: the page scrolls.
          (context) => SingleChildScrollView(
            child: _group(
              type: type,
              documents: [
                for (var i = 0; i < count; i++)
                  _doc(type: type, name: 'file-$i.pdf', id: 100 + i),
              ],
            ),
          ),
          (layout) {
            final l10n = _l10n(layout);
            expect(
              find.text(switch (type) {
                DocumentType.passport => l10n.documentsGroupCountOf(1, 1),
                DocumentType.attachment => l10n.documentsFilesCount(count),
              }),
              findsOneWidget,
              reason: '$type $count ${layout.locale}',
            );
            expect(find.byType(AppFileRow), findsNWidgets(count));
          },
        );
      }
    });

    testWidgets('the English counters read as the frame draws them', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          document: _doc(type: DocumentType.passport),
        ),
      );
      expect(find.text('1 of 1'), findsOneWidget);
      await pumpComponent(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          documents: [_doc(id: 3), _doc(id: 4)],
        ),
      );
      expect(find.text('2 files'), findsOneWidget);
      expect(find.text('Attachments'), findsOneWidget);
      await pumpComponent(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(id: 3),
        ),
      );
      expect(find.text('1 file'), findsOneWidget);
    });

    testWidgets('no counter while the group holds only an upload', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          job: _job(const UploadJobUploading(), progress: 0.4),
        ),
        (layout) {
          expect(
            find.textContaining(RegExp(r'\d+ (of|files?)')),
            findsNothing,
          );
          expect(find.text(_l10n(layout).documentsAttachmentsGroup), findsOne);
        },
        animated: true,
      );
    });

    testWidgets('PTS: ten files and uploads fit at 360 x 640 @1.3, the '
        'header too, with 120-character names', (tester) async {
      await forEachLayout(
        tester,
        (context) => SingleChildScrollView(
          child: _group(
            type: DocumentType.attachment,
            documents: [
              for (var i = 0; i < 10; i++)
                _doc(name: '${'y' * 100}-$i.pdf', id: 200 + i),
            ],
            jobs: [_job(const UploadJobUploading(), name: _longName, id: 3)],
            onOpen: (_) {},
            onDelete: (_) {},
          ),
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(find.text(_l10n(layout).documentsFilesCount(10)), findsOne);
        },
        layouts: _smallest,
        animated: true,
      );
    });
  });

  group('semantics', () {
    testWidgets(
      'the row is announced "Open {name}", the trash "Delete {name}"',
      (
        tester,
      ) async {
        await forEachLayout(
          tester,
          (context) => _group(
            type: DocumentType.attachment,
            document: _doc(name: 'transcript.pdf'),
            onOpen: (_) {},
            onDelete: (_) {},
          ),
          (layout) {
            final l10n = _l10n(layout);
            expect(
              find.bySemanticsLabel(
                RegExp(l10n.documentsOpenLabel('transcript.pdf')),
              ),
              findsOneWidget,
            );
            expect(
              find.bySemanticsLabel(
                l10n.documentsDeleteLabel('transcript.pdf'),
              ),
              findsOneWidget,
            );
          },
        );
      },
    );

    testWidgets('a plain row has no "Open" announcement', (tester) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(name: 'transcript.pdf'),
        ),
        (layout) => expect(
          find.bySemanticsLabel(
            RegExp(_l10n(layout).documentsOpenLabel('transcript.pdf')),
          ),
          findsNothing,
        ),
      );
    });
  });

  group('uploads', () {
    testWidgets('a first upload: only its row, in place of a stored row', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          job: _job(const UploadJobUploading(), progress: 0.62),
          onOpen: (_) {},
          onDelete: (_) {},
        ),
        (layout) {
          final l10n = _l10n(layout);
          expectNoOverflow(tester);
          expect(find.byType(UploadRow), findsOneWidget);
          expect(find.text(l10n.documentsAttachmentsGroup), findsOneWidget);
          expect(find.text(ltr('new-transcript.pdf')), findsOneWidget);
          expect(
            find.text(
              '${l10n.documentsUploading} ${ltr(l10n.documentsProgress(62))}',
            ),
            findsOneWidget,
          );
          // No stored row: no trash, and the row isn't a stored one.
          expect(_trash, findsNothing);
          final row = tester.widget<AppFileRow>(find.byType(AppFileRow));
          expect(row.onTap, isNull);
        },
        animated: true,
      );
    });

    testWidgets('a replacement: the stored row stays, the upload row comes '
        'under it in the same card', (tester) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(),
          job: _job(const UploadJobUploading()),
          onOpen: (_) {},
          onDelete: (_) {},
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(find.byType(AppListCard), findsOneWidget);
          expect(find.byType(AppFileRow), findsNWidgets(2));
          expect(find.text(ltr('high-school-transcript.pdf')), findsOneWidget);
          expect(find.text(ltr('new-transcript.pdf')), findsOneWidget);
          expect(_trash, findsOneWidget);
          final stored = tester.getTopLeft(
            find.text(ltr('high-school-transcript.pdf')),
          );
          final uploading = tester.getTopLeft(
            find.text(ltr('new-transcript.pdf')),
          );
          expect(uploading.dy, greaterThan(stored.dy));
        },
        animated: true,
      );
    });

    testWidgets('a failed upload: the reason, Retry and the close button '
        'call back with the job id', (tester) async {
      final calls = <String>[];
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.passport,
          job: _job(
            const UploadJobFailed(UploadFailure.network),
            type: DocumentType.passport,
            name: 'new-passport.jpg',
          ),
          calls: calls,
        ),
        (layout) async {
          final l10n = _l10n(layout);
          expect(find.text(l10n.documentsFailedNetwork), findsOneWidget);
          await tester.tap(find.text(l10n.documentsRetry));
          await tester.tap(find.byIcon(AppIcons.x));
          expect(calls, ['retry:1', 'dismiss:1']);
          calls.clear();
        },
      );
    });

    testWidgets('an upload under way: its close button cancels', (
      tester,
    ) async {
      final calls = <String>[];
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          job: _job(const UploadJobUploading()),
          calls: calls,
        ),
        (layout) async {
          await tester.tap(find.byIcon(AppIcons.x));
          expect(calls, ['cancel:1']);
          calls.clear();
        },
        animated: true,
      );
    });

    testWidgets('several attachment uploads: a row each, after the stored '
        'files, and each button calls back with its own job id', (
      tester,
    ) async {
      final calls = <String>[];
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(),
          jobs: [
            _job(const UploadJobUploading(), id: 4, name: 'a.pdf'),
            _job(
              const UploadJobFailed(UploadFailure.network),
              id: 5,
              name: 'b.pdf',
            ),
            _job(const UploadJobUploading(), id: 6, name: 'c.pdf'),
          ],
          calls: calls,
        ),
        (layout) async {
          expectNoOverflow(tester);
          expect(find.byType(UploadRow), findsNWidgets(3));
          expect(find.byType(AppFileRow), findsNWidgets(4));
          final stored = tester.getTopLeft(
            find.text(ltr('high-school-transcript.pdf')),
          );
          final first = tester.getTopLeft(find.text(ltr('a.pdf')));
          final last = tester.getTopLeft(find.text(ltr('c.pdf')));
          expect(first.dy, greaterThan(stored.dy));
          expect(last.dy, greaterThan(first.dy));

          await tester.tap(find.text(_l10n(layout).documentsRetry));
          await tester.tap(find.byIcon(AppIcons.x).at(2));
          expect(calls, ['retry:5', 'cancel:6']);
          calls.clear();
        },
        animated: true,
      );
    });

    testWidgets('a cancelled job draws no row, only the stored one', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _group(
          type: DocumentType.attachment,
          document: _doc(),
          job: _job(const UploadJobCancelled()),
        ),
        (layout) {
          expect(find.byType(AppFileRow), findsOneWidget);
          expect(find.text(ltr('new-transcript.pdf')), findsNothing);
        },
      );
    });

    testWidgets('PTS: a 120-character upload name, first and replacing, '
        'fits at 360 x 640 @1.3', (tester) async {
      for (final document in <StoredDocument?>[null, _doc(name: _longName)]) {
        await forEachLayout(
          tester,
          (context) => _group(
            type: DocumentType.attachment,
            document: document,
            job: _job(
              const UploadJobFailed(UploadFailure.server),
              name: _longName,
            ),
            onOpen: (_) {},
            onDelete: (_) {},
          ),
          (layout) => expectNoOverflow(tester),
          layouts: _smallest,
        );
      }
    });
  });
}
