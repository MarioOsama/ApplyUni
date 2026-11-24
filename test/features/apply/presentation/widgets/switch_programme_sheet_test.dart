// "Switch programme?" (AP.2; spec 006 US3, T052) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/switch_preview.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/switch_programme_sheet.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../../apply_samples.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const String _business = 'Diploma in Business Admin';

/// [current]'s universities in [keptIds] kept, the others removed.
SwitchPreview _preview(
  Selection current,
  List<int> keptIds, {
  String name = _business,
}) {
  final programme = ApplySamples.programme(id: 301, name: name);
  return SwitchPreview(
    newSubject: programme,
    kept: [
      for (final o in current.universities)
        if (keptIds.contains(o.universityId))
          ApplySamples.offering(
            o.universityId,
            programme: ApplySamples.programme(
              id: 300 + o.universityId,
              universityId: o.universityId,
              name: name,
            ),
          ),
    ],
    removed: [
      for (final o in current.universities)
        if (!keptIds.contains(o.universityId)) o,
    ],
  );
}

Finder _row(int universityId) => find.byKey(ValueKey(universityId));

Finder _inRow(int universityId, String text) =>
    find.descendant(of: _row(universityId), matching: find.text(text));

void main() {
  late List<bool?> results;

  setUp(() => results = []);

  Future<void> openSheet(
    WidgetTester tester, {
    Selection? current,
    SwitchPreview? preview,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) async {
    final selection = current ?? sampleSelection();
    await tester.pumpApp(
      Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              onPressed: () async => results.add(
                await showSwitchProgrammeSheet(
                  context,
                  current: selection,
                  preview: preview ?? _preview(selection, [1]),
                ),
              ),
              child: const Text('Apply'),
            ),
          ),
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
  }

  testWidgets('the frame: the icon, "Switch to {new}?", what the application '
      'is for with its programme in bold, how many go, each university '
      'Kept or Removed, and both buttons (US3 #1)', (tester) async {
    await openSheet(tester);
    expect(find.byIcon(AppIcons.repeat), findsOneWidget);
    expect(find.text(_en.applySwitchTitle(ltr(_business))), findsOneWidget);
    final current = ltr('Diploma in Accounting');
    final body =
        '${_en.applySwitchCurrent(3, current)} '
        '${_en.applySwitchRemoved(2, ltr(_business))}';
    expect(find.text(body, findRichText: true), findsOneWidget);
    final bold = <TextSpan>[];
    tester
        .widget<RichText>(find.text(body, findRichText: true))
        .text
        .visitChildren((span) {
          if (span is TextSpan && span.text == current) bold.add(span);
          return true;
        });
    expect(bold.single.style?.fontWeight, FontWeight.w700);
    expect(bold.single.style?.color, AppColors.ink);

    expect(_inRow(1, _en.applySwitchKept), findsOneWidget);
    expect(_inRow(2, _en.applySwitchRemovedTag), findsOneWidget);
    expect(_inRow(3, _en.applySwitchRemovedTag), findsOneWidget);
    expect(find.text(_en.applySwitchKept), findsOneWidget);
    expect(
      find.widgetWithText(AppButton, _en.applySwitchConfirm),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(AppButton, _en.applySwitchKeep(current)),
      findsOneWidget,
    );
  });

  testWidgets('removed rows fade to 60%, kept ones are opaque, and every '
      'name is in Ink', (tester) async {
    await openSheet(tester);
    Color? colorOf(int id) => tester
        .widget<Text>(
          find.descendant(
            of: _row(id),
            matching: find.text(isolate('University $id')),
          ),
        )
        .style
        ?.color;
    double opacityOf(int id) => tester
        .widget<Opacity>(
          find.descendant(of: _row(id), matching: find.byType(Opacity)).first,
        )
        .opacity;
    expect(AppStateTokens.removedOpacity, 0.6);
    expect(opacityOf(1), 1);
    expect(opacityOf(2), AppStateTokens.removedOpacity);
    expect(opacityOf(3), AppStateTokens.removedOpacity);
    expect(colorOf(1), AppColors.ink);
    expect(colorOf(2), AppColors.ink);
  });

  testWidgets('the tags are the shared badge: Kept in success, Removed in '
      'rose, at the small size', (tester) async {
    await openSheet(tester);
    AppStatusChip chipIn(int id) => tester.widget<AppStatusChip>(
      find.descendant(of: _row(id), matching: find.byType(AppStatusChip)),
    );
    expect(chipIn(1).tone, AppStatusTone.success);
    expect(chipIn(2).tone, AppStatusTone.roseSmall);
  });

  testWidgets('each row reads as one item: the name and its tag', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openSheet(tester);
    expect(
      find.bySemanticsLabel(
        RegExp('University 2.*${_en.applySwitchRemovedTag}', dotAll: true),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('every university kept: "they all stay"', (tester) async {
    final current = sampleSelection(count: 2);
    await openSheet(
      tester,
      current: current,
      preview: _preview(current, [1, 2]),
    );
    expect(
      find.textContaining(_en.applySwitchRemoved(0, ltr(_business))),
      findsOneWidget,
    );
    expect(find.text(_en.applySwitchRemovedTag), findsNothing);
  });

  testWidgets('one university: "at 1 university"', (tester) async {
    final current = sampleSelection(count: 1);
    await openSheet(tester, current: current, preview: _preview(current, []));
    expect(
      find.textContaining(
        _en.applySwitchCurrent(1, ltr('Diploma in Accounting')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the university it adds is not listed', (tester) async {
    final current = sampleSelection(count: 1);
    final preview = _preview(current, []);
    await openSheet(
      tester,
      current: current,
      preview: SwitchPreview(
        newSubject: preview.newSubject,
        kept: preview.kept,
        removed: preview.removed,
        added: ApplySamples.offering(9),
      ),
    );
    expect(_row(9), findsNothing);
    expect(find.text(isolate('University 9')), findsNothing);
  });

  testWidgets('"Switch programme" closes with true', (tester) async {
    await openSheet(tester);
    await tester.tap(find.widgetWithText(AppButton, _en.applySwitchConfirm));
    await tester.pumpAndSettle();
    expect(results, [true]);
    expect(find.byType(SwitchProgrammeRows), findsNothing);
  });

  testWidgets('"Keep {programme}" closes with false; a tap outside with '
      'null (US3 #3)', (tester) async {
    await openSheet(tester);
    await tester.tap(
      find.widgetWithText(
        AppButton,
        _en.applySwitchKeep(ltr('Diploma in Accounting')),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(results, [false, null]);
  });

  group('PTS 1: 5 long names at 360 x 640 @1.3', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow, the sheet scrolls to both buttons, at 48 '
          'tall, in ${locale.languageCode}', (tester) async {
        final current = sampleSelection(
          count: 5,
          name: CatalogueSamples.longestUniversityName,
          programme: ApplySamples.programme(name: longProgramme),
        );
        await openSheet(
          tester,
          current: current,
          preview: _preview(current, [1, 4], name: longProgramme),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        final keep = find.widgetWithText(
          AppButton,
          l10n.applySwitchKeep(ltr(longProgramme)),
        );
        await tester.scrollUntilVisible(
          keep,
          100,
          scrollable: find.descendant(
            of: find.byType(AppConfirmSheet),
            matching: find.byType(Scrollable),
          ),
        );
        expect(
          tester.getRect(keep).bottom,
          lessThanOrEqualTo(ComponentLayout.smallSize.height),
        );
        expectMinTapTarget(tester, keep);
        expectMinTapTarget(
          tester,
          find.widgetWithText(AppButton, l10n.applySwitchConfirm),
        );
      });
    }
  });

  testWidgets('ar: the bubble and the logos at the right, the tags at the '
      'left', (tester) async {
    await openSheet(tester, locale: const Locale('ar'));
    final logo = tester.getCenter(
      find.descendant(of: _row(1), matching: find.byType(AppLogoTile)),
    );
    final tag = tester.getCenter(_inRow(1, _ar.applySwitchKept));
    expect(tag.dx, lessThan(logo.dx));
    final icon = tester.getCenter(find.byIcon(AppIcons.repeat));
    expect(icon.dx, greaterThan(ComponentLayout.designSize.width / 2));
  });

  testWidgets('the title is a header', (tester) async {
    final semantics = tester.ensureSemantics();
    await openSheet(tester);
    expect(
      tester.getSemantics(
        find.text(_en.applySwitchTitle(ltr(_business))),
      ),
      matchesSemantics(
        label: _en.applySwitchTitle(ltr(_business)),
        isHeader: true,
      ),
    );
    semantics.dispose();
  });
}
