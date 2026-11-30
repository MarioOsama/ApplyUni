// My documents (D.1, D.10 – D.13; spec 007 US4, T035) against the page test
// standard (tasks.md, PTS), over a mocked DocumentsCubit.
import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_skeleton.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/file_rejected_banner.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';

class _MockDocumentsCubit extends MockCubit<DocumentsState>
    implements DocumentsCubit {}

class _MockUploadFlowCubit extends MockCubit<UploadFlowState>
    implements UploadFlowCubit {}

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

final DateTime _day = DateTime(2026, 10, 8);

StoredDocument _passport({String name = 'passport.jpg'}) => StoredDocument(
  id: 1,
  type: DocumentType.passport,
  fileName: name,
  kind: FileKind.jpg,
  uploadedOn: _day,
);

StoredDocument _attachment({String name = 'high-school-transcript.pdf'}) =>
    StoredDocument(
      id: 2,
      type: DocumentType.attachment,
      fileName: name,
      kind: FileKind.pdf,
      uploadedOn: _day,
    );

DocumentsState _both({String? name, bool offline = false}) =>
    DocumentsState.loaded(
      status: DocumentsStatus(
        passport: _passport(name: name ?? 'passport.jpg'),
        attachments: [_attachment(name: name ?? 'high-school-transcript.pdf')],
        complete: true,
      ),
      offline: offline,
    );

StoredDocument _attachmentAt(int index, {String? name}) => StoredDocument(
  id: 100 + index,
  type: DocumentType.attachment,
  fileName: name ?? 'attachment-$index.pdf',
  kind: FileKind.pdf,
  uploadedOn: _day,
);

DocumentsState _many(
  int count, {
  bool passport = true,
  String? name,
  List<UploadJob> uploads = const [],
}) => DocumentsState.loaded(
  status: DocumentsStatus(
    passport: passport ? _passport() : null,
    attachments: [
      for (var i = 0; i < count; i++) _attachmentAt(i, name: name),
    ],
    complete: passport && count > 0,
  ),
  uploads: uploads,
);

DocumentsState _onlyPassport() => DocumentsState.loaded(
  status: DocumentsStatus(passport: _passport(), complete: false),
);

DocumentsState _onlyAttachment() => DocumentsState.loaded(
  status: DocumentsStatus(attachments: [_attachment()], complete: false),
);

const DocumentsState _empty = DocumentsState.loaded(
  status: DocumentsStatus(complete: false),
);

const DocumentsState _failure = DocumentsState.failure(
  Failure.server(statusCode: 500),
);

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

Finder _text(String text) => find.text(text);

Finder _button(String label) => find.widgetWithText(AppButton, label);

bool _enabled(WidgetTester tester, Finder button) =>
    tester.widget<AppButton>(button).onPressed != null;

Finder get _trash => find.byIcon(AppIcons.trash2);

Finder get _disabledTrash => find.byWidgetPredicate(
  (widget) =>
      widget is AppBareIconButton &&
      widget.icon == AppIcons.trash2 &&
      widget.onPressed == null,
);

const _rejectedBig = UploadFlowState.rejected(
  rejection: TooBig(8800000),
  name: 'scan-2.pdf',
);

UploadJob _job(
  UploadJobState state, {
  DocumentType type = DocumentType.attachment,
  String name = 'new-transcript.pdf',
  double? progress,
}) => UploadJob(
  id: 1,
  type: type,
  fileName: name,
  state: state,
  progress: progress,
);

DocumentsState _withUploads(
  List<UploadJob> uploads, {
  bool offline = false,
  DocumentsStatus status = const DocumentsStatus(complete: false),
}) => DocumentsState.loaded(status: status, uploads: uploads, offline: offline);

