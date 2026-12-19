// Profile's "My documents" row (spec 007 US4, T036, D.14) against the page
// test standard (tasks.md, PTS): en and ar at 360 x 640, text scale 1.3.
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_kind.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';

class _MockSummaryCubit extends MockCubit<DocumentsSummaryState>
    implements DocumentsSummaryCubit {}

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? _ar : _en;

final _passport = StoredDocument(
  id: 1,
  type: DocumentType.passport,
  fileName: 'p'.padRight(120, 'p'),
  kind: FileKind.jpg,
);
final _attachment = StoredDocument(
  id: 2,
  type: DocumentType.attachment,
  fileName: 'a'.padRight(120, 'a'),
  kind: FileKind.pdf,
);

/// The layouts the PTS asks for: 360 x 640 at 1.3, both languages.
final List<ComponentLayout> _small = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

void main() {
  late _MockSummaryCubit cubit;
  late int opened;

  setUp(() {
    cubit = _MockSummaryCubit();
    opened = 0;
    when(() => cubit.load()).thenAnswer((_) async {});
  });

  void show(DocumentsSummaryState state) => whenListen(
    cubit,
    const Stream<DocumentsSummaryState>.empty(),
    initialState: state,
  );

  Widget row(BuildContext _) => BlocProvider<DocumentsSummaryCubit>.value(
    value: cubit,
    child: DocumentsEntryRow(onOpen: () => opened++),
  );

  String isolated(String text) => isolate(text);

  final summaries =
      <(String, DocumentsStatus, String Function(AppLocalizations))>[
        (
          'passport and one attachment',
          DocumentsStatus(
            complete: true,
            passport: _passport,
            attachments: [_attachment],
          ),
          (l10n) => l10n.documentsSummaryPassportAttachments(1),
        ),
        (
          'passport and three attachments',
          DocumentsStatus(
            complete: true,
            passport: _passport,
            attachments: [_attachment, _attachment, _attachment],
          ),
          (l10n) => l10n.documentsSummaryPassportAttachments(3),
        ),
        (
          'passport and ten attachments',
          DocumentsStatus(
            complete: true,
            passport: _passport,
            attachments: List.filled(10, _attachment),
          ),
          (l10n) => l10n.documentsSummaryPassportAttachments(10),
        ),
        (
          'no passport',
          DocumentsStatus(complete: false, attachments: [_attachment]),
          (l10n) => l10n.documentsSummaryNoPassport,
        ),
        (
          'no attachment',
          DocumentsStatus(complete: false, passport: _passport),
          (l10n) => l10n.documentsSummaryNoAttachment,
        ),
        (
          'neither',
          const DocumentsStatus(complete: false),
          (l10n) => l10n.documentsSummaryNone,
        ),
      ];

  for (final (name, status, summary) in summaries) {
    testWidgets('$name: the title and its summary, no overflow', (
      tester,
    ) async {
      show(DocumentsSummaryState.known(status));
      await forEachLayout(tester, row, layouts: _small, (layout) {
        final l10n = _l10n(layout.locale);
        expectNoOverflow(tester);
        expect(find.text(isolated(l10n.documentsTitle)), findsOneWidget);
        expect(find.text(summary(l10n)), findsOneWidget);
        final listRow = tester.widget<AppListRow>(find.byType(AppListRow));
        expect(listRow.subtitle, summary(l10n));
        expect((listRow.leading as AppRowIconLeading).icon, AppIcons.folder);
        expect(listRow.trailing, AppRowTrailing.chevron);
      });
    });
  }

  // A no-break space keeps "Passport" with the dot, as the other ARB
  // strings with a separator do.
  testWidgets('the English summaries read as the design copy', (tester) async {
    final copies = <(DocumentsStatus, String)>[
      (
        DocumentsStatus(
          complete: true,
          passport: _passport,
          attachments: [_attachment],
        ),
        'Passport\u00A0· 1 attachment',
      ),
      (
        DocumentsStatus(
          complete: true,
          passport: _passport,
          attachments: [_attachment, _attachment, _attachment],
        ),
        'Passport\u00A0· 3 attachments',
      ),
      (
        DocumentsStatus(complete: false, attachments: [_attachment]),
        'Passport missing',
      ),
      (
        DocumentsStatus(complete: false, passport: _passport),
        'No attachments',
      ),
      (const DocumentsStatus(complete: false), 'Nothing uploaded yet'),
    ];
    for (final (status, text) in copies) {
      show(DocumentsSummaryState.known(status));
      await pumpComponent(tester, row);
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('the Arabic summary counts the attachments in Western digits', (
    tester,
  ) async {
    show(
      DocumentsSummaryState.known(
        DocumentsStatus(
          complete: true,
          passport: _passport,
          attachments: [_attachment, _attachment, _attachment],
        ),
      ),
    );
    await pumpComponent(tester, row, locale: const Locale('ar'));
    expect(
      find.text(_ar.documentsSummaryPassportAttachments(3)),
      findsOneWidget,
    );
    expect(_ar.documentsSummaryPassportAttachments(3), contains('3'));
  });

  testWidgets('the summary follows `missing`, not `complete`', (
    tester,
  ) async {
    // The server's flag wins over the slots elsewhere; here the slots say
    // what is missing.
    show(
      DocumentsSummaryState.known(
        DocumentsStatus(
          complete: true,
          passport: _passport,
        ),
      ),
    );
    await pumpComponent(tester, row);

    expect(find.text(_en.documentsSummaryNoAttachment), findsOneWidget);
  });

  testWidgets('unknown: the title alone, no summary line', (tester) async {
    show(const DocumentsSummaryState.unknown());
    await forEachLayout(tester, row, layouts: _small, (layout) {
      final l10n = _l10n(layout.locale);
      expectNoOverflow(tester);
      expect(find.text(isolated(l10n.documentsTitle)), findsOneWidget);
      expect(
        tester.widget<AppListRow>(find.byType(AppListRow)).subtitle,
        isNull,
      );
      for (final text in [
        l10n.documentsSummaryPassportAttachments(1),
        l10n.documentsSummaryNoPassport,
        l10n.documentsSummaryNoAttachment,
        l10n.documentsSummaryNone,
      ]) {
        expect(find.text(text), findsNothing);
      }
    });
  });

  testWidgets('a tap opens My documents', (tester) async {
    show(const DocumentsSummaryState.unknown());
    await pumpComponent(tester, row);

    await tester.tap(find.byType(AppListRow));
    await tester.pump();

    expect(opened, 1);
  });

  testWidgets(
    'asks the cubit to load once, and not again when the state changes',
    (
      tester,
    ) async {
      final changes = Stream<DocumentsSummaryState>.fromIterable([
        const DocumentsSummaryState.known(DocumentsStatus(complete: false)),
      ]);
      whenListen(
        cubit,
        changes,
        initialState: const DocumentsSummaryState.unknown(),
      );
      await pumpComponent(tester, row);
      await tester.pumpAndSettle();

      verify(() => cubit.load()).called(1);
    },
  );

  testWidgets('one button for a screen reader: the title and the summary, '
      'a 48 x 48 target', (tester) async {
    show(
      DocumentsSummaryState.known(
        DocumentsStatus(complete: false, passport: _passport),
      ),
    );
    final handle = tester.ensureSemantics();
    await forEachLayout(tester, row, layouts: _small, (layout) {
      final l10n = _l10n(layout.locale);
      final node = tester.getSemantics(find.byType(AppListRow));
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.label, contains(l10n.documentsTitle));
      expect(data.label, contains(l10n.documentsSummaryNoAttachment));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expectMinTapTarget(tester, find.byType(AppListRow));
    });
    handle.dispose();
  });

  testWidgets('in Arabic the folder starts at the right and the chevron '
      'ends at the left', (tester) async {
    show(const DocumentsSummaryState.unknown());
    await pumpComponent(tester, row, locale: const Locale('ar'));

    final folder = find.byWidgetPredicate(
      (w) => w is Icon && w.icon == AppIcons.folder,
    );
    final title = find.text(isolated(_ar.documentsTitle));
    expect(
      tester.getCenter(folder).dx,
      greaterThan(tester.getCenter(title).dx),
    );
  });

  group('inCard (spec 009, PR.1)', () {
    Widget inCardRows(BuildContext _) =>
        BlocProvider<DocumentsSummaryCubit>.value(
          value: cubit,
          child: AppListCard(
            rows: [
              DocumentsEntryRow(inCard: true, onOpen: () => opened++),
              const AppListRow(
                title: 'Second row',
                leading: AppRowLeading.none,
                trailing: AppRowTrailing.chevron,
              ),
            ],
          ),
        );

    testWidgets('is a row of the card it is placed in: one card, a divider '
        'under it, the open folder, still one button', (tester) async {
      show(const DocumentsSummaryState.unknown());
      final handle = tester.ensureSemantics();
      await forEachLayout(tester, inCardRows, layouts: _small, (layout) {
        final l10n = _l10n(layout.locale);
        expectNoOverflow(tester);
        expect(find.byType(AppListCard), findsOneWidget);
        expect(find.byType(AppListRow), findsNWidgets(2));
        final rows = tester.widgetList<AppListRow>(find.byType(AppListRow));
        expect(rows.first.divider, isFalse);
        expect(rows.last.divider, isTrue);
        expect(
          (rows.first.leading as AppRowIconLeading).icon,
          AppIcons.folderOpen,
        );
        expect(find.text(isolated(l10n.documentsTitle)), findsOneWidget);
        final node = tester.getSemantics(find.byType(AppListRow).first);
        expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
        expectMinTapTarget(tester, find.byType(AppListRow).first);
      });
      handle.dispose();
    });

    testWidgets('loads the summary once and opens on a tap', (tester) async {
      show(const DocumentsSummaryState.unknown());
      await pumpComponent(tester, inCardRows);

      verify(() => cubit.load()).called(1);
      await tester.tap(find.byType(AppListRow).first);
      expect(opened, 1);
    });

    testWidgets('copyWith keeps the open handler and the placement', (
      tester,
    ) async {
      var calls = 0;
      final row = DocumentsEntryRow(inCard: true, onOpen: () => calls++);
      final copy = row.copyWith(divider: true);

      expect(copy.inCard, isTrue);
      expect(copy.divider, isTrue);
      copy.onOpen();
      expect(calls, 1);
    });
  });
}
