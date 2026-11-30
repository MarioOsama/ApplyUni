// D.4 and D.5, the upload row (spec 007, T044) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_bare_icon_button.dart';
import 'package:apply_uni_app/core/widgets/app_file_row.dart';
import 'package:apply_uni_app/core/widgets/app_list_card.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_retry_pill.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

const _name = 'university-reference-letter.pdf';

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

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

UploadJob _job(
  UploadJobState state, {
  double? progress,
  String name = _name,
}) => UploadJob(
  id: 1,
  type: DocumentType.attachment,
  fileName: name,
  state: state,
  progress: progress,
);

UploadRow _row(
  UploadJob job, {
  VoidCallback? onCancel,
  VoidCallback? onRetry,
  VoidCallback? onDismiss,
  int maxAttachments = 10,
}) => UploadRow(
  job: job,
  onCancel: onCancel ?? () {},
  onRetry: onRetry ?? () {},
  onDismiss: onDismiss ?? () {},
  maxAttachments: maxAttachments,
);

Finder _button(IconData icon) => find.byWidgetPredicate(
  (widget) => widget is AppBareIconButton && widget.icon == icon,
);

LinearProgressIndicator get _bar =>
    find.byType(LinearProgressIndicator).evaluate().isEmpty
    ? throw StateError('no bar')
    : find.byType(LinearProgressIndicator).evaluate().first.widget
          as LinearProgressIndicator;

