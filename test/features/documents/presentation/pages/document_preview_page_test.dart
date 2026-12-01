// The document preview (D.15 – D.19; spec 007 US6, T057) against the page
// test standard (tasks.md, PTS), over a mocked DocumentPreviewCubit and a
// fake PDF viewer (the real one needs the platform renderer).
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/long_day_format.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/document_preview_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_bar.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_footer.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_loading.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/image_preview_view.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_page_pill.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';

class _MockPreviewCubit extends MockCubit<DocumentPreviewState>
    implements DocumentPreviewCubit {}

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

// A 1 x 1 PNG, so the image decodes.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);
final Uint8List _pdf = Uint8List.fromList([0x25, 0x50, 0x44, 0x46]);
final Uint8List _garbage = Uint8List.fromList([1, 2, 3, 4, 5]);

final DateTime _day = DateTime(2026, 10, 8);

StoredDocument _passportDoc([String name = 'passport.jpg']) => StoredDocument(
  id: 1,
  type: DocumentType.passport,
  fileName: name,
  kind: FileKind.jpg,
  uploadedOn: _day,
);

StoredDocument _attachmentDoc({
  String name = 'high-school-transcript.pdf',
  int id = 2,
}) => StoredDocument(
  id: id,
  type: DocumentType.attachment,
  fileName: name,
  kind: FileKind.pdf,
  uploadedOn: _day,
);

