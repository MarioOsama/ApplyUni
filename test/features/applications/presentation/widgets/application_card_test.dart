// MA.1's card (spec 007 US1, T025) against the page test standard
// (tasks.md, PTS): en and ar, 360 x 640 at text scale 1.3, long names.
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_card.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/application_logo_stack.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../applications_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? _ar : _en;

Finder _anyText(String fragment) => find.byWidgetPredicate(
  (widget) => widget is Text && (widget.data ?? '').contains(fragment),
);

/// The card's "field · level" line as the card writes it: the field
/// isolated, then a no-break space, a dot and the level.
String _line({String? field, String? level}) => [
  ?(field == null ? null : '\u2068$field\u2069'),
  ?level,
].join('\u00A0· ');

void main() {
  Widget card({
    int universities = 3,
    ApplicationLabels labels = ApplicationsSamples.accounting,
    String? name = 'Diploma in Accounting',
    VoidCallback? onTap,
    String? firstUniversity,
  }) => ApplicationCard(
    application: ApplicationsSamples.application(
      universityCount: universities,
      programmeName: name,
      firstUniversity: firstUniversity,
    ),
    labels: labels,
    onTap: onTap ?? () {},
  );

  group('universities', () {
    for (final (count, shownLogos) in [(0, 0), (1, 1), (3, 3), (5, 3)]) {
      testWidgets('$count: $shownLogos logos and the count', (tester) async {
        await forEachLayout(
          tester,
          (_) => card(
            universities: count,
            name: ApplicationsSamples.longProgramme,
            firstUniversity: ApplicationsSamples.longUniversity,
            labels: const ApplicationLabels(
              fieldName: ApplicationsSamples.longField,
              level: ApplicationsSamples.diploma,
            ),
          ),
          (layout) {
            expectNoOverflow(tester);
            expect(find.byType(AppLogoTile), findsNWidgets(shownLogos));
            final l10n = _l10n(layout.locale);
            if (count == 0) {
              // No universities: no logos and no count (spec edge case).
              expect(find.byType(ApplicationLogoStack), findsNothing);
              expect(_anyText('universit'), findsNothing);
            } else {
              expect(
                find.text(l10n.applicationsUniversityCount(count)),
                findsOneWidget,
              );
            }
            expect(
              find.text(
                l10n.applicationsSentOn(
                  layout.locale.languageCode == 'ar'
                      ? '12 أكتوبر 2026'
                      : '12 October 2026',
                ),
              ),
              findsOneWidget,
            );
          },
        );
      });
    }

    testWidgets('the logos overlap and stay inside the card', (tester) async {
      await pumpComponent(tester, (_) => card());
      final tiles = find.byType(AppLogoTile);
      final first = tester.getRect(tiles.at(0));
      final second = tester.getRect(tiles.at(1));
      final third = tester.getRect(tiles.at(2));
      expect(second.left, lessThan(first.right));
      expect(third.left, lessThan(second.right));
      expect(second.left, greaterThan(first.left));
      expect(
        tester.getRect(find.byType(AppCard)).contains(third.bottomRight),
        isTrue,
      );
    });

    testWidgets('in Arabic the stack starts at the right edge', (tester) async {
      await pumpComponent(
        tester,
        (_) => card(universities: 2),
        locale: const Locale('ar'),
      );
      final tiles = find.byType(AppLogoTile);
      expect(
        tester.getRect(tiles.at(1)).left,
        lessThan(tester.getRect(tiles.at(0)).left),
        reason: 'later logos sit towards the end (left) in RTL',
      );
    });
  });

  group('field and level', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      final level = code == 'ar' ? 'دبلومه' : 'Diploma';

      testWidgets('both in $code, with the Arabic level name in ar', (
        tester,
      ) async {
        await pumpComponent(
          tester,
          (_) => card(),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        expectNoOverflow(tester);
        expect(
          find.text(
            _line(field: 'Accounting, banking & finance', level: level),
          ),
          findsOneWidget,
        );
        // The level is named in the app's language only.
        expect(_anyText(code == 'ar' ? '· Diploma' : '· دبلومه'), findsNothing);
      });

      testWidgets('only the field in $code: no stray dot', (tester) async {
        await pumpComponent(
          tester,
          (_) => card(
            labels: const ApplicationLabels(fieldName: 'Business'),
          ),
          locale: locale,
        );
        expect(find.text(_line(field: 'Business')), findsOneWidget);
        expect(_anyText('·'), findsNothing);
      });

      testWidgets('only the level in $code: no stray dot', (tester) async {
        await pumpComponent(
          tester,
          (_) => card(
            labels: const ApplicationLabels(level: ApplicationsSamples.diploma),
          ),
          locale: locale,
        );
        expect(find.text(level), findsOneWidget);
        expect(_anyText('·'), findsNothing);
      });

      testWidgets('no labels in $code: no second line and no gap', (
        tester,
      ) async {
        await pumpComponent(
          tester,
          (_) => card(labels: ApplicationLabels.none),
          locale: locale,
        );
        expect(_anyText('·'), findsNothing);
        expect(_anyText('banking'), findsNothing);
        final without = tester.getSize(find.byType(ApplicationCard)).height;
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpComponent(tester, (_) => card(), locale: locale);
        final withLine = tester.getSize(find.byType(ApplicationCard)).height;
        // The missing line takes its text and its gap with it.
        expect(without, lessThan(withLine));
      });
    }

    testWidgets('a blank field name is no name', (tester) async {
      await pumpComponent(
        tester,
        (_) => card(labels: const ApplicationLabels(fieldName: '  ')),
      );
      expect(_anyText('·'), findsNothing);
    });
  });

  group('title', () {
    testWidgets('a long programme name ends in an ellipsis after 2 lines', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => card(name: '${ApplicationsSamples.longProgramme} ' * 4),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expectNoOverflow(tester);
      final title = tester.widget<Text>(
        find.byWidgetPredicate(
          (w) => w is Text && (w.data ?? '').contains('Bachelor of'),
        ),
      );
      expect(title.maxLines, 2);
      expect(title.overflow, TextOverflow.ellipsis);
    });

    testWidgets('no programme name shows "Unavailable"', (tester) async {
      await pumpComponent(tester, (_) => card(name: null));
      expect(find.text(_en.applicationsUnavailable), findsOneWidget);
    });

    testWidgets('the chevron mirrors in Arabic', (tester) async {
      await pumpComponent(
        tester,
        (_) => card(),
        locale: const Locale('ar'),
      );
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.icon, AppIcons.chevronRight);
      expect(icon.icon!.matchTextDirection, isTrue);
      // At the end edge, which is the left one in Arabic.
      expect(
        tester.getCenter(find.byType(Icon)).dx,
        lessThan(tester.getCenter(find.byType(AppCard)).dx),
      );
    });
  });

  group('no status, one tap target', () {
    testWidgets('there is no status chip, badge or progress', (tester) async {
      await forEachLayout(tester, (_) => card(), (layout) {
        expect(find.byType(AppStatusChip), findsNothing);
        expect(find.byType(AppProgressSegments), findsNothing);
        expect(find.byType(AppTrackerTimeline), findsNothing);
      });
    });

    testWidgets('a tap anywhere on the card fires once', (tester) async {
      var taps = 0;
      await pumpComponent(tester, (_) => card(onTap: () => taps++));
      await tester.tap(find.byType(ApplicationCard));
      expect(taps, 1);
      await tester.tap(find.textContaining('Diploma in Accounting'));
      expect(taps, 2);
    });

    testWidgets('it is one button for a screen reader, named by the '
        'programme', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(tester, (_) => card());
      final data = tester
          .getSemantics(find.byType(ApplicationCard))
          .getSemanticsData();
      expect(data.label, startsWith('Diploma in Accounting'));
      expect(data.label, contains('3 universities'));
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('the target is at least 48 tall and has a label in ar', (
      tester,
    ) async {
      await forEachLayout(tester, (_) => card(), (layout) {
        expectMinTapTarget(tester, find.byType(ApplicationCard));
      });
    });
  });
}