void main() {
  group('uploading (D.4)', () {
    testWidgets('62%: the name, a bar at 0.62 and "Uploading… 62%", in en '
        'and ar', (tester) async {
      await forEachLayout(
        tester,
        (context) => _row(_job(const UploadJobUploading(), progress: 0.62)),
        layouts: _smallest,
        (layout) {
          final l10n = _l10n(layout);
          expectNoOverflow(tester);
          expect(find.text(ltr(_name)), findsOneWidget);
          expect(
            find.text(
              '${l10n.documentsUploading} ${ltr(l10n.documentsProgress(62))}',
            ),
            findsOneWidget,
          );
          expect(_bar.value, 0.62);
          expect(_bar.color, AppColors.raspberry);
          expect(find.byIcon(AppIcons.fileText), findsOneWidget);
        },
      );
    });

    testWidgets('the percent is floored, kept within 0..100 and in Western '
        'digits', (tester) async {
      final l10n = lookupAppLocalizations(const Locale('ar'));
      for (final (progress, percent) in [
        (0.999, 99),
        (0.0, 0),
        (0.07, 7),
        (1.5, 100),
        (-0.3, 0),
      ]) {
        await pumpComponent(
          tester,
          (context) =>
              _row(_job(const UploadJobUploading(), progress: progress)),
          locale: const Locale('ar'),
        );
        final label =
            '${l10n.documentsUploading} '
            '${ltr(l10n.documentsProgress(percent))}';
        expect(find.text(label), findsOneWidget, reason: '$progress');
        expect(label, contains('$percent%'));
      }
    });

    testWidgets('preparing, uploading without progress and done: an '
        'indeterminate bar and "Uploading…" with no percent', (tester) async {
      for (final job in [
        _job(const UploadJobPreparing()),
        _job(const UploadJobUploading()),
        // A done job shows no progress, even if it had some.
        _job(const UploadJobDone(), progress: 1),
      ]) {
        await forEachLayout(
          tester,
          (context) => _row(job),
          layouts: _smallest,
          animated: true,
          (layout) {
            expectNoOverflow(tester);
            expect(_bar.value, isNull);
            expect(find.text(_l10n(layout).documentsUploading), findsOneWidget);
            expect(find.textContaining('%'), findsNothing);
          },
        );
      }
    });

    testWidgets('semantics: the row says "Uploading {name}, {n} percent" '
        'and cancel keeps its own label', (tester) async {
      final semantics = tester.ensureSemantics();
      await forEachLayout(
        tester,
        (context) => _row(_job(const UploadJobUploading(), progress: 0.62)),
        layouts: _smallest,
        (layout) {
          final l10n = _l10n(layout);
          expect(
            find.bySemanticsLabel(l10n.documentsUploadingLabel(_name, 62)),
            findsOneWidget,
          );
          expectLocalizedLabel(
            tester,
            _button(AppIcons.x),
            en: lookupAppLocalizations(
              const Locale('en'),
            ).documentsCancelUploadLabel(_name),
            ar: lookupAppLocalizations(
              const Locale('ar'),
            ).documentsCancelUploadLabel(_name),
          );
          expectMinTapTarget(tester, _button(AppIcons.x));
        },
      );
      semantics.dispose();
    });

    testWidgets('without a known percent the visible texts are announced', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (context) => _row(_job(const UploadJobPreparing())),
        animated: true,
      );
      expect(find.bySemanticsLabel(RegExp('Uploading…')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('percent')), findsNothing);
      semantics.dispose();
    });

    testWidgets('cancel calls onCancel once', (tester) async {
      var cancels = 0;
      await pumpComponent(
        tester,
        (context) => _row(
          _job(const UploadJobUploading(), progress: 0.1),
          onCancel: () => cancels++,
        ),
      );
      await tester.tap(_button(AppIcons.x));
      expect(cancels, 1);
    });

    testWidgets('a 120-character name does not overflow', (tester) async {
      await forEachLayout(
        tester,
        (context) => _row(
          _job(const UploadJobUploading(), progress: 0.5, name: _longName),
        ),
        layouts: _smallest,
        (_) => expectNoOverflow(tester),
      );
    });

    testWidgets('the icon follows the name: pdf, image, other', (tester) async {
      for (final (name, icon) in [
        ('a.pdf', AppIcons.fileText),
        ('a.JPG', AppIcons.image),
        ('a.png', AppIcons.image),
        ('a.heic', AppIcons.file),
        ('noending', AppIcons.file),
      ]) {
        await pumpComponent(
          tester,
          (context) => _row(_job(const UploadJobUploading(), name: name)),
          animated: true,
        );
        expect(find.byIcon(icon), findsOneWidget, reason: name);
      }
    });
  });

  group('failed (D.5)', () {
    testWidgets('each reason has its line, a Retry pill and a close button, '
        'in en and ar', (tester) async {
      final lines = <UploadFailure, String Function(AppLocalizations)>{
        UploadFailure.network: (l) => l.documentsFailedNetwork,
        UploadFailure.timeout: (l) => l.documentsFailedTimeout,
        UploadFailure.tooLarge: (l) => l.documentsFailedTooLarge,
        UploadFailure.server: (l) => l.documentsFailedServer,
        // Never shown for real; mapped to the server line, defensively.
        UploadFailure.sessionExpired: (l) => l.documentsFailedServer,
      };
      for (final MapEntry(key: failure, value: line) in lines.entries) {
        await forEachLayout(
          tester,
          (context) => _row(_job(UploadJobFailed(failure), progress: 0.4)),
          layouts: _smallest,
          (layout) {
            final l10n = _l10n(layout);
            expectNoOverflow(tester, reason: failure.name);
            expect(find.text(line(l10n)), findsOneWidget, reason: failure.name);
            expect(find.text(l10n.documentsRetry), findsOneWidget);
            expect(_button(AppIcons.x), findsOneWidget);
            expect(_bar.value, 0.4);
            expect(_bar.color, AppColors.raspberryDeep);
          },
        );
      }
    });

    testWidgets('the attachment limit says so, with the close button only '
        'and no Retry (Maro, 2026-11-29)', (tester) async {
      await forEachLayout(
        tester,
        (context) => _row(
          _job(const UploadJobFailed(UploadFailure.attachmentLimit)),
        ),
        layouts: _smallest,
        (layout) {
          final l10n = _l10n(layout);
          expectNoOverflow(tester);
          expect(
            find.text(l10n.documentsFailedAttachmentLimit(10)),
            findsOneWidget,
          );
          expect(find.text(l10n.documentsRetry), findsNothing);
          expect(find.byType(FileRowRetryPill), findsNothing);
          expect(_button(AppIcons.x), findsOneWidget);
          // The server's English text never reaches the row.
          expect(find.text(l10n.documentsFailedServer), findsNothing);
        },
      );
    });

    testWidgets('the limit row names the maximum the server sent', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) => _row(
          _job(const UploadJobFailed(UploadFailure.attachmentLimit)),
          maxAttachments: 5,
        ),
      );
      expect(
        find.text(
          'You already have 5 attachments. Delete one to add another.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('the limit row: the close button is announced with the file, '
        'there is no Retry announcement, and the close takes 48 x 48', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var dismissals = 0;
      await forEachLayout(
        tester,
        (context) => _row(
          _job(const UploadJobFailed(UploadFailure.attachmentLimit)),
          onDismiss: () => dismissals++,
        ),
        layouts: _smallest,
        (layout) async {
          final l10n = _l10n(layout);
          expect(
            find.bySemanticsLabel(l10n.documentsCloseFailedLabel(_name)),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(l10n.documentsRetryLabel(_name)),
            findsNothing,
          );
          expectMinTapTarget(tester, _button(AppIcons.x));
          await tester.tap(_button(AppIcons.x));
          expect(dismissals, 1);
          dismissals = 0;
        },
      );
      semantics.dispose();
    });

    testWidgets('the limit row with a 120-character name fits at 360 x 640 '
        '@1.3 in en and ar', (tester) async {
      await forEachLayout(
        tester,
        (context) => _row(
          _job(
            const UploadJobFailed(UploadFailure.attachmentLimit),
            progress: 0.9,
            name: _longName,
          ),
        ),
        layouts: _smallest,
        (_) => expectNoOverflow(tester),
      );
    });

    testWidgets('every other failed row keeps Retry and the close button', (
      tester,
    ) async {
      for (final failure in UploadFailure.values) {
        if (failure == UploadFailure.attachmentLimit) continue;
        await pumpComponent(
          tester,
          (context) => _row(_job(UploadJobFailed(failure))),
        );
        expect(find.text('Retry'), findsOneWidget, reason: failure.name);
        expect(_button(AppIcons.x), findsOneWidget, reason: failure.name);
      }
    });

    testWidgets('no known progress draws no bar', (tester) async {
      await pumpComponent(
        tester,
        (context) => _row(_job(const UploadJobFailed(UploadFailure.network))),
      );
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('semantics: Retry and close are named with the file, in en '
        'and ar', (tester) async {
      final semantics = tester.ensureSemantics();
      await forEachLayout(
        tester,
        (context) => _row(_job(const UploadJobFailed(UploadFailure.timeout))),
        layouts: _smallest,
        (layout) {
          final l10n = _l10n(layout);
          expect(
            find.bySemanticsLabel(l10n.documentsRetryLabel(_name)),
            findsOneWidget,
          );
          expect(
            find.bySemanticsLabel(l10n.documentsCloseFailedLabel(_name)),
            findsOneWidget,
          );
          expectMinTapTarget(tester, _button(AppIcons.x));
          expectMinTapTarget(tester, find.byType(FileRowRetryPill));
        },
      );
      semantics.dispose();
    });

    testWidgets('Retry calls onRetry and close calls onDismiss, once each', (
      tester,
    ) async {
      var retries = 0;
      var dismissals = 0;
      await pumpComponent(
        tester,
        (context) => _row(
          _job(const UploadJobFailed(UploadFailure.network)),
          onRetry: () => retries++,
          onDismiss: () => dismissals++,
        ),
      );
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
      expect(dismissals, 0);
      await tester.tap(_button(AppIcons.x));
      expect(dismissals, 1);
      expect(retries, 1);
    });

    testWidgets('a 120-character name does not overflow', (tester) async {
      await forEachLayout(
        tester,
        (context) => _row(
          _job(
            const UploadJobFailed(UploadFailure.server),
            progress: 0.9,
            name: _longName,
          ),
        ),
        layouts: _smallest,
        (_) => expectNoOverflow(tester),
      );
    });
  });

  group('cancelled and card use', () {
    testWidgets('a cancelled job draws nothing', (tester) async {
      await pumpComponent(
        tester,
        (context) => _row(_job(const UploadJobCancelled())),
      );
      expect(find.byType(AppFileRow), findsNothing);
      expect(find.text(_name), findsNothing);
    });

    testWidgets('in an AppListCard, the row takes the hairline and the '
        "card's corners", (tester) async {
      await pumpComponent(
        tester,
        (context) => AppListCard(
          rows: [
            const AppFileRow.stored(
              name: 'high-school-transcript.pdf',
              kind: AppFileKind.pdf,
            ),
            _row(_job(const UploadJobFailed(UploadFailure.network))),
          ],
        ),
      );
      expectNoOverflow(tester);
      final rows = tester
          .widgetList<AppFileRow>(find.byType(AppFileRow))
          .toList();
      expect(rows, hasLength(2));
      expect(rows[0].divider, isFalse);
      expect(rows[1].divider, isTrue);
    });
  });
}
