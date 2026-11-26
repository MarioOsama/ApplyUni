// D.7, "Camera access is off" / "Photos access is off" (spec 007, T052)
// against the page test standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/access_denied_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// What the last opened sheet returned, and whether it has returned.
class _Result {
  bool returned = false;
  AccessDeniedChoice? value;
}

Future<void> _open(
  WidgetTester tester,
  _Result result, {
  PickSource source = PickSource.camera,
  DocumentType type = DocumentType.passport,
  bool canOpenSettings = true,
  Locale locale = const Locale('en'),
  Size size = ComponentLayout.smallSize,
  double textScale = ComponentLayout.largeTextScale,
}) async {
  await pumpComponent(
    tester,
    (context) => TextButton(
      onPressed: () async {
        result.returned = false;
        final answer = await showAccessDeniedSheet(
          context,
          source: source,
          type: type,
          canOpenSettings: canOpenSettings,
        );
        result
          ..value = answer
          ..returned = true;
      },
      child: const Text('open'),
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

String _title(AppLocalizations l10n, PickSource source) =>
    source == PickSource.camera
    ? l10n.documentsCameraOffTitle
    : l10n.documentsPhotosOffTitle;

String _body(AppLocalizations l10n, PickSource source, DocumentType type) =>
    switch ((source, type)) {
      (PickSource.camera, DocumentType.passport) =>
        l10n.documentsCameraOffPassportBody,
      (PickSource.camera, DocumentType.attachment) =>
        l10n.documentsCameraOffAttachmentBody,
      (_, DocumentType.passport) => l10n.documentsPhotosOffPassportBody,
      (_, DocumentType.attachment) => l10n.documentsPhotosOffAttachmentBody,
    };

void main() {
  for (final locale in ComponentLayout.locales) {
    group('PTS: ${locale.languageCode} at 360 x 640 @1.3', () {
      for (final source in [PickSource.camera, PickSource.photos]) {
        for (final type in DocumentType.values) {
          testWidgets('${source.name} x ${type.name}: title, body and the '
              'three actions', (tester) async {
            final l10n = _l10n(locale);
            await _open(
              tester,
              _Result(),
              source: source,
              type: type,
              locale: locale,
            );
            expectNoOverflow(tester);
            expect(find.text(_title(l10n, source)), findsOneWidget);
            expect(find.text(_body(l10n, source, type)), findsOneWidget);
            expect(find.text(l10n.documentsOpenSettings), findsOneWidget);
            expect(
              find.text(l10n.documentsChooseFileInstead),
              findsOneWidget,
            );
            expect(find.text(l10n.documentsNotNow), findsOneWidget);
            expect(
              find.byIcon(
                source == PickSource.camera
                    ? AppIcons.cameraOff
                    : AppIcons.imageOff,
              ),
              findsOneWidget,
            );
          });

          testWidgets('${source.name} x ${type.name}: without "Open '
              'Settings", the message and two actions', (tester) async {
            final l10n = _l10n(locale);
            await _open(
              tester,
              _Result(),
              source: source,
              type: type,
              canOpenSettings: false,
              locale: locale,
            );
            expectNoOverflow(tester);
            expect(find.text(_body(l10n, source, type)), findsOneWidget);
            expect(find.text(l10n.documentsOpenSettings), findsNothing);
            expect(find.byType(AppButton), findsNWidgets(2));
            expect(
              find.text(l10n.documentsChooseFileInstead),
              findsOneWidget,
            );
            expect(find.text(l10n.documentsNotNow), findsOneWidget);
          });
        }
      }
    });
  }

  group('each choice', () {
    final en = _l10n(const Locale('en'));
    for (final (label, choice) in [
      ('Open Settings', AccessDeniedChoice.openSettings),
      ('Choose a file instead', AccessDeniedChoice.chooseFile),
      ('Not now', AccessDeniedChoice.notNow),
    ]) {
      testWidgets('"$label" returns ${choice.name}', (tester) async {
        final result = _Result();
        await _open(tester, result);
        await tester.tap(
          find.widgetWithText(AppButton, switch (choice) {
            AccessDeniedChoice.openSettings => en.documentsOpenSettings,
            AccessDeniedChoice.chooseFile => en.documentsChooseFileInstead,
            AccessDeniedChoice.notNow => en.documentsNotNow,
          }),
        );
        await tester.pumpAndSettle();
        expect(result.returned, isTrue);
        expect(result.value, choice);
        expect(find.byType(AppConfirmSheet), findsNothing);
      });
    }

    testWidgets('without Settings, "Choose a file instead" and "Not now" '
        'still answer', (tester) async {
      final result = _Result();
      await _open(tester, result, canOpenSettings: false);
      await tester.tap(find.text(en.documentsChooseFileInstead));
      await tester.pumpAndSettle();
      expect(result.value, AccessDeniedChoice.chooseFile);

      await _open(tester, result, canOpenSettings: false);
      await tester.tap(find.text(en.documentsNotNow));
      await tester.pumpAndSettle();
      expect(result.value, AccessDeniedChoice.notNow);
    });

    testWidgets('dismissing the sheet returns null', (tester) async {
      final result = _Result();
      await _open(tester, result);
      await tester.tapAt(const Offset(180, 20));
      await tester.pumpAndSettle();
      expect(result.returned, isTrue);
      expect(result.value, isNull);
    });
  });

  testWidgets('semantics: the title is a header and the dimmed page is '
      'named Close, in both languages', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final locale in ComponentLayout.locales) {
      final l10n = _l10n(locale);
      await _open(tester, _Result(), locale: locale);
      expect(
        tester.getSemantics(find.text(l10n.documentsCameraOffTitle)),
        containsSemantics(isHeader: true),
      );
      expect(find.bySemanticsLabel(l10n.actionClose), findsWidgets);
      await tester.pumpWidget(const SizedBox.shrink());
    }
    semantics.dispose();
  });

  testWidgets('every button is a 48 x 48 target', (tester) async {
    await _open(tester, _Result());
    expect(find.byType(AppButton), findsNWidgets(3));
    expectMinTapTarget(tester, find.byType(AppButton));
  });
}
