// MA.2's university row (spec 007 US2, T031) against the page test standard
// (tasks.md, PTS): en and ar, 360 x 640 at text scale 1.3, long names.
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:apply_uni_app/features/applications/presentation/widgets/applied_university_row.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../applications_samples.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? _ar : _en;

const AppliedUniversity _apu = AppliedUniversity(
  universityId: 7,
  programmeId: 70,
  universityName: 'APU (own name)',
);

const AppliedUniversity _nameless = AppliedUniversity(
  universityId: 8,
  programmeId: 80,
);

void main() {
  late List<int> opened;

  setUp(() => opened = []);

  // In a card, as the page puts it.
  Widget row({
    AppliedUniversity university = _apu,
    UniversityRowInfo? info,
  }) => AppListCard(
    rows: [
      AppliedUniversityRow(
        university: university,
        info: info,
        onOpen: opened.add,
      ),
    ],
  );

  testWidgets('long names do not overflow, in every layout', (tester) async {
    await forEachLayout(
      tester,
      (_) => row(
        info: const UniversityRowInfo(
          name: ApplicationsSamples.longUniversity,
          fee: r'12000$',
          opensDetails: true,
        ),
      ),
      (layout) {
        expectNoOverflow(tester);
        expect(
          find.text(isolate(ApplicationsSamples.longUniversity)),
          findsOneWidget,
        );
        expect(
          find.text(_l10n(layout.locale).programmeFeePerYear(ltr(r'12000$'))),
          findsOneWidget,
        );
        expect(find.byIcon(AppIcons.chevronRight), findsOneWidget);
      },
    );
  });

  group('before the catalogue answers', () {
    testWidgets("the application's own name, no fee, no chevron, no tap", (
      tester,
    ) async {
      await pumpComponent(tester, (_) => row());
      expect(find.text(isolate('APU (own name)')), findsOneWidget);
      expect(find.textContaining('year'), findsNothing);
      expect(find.byIcon(AppIcons.chevronRight), findsNothing);
      await tester.tap(find.byType(AppliedUniversityRow));
      expect(opened, isEmpty);
    });

    testWidgets('with no name at all: Unavailable', (tester) async {
      await pumpComponent(tester, (_) => row(university: _nameless));
      expect(
        find.text(isolate(_en.applicationsUnavailable)),
        findsOneWidget,
      );
    });
  });

  group('once it answers', () {
    for (final locale in ComponentLayout.locales) {
      final code = locale.languageCode;
      testWidgets('a university it has: name, fee, chevron and tap in $code', (
        tester,
      ) async {
        await pumpComponent(
          tester,
          (_) => row(
            info: const UniversityRowInfo(
              name: 'APU',
              fee: r'5800$',
              opensDetails: true,
            ),
          ),
          locale: locale,
        );
        expect(find.text(isolate('APU')), findsOneWidget);
        expect(
          find.text(_l10n(locale).programmeFeePerYear(ltr(r'5800$'))),
          findsOneWidget,
        );
        expect(find.byIcon(AppIcons.chevronRight), findsOneWidget);
        await tester.tap(find.byType(AppliedUniversityRow));
        expect(opened, [7]);
        expectMinTapTarget(tester, find.byType(AppListRow));
      });
    }

    testWidgets('one the catalogue lacks: no chevron and no tap', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => row(
          info: const UniversityRowInfo(name: 'APU', opensDetails: false),
        ),
      );
      expect(find.text(isolate('APU')), findsOneWidget);
      expect(find.byIcon(AppIcons.chevronRight), findsNothing);
      await tester.tap(find.byType(AppliedUniversityRow));
      expect(opened, isEmpty);
    });

    testWidgets('a fee that is unknown leaves the line out', (tester) async {
      await pumpComponent(
        tester,
        (_) => row(
          info: const UniversityRowInfo(name: 'APU', opensDetails: true),
        ),
      );
      expect(find.textContaining('year'), findsNothing);
    });

    testWidgets('a blank fee is no fee', (tester) async {
      await pumpComponent(
        tester,
        (_) => row(
          info: const UniversityRowInfo(
            name: 'APU',
            fee: '  ',
            opensDetails: true,
          ),
        ),
      );
      expect(find.textContaining('year'), findsNothing);
    });

    testWidgets("the catalogue's name wins over the application's", (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => row(
          info: const UniversityRowInfo(
            name: 'Catalogue name',
            opensDetails: true,
          ),
        ),
      );
      expect(find.text(isolate('Catalogue name')), findsOneWidget);
      expect(find.textContaining('own name'), findsNothing);
    });

    testWidgets('no name anywhere: Unavailable', (tester) async {
      await pumpComponent(
        tester,
        (_) => row(
          university: _nameless,
          info: const UniversityRowInfo(opensDetails: false),
        ),
      );
      expect(
        find.text(isolate(_en.applicationsUnavailable)),
        findsOneWidget,
      );
    });
  });

  testWidgets('an opening row is announced as "Open {name}" with its fee', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => row(
        info: const UniversityRowInfo(
          name: 'APU',
          fee: r'5800$',
          opensDetails: true,
        ),
      ),
    );
    expect(
      find.bySemanticsLabel(_en.applicationsOpenUniversity('APU')),
      findsOneWidget,
    );
    final node = tester.getSemantics(find.byType(AppliedUniversityRow));
    expect(node.value, _en.programmeFeePerYear(r'5800$'));
    handle.dispose();
  });

  testWidgets('the card adds the divider through copyWith', (tester) async {
    await pumpComponent(
      tester,
      (_) => AppListCard(
        rows: [
          AppliedUniversityRow(university: _apu, onOpen: opened.add),
          AppliedUniversityRow(university: _nameless, onOpen: opened.add),
        ],
      ),
    );
    final rows = tester
        .widgetList<AppListRow>(find.byType(AppListRow))
        .toList();
    expect(rows.map((r) => r.divider), [false, true]);
  });
}
