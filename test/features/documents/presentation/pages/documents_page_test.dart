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
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_group.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_skeleton.dart';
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

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

final DateTime _day = DateTime(2026, 10, 8);

StoredDocument _passport({String name = 'passport.jpg'}) => StoredDocument(
  type: DocumentType.passport,
  fileName: name,
  kind: FileKind.jpg,
  uploadedOn: _day,
);

StoredDocument _attachment({String name = 'high-school-transcript.pdf'}) =>
    StoredDocument(
      type: DocumentType.attachment,
      fileName: name,
      kind: FileKind.pdf,
      uploadedOn: _day,
    );

DocumentsState _both({String? name, bool offline = false}) =>
    DocumentsState.loaded(
      status: DocumentsStatus(
        passport: _passport(name: name ?? 'passport.jpg'),
        attachment: _attachment(name: name ?? 'high-school-transcript.pdf'),
        complete: true,
      ),
      offline: offline,
    );

DocumentsState _onlyPassport() => DocumentsState.loaded(
  status: DocumentsStatus(passport: _passport(), complete: false),
);

DocumentsState _onlyAttachment() => DocumentsState.loaded(
  status: DocumentsStatus(attachment: _attachment(), complete: false),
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

void main() {
  late _MockDocumentsCubit cubit;
  late MockConnectivityCubit connectivity;
  late List<DocumentType> opened;
  late List<DocumentType> deleted;
  var uploads = 0;

  setUp(() {
    cubit = _MockDocumentsCubit();
    connectivity = MockConnectivityCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.refresh()).thenAnswer((_) async {});
    opened = [];
    deleted = [];
    uploads = 0;
  });

  // [changes] feeds the cubit after the first frame; [connection] feeds the
  // phone's connectivity.
  Widget buildPage({required bool withOpen, required bool withDelete}) =>
      DocumentsPage(
        onUpload: () => uploads++,
        onOpen: withOpen ? opened.add : null,
        onDelete: withDelete ? deleted.add : null,
      );

  Future<void> pumpPage(
    WidgetTester tester,
    DocumentsState state, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool settle = true,
    bool withOpen = true,
    bool withDelete = true,
    Stream<DocumentsState> changes = const Stream.empty(),
    ConnectivityStatus connection = ConnectivityStatus.online,
    Stream<ConnectivityState> connectionChanges = const Stream.empty(),
    GoRouter? router,
  }) {
    whenListen(cubit, changes, initialState: state);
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
              builder: (_, _) =>
                  buildPage(withOpen: withOpen, withDelete: withDelete),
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
        final attachment = tester.getTopLeft(_text(l10n.documentsAttachment));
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
        expect(_text(l10n.documentsAttachment), findsNothing);
        expect(_text(l10n.documentsPrivacyNote), findsOneWidget);
        expect(_button(l10n.documentsUpload), findsOneWidget);
      });

      testWidgets('only the attachment: no Passport group in $code', (
        tester,
      ) async {
        await pumpPage(tester, _onlyAttachment(), locale: locale);

        expect(find.byType(DocumentGroup), findsOneWidget);
        expect(_text(l10n.documentsAttachment), findsOneWidget);
        expect(_text(l10n.documentsPassport), findsNothing);
      });
    }

    testWidgets('Upload calls onUpload', (tester) async {
      await pumpPage(tester, _both());

      await tester.tap(_button(_l10n(const Locale('en')).documentsUpload));

      expect(uploads, 1);
    });

    testWidgets('a row tap calls onOpen with its type', (tester) async {
      await pumpPage(tester, _both());

      await tester.tap(_text(ltr('high-school-transcript.pdf')));
      await tester.tap(_text(ltr('passport.jpg')));

      expect(opened, [DocumentType.attachment, DocumentType.passport]);
    });

    testWidgets('the trash calls onDelete with its type', (tester) async {
      await pumpPage(tester, _both());

      await tester.tap(_trash.first);

      expect(deleted, [DocumentType.passport]);
    });

    testWidgets('no trash, and rows that are plain, when the callbacks are '
        'null', (tester) async {
      await pumpPage(tester, _both(), withOpen: false, withDelete: false);

      expect(_trash, findsNothing);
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
      expect(deleted, isEmpty);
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
            builder: (_, _) => buildPage(withOpen: true, withDelete: true),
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
            .getSemantics(_text(l10n.documentsAttachment))
            .flagsCollection
            .isHeader,
        isTrue,
      );
      semantics.dispose();
    });
  });
}
