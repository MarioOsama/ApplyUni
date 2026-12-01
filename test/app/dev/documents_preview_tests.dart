import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_bytes.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kit.dart';
import 'package:apply_uni_app/app/dev/documents_preview_page.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/documents_needed_notice.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/profile_sign_out_page.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/document_preview_page.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_bar.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_footer.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_loading.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_skeleton.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/file_rejected_banner.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/image_preview_view.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_page_pill.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_preview_view.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dev_app_harness.dart';
import 'preview_test_helpers.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const Key _fakePdfKey = ValueKey('fake-pdf-viewer');

// The PDF viewer of these tests: pdfx needs a platform renderer. Like the
// real one, it reports the first page and the page count once it is up.
Widget _fakePdf({
  required Uint8List bytes,
  required void Function(int page, int pages) onPageChanged,
  required VoidCallback onUnreadable,
}) => _FakePdf(onPageChanged: onPageChanged);

class _FakePdf extends StatefulWidget {
  const _FakePdf({required this.onPageChanged});

  final void Function(int page, int pages) onPageChanged;

  @override
  State<_FakePdf> createState() => _FakePdfState();
}

class _FakePdfState extends State<_FakePdf> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onPageChanged(1, 2);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand(key: _fakePdfKey);
}

// The preview cubit of the page on screen.
DocumentPreviewState _previewState(WidgetTester tester) => tester
    .element(find.byType(DocumentPreviewPage))
    .read<DocumentPreviewCubit>()
    .state;