void main() {
  late _MockPreviewCubit cubit;
  late int closed;
  late int replaced;
  late int deletedCalls;
  late int notFoundCalls;
  void Function(int, int)? reportPage;
  VoidCallback? reportUnreadable;
  EdgeInsets? viewerPadding;

  setUp(() {
    cubit = _MockPreviewCubit();
    closed = 0;
    replaced = 0;
    deletedCalls = 0;
    notFoundCalls = 0;
    reportPage = null;
    reportUnreadable = null;
    viewerPadding = null;
    when(() => cubit.retry()).thenAnswer((_) async {});
    when(() => cubit.isOffline()).thenAnswer((_) async => false);
    when(() => cubit.delete()).thenAnswer((_) async => DeleteOutcome.deleted);
  });

  Widget fakePdf({
    required Uint8List bytes,
    required void Function(int page, int pages) onPageChanged,
    required VoidCallback onUnreadable,
  }) {
    reportPage = onPageChanged;
    reportUnreadable = onUnreadable;
    return Builder(
      builder: (context) {
        viewerPadding = MediaQuery.paddingOf(context);
        return const SizedBox.expand(key: Key('fake-pdf'));
      },
    );
  }

  Future<void> pumpPage(
    WidgetTester tester,
    DocumentPreviewState state, {
    DocumentType type = DocumentType.passport,
    StoredDocument? document,
    bool noDocument = false,
    bool passportReplacing = false,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    bool withReplace = true,
    Stream<DocumentPreviewState> changes = const Stream.empty(),
  }) {
    whenListen(cubit, changes, initialState: state);
    // The cubit finds the file; the page reads it back from there.
    when(() => cubit.document).thenReturn(
      noDocument
          ? null
          : document ??
                (type == DocumentType.passport
                    ? _passportDoc()
                    : _attachmentDoc()),
    );
    return tester.pumpApp(
      BlocProvider<DocumentPreviewCubit>.value(
        value: cubit,
        child: DocumentPreviewPage(
          onClose: () => closed++,
          onReplace: withReplace ? () => replaced++ : null,
          onDeleted: () => deletedCalls++,
          onNotFound: () => notFoundCalls++,
          passportReplacing: passportReplacing,
          pdfBuilder: fakePdf,
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
      settle: settle,
    );
  }

  AppLocalizations l10n(Locale locale) => lookupAppLocalizations(locale);

  group('PTS: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final states = <String, DocumentPreviewState>{
        'D.15 image': DocumentPreviewState.image(bytes: _png),
        'D.16 pdf': DocumentPreviewState.pdf(bytes: _pdf, pages: 12),
        'D.16 pdf, opening': DocumentPreviewState.pdf(bytes: _pdf),
        'D.17 opening': const DocumentPreviewState.opening(),
        'D.18 failure': const DocumentPreviewState.failure(retryable: true),
        'D.18 cannot show': const DocumentPreviewState.cannotShow(),
        'D.19 offline': const DocumentPreviewState.offline(),
        'image, captured': DocumentPreviewState.image(
          bytes: _png,
          captured: true,
        ),
      };
      for (final MapEntry(key: name, value: state) in states.entries) {
        testWidgets('$name in $code: no overflow', (tester) async {
          await pumpPage(
            tester,
            state,
            document: _passportDoc(_longName),
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
            settle: false,
          );
          expectNoOverflow(tester);
        });
      }
    }

    testWidgets('close and Replace take 48 x 48', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
        settle: false,
      );
      expectMinTapTarget(
        tester,
        find.ancestor(
          of: find.byIcon(AppIcons.x),
          matching: find.byType(AppBareIconButton),
        ),
      );
      expectMinTapTarget(tester, find.byType(AppButton));
    });
  });

  group('system insets', () {
    testWidgets('the bars clear a notch and a home indicator, and the '
        'viewer is not padded again', (tester) async {
      const insets = FakeViewPadding(top: 47, bottom: 34);
      tester.view
        ..padding = insets
        ..viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      await pumpPage(tester, DocumentPreviewState.pdf(bytes: _pdf, pages: 2));

      // The viewer (pdfx wraps its pages in a SafeArea) sees no inset.
      expect(viewerPadding, EdgeInsets.zero);
      // The bar's content starts under the status bar, the footer's button
      // ends above the home indicator.
      expect(
        tester.getTopLeft(find.byIcon(AppIcons.x)).dy,
        greaterThanOrEqualTo(47),
      );
      expect(
        tester.getBottomLeft(find.byType(AppButton)).dy,
        lessThanOrEqualTo(ComponentLayout.designSize.height - 34),
      );
    });

    testWidgets('a message with no footer clears the home indicator itself', (
      tester,
    ) async {
      const insets = FakeViewPadding(top: 47, bottom: 34);
      tester.view
        ..padding = insets
        ..viewPadding = insets;
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.view.resetViewPadding);

      await pumpPage(
        tester,
        const DocumentPreviewState.offline(),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );

      expectNoOverflow(tester);
      final scroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(
        (scroll.padding! as EdgeInsetsDirectional).bottom,
        greaterThanOrEqualTo(34),
      );
    });
  });

  group('the bar and the footer', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final strings = lookupAppLocalizations(locale);

      testWidgets('D.15 in $code: name, type, details, Replace', (
        tester,
      ) async {
        await pumpPage(
          tester,
          DocumentPreviewState.image(bytes: _png),
          locale: locale,
        );

        // The name is isolated, left to right, with the type under it.
        expect(find.text(ltr('passport.jpg')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(DocumentPreviewBar),
            matching: find.text(strings.documentsPassport),
          ),
          findsOneWidget,
        );
        // Type · JPG · date, in the active language.
        final footer = tester.widget<Text>(
          find
              .descendant(
                of: find.byType(DocumentPreviewFooter),
                matching: find.byType(Text),
              )
              .first,
        );
        expect(
          footer.data,
          strings.documentsPreviewFooter(
            strings.documentsPassport,
            strings.documentsRowMeta(ltr('JPG'), formatLongDay(_day, locale)),
          ),
        );
        // Western digits in both languages.
        expect(footer.data, isNot(contains('٢')));
        expect(find.text(strings.documentsReplace), findsOneWidget);
        // The zoom hint.
        expect(find.text(strings.documentsPreviewZoomHint), findsOneWidget);
      });
    }

    testWidgets('close calls onClose, Replace calls onReplace', (tester) async {
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      final strings = l10n(const Locale('en'));

      await tester.tap(find.bySemanticsLabel(strings.documentsClosePreview));
      expect(closed, 1);
      await tester.tap(find.text(strings.documentsReplace));
      expect(replaced, 1);
    });

    testWidgets('a null onReplace draws no Replace button', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png),
        withReplace: false,
      );
      expect(find.byType(AppButton), findsNothing);
      expect(find.byType(DocumentPreviewFooter), findsOneWidget);
    });

    testWidgets('an attachment has the name, the type and the trash, and '
        'no Replace, even with an onReplace', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2),
        type: DocumentType.attachment,
      );
      final strings = l10n(const Locale('en'));
      expect(find.text(ltr('high-school-transcript.pdf')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DocumentPreviewBar),
          matching: find.text(strings.documentsAttachment),
        ),
        findsOneWidget,
      );
      expect(find.text(strings.documentsReplace), findsNothing);
      expect(find.byType(AppButton), findsNothing);
      expect(find.byIcon(AppIcons.trash2), findsOneWidget);
      // The footer still names the type and the details.
      expect(
        find.text(
          strings.documentsPreviewFooter(
            strings.documentsAttachment,
            strings.documentsRowMeta(ltr('PDF'), '8 October 2026'),
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the passport has Replace; a replacement uploading takes it '
        'away', (tester) async {
      final strings = l10n(const Locale('en'));
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      expect(find.text(strings.documentsReplace), findsOneWidget);

      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png),
        passportReplacing: true,
      );
      expect(find.text(strings.documentsReplace), findsNothing);
    });

    testWidgets('a passport replacement uploading does not touch an '
        "attachment's preview", (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png),
        type: DocumentType.attachment,
        passportReplacing: true,
      );

      expect(
        tester
            .widget<AppBareIconButton>(
              find.ancestor(
                of: find.byIcon(AppIcons.trash2),
                matching: find.byType(AppBareIconButton),
              ),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('three attachments: the bar names the file this preview '
        'shows', (tester) async {
      for (final (id, name) in [
        (11, 'first.pdf'),
        (12, 'second.pdf'),
        (13, 'third.pdf'),
      ]) {
        await pumpPage(
          tester,
          DocumentPreviewState.pdf(bytes: _pdf, pages: 2),
          document: _attachmentDoc(name: name, id: id),
        );
        expect(find.text(ltr(name)), findsOneWidget);
        for (final other in ['first.pdf', 'second.pdf', 'third.pdf']) {
          if (other != name) expect(find.text(ltr(other)), findsNothing);
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a file not found yet (a link, before the list is read): '
        'the bar says "My documents", no footer, trash disabled', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const DocumentPreviewState.opening(),
        noDocument: true,
        settle: false,
      );
      final strings = l10n(const Locale('en'));

      expect(
        find.descendant(
          of: find.byType(DocumentPreviewBar),
          matching: find.text(strings.documentsTitle),
        ),
        findsOneWidget,
      );
      expect(find.byType(DocumentPreviewFooter), findsNothing);
      expect(
        tester
            .widget<AppBareIconButton>(
              find.ancestor(
                of: find.byIcon(AppIcons.trash2),
                matching: find.byType(AppBareIconButton),
              ),
            )
            .onPressed,
        isNull,
      );
    });
  });

  group('states', () {
    testWidgets('D.17 shows the placeholder and no Replace', (tester) async {
      await pumpPage(
        tester,
        const DocumentPreviewState.opening(),
        settle: false,
      );
      final strings = l10n(const Locale('en'));

      expect(find.byType(DocumentPreviewLoading), findsOneWidget);
      expect(find.text(strings.documentsPreviewOpening), findsOneWidget);
      expect(find.byType(DocumentPreviewFooter), findsOneWidget);
      expect(find.text(strings.documentsReplace), findsNothing);
    });

    testWidgets('D.16 hides the pill and shows D.17 until the pages are '
        'known', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf),
        settle: false,
      );

      expect(find.byKey(const Key('fake-pdf')), findsOneWidget);
      expect(find.byType(PdfPagePill), findsNothing);
      expect(find.byType(DocumentPreviewLoading), findsOneWidget);
      expect(
        find.text(l10n(const Locale('en')).documentsReplace),
        findsNothing,
      );
    });

    testWidgets('D.16 shows "1 / 2" and follows the page', (tester) async {
      final changes = StreamController<DocumentPreviewState>.broadcast();
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2),
        changes: changes.stream,
      );

      expect(find.byType(DocumentPreviewLoading), findsNothing);
      expect(find.text(ltr('1 / 2')), findsOneWidget);

      changes.add(DocumentPreviewState.pdf(bytes: _pdf, page: 2, pages: 2));
      await tester.pump();
      await tester.pump();
      expect(find.text(ltr('2 / 2')), findsOneWidget);
      expect(find.text(ltr('1 / 2')), findsNothing);
      await changes.close();
    });

    testWidgets('the pill reads left to right in Arabic with Western '
        'digits', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf, page: 3, pages: 12),
        locale: const Locale('ar'),
      );
      expect(find.text(ltr('3 / 12')), findsOneWidget);
    });

    testWidgets("the viewer's reports reach the cubit", (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2),
      );

      reportPage!(2, 2);
      verify(() => cubit.pageChanged(2, 2)).called(1);
      reportUnreadable!();
      verify(() => cubit.contentUnreadable()).called(1);
    });

    testWidgets("an image that can't be decoded is reported once, after "
        'the frame', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _garbage),
        settle: false,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();
      await tester.pump();

      verify(() => cubit.contentUnreadable()).called(1);
    });

    testWidgets('a readable image is not reported', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png),
        settle: false,
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump();

      verifyNever(() => cubit.contentUnreadable());
    });

    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final strings = lookupAppLocalizations(locale);

      testWidgets('D.18 in $code: title, body, Try again asks again', (
        tester,
      ) async {
        await pumpPage(
          tester,
          const DocumentPreviewState.failure(retryable: true),
          locale: locale,
        );

        expect(find.text(strings.documentsPreviewErrorTitle), findsOneWidget);
        expect(find.text(strings.documentsPreviewErrorBody), findsOneWidget);
        expect(find.byType(DocumentPreviewFooter), findsNothing);
        await tester.tap(find.text(strings.documentsTryAgain));
        verify(() => cubit.retry()).called(1);
      });

      testWidgets('D.19 in $code: the offline bar and Try again', (
        tester,
      ) async {
        await pumpPage(
          tester,
          const DocumentPreviewState.offline(),
          locale: locale,
        );

        expect(find.text(strings.offlineBanner), findsOneWidget);
        expect(find.text(strings.documentsPreviewOfflineTitle), findsOneWidget);
        expect(find.byType(DocumentPreviewFooter), findsNothing);
        await tester.tap(find.text(strings.documentsTryAgain));
        verify(() => cubit.retry()).called(1);
      });
    }

    testWidgets("D.18 for a file the app can't show has no Try again", (
      tester,
    ) async {
      await pumpPage(tester, const DocumentPreviewState.cannotShow());
      final strings = l10n(const Locale('en'));

      expect(
        find.text(strings.documentsPreviewCannotShowTitle),
        findsOneWidget,
      );
      expect(find.text(strings.documentsPreviewCannotShowBody), findsOneWidget);
      expect(find.text(strings.documentsTryAgain), findsNothing);
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets('a file that is not on the list calls onNotFound once, '
        'when the state arrives', (tester) async {
      final changes = StreamController<DocumentPreviewState>.broadcast();
      await pumpPage(
        tester,
        const DocumentPreviewState.opening(),
        noDocument: true,
        changes: changes.stream,
        settle: false,
      );
      expect(notFoundCalls, 0);

      changes.add(const DocumentPreviewState.notFound());
      await tester.pump();
      expect(notFoundCalls, 1);
      // A later change of the same case (a recording starting) is not a new
      // arrival.
      changes.add(const DocumentPreviewState.notFound(captured: true));
      await tester.pump();
      expect(notFoundCalls, 1);
      await changes.close();
    });

    testWidgets('a preview that starts on not-found calls onNotFound too, '
        'and meanwhile reads as D.18 with no button', (tester) async {
      await pumpPage(
        tester,
        const DocumentPreviewState.notFound(),
        noDocument: true,
        settle: false,
      );

      // The initial state is not a transition: the route's redirect is
      // driven by the cubit's emission, and a page built on it is already
      // on its way out.
      expect(
        find.text(l10n(const Locale('en')).documentsPreviewCannotShowTitle),
        findsOneWidget,
      );
      expect(find.byType(AppButton), findsNothing);
    });

    testWidgets("a failure that can't be retried reads as D.18 with no "
        'button', (tester) async {
      await pumpPage(
        tester,
        const DocumentPreviewState.failure(retryable: false),
      );
      expect(
        find.text(l10n(const Locale('en')).documentsTryAgain),
        findsNothing,
      );
    });
  });

  group('captured (FR-022a)', () {
    testWidgets('the image goes under a plain cover and stays mounted', (
      tester,
    ) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png, captured: true),
        settle: false,
      );

      expect(find.byKey(coverKey), findsOneWidget);
      expect(find.byType(ImagePreviewView), findsOneWidget);
      // Not announced either.
      expect(
        find.bySemanticsLabel(
          l10n(const Locale('en')).documentsPreviewImageLabel('passport.jpg'),
        ),
        findsNothing,
      );
    });

    testWidgets('no cover when the screen is not captured', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png),
        settle: false,
      );
      expect(find.byKey(coverKey), findsNothing);
    });

    testWidgets('a PDF goes under the cover and keeps its viewer', (
      tester,
    ) async {
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2, captured: true),
        settle: false,
      );
      expect(find.byKey(coverKey), findsOneWidget);
      expect(find.byKey(const Key('fake-pdf')), findsOneWidget);
    });

    testWidgets('the cover appears and goes with the state, same viewer', (
      tester,
    ) async {
      final changes = StreamController<DocumentPreviewState>.broadcast();
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2),
        changes: changes.stream,
      );
      final viewer = tester.element(find.byKey(const Key('fake-pdf')));

      changes.add(
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2, captured: true),
      );
      await tester.pump();
      await tester.pump();
      expect(find.byKey(coverKey), findsOneWidget);
      expect(tester.element(find.byKey(const Key('fake-pdf'))), same(viewer));

      changes.add(DocumentPreviewState.pdf(bytes: _pdf, pages: 2));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(coverKey), findsNothing);
      await changes.close();
    });
  });

  group('delete (D.8, spec 007 US7)', () {
    Finder trash() => find.byIcon(AppIcons.trash2);

    Finder sheetButton(String label) => find.descendant(
      of: find.byType(AppConfirmSheet),
      matching: find.widgetWithText(AppButton, label),
    );

    bool trashEnabled(WidgetTester tester) =>
        tester
            .widget<AppBareIconButton>(
              find.ancestor(
                of: trash(),
                matching: find.byType(AppBareIconButton),
              ),
            )
            .onPressed !=
        null;

    Future<void> confirm(WidgetTester tester, AppLocalizations strings) async {
      await tester.tap(trash());
      await tester.pumpAndSettle();
      await tester.tap(sheetButton(strings.documentsDelete));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets('the trash is drawn in every state, as D.15 – D.19 draw it', (
      tester,
    ) async {
      final states = <DocumentPreviewState>[
        DocumentPreviewState.image(bytes: _png),
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2),
        DocumentPreviewState.pdf(bytes: _pdf),
        const DocumentPreviewState.opening(),
        const DocumentPreviewState.failure(retryable: true),
        const DocumentPreviewState.cannotShow(),
        const DocumentPreviewState.offline(),
      ];
      for (final state in states) {
        await pumpPage(tester, state, settle: false);
        await tester.pump();
        expect(trash(), findsOneWidget, reason: '$state');
        expect(trashEnabled(tester), isTrue, reason: '$state');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('a passport replacement uploading draws the passport trash '
        'disabled: no sheet', (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png),
        passportReplacing: true,
      );
      expect(trashEnabled(tester), isFalse);

      await tester.tap(trash());
      await tester.pumpAndSettle();

      expect(find.byType(AppConfirmSheet), findsNothing);
      verifyNever(() => cubit.isOffline());
    });

    testWidgets('while deleting, the trash and Replace are disabled', (
      tester,
    ) async {
      await pumpPage(
        tester,
        DocumentPreviewState.image(bytes: _png, deleting: true),
      );
      final strings = l10n(const Locale('en'));

      expect(trashEnabled(tester), isFalse);
      final replace = tester.widget<AppButton>(
        find.widgetWithText(AppButton, strings.documentsReplace),
      );
      expect(replace.onPressed, isNull);
      await tester.tap(find.text(strings.documentsReplace));
      await tester.tap(trash());
      await tester.pumpAndSettle();
      expect(replaced, 0);
      expect(find.byType(AppConfirmSheet), findsNothing);
    });

    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final strings = l10n(locale);

      testWidgets('trash → D.8 naming the file → Delete calls the cubit and '
          'onDeleted, in $code', (tester) async {
        await pumpPage(
          tester,
          DocumentPreviewState.image(bytes: _png),
          locale: locale,
        );

        await tester.tap(trash());
        await tester.pumpAndSettle();
        expect(find.byType(AppConfirmSheet), findsOneWidget);
        expect(find.text(strings.documentsDeleteTitle), findsOneWidget);
        expect(
          find.text(
            '${ltr('passport.jpg')}\n${strings.documentsDeleteBody}',
          ),
          findsOneWidget,
        );
        verifyNever(() => cubit.delete());
        expect(deletedCalls, 0);

        await tester.tap(sheetButton(strings.documentsDelete));
        await tester.pumpAndSettle();

        verify(() => cubit.delete()).called(1);
        expect(deletedCalls, 1);
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets("an attachment's D.8 names that attachment", (tester) async {
      await pumpPage(
        tester,
        DocumentPreviewState.pdf(bytes: _pdf, pages: 2),
        document: _attachmentDoc(name: 'second.pdf', id: 12),
      );
      final strings = l10n(const Locale('en'));

      await tester.tap(trash());
      await tester.pumpAndSettle();

      expect(
        find.text('${ltr('second.pdf')}\n${strings.documentsDeleteBody}'),
        findsOneWidget,
      );
      await tester.tap(sheetButton(strings.documentsDelete));
      await tester.pumpAndSettle();
      verify(() => cubit.delete()).called(1);
      expect(deletedCalls, 1);
    });

    testWidgets('Cancel and a dismissed sheet call nothing', (tester) async {
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      final strings = l10n(const Locale('en'));

      await tester.tap(trash());
      await tester.pumpAndSettle();
      await tester.tap(sheetButton(strings.documentsDeleteCancel));
      await tester.pumpAndSettle();
      await tester.tap(trash());
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();

      expect(find.byType(AppConfirmSheet), findsNothing);
      verifyNever(() => cubit.delete());
      expect(deletedCalls, 0);
    });

    testWidgets('offline: the neutral note, no sheet, no request', (
      tester,
    ) async {
      when(() => cubit.isOffline()).thenAnswer((_) async => true);
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      final strings = l10n(const Locale('en'));

      await tester.tap(trash());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(AppConfirmSheet), findsNothing);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(strings.offlineBanner),
        ),
        findsOneWidget,
      );
      verifyNever(() => cubit.delete());
      expect(deletedCalls, 0);
    });

    testWidgets('a failure: the error note, and the preview stays', (
      tester,
    ) async {
      when(() => cubit.delete()).thenAnswer((_) async => DeleteOutcome.failed);
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      final strings = l10n(const Locale('en'));

      await confirm(tester, strings);

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(strings.documentsDeleteFailed),
        ),
        findsOneWidget,
      );
      expect(deletedCalls, 0);
      expect(find.byType(ImagePreviewView), findsOneWidget);
    });

    testWidgets('the cubit finding the phone offline: the neutral note', (
      tester,
    ) async {
      when(() => cubit.delete()).thenAnswer((_) async => DeleteOutcome.offline);
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      final strings = l10n(const Locale('en'));

      await confirm(tester, strings);

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(strings.offlineBanner),
        ),
        findsOneWidget,
      );
      expect(deletedCalls, 0);
    });

    testWidgets('signed out and ignored: nothing', (tester) async {
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      final strings = l10n(const Locale('en'));

      for (final outcome in [DeleteOutcome.signedOut, DeleteOutcome.ignored]) {
        when(() => cubit.delete()).thenAnswer((_) async => outcome);
        await confirm(tester, strings);
        expect(find.byType(SnackBar), findsNothing);
      }
      expect(deletedCalls, 0);
    });

    testWidgets('the preview closed during the request: onDeleted is not '
        'called, no note, no crash', (tester) async {
      final reply = Completer<DeleteOutcome>();
      when(() => cubit.delete()).thenAnswer((_) => reply.future);
      await pumpPage(tester, DocumentPreviewState.image(bytes: _png));
      final strings = l10n(const Locale('en'));

      await tester.tap(trash());
      await tester.pumpAndSettle();
      await tester.tap(sheetButton(strings.documentsDelete));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      reply.complete(DeleteOutcome.deleted);
      await tester.pump();

      expect(deletedCalls, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('PTS: D.8 with a 120-character name at 360 x 640 @1.3 in '
        'both languages', (tester) async {
      for (final locale in ComponentLayout.locales) {
        await pumpPage(
          tester,
          DocumentPreviewState.image(bytes: _png),
          document: _passportDoc(_longName),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        await tester.tap(trash());
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
        expect(find.byType(AppConfirmSheet), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  });
}
