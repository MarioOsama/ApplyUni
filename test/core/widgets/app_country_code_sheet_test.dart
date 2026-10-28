import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_country_code_sheet.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:apply_uni_app/core/widgets/src/country_row.dart';
import 'package:apply_uni_app/core/widgets/src/country_search_field.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/nav_leading_button.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const List<AppCountryItem<String>> _items = [
  AppCountryItem(value: 'AF', name: 'Afghanistan', dialCode: '+93'),
  AppCountryItem(value: 'AL', name: 'Albania', dialCode: '+355'),
  AppCountryItem(value: 'EG', name: 'Egypt', dialCode: '+20'),
  AppCountryItem(value: 'AE', name: 'United Arab Emirates', dialCode: '+971'),
];

List<AppCountryItem<String>> _search(String query) => [
  for (final item in _items)
    if (item.name.toLowerCase().contains(query.toLowerCase()) ||
        item.dialCode.contains(query))
      item,
];

const String _hint = 'Search country or code';

AppCountryCodeSheet<String> _sheet({
  List<AppCountryItem<String>> items = _items,
  String selected = 'EG',
}) => AppCountryCodeSheet<String>(
  title: 'Country code',
  searchHint: _hint,
  selectedLabel: 'Selected',
  allLabel: 'All countries',
  noResultsTitle: 'No matches',
  noResultsBody: 'No countries match your search.',
  items: items,
  selected: selected,
  search: _search,
);

final Finder _rows = find.byType(CountryRow);

Finder _rowNamed(String name) =>
    find.ancestor(of: find.text(name), matching: _rows);

