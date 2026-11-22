import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_country_code_sheet.dart';
import 'package:apply_uni_app/core/widgets/app_country_sheet_status.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:apply_uni_app/core/widgets/app_error_state.dart';
import 'package:apply_uni_app/core/widgets/app_offline_state.dart';
import 'package:apply_uni_app/core/widgets/src/country_row.dart';
import 'package:apply_uni_app/core/widgets/src/country_row_skeleton.dart';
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
        (item.dialCode?.contains(query) ?? false))
      item,
];

const String _hint = 'Search country or code';

AppCountryCodeSheet<String> _sheet({
  List<AppCountryItem<String>> items = _items,
  String? selected = 'EG',
  AppCountrySheetStatus status = const AppCountrySheetStatus.ready(),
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
  status: status,
);

const List<AppCountryItem<String>> _names = [
  AppCountryItem(value: 'EG', name: 'Egypt'),
  AppCountryItem(value: 'SA', name: 'Saudi Arabia'),
  AppCountryItem(value: 'AE', name: 'United Arab Emirates'),
];

const List<AppCountryItem<String>> _namesAr = [
  AppCountryItem(value: 'EG', name: 'مصر'),
  AppCountryItem(value: 'SA', name: 'المملكة العربية السعودية'),
  AppCountryItem(value: 'AE', name: 'الإمارات العربية المتحدة'),
];

List<AppCountryItem<String>> _itemsFor(Locale locale) =>
    locale.languageCode == 'ar' ? _namesAr : _names;

/// A names-only sheet in [locale]'s language, searching names.
AppCountryCodeSheet<String> _namesSheet(
  Locale locale, {
  AppCountrySheetStatus status = const AppCountrySheetStatus.ready(),
  String? selected = 'EG',
}) {
  final items = _itemsFor(locale);
  return AppCountryCodeSheet<String>(
    title: 'Choose your country',
    searchHint: 'Search countries',
    selectedLabel: 'Selected',
    allLabel: 'All countries',
    noResultsTitle: 'No matches',
    noResultsBody: 'No countries match your search.',
    items: items,
    selected: selected,
    search: (query) => [
      for (final item in items)
        if (item.name.contains(query)) item,
    ],
    status: status,
  );
}

AppCountrySheetStatus _error({VoidCallback? onRetry}) =>
    AppCountrySheetStatus.error(
      title: 'Couldn’t load the countries',
      body: 'Something unexpected happened. Please try again.',
      retryLabel: 'Try again',
      onRetry: onRetry ?? () {},
    );

AppCountrySheetStatus _offline({VoidCallback? onRetry}) =>
    AppCountrySheetStatus.offline(
      title: 'You’re offline',
      body: 'No internet connection. Check your connection and try again.',
      retryLabel: 'Try again',
      onRetry: onRetry ?? () {},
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

  group('names only (no dial code)', () {
    testWidgets('rows show the name and a check, and no code', (tester) async {
      await pumpComponent(
        tester,
        (_) => _namesSheet(const Locale('en')),
        gutter: false,
      );
      expect(_rows, findsNWidgets(_names.length + 1));
      expect(find.textContaining('+'), findsNothing);
      final row = tester.getRect(_rowNamed('Saudi Arabia').first);
      final name = tester.getRect(find.text('Saudi Arabia').first);
      // The name takes the whole row: no empty code column beside it.
      expect(row.right - name.right, lessThan(row.width * 0.5));
    });

    testWidgets('a row is one button with only the name', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (_) => _namesSheet(const Locale('en')),
        gutter: false,
      );
      final data = tester
          .getSemantics(_rowNamed('Egypt').first)
          .getSemanticsData();
      expect(data.label, 'Egypt');
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isSelected, isTrue);
      handle.dispose();
    });

    testWidgets('searches by name in English and in Arabic', (tester) async {
      await pumpComponent(
        tester,
        (_) => _namesSheet(const Locale('en')),
        gutter: false,
      );
      await tester.enterText(find.byType(TextField), 'Saudi');
      await tester.pump();
      expect(_rows, findsOneWidget);
      expect(_rowNamed('Saudi Arabia'), findsOneWidget);

      await pumpComponent(
        tester,
        (_) => _namesSheet(const Locale('ar')),
        locale: const Locale('ar'),
        gutter: false,
      );
      await tester.enterText(find.byType(TextField), 'السعودية');
      await tester.pump();
      expect(_rows, findsOneWidget);
      expect(_rowNamed('المملكة العربية السعودية'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.byType(AppEmptyState), findsOneWidget);
      expect(find.text('No countries match your search.'), findsOneWidget);
    });

    testWidgets('nothing selected shows no Selected section', (tester) async {
      await pumpComponent(
        tester,
        (_) => _namesSheet(const Locale('en'), selected: null),
        gutter: false,
      );
      expect(find.text('Selected'), findsNothing);
      expect(_rows, findsNWidgets(_names.length));
    });
  });

  group('status', () {
    testWidgets('loading shows shimmer rows and one Loading label, no '
        'list', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (_) => _namesSheet(
          const Locale('en'),
          status: const AppCountrySheetStatus.loading(),
        ),
        gutter: false,
        animated: true,
      );
      expect(find.byType(CountryRowSkeletons), findsOneWidget);
      expect(_rows, findsNothing);
      expect(find.text('Egypt'), findsNothing);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.byType(CountrySearchField), findsOneWidget);
      handle.dispose();
    });

    testWidgets('error shows the texts and Try again calls onRetry', (
      tester,
    ) async {
      var retries = 0;
      await pumpComponent(
        tester,
        (_) => _namesSheet(
          const Locale('en'),
          status: _error(onRetry: () => retries++),
        ),
        gutter: false,
      );
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text('Couldn’t load the countries'), findsOneWidget);
      expect(_rows, findsNothing);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });

    testWidgets('offline shows the offline state and Try again calls '
        'onRetry', (tester) async {
      var retries = 0;
      await pumpComponent(
        tester,
        (_) => _namesSheet(
          const Locale('en'),
          status: _offline(onRetry: () => retries++),
        ),
        gutter: false,
      );
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text('You’re offline'), findsOneWidget);
      expect(_rows, findsNothing);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });

    testWidgets('the list can arrive while the sheet is open, keeping the '
        'search text and its results', (tester) async {
      final status = ValueNotifier<AppCountrySheetStatus>(
        const AppCountrySheetStatus.loading(),
      );
      final items = ValueNotifier<List<AppCountryItem<String>>>(const []);
      addTearDown(status.dispose);
      addTearDown(items.dispose);
      await pumpComponent(
        tester,
        (_) => ListenableBuilder(
          listenable: Listenable.merge([status, items]),
          builder: (_, _) => AppCountryCodeSheet<String>(
            title: 'Choose your country',
            searchHint: 'Search countries',
            selectedLabel: 'Selected',
            allLabel: 'All countries',
            noResultsTitle: 'No matches',
            noResultsBody: 'No countries match your search.',
            items: items.value,
            selected: 'EG',
            search: (q) => [
              for (final i in items.value)
                if (i.name.contains(q)) i,
            ],
            status: status.value,
          ),
        ),
        gutter: false,
        animated: true,
      );
      await tester.enterText(find.byType(TextField), 'Saudi');
      await tester.pump();

      status.value = _error();
      await tester.pump();
      expect(find.byType(AppErrorState), findsOneWidget);

      items.value = _names;
      status.value = const AppCountrySheetStatus.ready();
      await tester.pump();
      expect(find.byType(AppErrorState), findsNothing);
      // The query typed while loading now filters the arrived list.
      expect(_rows, findsOneWidget);
      expect(_rowNamed('Saudi Arabia'), findsOneWidget);
    });

    testWidgets('showAppCountrySheetBuilt opens the sheet it is given', (
      tester,
    ) async {
      String? picked;
      await pumpComponent(
        tester,
        (context) => TextButton(
          onPressed: () async =>
              picked = await showAppCountrySheetBuilt<String>(
                context,
                builder: (_) => _namesSheet(const Locale('en')),
              ),
          child: const Text('open'),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(_rowNamed('Saudi Arabia'));
      await tester.pumpAndSettle();
      expect(picked, 'SA');
    });

    testWidgets('PTS: every status in EN and AR at every layout, no '
        'overflow, 48 targets, semantics', (tester) async {
      final statuses = <String, AppCountrySheetStatus>{
        'ready': const AppCountrySheetStatus.ready(),
        'loading': const AppCountrySheetStatus.loading(),
        'error': _error(),
        'offline': _offline(),
      };
      for (final entry in statuses.entries) {
        await forEachLayout(
          tester,
          (context) => _namesSheet(
            Localizations.localeOf(context),
            status: entry.value,
          ),
          gutter: false,
          animated: true,
          (layout) {
            expectNoOverflow(tester, reason: entry.key);
            expectMinTapTarget(tester, find.byType(NavLeadingButton));
            if (entry.key == 'ready') {
              expectMinTapTarget(
                tester,
                find.descendant(
                  of: _rows,
                  matching: find.byType(InteractiveSurface),
                ),
              );
            }
            if (entry.key == 'error' || entry.key == 'offline') {
              expectMinTapTarget(tester, find.byType(AppButton));
            }
          },
        );
      }
    });
  });
}