/// The dev-only My documents previews of spec 007 (T066): every entry opens
/// its real screen in its state, in English and Arabic, without an
/// exception or an overflow, on in-memory stubs. Nothing in the service
/// locator serves them here, so a screen reaching for it would throw, and
/// the app's own `AuthBloc` must stay as it was.
void documentsPreviewTests(DevAppHarness harness) {
  group('documents', () {
    setUp(() => DocumentsPreviewKit.pdfBuilder = _fakePdf);
    tearDown(() => DocumentsPreviewKit.pdfBuilder = pdfxPreviewBuilder);

    // The page each entry opens, and what shows it reached its state.
    final expected = <String, (Type, Finder Function(AppLocalizations))>{
      'D.1 My documents': (DocumentsPage, (_) => find.byType(DocumentGroup)),
      'D.1 Three attachments': (
        DocumentsPage,
        (l) => find.text(l.documentsFilesCount(3)),
      ),
      'D.1 Ten attachments': (
        DocumentsPage,
        (l) => find.text(l.documentsFilesCount(10)),
      ),
      'D.1 Long file names': (
        DocumentsPage,
        (_) => find.byType(DocumentGroup),
      ),
      'D.1 Only a passport': (
        DocumentsPage,
        (_) => find.byType(DocumentGroup),
      ),
      'D.1 Only an attachment': (
        DocumentsPage,
        (_) => find.byType(DocumentGroup),
      ),
      'D.1 Only attachments': (
        DocumentsPage,
        (l) => find.text(l.documentsFilesCount(3)),
      ),
      'D.1 Phone offline, trash disabled': (
        DocumentsPage,
        (_) => find.byType(OfflineBanner),
      ),
      'D.1 Deleting, trash disabled': (
        DocumentsPage,
        (_) => find.byType(DocumentGroup),
      ),
      'D.1 Replacement uploading, trash disabled': (
        DocumentsPage,
        (_) => find.byType(UploadRow),
      ),
      'D.4 Upload in progress': (DocumentsPage, (_) => find.byType(UploadRow)),
      'D.4 Attachments uploading next to listed files': (
        DocumentsPage,
        (_) => find.byType(UploadRow),
      ),
      'D.4 Preparing the file': (DocumentsPage, (_) => find.byType(UploadRow)),
      'D.5 Upload failed, no connection and timeout': (
        DocumentsPage,
        (l) => find.text(l.documentsFailedTimeout),
      ),
      'D.5 Upload failed, too large and server error': (
        DocumentsPage,
        (l) => find.text(l.documentsFailedTooLarge),
      ),
      'D.5 Upload failed, attachment limit': (
        DocumentsPage,
        (l) => find.text(l.documentsFailedAttachmentLimit(10)),
      ),
      'D.10 My documents empty': (
        DocumentsPage,
        (l) => find.text(l.documentsEmptyTitle),
      ),
      'D.11 My documents loading': (
        DocumentsPage,
        (_) => find.byType(DocumentsSkeleton),
      ),
      'D.12 My documents error': (
        DocumentsPage,
        (l) => find.text(l.documentsErrorTitle),
      ),
      'D.13 My documents offline': (
        DocumentsPage,
        (l) => find.text(l.documentsOfflineTitle),
      ),
      'D.14 Profile row, one attachment': (
        ProfileSignOutPage,
        (l) => find.text(l.documentsSummaryPassportAttachments(1)),
      ),
      'D.14 Profile row, three attachments': (
        ProfileSignOutPage,
        (l) => find.text(l.documentsSummaryPassportAttachments(3)),
      ),
      'D.14 Profile row, nothing uploaded': (
        ProfileSignOutPage,
        (l) => find.text(l.documentsSummaryNone),
      ),
      'D.14 Profile row, no passport': (
        ProfileSignOutPage,
        (l) => find.text(l.documentsSummaryNoPassport),
      ),
      'D.14 Profile row, no attachment': (
        ProfileSignOutPage,
        (l) => find.text(l.documentsSummaryNoAttachment),
      ),
      'D.2 Choose a type': (
        DocumentsPage,
        (l) => find.text(l.documentsPickTypeTitle),
      ),
      'D.2 Choose a type, passport Uploading…': (
        DocumentsPage,
        // Exact: the row behind says "Uploading… 62%".
        (l) => find.text(l.documentsUploading),
      ),
      'D.2 Choose a type, attachment limit': (
        DocumentsPage,
        (l) => find.text(l.documentsAttachmentLimitNote(10)),
      ),
      'D.3 Choose a source, passport': (
        DocumentsPage,
        (l) => find.text(l.documentsAddPassportTitle),
      ),
      'D.3 Choose a source, attachment': (
        DocumentsPage,
        (l) => find.text(l.documentsAddAttachmentTitle),
      ),
      'D.6 File rejected, not supported': (
        DocumentsPage,
        (_) => find.byType(FileRejectedBanner),
      ),
      'D.6 File rejected, too big': (
        DocumentsPage,
        (_) => find.byType(FileRejectedBanner),
      ),
      'D.6 File rejected, could not be read': (
        DocumentsPage,
        (_) => find.byType(FileRejectedBanner),
      ),
      'D.7 Camera access is off': (
        DocumentsPage,
        (l) => find.text(l.documentsCameraOffTitle),
      ),
      'D.7 Photos access is off': (
        DocumentsPage,
        (l) => find.text(l.documentsPhotosOffTitle),
      ),
      'D.8 Delete confirmation': (
        DocumentsPage,
        (_) => find.byType(DocumentGroup),
      ),
      'D.8 Delete fails': (DocumentsPage, (_) => find.byType(DocumentGroup)),
      'D.9 Replace your passport?': (
        DocumentsPage,
        (l) => find.text(l.documentsReplacePassportTitle),
      ),
      'D.15 Preview, image': (
        DocumentPreviewPage,
        (_) => find.byType(ImagePreviewView),
      ),
      'D.15 Preview, trash disabled while deleting': (
        DocumentPreviewPage,
        (_) => find.byType(ImagePreviewView),
      ),
      'D.15 Preview, replacement uploading': (
        DocumentPreviewPage,
        (_) => find.byType(ImagePreviewView),
      ),
      'D.15 Preview, an attachment among several': (
        DocumentPreviewPage,
        (_) => find.byType(ImagePreviewView),
      ),
      'D.16 Preview, PDF': (
        DocumentPreviewPage,
        (_) => find.byKey(_fakePdfKey),
      ),
      'D.17 Preview, opening': (
        DocumentPreviewPage,
        (_) => find.byType(DocumentPreviewLoading),
      ),
      'D.18 Preview, cannot open': (
        DocumentPreviewPage,
        (l) => find.text(l.documentsPreviewErrorTitle),
      ),
      'D.18 Preview, a file the app cannot show': (
        DocumentPreviewPage,
        (l) => find.text(l.documentsPreviewCannotShowTitle),
      ),
      'D.19 Preview, offline': (
        DocumentPreviewPage,
        (l) => find.text(l.documentsPreviewOfflineTitle),
      ),
    };

    Future<void> open(
      WidgetTester tester,
      AppLanguage language, {
      double textScale = 1,
    }) => openPreviewPage(
      tester,
      harness,
      const DocumentsPreviewPage(),
      type: DocumentsPreviewPage,
      language: language,
      textScale: textScale,
    );

    DocumentsPreviewEntry entryOf(String title) =>
        DocumentsPreviewEntry.all.firstWhere((e) => e.title == title);

    Future<void> openEntry(WidgetTester tester, String title) =>
        openPreviewEntry(tester, title, animates: entryOf(title).animates);

    testWidgets('Dev tools links to it', (tester) async {
      final router = await harness.pump(tester);
      router.go('/dev');
      await tester.pumpAndSettle();
      final row = previewRow('My documents screens');
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(DocumentsPreviewPage), findsOneWidget);
      expect(locationOf(router), '/dev/documents');
    });

    test("the student's own documents are not in the service locator", () {
      expect(sl.isRegistered<DocumentsRepository>(), isFalse);
      expect(sl.isRegistered<DocumentUploads>(), isFalse);
    });

    test('every frame is covered, every entry is checked, titles are '
        'unique', () {
      expect(expected.keys.toSet(), {
        for (final e in DocumentsPreviewEntry.all) e.title,
      });
      final titles = [for (final e in DocumentsPreviewEntry.all) e.title];
      expect(titles.toSet(), hasLength(titles.length));
      for (var n = 1; n <= 19; n++) {
        expect(
          titles.any((title) => title.startsWith('D.$n ')),
          isTrue,
          reason: 'D.$n',
        );
      }
    });

    test('the sample PDF is a PDF whose offsets point at its objects', () {
      final text = String.fromCharCodes(DocumentsPreviewBytes.pdf());
      expect(text, startsWith('%PDF-1.4'));
      final xref = int.parse(
        RegExp(r'startxref\n(\d+)').firstMatch(text)!.group(1)!,
      );
      expect(text.substring(xref), startsWith('xref'));
      final offsets = RegExp(
        r'(\d{10}) 00000 n',
      ).allMatches(text).map((m) => int.parse(m.group(1)!)).toList();
      expect(offsets, hasLength(7));
      for (var i = 0; i < offsets.length; i++) {
        expect(text.substring(offsets[i]), startsWith('${i + 1} 0 obj'));
      }
    });

    testWidgets('the sample PNG decodes', (tester) async {
      await tester.runAsync(() async {
        final codec = await ui.instantiateImageCodec(
          DocumentsPreviewBytes.png(),
        );
        final frame = await codec.getNextFrame();
        expect(frame.image.width, 320);
        expect(frame.image.height, 200);
        frame.image.dispose();
        codec.dispose();
      });
    });

    for (final language in AppLanguage.values) {
      for (final MapEntry(key: title, value: (page, marker))
          in expected.entries) {
        testWidgets('${language.name}: $title opens in its state, and back '
            'returns here', (tester) async {
          await open(tester, language);
          await openEntry(tester, title);

          expect(find.byType(page), findsWidgets);
          expect(
            marker(lookupAppLocalizations(Locale(language.name))),
            findsWidgets,
            reason: title,
          );
          expect(tester.takeException(), isNull);

          // A sheet closes first.
          for (var back = 0; back < 3; back++) {
            if (find.byType(DocumentsPreviewPage).evaluate().isNotEmpty) {
              break;
            }
            await systemBack(tester);
            await settlePreview(tester, animates: false);
          }
          expect(find.byType(DocumentsPreviewPage), findsOneWidget);
          expect(tester.takeException(), isNull);
          expect(
            appAuthOf(tester, DocumentsPreviewPage),
            const AuthState.unauthenticated(),
          );
        });
      }
    }

    testWidgets('every entry fits at text scale 1.3 in Arabic', (
      tester,
    ) async {
      for (final entry in DocumentsPreviewEntry.all) {
        await open(tester, AppLanguage.ar, textScale: 1.3);
        await openEntry(tester, entry.title);
        expect(tester.takeException(), isNull, reason: entry.title);
        // Another entry needs a fresh app.
        await tester.pumpWidget(const SizedBox.shrink());
        await harness.tearDown();
        harness.setUp();
      }
    });

    group('previews show the state in the cubit, not just a widget', () {
      for (final (title, check) in <(String, bool Function(Object))>[
        ('D.15 Preview, image', (s) => s is DocumentPreviewImage),
        (
          'D.16 Preview, PDF',
          (s) => s is DocumentPreviewPdf && s.page == 1 && s.pages == 2,
        ),
        ('D.17 Preview, opening', (s) => s is DocumentPreviewOpening),
        (
          'D.18 Preview, cannot open',
          (s) => s is DocumentPreviewFailure && s.retryable,
        ),
        (
          'D.18 Preview, a file the app cannot show',
          (s) => s is DocumentPreviewCannotShow,
        ),
        ('D.19 Preview, offline', (s) => s is DocumentPreviewOffline),
      ]) {
        testWidgets(title, (tester) async {
          await open(tester, AppLanguage.en);
          await openEntry(tester, title);
          expect(check(_previewState(tester)), isTrue, reason: title);
          if (title.startsWith('D.16')) {
            expect(find.byType(PdfPagePill), findsOneWidget);
          }
          // Try again is offered, except for a file the app can't show.
          expect(
            find.text(_en.documentsTryAgain),
            title.contains('cannot open') || title.contains('offline')
                ? findsOneWidget
                : findsNothing,
            reason: title,
          );
        });
      }
    });

    testWidgets('a passport preview has Replace and an enabled trash', (
      tester,
    ) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.15 Preview, image');
      final bar = tester.widget<DocumentPreviewBar>(
        find.byType(DocumentPreviewBar),
      );
      expect(bar.onDelete, isNotNull);
      expect(bar.canDelete, isTrue);
      final footer = tester.widget<DocumentPreviewFooter>(
        find.byType(DocumentPreviewFooter),
      );
      expect(footer.onReplace, isNotNull);
      expect(footer.replaceEnabled, isTrue);
    });

    testWidgets('an attachment preview, found by its id among several, has '
        'the trash and no Replace', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.15 Preview, an attachment among several');
      final bar = tester.widget<DocumentPreviewBar>(
        find.byType(DocumentPreviewBar),
      );
      // The second of the three files, not the first.
      expect(bar.name, 'diploma-sample.png');
      expect(bar.typeLabel, _en.documentsAttachment);
      expect(bar.onDelete, isNotNull);
      expect(bar.canDelete, isTrue);
      expect(
        tester
            .widget<DocumentPreviewFooter>(find.byType(DocumentPreviewFooter))
            .onReplace,
        isNull,
      );
    });

    testWidgets('a PDF attachment preview has no Replace either', (
      tester,
    ) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.16 Preview, PDF');
      expect(
        tester
            .widget<DocumentPreviewFooter>(find.byType(DocumentPreviewFooter))
            .onReplace,
        isNull,
      );
      expect(
        tester
            .widget<DocumentPreviewBar>(find.byType(DocumentPreviewBar))
            .canDelete,
        isTrue,
      );
    });

    testWidgets('while the replacement uploads the preview has no Replace and '
        'a disabled trash', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.15 Preview, replacement uploading');
      final bar = tester.widget<DocumentPreviewBar>(
        find.byType(DocumentPreviewBar),
      );
      expect(bar.onDelete, isNotNull);
      expect(bar.canDelete, isFalse);
      expect(
        tester
            .widget<DocumentPreviewFooter>(find.byType(DocumentPreviewFooter))
            .onReplace,
        isNull,
      );
    });

    testWidgets('while its delete runs the preview disables the trash and '
        'Replace', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.15 Preview, trash disabled while deleting');
      expect(
        (_previewState(tester) as DocumentPreviewImage).deleting,
        isTrue,
      );
      expect(
        tester
            .widget<DocumentPreviewBar>(find.byType(DocumentPreviewBar))
            .canDelete,
        isFalse,
      );
      expect(
        tester
            .widget<DocumentPreviewFooter>(find.byType(DocumentPreviewFooter))
            .replaceEnabled,
        isFalse,
      );
    });

    // The stored rows whose trash is drawn but takes no taps.
    Finder disabledTrash() => find.byWidgetPredicate(
      (widget) =>
          widget is AppFileRow &&
          widget.deleteLabel != null &&
          widget.onDelete == null,
    );

    testWidgets('D.1 offline, deleting and replacing each disable a trash', (
      tester,
    ) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.1 My documents');
      expect(disabledTrash(), findsNothing);
      await tapBack(tester);

      await openEntry(tester, 'D.1 Phone offline, trash disabled');
      expect(disabledTrash(), findsNWidgets(2));
      final upload = find.widgetWithText(AppButton, _en.documentsUpload);
      expect(tester.widget<AppButton>(upload).onPressed, isNull);
      await tapBack(tester);

      await openEntry(tester, 'D.1 Deleting, trash disabled');
      expect(disabledTrash(), findsOneWidget);
      await tapBack(tester);

      await openEntry(tester, 'D.1 Replacement uploading, trash disabled');
      expect(disabledTrash(), findsOneWidget);
    });

    testWidgets('a row opens its preview, back returns, and Replace goes to '
        'D.3 for that type', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.1 My documents');

      await tester.tap(find.byType(AppFileRow).first);
      await tester.pumpAndSettle();
      expect(find.byType(DocumentPreviewPage), findsOneWidget);

      await tester.tap(find.text(_en.documentsReplace));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentPreviewPage), findsNothing);
      expect(find.text(_en.documentsAddPassportTitle), findsOneWidget);
    });

    testWidgets('a stored attachment row opens its own preview, with no '
        'Replace', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.1 Three attachments');

      // The rows are the passport, then the three attachments in order.
      await tester.tap(find.byType(AppFileRow).at(3));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentPreviewPage), findsOneWidget);
      expect(
        tester.widget<DocumentPreviewBar>(find.byType(DocumentPreviewBar)).name,
        'reference-letter-sample.pdf',
      );
      expect(find.text(_en.documentsReplace), findsNothing);
    });

    // The group headers' counters: "1 of 1" and "{n} files".
    testWidgets('D.1 shows each group with its counter', (tester) async {
      await open(tester, AppLanguage.en);
      for (final (title, counters, rows) in <(String, List<String>, int)>[
        ('D.1 My documents', ['1 of 1', '1 file'], 2),
        ('D.1 Three attachments', ['1 of 1', '3 files'], 4),
        ('D.1 Ten attachments', ['1 of 1', '10 files'], 11),
        ('D.1 Only attachments', ['3 files'], 3),
        ('D.1 Only a passport', ['1 of 1'], 1),
      ]) {
        await openEntry(tester, title);
        for (final counter in counters) {
          expect(find.text(counter), findsOneWidget, reason: title);
        }
        expect(find.byType(DocumentGroup), findsNWidgets(counters.length));
        expect(find.byType(AppFileRow), findsNWidgets(rows), reason: title);
        await tapBack(tester);
      }
    });

    testWidgets('D.4: attachments upload next to the stored ones, and the '
        'passport is not blocked', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.4 Attachments uploading next to listed files');
      expect(find.byType(UploadRow), findsNWidgets(2));
      // Three stored attachments, the passport, and two upload rows.
      expect(find.byType(AppFileRow), findsNWidgets(6));
      // The stored rows' trash stays enabled: an attachment upload adds a
      // file and touches none that is stored.
      expect(disabledTrash(), findsNothing);
    });

    testWidgets('D.2: at ten attachments the Attachment row is disabled with '
        'its note, and the Passport row works', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.2 Choose a type, attachment limit');
      expect(find.text(_en.documentsAttachmentLimitNote(10)), findsOneWidget);
      // Tapping a disabled row does nothing; the sheet stays.
      await tester.tap(
        find.textContaining(_en.documentsAttachmentLimitNote(10)),
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
      expect(find.text(_en.documentsAddAttachmentTitle), findsNothing);
      // The passport is a replacement, which D.9 confirms first.
      await tester.tap(find.textContaining(_en.documentsPassportHint));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsReplacePassportTitle), findsOneWidget);
    });

    testWidgets('D.2 below the limit has no limit note', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.2 Choose a type');
      expect(find.text(_en.documentsAttachmentLimitNote(10)), findsNothing);
      expect(find.text(_en.documentsAttachmentHint), findsOneWidget);
    });

    testWidgets('D.5: the limit reason has the X and no Try again', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.5 Upload failed, attachment limit');
      expect(find.text(_en.documentsFailedAttachmentLimit(10)), findsOneWidget);
      expect(find.text(_en.documentsRetry), findsNothing);
      // Ten stored rows push the failed one below the fold.
      await tester.ensureVisible(find.byType(UploadRow));
      await tester.pumpAndSettle();
      await tester.tap(
        find.bySemanticsLabel(
          _en.documentsCloseFailedLabel('transcript-sample.pdf'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(UploadRow), findsNothing);
      semantics.dispose();
    });

    testWidgets('D.14: each summary says what is there or missing', (
      tester,
    ) async {
      await open(tester, AppLanguage.en);
      for (final (title, text) in [
        (
          'D.14 Profile row, one attachment',
          _en.documentsSummaryPassportAttachments(1),
        ),
        (
          'D.14 Profile row, three attachments',
          _en.documentsSummaryPassportAttachments(3),
        ),
        ('D.14 Profile row, nothing uploaded', _en.documentsSummaryNone),
        ('D.14 Profile row, no passport', _en.documentsSummaryNoPassport),
        ('D.14 Profile row, no attachment', _en.documentsSummaryNoAttachment),
      ]) {
        await openEntry(tester, title);
        expect(find.text(text), findsOneWidget, reason: title);
        await systemBack(tester);
        await settlePreview(tester, animates: false);
      }
    });

    testWidgets('D.8: Delete takes the file out of the list', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.8 Delete confirmation');
      expect(find.byType(DocumentGroup), findsNWidgets(2));

      await tester.tap(
        find.bySemanticsLabel(
          _en.documentsDeleteLabel('passport-sample.png'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsDeleteTitle), findsOneWidget);

      await tester.tap(find.text(_en.documentsDelete));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentGroup), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('D.8: a delete that fails keeps the row and says why', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.8 Delete fails');

      await tester.tap(
        find.bySemanticsLabel(
          _en.documentsDeleteLabel('passport-sample.png'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.documentsDelete));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsDeleteFailed), findsOneWidget);
      expect(find.byType(DocumentGroup), findsNWidgets(2));
      semantics.dispose();
    });

    testWidgets('D.9: Replace goes on to D.3, and Choose a file starts the '
        'upload', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.9 Replace your passport?');
      await tester.tap(find.text(_en.documentsReplace));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsAddPassportTitle), findsOneWidget);

      // Rows bidi-isolate their labels: match on a part.
      await tester.tap(find.textContaining(_en.documentsSourceFile));
      await tester.pumpAndSettle();
      expect(find.byType(UploadRow), findsOneWidget);
    });

    testWidgets('D.9: Keep the current one ends the flow', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.9 Replace your passport?');
      await tester.tap(find.text(_en.documentsKeepCurrent));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsAddPassportTitle), findsNothing);
      expect(find.byType(UploadRow), findsNothing);
    });

    testWidgets('D.5: the X removes the failed row', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.5 Upload failed, no connection and timeout');
      expect(find.byType(UploadRow), findsNWidgets(2));

      await tester.tap(
        find.bySemanticsLabel(
          _en.documentsCloseFailedLabel('passport-upload-sample.png'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(UploadRow), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('D.2: the passport is disabled while it uploads', (
      tester,
    ) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.2 Choose a type, passport Uploading…');
      // Tapping a disabled row does nothing; the sheet stays.
      await tester.tap(find.text(_en.documentsUploading));
      await tester.pumpAndSettle();
      expect(find.text(_en.documentsPickTypeTitle), findsOneWidget);
      expect(find.text(_en.documentsAddPassportTitle), findsNothing);
    });

    testWidgets('D.7: Choose a file instead picks, and the app keeps its '
        'session', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.7 Camera access is off');
      expect(find.text(_en.documentsOpenSettings), findsOneWidget);
      await tester.tap(find.textContaining(_en.documentsChooseFileInstead));
      await tester.pumpAndSettle();
      // The stub's file starts uploading.
      expect(find.byType(UploadRow), findsOneWidget);
    });

    testWidgets("D.14: the row opens D.1, and Sign out leaves the app's "
        'session alone', (tester) async {
      await open(tester, AppLanguage.en);
      await openEntry(tester, 'D.14 Profile row, one attachment');

      await tester.tap(find.textContaining(_en.profileSignOut));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, _en.signOutConfirm));
      await tester.pumpAndSettle();
      expect(
        appAuthOf(tester, DocumentsPreviewPage),
        const AuthState.unauthenticated(),
      );

      await tester.tap(find.byType(DocumentsEntryRow));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentsPage), findsOneWidget);
    });

    testWidgets("Review's documents notice: each row opens Review with it", (
      tester,
    ) async {
      for (final title in DocumentsPreviewPage.reviewNoticeTitles) {
        expect(
          ApplyPreviewEntry.all.any((entry) => entry.title == title),
          isTrue,
          reason: title,
        );
        await open(tester, AppLanguage.en);
        await openPreviewEntry(tester, title, animates: false);
        expect(find.byType(ReviewPage), findsOneWidget, reason: title);
        expect(
          find.byType(DocumentsNeededNotice),
          findsOneWidget,
          reason: title,
        );
        await tester.pumpWidget(const SizedBox.shrink());
        await harness.tearDown();
        harness.setUp();
      }
    });
  });
}
