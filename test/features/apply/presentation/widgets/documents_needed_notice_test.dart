// The documents notice on Review (spec 007 US10, FR-023a) against the page
// test standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/documents_needed_notice.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

AppLocalizations _l10n(ComponentLayout layout) =>
    lookupAppLocalizations(layout.locale);

// PTS: the smallest phone at the largest text, in both languages.
final List<ComponentLayout> _smallest = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

void main() {
  Future<void> expectWording(
    WidgetTester tester,
    Set<DocumentType> missing,
    String Function(AppLocalizations l10n) wording,
  ) => forEachLayout(
    tester,
    (_) => DocumentsNeededNotice(missing: missing, onOpenDocuments: () {}),
    layouts: _smallest,
    (layout) {
      final l10n = _l10n(layout);
      expectNoOverflow(tester);
      expect(find.text(wording(l10n)), findsOneWidget);
      expect(find.text(l10n.applyDocumentsGo), findsOneWidget);
      expect(find.byType(AppBanner), findsOneWidget);
      expect(find.byIcon(AppIcons.circleAlert), findsOneWidget);
      expectMinTapTarget(tester, find.byType(AppButton));
    },
  );

  testWidgets('both missing: "Upload your passport and an attachment '
      'first"', (tester) async {
    await expectWording(
      tester,
      {DocumentType.passport, DocumentType.attachment},
      (l10n) => l10n.applyDocumentsMissingBoth,
    );
  });

  testWidgets('only the passport: "Upload your passport first"', (
    tester,
  ) async {
    await expectWording(
      tester,
      {DocumentType.passport},
      (l10n) => l10n.applyDocumentsMissingPassport,
    );
  });

  testWidgets('only the attachment: "Upload an attachment first"', (
    tester,
  ) async {
    await expectWording(
      tester,
      {DocumentType.attachment},
      (l10n) => l10n.applyDocumentsMissingAttachment,
    );
  });

  testWidgets('the three wordings are told apart, in both languages', (
    tester,
  ) async {
    for (final locale in ComponentLayout.locales) {
      final l10n = lookupAppLocalizations(locale);
      expect(
        {
          l10n.applyDocumentsMissingBoth,
          l10n.applyDocumentsMissingPassport,
          l10n.applyDocumentsMissingAttachment,
        },
        hasLength(3),
      );
    }
  });

  testWidgets('"Go to My documents" calls back once per tap, in every '
      'layout', (tester) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (_) => DocumentsNeededNotice(
        missing: const {DocumentType.passport},
        onOpenDocuments: () => taps++,
      ),
      layouts: _smallest,
      (layout) async {
        taps = 0;
        await tester.tap(find.byType(AppButton));
        expect(taps, 1);
      },
    );
  });
}