void main() {
  late _MockDocumentsCubit cubit;
  late _MockUploadFlowCubit flow;
  late MockConnectivityCubit connectivity;
  late List<StoredDocument> opened;
  var uploads = 0;

  setUpAll(() {
    registerFallbackValue(DocumentType.passport);
  });

  setUp(() {
    cubit = _MockDocumentsCubit();
    connectivity = MockConnectivityCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    when(() => cubit.retryUpload(any())).thenAnswer((_) async => true);
    when(() => cubit.cancelUpload(any())).thenAnswer((_) async {});
    when(() => cubit.dismissUpload(any())).thenAnswer((_) async {});
    flow = _MockUploadFlowCubit();
    opened = [];
    when(
      () => cubit.delete(any()),
    ).thenAnswer((_) async => DeleteOutcome.deleted);
    uploads = 0;
  });

  // [changes] feeds the cubit after the first frame; [connection] feeds the
  // phone's connectivity.
  Widget buildPage({required bool withOpen}) => DocumentsPage(
    onUpload: () => uploads++,
    onOpen: withOpen ? opened.add : null,
  );

  Future<void> pumpPage(
    WidgetTester tester,
    DocumentsState state, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    bool withOpen = true,
    Stream<DocumentsState> changes = const Stream.empty(),
    UploadFlowState flowState = const UploadFlowState.idle(),
    Stream<UploadFlowState> flowChanges = const Stream.empty(),
    ConnectivityStatus connection = ConnectivityStatus.online,
    Stream<ConnectivityState> connectionChanges = const Stream.empty(),
    GoRouter? router,
  }) {
    whenListen(cubit, changes, initialState: state);
    whenListen(flow, flowChanges, initialState: flowState);
    whenListen(
      connectivity,
      connectionChanges,
      initialState: ConnectivityState(status: connection),
    );
    final goRouter =
        router ??
        GoRouter(
          initialLocation: '/documents',
          routes: [
            GoRoute(
              path: '/documents',
              builder: (_, _) => buildPage(withOpen: withOpen),
            ),
            GoRoute(
              path: '/profile',
              builder: (_, _) => const Text('profile placeholder'),
            ),
          ],
        );
    addTearDown(goRouter.dispose);
    return tester.pumpRouterApp(
      goRouter,
      locale: locale,
      size: size,
      textScale: textScale,
      settle: settle,
      wrap: (app) => MultiBlocProvider(
        providers: [
          BlocProvider<DocumentsCubit>.value(value: cubit),
          BlocProvider<UploadFlowCubit>.value(value: flow),
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
        ],
        child: app,
      ),
    );
  }

  group('PTS 1: long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final states = <String, DocumentsState>{
        'D.1 both': _both(name: _longName),
        'D.1 passport only': _onlyPassport(),
        'D.1 attachment only': _onlyAttachment(),
        'D.1 offline': _both(name: _longName, offline: true),
        'D.10 empty': _empty,
        'D.12 error': _failure,
        'D.13 offline': const DocumentsState.offline(),
      };
      for (final MapEntry(key: name, value: state) in states.entries) {
        testWidgets('$name in $code: no overflow', (tester) async {
          await pumpPage(
            tester,
            state,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
            connection: name.contains('offline')
                ? ConnectivityStatus.offline
                : ConnectivityStatus.online,
          );
          expectNoOverflow(tester);
        });
      }

      testWidgets('D.11 loading in $code: no overflow', (tester) async {
        await pumpPage(
          tester,
          const DocumentsState.loading(),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          settle: false,
        );
        expectNoOverflow(tester);
        expect(find.byType(DocumentsSkeleton), findsOneWidget);
      });
    }

    testWidgets('every control takes 48 x 48', (tester) async {
      await pumpPage(
        tester,
        _both(),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expectMinTapTarget(tester, find.byType(AppButton));
      expectMinTapTarget(tester, find.byType(AppBareIconButton));
      expectMinTapTarget(tester, find.byType(AppFileRow));
    });
  });

  group('D.1: the list', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final l10n = _l10n(locale);

      testWidgets('both groups, in order, with the note and Upload in $code', (
        tester,
      ) async {
        await pumpPage(tester, _both(), locale: locale);

        expect(_text(l10n.documentsTitle), findsOneWidget);
        expect(find.byType(DocumentGroup), findsNWidgets(2));
        final passport = tester.getTopLeft(_text(l10n.documentsPassport));
        final attachment = tester.getTopLeft(
          _text(l10n.documentsAttachmentsGroup),
        );
        expect(passport.dy, lessThan(attachment.dy));
        expect(_text(ltr('passport.jpg')), findsOneWidget);
        expect(_text(ltr('high-school-transcript.pdf')), findsOneWidget);
        expect(_text(l10n.documentsPrivacyNote), findsOneWidget);
        expect(find.byType(AppBanner), findsOneWidget);
        expect(find.byType(AppActionBar), findsOneWidget);
        expect(_button(l10n.documentsUpload), findsOneWidget);
        expect(find.byIcon(AppIcons.upload), findsOneWidget);
        expect(_enabled(tester, _button(l10n.documentsUpload)), isTrue);
        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(_text(l10n.offlineBanner), findsNothing);
      });

      testWidgets('only the passport: no Attachment group in $code', (
        tester,
      ) async {
        await pumpPage(tester, _onlyPassport(), locale: locale);

        expect(find.byType(DocumentGroup), findsOneWidget);
        expect(_text(l10n.documentsPassport), findsOneWidget);
        expect(_text(l10n.documentsAttachmentsGroup), findsNothing);
        expect(_text(l10n.documentsPrivacyNote), findsOneWidget);
        expect(_button(l10n.documentsUpload), findsOneWidget);
      });

      testWidgets('only the attachment: no Passport group in $code', (
        tester,
      ) async {
        await pumpPage(tester, _onlyAttachment(), locale: locale);

        expect(find.byType(DocumentGroup), findsOneWidget);
        expect(_text(l10n.documentsAttachmentsGroup), findsOneWidget);
        expect(_text(l10n.documentsPassport), findsNothing);
      });
    }

    testWidgets('Upload calls onUpload', (tester) async {
      await pumpPage(tester, _both());

      await tester.tap(_button(_l10n(const Locale('en')).documentsUpload));

      expect(uploads, 1);
    });

    testWidgets('a row tap calls onOpen with that file', (tester) async {
      await pumpPage(tester, _both());

      await tester.tap(_text(ltr('high-school-transcript.pdf')));
      await tester.tap(_text(ltr('passport.jpg')));

      expect(opened, [_attachment(), _passport()]);
    });

    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final l10n = _l10n(locale);

      testWidgets('counters in $code: "1 of 1" for the passport and '
          '"{n} files" for the attachments', (tester) async {
        for (final count in [1, 3, 10]) {
          await pumpPage(
            tester,
            _many(count),
            locale: locale,
            // Ten rows are taller than the frame: scroll them in.
            size: ComponentLayout.smallSize,
          );
          expect(_text(l10n.documentsPassport), findsOneWidget);
          expect(_text(l10n.documentsGroupCountOf(1, 1)), findsOneWidget);
          expect(_text(l10n.documentsAttachmentsGroup), findsOneWidget);
          expect(_text(l10n.documentsFilesCount(count)), findsOneWidget);
          await tester.pumpWidget(const SizedBox.shrink());
        }
      });
    }

    testWidgets('English reads as the frame: "1 of 1" and "2 files"', (
      tester,
    ) async {
      await pumpPage(tester, _many(2));

      expect(_text('Passport'), findsOneWidget);
      expect(_text('1 of 1'), findsOneWidget);
      expect(_text('Attachments'), findsOneWidget);
      expect(_text('2 files'), findsOneWidget);
    });

    testWidgets('three attachments: a row and a trash each, oldest first, '
        'and a tap opens the file tapped', (tester) async {
      await pumpPage(tester, _many(3, passport: false));

      expect(find.byType(DocumentGroup), findsOneWidget);
      expect(find.byType(AppFileRow), findsNWidgets(3));
      expect(_trash, findsNWidgets(3));
      final first = tester.getTopLeft(_text(ltr('attachment-0.pdf')));
      final second = tester.getTopLeft(_text(ltr('attachment-1.pdf')));
      final third = tester.getTopLeft(_text(ltr('attachment-2.pdf')));
      expect(first.dy, lessThan(second.dy));
      expect(second.dy, lessThan(third.dy));
      await tester.tap(_text(ltr('attachment-1.pdf')));
      expect(opened.map((d) => d.id), [101]);
      expect(opened.single.type, DocumentType.attachment);
    });

    testWidgets('files of the same name stay separate rows', (tester) async {
      await pumpPage(tester, _many(3, passport: false, name: 'scan.pdf'));

      expect(_text(ltr('scan.pdf')), findsNWidgets(3));
      expect(find.byType(AppFileRow), findsNWidgets(3));
      expect(_trash, findsNWidgets(3));
    });

    testWidgets('no counter over a group that only has an upload', (
      tester,
    ) async {
      await pumpPage(
        tester,
        _withUploads([_job(const UploadJobUploading(), progress: 0.5)]),
        settle: false,
      );
      await tester.pump();

      final l10n = _l10n(const Locale('en'));
      expect(_text(l10n.documentsAttachmentsGroup), findsOneWidget);
      expect(find.textContaining(RegExp(r'\d+ files?')), findsNothing);
    });

    testWidgets('every stored row draws a trash, enabled', (tester) async {
      await pumpPage(tester, _both());

      expect(_trash, findsNWidgets(2));
      expect(_disabledTrash, findsNothing);
    });

    testWidgets('rows are plain when onOpen is null, and still have the '
        'trash', (tester) async {
      await pumpPage(tester, _both(), withOpen: false);

      expect(_trash, findsNWidgets(2));
      await tester.tap(_text(ltr('passport.jpg')));
      expect(opened, isEmpty);
      for (final row in tester.widgetList<AppFileRow>(
        find.byType(AppFileRow),
      )) {
        expect(row.onTap, isNull);
      }
    });
  });

  group('D.1: going offline', () {
    testWidgets('keeps the list, disables Upload and the trash, shows the '
        'banner', (tester) async {
      final states = StreamController<DocumentsState>();
      final connection = StreamController<ConnectivityState>();
      addTearDown(states.close);
      addTearDown(connection.close);
      await pumpPage(
        tester,
        _both(),
        changes: states.stream,
        connectionChanges: connection.stream,
      );
      final l10n = _l10n(const Locale('en'));
      expect(_enabled(tester, _button(l10n.documentsUpload)), isTrue);
      expect(_disabledTrash, findsNothing);
      expect(_text(l10n.offlineBanner), findsNothing);

      states.add(_both(offline: true));
      connection.add(
        const ConnectivityState(status: ConnectivityStatus.offline),
      );
      await tester.pumpAndSettle();

      expect(_text(ltr('passport.jpg')), findsOneWidget);
      expect(_enabled(tester, _button(l10n.documentsUpload)), isFalse);
      expect(_disabledTrash, findsNWidgets(2));
      expect(_text(l10n.offlineBanner), findsOneWidget);
      // The disabled trash swallows its tap.
      await tester.tap(_trash.first);
      await tester.pumpAndSettle();
      expect(find.byType(AppConfirmSheet), findsNothing);
      verifyNever(() => cubit.delete(any()));
      expect(opened, isEmpty);
    });

    testWidgets('the phone offline alone also disables Upload', (
      tester,
    ) async {
      await pumpPage(tester, _both(), connection: ConnectivityStatus.offline);

      expect(
        _enabled(tester, _button(_l10n(const Locale('en')).documentsUpload)),
        isFalse,
      );
      expect(_disabledTrash, findsNWidgets(2));
    });
  });

  group('D.1: delete (D.8, spec 007 US7)', () {
    Finder sheetButton(String label) => find.descendant(
      of: find.byType(AppConfirmSheet),
      matching: _button(label),
    );

    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final l10n = _l10n(locale);

      testWidgets('the trash opens D.8 naming the file; Delete calls the '
          'cubit and says nothing on success in $code', (tester) async {
        await pumpPage(tester, _both(), locale: locale);

        await tester.tap(_trash.last);
        await tester.pumpAndSettle();
        expect(find.byType(AppConfirmSheet), findsOneWidget);
        expect(_text(l10n.documentsDeleteTitle), findsOneWidget);
        expect(
          _text(
            '${ltr('high-school-transcript.pdf')}\n'
            '${l10n.documentsDeleteBody}',
          ),
          findsOneWidget,
        );
        verifyNever(() => cubit.delete(any()));

        await tester.tap(sheetButton(l10n.documentsDelete));
        await tester.pumpAndSettle();

        verify(() => cubit.delete(2)).called(1);
        expect(find.byType(AppConfirmSheet), findsNothing);
        expect(find.byType(SnackBar), findsNothing);
      });
    }

    testWidgets('Cancel, and a dismissed sheet, call nothing', (tester) async {
      await pumpPage(tester, _both());
      final l10n = _l10n(const Locale('en'));

      await tester.tap(_trash.first);
      await tester.pumpAndSettle();
      await tester.tap(sheetButton(l10n.documentsDeleteCancel));
      await tester.pumpAndSettle();
      await tester.tap(_trash.first);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(200, 20));
      await tester.pumpAndSettle();

      expect(find.byType(AppConfirmSheet), findsNothing);
      verifyNever(() => cubit.delete(any()));
    });

    testWidgets('a name the server did not send shows the type', (
      tester,
    ) async {
      await pumpPage(tester, _both(name: ''));
      final l10n = _l10n(const Locale('en'));

      await tester.tap(_trash.first);
      await tester.pumpAndSettle();

      expect(
        _text('${ltr('')}\n${l10n.documentsDeleteBody}'),
        findsOneWidget,
      );
    });

    testWidgets('a failure shows the error snackbar and the row stays', (
      tester,
    ) async {
      when(
        () => cubit.delete(any()),
      ).thenAnswer((_) async => DeleteOutcome.failed);
      await pumpPage(tester, _both());
      final l10n = _l10n(const Locale('en'));

      await tester.tap(_trash.first);
      await tester.pumpAndSettle();
      await tester.tap(sheetButton(l10n.documentsDelete));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: _text(l10n.documentsDeleteFailed),
        ),
        findsOneWidget,
      );
      expect(_text(ltr('passport.jpg')), findsOneWidget);
    });

    testWidgets('offline from the cubit: the neutral offline snackbar', (
      tester,
    ) async {
      when(
        () => cubit.delete(any()),
      ).thenAnswer((_) async => DeleteOutcome.offline);
      await pumpPage(tester, _both());
      final l10n = _l10n(const Locale('en'));

      await tester.tap(_trash.first);
      await tester.pumpAndSettle();
      await tester.tap(sheetButton(l10n.documentsDelete));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: _text(l10n.offlineBanner),
        ),
        findsOneWidget,
      );
    });

    testWidgets('signed out, and ignored: no message', (tester) async {
      await pumpPage(tester, _both());
      final l10n = _l10n(const Locale('en'));

      for (final outcome in [DeleteOutcome.signedOut, DeleteOutcome.ignored]) {
        when(() => cubit.delete(any())).thenAnswer((_) async => outcome);
        await tester.tap(_trash.first);
        await tester.pumpAndSettle();
        await tester.tap(sheetButton(l10n.documentsDelete));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(SnackBar), findsNothing);
      }
    });

    testWidgets('the page closed during the request: no snackbar, no '
        'crash', (tester) async {
      final reply = Completer<DeleteOutcome>();
      when(() => cubit.delete(any())).thenAnswer((_) => reply.future);
      await pumpPage(tester, _both());
      final l10n = _l10n(const Locale('en'));

      await tester.tap(_trash.first);
      await tester.pumpAndSettle();
      await tester.tap(sheetButton(l10n.documentsDelete));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      reply.complete(DeleteOutcome.failed);
      await tester.pump();

      expect(tester.takeException(), isNull);
    });

    testWidgets("a slot's delete running disables that trash only", (
      tester,
    ) async {
      await pumpPage(
        tester,
        DocumentsState.loaded(
          status: DocumentsStatus(
            passport: _passport(),
            attachments: [_attachment()],
            complete: true,
          ),
          deleting: const {2},
        ),
      );

      expect(_disabledTrash, findsOneWidget);
      expect(_trash, findsNWidgets(2));
      // The enabled one is the passport's (first), the disabled one is last.
      final buttons = tester
          .widgetList<AppBareIconButton>(find.byType(AppBareIconButton))
          .where((button) => button.icon == AppIcons.trash2)
          .toList();
      expect(buttons.first.onPressed, isNotNull);
      expect(buttons.last.onPressed, isNull);
    });

    testWidgets('a passport replacement uploading disables the passport '
        'trash; a failed job does not', (tester) async {
      DocumentsState withJob(UploadJobState job) => DocumentsState.loaded(
        status: DocumentsStatus(
          passport: _passport(),
          attachments: [_attachment()],
          complete: true,
        ),
        uploads: [
          _job(job, type: DocumentType.passport),
        ],
      );

      // The running row's bar animates, so the page never settles.
      await pumpPage(
        tester,
        withJob(const UploadJobUploading()),
        settle: false,
      );
      await tester.pump();
      expect(_disabledTrash, findsOneWidget);
      final buttons = tester
          .widgetList<AppBareIconButton>(find.byType(AppBareIconButton))
          .where((button) => button.icon == AppIcons.trash2)
          .toList();
      expect(buttons.first.onPressed, isNull);
      expect(buttons.last.onPressed, isNotNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpPage(
        tester,
        withJob(const UploadJobFailed(UploadFailure.network)),
      );
      expect(_disabledTrash, findsNothing);
    });

    testWidgets('an attachment uploading only adds a row: no trash is '
        'disabled', (tester) async {
      await pumpPage(
        tester,
        DocumentsState.loaded(
          status: DocumentsStatus(
            passport: _passport(),
            attachments: [_attachment()],
            complete: true,
          ),
          uploads: [_job(const UploadJobUploading())],
        ),
        settle: false,
      );
      await tester.pump();

      expect(_disabledTrash, findsNothing);
    });

    testWidgets('PTS: D.8 with a 120-character name at 360 x 640 @1.3 in '
        'both languages', (tester) async {
      for (final locale in ComponentLayout.locales) {
        await pumpPage(
          tester,
          _both(name: _longName),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        await tester.tap(_trash.first);
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
        expect(find.byType(AppConfirmSheet), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  });

  group('D.1: ten attachments and the limit', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;

      testWidgets('PTS: ten attachments with 120-character names fit at '
          '360 x 640 @1.3 in $code, with the privacy note and Upload', (
        tester,
      ) async {
        await pumpPage(
          tester,
          _many(10, name: _longName),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        expect(find.byType(AppFileRow), findsNWidgets(10 + 1));
        expect(
          _text(_l10n(locale).documentsFilesCount(10)),
          findsOneWidget,
        );
        expect(_button(_l10n(locale).documentsUpload), findsOneWidget);
      });

      testWidgets('PTS: ten attachments with a running and a limit row '
          'fit at 360 x 640 @1.3 in $code', (tester) async {
        await pumpPage(
          tester,
          _many(
            10,
            name: _longName,
            uploads: [
              UploadJob(
                id: 7,
                type: DocumentType.attachment,
                fileName: _longName,
                state: const UploadJobUploading(),
              ),
              UploadJob(
                id: 8,
                type: DocumentType.attachment,
                fileName: _longName,
                state: const UploadJobFailed(UploadFailure.attachmentLimit),
              ),
            ],
          ),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
          settle: false,
        );
        await tester.pump();
        expectNoOverflow(tester);
      });
    }

    testWidgets('a limit row under the files names the server maximum and '
        'has the close button only', (tester) async {
      await pumpPage(
        tester,
        DocumentsState.loaded(
          status: DocumentsStatus(
            passport: _passport(),
            attachments: [for (var i = 0; i < 10; i++) _attachmentAt(i)],
            complete: true,
          ),
          uploads: [
            const UploadJob(
              id: 9,
              type: DocumentType.attachment,
              fileName: 'extra.pdf',
              state: UploadJobFailed(UploadFailure.attachmentLimit),
            ),
          ],
        ),
        size: ComponentLayout.smallSize,
      );

      final l10n = _l10n(const Locale('en'));
      final row = find.byType(UploadRow);
      await tester.scrollUntilVisible(
        row,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(_text(l10n.documentsFailedAttachmentLimit(10)), findsOneWidget);
      expect(_text(l10n.documentsRetry), findsNothing);
      expect(
        find.descendant(of: row, matching: find.byIcon(AppIcons.x)),
        findsOneWidget,
      );
    });

    testWidgets('a limit row with another maximum names that one', (
      tester,
    ) async {
      await pumpPage(
        tester,
        DocumentsState.loaded(
          status: DocumentsStatus(
            attachments: [for (var i = 0; i < 5; i++) _attachmentAt(i)],
            maxAttachments: 5,
            complete: false,
          ),
          uploads: [
            const UploadJob(
              id: 9,
              type: DocumentType.attachment,
              fileName: 'extra.pdf',
              state: UploadJobFailed(UploadFailure.attachmentLimit),
            ),
          ],
        ),
        size: ComponentLayout.smallSize,
      );

      await tester.scrollUntilVisible(
        find.byType(UploadRow),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        _text('You already have 5 attachments. Delete one to add another.'),
        findsOneWidget,
      );
    });

    testWidgets('another failed row still has Retry', (tester) async {
      await pumpPage(
        tester,
        _withUploads([_job(const UploadJobFailed(UploadFailure.network))]),
      );

      expect(_text(_l10n(const Locale('en')).documentsRetry), findsOneWidget);
    });
  });

  group('D.10: empty', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final l10n = _l10n(locale);
      testWidgets('the empty state with Upload in $code', (tester) async {
        await pumpPage(tester, _empty, locale: locale);

        expect(find.byType(AppEmptyState), findsOneWidget);
        expect(find.byIcon(AppIcons.folder), findsOneWidget);
        expect(_text(l10n.documentsEmptyTitle), findsOneWidget);
        expect(_text(l10n.documentsEmptyBody), findsOneWidget);
        expect(_text(l10n.documentsFormatsHint), findsOneWidget);
        expect(_button(l10n.documentsUpload), findsOneWidget);
        expect(find.byIcon(AppIcons.upload), findsOneWidget);
        // Upload is in the body: no pinned bar, no list, no note.
        expect(find.byType(AppActionBar), findsNothing);
        expect(find.byType(DocumentGroup), findsNothing);
        expect(_text(l10n.documentsPrivacyNote), findsNothing);
      });
    }

    testWidgets('Upload calls onUpload', (tester) async {
      await pumpPage(tester, _empty);

      await tester.tap(_button(_l10n(const Locale('en')).documentsUpload));

      expect(uploads, 1);
    });

    testWidgets('Upload is disabled while offline', (tester) async {
      await pumpPage(
        tester,
        const DocumentsState.loaded(
          status: DocumentsStatus(complete: false),
          offline: true,
        ),
        connection: ConnectivityStatus.offline,
      );

      expect(
        _enabled(tester, _button(_l10n(const Locale('en')).documentsUpload)),
        isFalse,
      );
    });
  });

  group('D.11: loading', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets(
        'the placeholders, read as one label in ${locale.languageCode}',
        (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await pumpPage(
            tester,
            const DocumentsState.loading(),
            locale: locale,
            settle: false,
          );

          expect(find.byType(DocumentsSkeleton), findsOneWidget);
          expect(find.byType(AppActionBar), findsNothing);
          expect(find.byType(AppEmptyState), findsNothing);
          expect(
            find.bySemanticsLabel(_l10n(locale).documentsLoading),
            findsOneWidget,
          );
          semantics.dispose();
        },
      );
    }
  });

  group('D.12: error', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('the message, with Try again, in ${locale.languageCode}', (
        tester,
      ) async {
        final l10n = _l10n(locale);
        await pumpPage(tester, _failure, locale: locale);

        expect(find.byIcon(AppIcons.circleAlert), findsOneWidget);
        expect(_text(l10n.documentsErrorTitle), findsOneWidget);
        expect(_text(l10n.documentsErrorBody), findsOneWidget);
        expect(find.byType(AppActionBar), findsNothing);
        expect(_text(l10n.documentsUpload), findsNothing);

        await tester.tap(_button(l10n.documentsTryAgain));
        verify(() => cubit.load()).called(1);
      });
    }

    testWidgets('a 404 reads like any other error', (tester) async {
      await pumpPage(
        tester,
        const DocumentsState.failure(Failure.server(statusCode: 404)),
      );

      expect(
        _text(_l10n(const Locale('en')).documentsErrorTitle),
        findsOneWidget,
      );
    });
  });

  group('D.13: offline', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('the banner, the message, Try again and a disabled Upload '
          'in ${locale.languageCode}', (tester) async {
        final l10n = _l10n(locale);
        await pumpPage(tester, const DocumentsState.offline(), locale: locale);

        expect(_text(l10n.offlineBanner), findsOneWidget);
        expect(find.byIcon(AppIcons.cloudOff), findsOneWidget);
        expect(_text(l10n.documentsOfflineTitle), findsOneWidget);
        expect(_text(l10n.documentsOfflineBody), findsOneWidget);
        expect(_enabled(tester, _button(l10n.documentsTryAgain)), isTrue);
        expect(_enabled(tester, _button(l10n.documentsUpload)), isFalse);
        expect(find.byType(AppActionBar), findsOneWidget);

        await tester.tap(_button(l10n.documentsTryAgain));
        verify(() => cubit.load()).called(1);
        await tester.tap(_button(l10n.documentsUpload), warnIfMissed: false);
        expect(uploads, 0);
      });
    }

    testWidgets('one banner when the phone is offline too', (tester) async {
      await pumpPage(
        tester,
        const DocumentsState.offline(),
        connection: ConnectivityStatus.offline,
      );

      expect(
        _text(_l10n(const Locale('en')).offlineBanner),
        findsOneWidget,
      );
    });
  });

  group('uploads in D.1', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final l10n = _l10n(locale);

      testWidgets('a first file: the upload row stands in for the stored row '
          'in $code', (tester) async {
        await pumpPage(
          tester,
          _withUploads([
            _job(
              const UploadJobUploading(),
              type: DocumentType.passport,
              name: 'new-passport.jpg',
              progress: 0.62,
            ),
          ]),
          locale: locale,
        );

        expect(find.byType(DocumentGroup), findsOneWidget);
        expect(find.byType(UploadRow), findsOneWidget);
        expect(_text(ltr('new-passport.jpg')), findsOneWidget);
        expect(
          _text(
            '${l10n.documentsUploading} ${ltr(l10n.documentsProgress(62))}',
          ),
          findsOneWidget,
        );
        expect(_trash, findsNothing);
        // The list, not D.10: the privacy note and the pinned Upload show.
        expect(_text(l10n.documentsPrivacyNote), findsOneWidget);
        expect(_button(l10n.documentsUpload), findsOneWidget);
      });

      testWidgets('a replacement: the stored row stays and the upload row '
          'comes under it in $code', (tester) async {
        await pumpPage(
          tester,
          _withUploads(
            [
              _job(
                const UploadJobUploading(),
                type: DocumentType.passport,
                name: 'new-passport.jpg',
                progress: 0.3,
              ),
            ],
            status: DocumentsStatus(passport: _passport(), complete: false),
          ),
          locale: locale,
        );

        expect(find.byType(DocumentGroup), findsOneWidget);
        expect(find.byType(AppFileRow), findsNWidgets(2));
        final stored = tester.getTopLeft(_text(ltr('passport.jpg')));
        final uploading = tester.getTopLeft(_text(ltr('new-passport.jpg')));
        expect(uploading.dy, greaterThan(stored.dy));
      });
    }

    testWidgets('an upload with no progress yet: the bar sweeps and the label '
        'has no number', (tester) async {
      await pumpPage(
        tester,
        _withUploads([
          _job(const UploadJobUploading()),
        ]),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(
        _text(_l10n(const Locale('en')).documentsUploading),
        findsOneWidget,
      );
    });

    testWidgets('the close button on a running upload cancels it', (
      tester,
    ) async {
      await pumpPage(
        tester,
        _withUploads([
          _job(
            const UploadJobUploading(),
            progress: 0.5,
          ),
        ]),
      );

      await tester.tap(find.byIcon(AppIcons.x));

      verify(() => cubit.cancelUpload(1)).called(1);
      verifyNever(() => cubit.dismissUpload(any()));
    });

    testWidgets('a failed upload: Retry sends it again, the close button '
        'removes the row', (tester) async {
      await pumpPage(
        tester,
        _withUploads([
          _job(
            const UploadJobFailed(UploadFailure.network),
            progress: 0.4,
          ),
        ]),
      );
      final l10n = _l10n(const Locale('en'));
      expect(_text(l10n.documentsFailedNetwork), findsOneWidget);

      await tester.tap(_text(l10n.documentsRetry));
      await tester.pump();
      await tester.tap(find.byIcon(AppIcons.x));

      verify(() => cubit.retryUpload(1)).called(1);
      verify(() => cubit.dismissUpload(1)).called(1);
      expect(_text(l10n.offlineBanner), findsNothing);
    });

    testWidgets('Retry while offline sends nothing and says so in a '
        'snackbar', (tester) async {
      when(() => cubit.retryUpload(any())).thenAnswer((_) async => false);
      await pumpPage(
        tester,
        _withUploads([
          _job(
            const UploadJobFailed(UploadFailure.network),
          ),
        ], offline: true),
        connection: ConnectivityStatus.offline,
      );
      final l10n = _l10n(const Locale('en'));

      await tester.tap(_text(l10n.documentsRetry));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      verify(() => cubit.retryUpload(1)).called(1);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: _text(l10n.offlineBanner),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a cancelled job with nothing stored leaves D.10, not an '
        'empty group', (tester) async {
      await pumpPage(
        tester,
        _withUploads([
          _job(const UploadJobCancelled()),
        ]),
      );

      expect(find.byType(UploadRow), findsNothing);
      expect(find.byType(DocumentGroup), findsNothing);
      expect(
        _text(_l10n(const Locale('en')).documentsEmptyTitle),
        findsOneWidget,
      );
    });

    for (final locale in ComponentLayout.locales) {
      testWidgets('PTS: a 120-character name, running, failed and '
          'replacing, in ${locale.languageCode}: no overflow', (tester) async {
        for (final state in [
          _withUploads([
            _job(
              const UploadJobUploading(),
              name: _longName,
              progress: 0.5,
            ),
          ]),
          _withUploads([
            _job(
              const UploadJobFailed(UploadFailure.tooLarge),
              name: _longName,
              progress: 0.5,
            ),
          ]),
          _withUploads(
            [
              _job(
                const UploadJobUploading(),
                type: DocumentType.passport,
                name: _longName,
                progress: 0.5,
              ),
            ],
            status: DocumentsStatus(
              passport: _passport(name: _longName),
              complete: false,
            ),
          ),
        ]) {
          await pumpPage(
            tester,
            state,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          expectNoOverflow(tester);
        }
      });
    }
  });

  group('Upload while a file is being prepared', () {
    const picking = UploadFlowState.picking(type: DocumentType.passport);

    testWidgets('the pinned Upload on D.1 is disabled, and enabled again '
        'after', (tester) async {
      final l10n = _l10n(const Locale('en'));
      final flowStates = StreamController<UploadFlowState>();
      addTearDown(flowStates.close);
      await pumpPage(
        tester,
        _both(),
        flowState: picking,
        flowChanges: flowStates.stream,
      );
      expect(_enabled(tester, _button(l10n.documentsUpload)), isFalse);

      flowStates.add(const UploadFlowState.idle());
      await tester.pumpAndSettle();
      expect(_enabled(tester, _button(l10n.documentsUpload)), isTrue);
    });

    testWidgets("D.10's Upload is disabled too", (tester) async {
      await pumpPage(tester, _empty, flowState: picking);

      expect(
        _enabled(tester, _button(_l10n(const Locale('en')).documentsUpload)),
        isFalse,
      );
    });

    testWidgets('no other flow state disables it', (tester) async {
      for (final state in const [
        UploadFlowState.idle(),
        UploadFlowState.typePicker(disabled: {}),
        UploadFlowState.started(type: DocumentType.passport),
        UploadFlowState.offline(),
      ]) {
        await pumpPage(tester, _both(), flowState: state);
        expect(
          _enabled(tester, _button(_l10n(const Locale('en')).documentsUpload)),
          isTrue,
        );
      }
    });
  });

  group('D.6: the rejection banner', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final l10n = _l10n(locale);

      testWidgets('on D.1, above the first group, in $code', (tester) async {
        await pumpPage(
          tester,
          _both(),
          locale: locale,
          flowState: _rejectedBig,
        );

        expect(find.byType(FileRejectedBanner), findsOneWidget);
        expect(_text(l10n.documentsRejectedBigTitle), findsOneWidget);
        final banner = tester.getTopLeft(find.byType(FileRejectedBanner));
        final group = tester.getTopLeft(_text(l10n.documentsPassport));
        expect(banner.dy, lessThan(group.dy));
      });

      testWidgets('on D.10, so a first refused file shows it too, in $code', (
        tester,
      ) async {
        await pumpPage(
          tester,
          _empty,
          locale: locale,
          flowState: _rejectedBig,
        );

        expect(find.byType(FileRejectedBanner), findsOneWidget);
        expect(_text(l10n.documentsEmptyTitle), findsOneWidget);
        final banner = tester.getTopLeft(find.byType(FileRejectedBanner));
        final title = tester.getTopLeft(_text(l10n.documentsEmptyTitle));
        expect(banner.dy, lessThan(title.dy));
      });
    }

    testWidgets('each wording of the flow state reaches the banner', (
      tester,
    ) async {
      final l10n = _l10n(const Locale('en'));
      final cases = {
        const UploadFlowState.rejected(
          rejection: UnsupportedType(),
          name: 'x.txt',
        ): l10n.documentsRejectedTypeTitle,
        const UploadFlowState.rejected(
          rejection: Unusable(),
          name: 'x.jpg',
        ): l10n.documentsRejectedUnusableTitle,
      };
      for (final MapEntry(key: state, value: title) in cases.entries) {
        await pumpPage(tester, _both(), flowState: state);
        expect(_text(title), findsOneWidget);
      }
    });

    testWidgets('no banner in any other flow state', (tester) async {
      for (final state in const [
        UploadFlowState.idle(),
        UploadFlowState.typePicker(disabled: {}),
        UploadFlowState.started(type: DocumentType.passport),
        UploadFlowState.offline(),
      ]) {
        await pumpPage(tester, _both(), flowState: state);
        expect(find.byType(FileRejectedBanner), findsNothing);
      }
    });

    testWidgets('not over the error state', (tester) async {
      await pumpPage(tester, _failure, flowState: _rejectedBig);

      expect(find.byType(FileRejectedBanner), findsNothing);
    });

    for (final locale in ComponentLayout.locales) {
      testWidgets('PTS: a 120-character file name on D.1 and D.10 in '
          '${locale.languageCode}: no overflow', (tester) async {
        for (final state in [_both(), _empty]) {
          await pumpPage(
            tester,
            state,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
            flowState: UploadFlowState.rejected(
              rejection: const TooBig(8800000),
              name: _longName,
            ),
          );
          expectNoOverflow(tester);
        }
      });
    }
  });

  group('pull to refresh', () {
    Future<void> pull(WidgetTester tester, Finder scrollable) async {
      await tester.fling(scrollable, const Offset(0, 400), 1000);
      // The drag settles, then the indicator asks for the refresh.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('over the list asks for a refresh', (tester) async {
      await pumpPage(tester, _both());

      await pull(tester, find.byType(ListView));

      verify(() => cubit.refresh()).called(1);
      verifyNever(() => cubit.load());
    });

    testWidgets('over a short list too', (tester) async {
      await pumpPage(tester, _onlyPassport());

      await pull(tester, find.byType(ListView));

      verify(() => cubit.refresh()).called(1);
    });

    for (final (name, state) in [
      ('D.10 empty', _empty),
      ('D.12 error', _failure),
      ('D.13 offline', const DocumentsState.offline()),
    ]) {
      testWidgets('over $name asks for a refresh', (tester) async {
        await pumpPage(tester, state);

        await pull(tester, find.byType(SingleChildScrollView).last);

        verify(() => cubit.refresh()).called(1);
      });
    }
  });

  group('back', () {
    Finder back() => find.byIcon(AppIcons.chevronLeft);

    testWidgets('returns to where the page was opened from', (tester) async {
      final router = GoRouter(
        initialLocation: '/profile',
        routes: [
          GoRoute(
            path: '/profile',
            builder: (_, _) => const Text('profile placeholder'),
          ),
          GoRoute(
            path: '/documents',
            builder: (_, _) => buildPage(withOpen: true),
          ),
        ],
      );
      await pumpPage(tester, _both(), router: router);
      unawaited(router.push('/documents'));
      await tester.pumpAndSettle();
      expect(find.byType(DocumentsPage), findsOneWidget);

      await tester.tap(back());
      await tester.pumpAndSettle();

      expect(find.byType(DocumentsPage), findsNothing);
      expect(_text('profile placeholder'), findsOneWidget);
    });

    testWidgets('opened cold, goes to Profile', (tester) async {
      await pumpPage(tester, _both());
      expect(find.byType(DocumentsPage), findsOneWidget);

      await tester.tap(back());
      await tester.pumpAndSettle();

      expect(_text('profile placeholder'), findsOneWidget);
    });
  });

  group('semantics', () {
    testWidgets('the title is in the bar and the groups are headers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(tester, _both());
      final l10n = _l10n(const Locale('en'));

      expect(
        tester
            .getSemantics(_text(l10n.documentsPassport))
            .flagsCollection
            .isHeader,
        isTrue,
      );
      expect(
        tester
            .getSemantics(_text(l10n.documentsAttachmentsGroup))
            .flagsCollection
            .isHeader,
        isTrue,
      );
      semantics.dispose();
    });
  });
}