void main() {
  testWidgets('shows the selected country with a check, then every '
      'country', (tester) async {
    await pumpComponent(tester, (_) => _sheet(), gutter: false);

    expect(find.text('Country code'), findsOneWidget);
    expect(find.text('Selected'), findsOneWidget);
    expect(find.text('All countries'), findsOneWidget);
    // Egypt twice: as the selected row and in the full list.
    expect(_rowNamed('Egypt'), findsNWidgets(2));
    expect(_rows, findsNWidgets(_items.length + 1));
    expect(
      find.byWidgetPredicate((w) => w is Icon && w.icon == AppIcons.check),
      findsNWidgets(2),
    );
    expect(
      tester.getTopLeft(find.text('Selected')).dy,
      lessThan(tester.getTopLeft(find.text('All countries')).dy),
    );
  });

  testWidgets('dialling codes are isolated left to right', (tester) async {
    await pumpComponent(tester, (_) => _sheet(), locale: const Locale('ar'));
    expect(find.text(ltr('+971')), findsOneWidget);
  });

  testWidgets('searching replaces the list, and clearing restores it', (
    tester,
  ) async {
    await pumpComponent(tester, (_) => _sheet(), gutter: false);

    await tester.enterText(find.byType(TextField), 'alb');
    await tester.pump();
    expect(find.text('Selected'), findsNothing);
    expect(find.text('All countries'), findsNothing);
    expect(_rows, findsOneWidget);
    expect(_rowNamed('Albania'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.text('Selected'), findsOneWidget);
    expect(_rows, findsNWidgets(_items.length + 1));
  });

  testWidgets('the search box is the hit area for touch and screen '
      'readers: a tap in its padding focuses the input, and its semantics '
      'node is the whole box, 48 or more at 360 × 640 × 1.3 (T071)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    for (final locale in ComponentLayout.locales) {
      await pumpComponent(
        tester,
        (_) => _sheet(),
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      final box = find.byType(CountrySearchField);
      final rect = tester.getRect(box);
      final node = tester.getSemantics(find.bySemanticsLabel(_hint));
      expect(node.rect.width, moreOrLessEquals(rect.width, epsilon: 0.01));
      expect(node.rect.height, moreOrLessEquals(rect.height, epsilon: 0.01));
      expect(node.rect.height, greaterThanOrEqualTo(48));

      final input = tester.getRect(find.byType(EditableText));
      // Below the input, inside the box.
      final tap = Offset(input.center.dx, (input.bottom + rect.bottom) / 2);
      expect(rect.contains(tap) && !input.contains(tap), isTrue);
      await tester.tapAt(tap);
      await tester.pump();
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    }
    semantics.dispose();
  });

  testWidgets('no match shows the empty state', (tester) async {
    await pumpComponent(tester, (_) => _sheet(), gutter: false);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    expect(_rows, findsNothing);
    expect(find.byType(AppEmptyState), findsOneWidget);
    expect(find.text('No matches'), findsOneWidget);
    expect(find.text('No countries match your search.'), findsOneWidget);
  });

  testWidgets('builds rows lazily', (tester) async {
    final many = [
      for (var i = 0; i < 300; i++)
        AppCountryItem(value: 'C$i', name: 'Country $i', dialCode: '+$i'),
    ];
    await pumpComponent(
      tester,
      (_) => _sheet(items: many, selected: 'C0'),
      gutter: false,
    );
    expect(_rows.evaluate().length, lessThan(50));
  });

  group('showAppCountryCodeSheet', () {
    Future<void> open(WidgetTester tester) async {
      await pumpComponent(
        tester,
        (context) => TextButton(
          onPressed: () => showAppCountryCodeSheet<String>(
            context,
            title: 'Country code',
            searchHint: _hint,
            selectedLabel: 'Selected',
            allLabel: 'All countries',
            noResultsTitle: 'No matches',
            noResultsBody: 'No countries match your search.',
            items: _items,
            selected: 'EG',
            search: _search,
          ),
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byType(AppCountryCodeSheet<String>), findsOneWidget);
    }

    testWidgets('returns the tapped country', (tester) async {
      String? picked;
      await pumpComponent(
        tester,
        (context) => TextButton(
          onPressed: () async => picked = await showAppCountryCodeSheet(
            context,
            title: 'Country code',
            searchHint: _hint,
            selectedLabel: 'Selected',
            allLabel: 'All countries',
            noResultsTitle: 'No matches',
            noResultsBody: 'No countries match your search.',
            items: _items,
            selected: 'EG',
            search: _search,
          ),
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(_rowNamed('Albania'));
      await tester.pumpAndSettle();
      expect(picked, 'AL');
      expect(find.byType(AppCountryCodeSheet<String>), findsNothing);
    });

    testWidgets('the close X returns null', (tester) async {
      await open(tester);
      await tester.tap(find.byType(NavLeadingButton));
      await tester.pumpAndSettle();
      expect(find.byType(AppCountryCodeSheet<String>), findsNothing);
    });

    testWidgets('covers about 90 % of the screen', (tester) async {
      await open(tester);
      final sheet = tester.getSize(find.byType(AppCountryCodeSheet<String>));
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(sheet.height / screen.height, closeTo(0.9, 0.05));
    });
  });

  testWidgets('CTS: no overflow, 48 targets, a localized close label', (
    tester,
  ) {
    return forEachLayout(
      tester,
      (_) => _sheet(
        items: const [
          ..._items,
          AppCountryItem(
            value: 'GS',
            name: 'South Georgia & South Sandwich Islands',
            dialCode: '+500',
          ),
        ],
      ),
      gutter: false,
      (layout) {
        expectNoOverflow(tester);
        expectMinTapTarget(
          tester,
          find.descendant(of: _rows, matching: find.byType(InteractiveSurface)),
        );
        expectMinTapTarget(tester, find.byType(NavLeadingButton));
        expectLocalizedLabel(
          tester,
          find.byType(NavLeadingButton),
          en: AppLocalizationsEn().actionClose,
          ar: AppLocalizationsAr().actionClose,
        );
      },
    );
  });

  testWidgets('a row is one button with the name and code, selected when '
      'current', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(tester, (_) => _sheet(), gutter: false);

    final selected = tester
        .getSemantics(_rowNamed('Egypt').first)
        .getSemanticsData();
    expect(selected.label, contains('Egypt'));
    expect(selected.label, contains('+20'));
    expect(selected.flagsCollection.isSelected, isTrue);
    expect(selected.flagsCollection.isButton, isTrue);
    final other = tester.getSemantics(_rowNamed('Albania')).getSemanticsData();
    expect(other.flagsCollection.isSelected, isFalse);
    handle.dispose();
  });
}
