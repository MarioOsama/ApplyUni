import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_search_field.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

final _en = AppLocalizationsEn();
final _ar = AppLocalizationsAr();

final Finder _field = find.byType(AppSearchField);
final Finder _clear = find.descendant(
  of: _field,
  matching: find.byWidgetPredicate(
    (w) => w is InteractiveSurface && w.semanticLabel != null,
  ),
);
Finder _icon(IconData icon) => find.descendant(
  of: _field,
  matching: find.byWidgetPredicate((w) => w is Icon && w.icon == icon),
);

/// The border colour of the field's box, or null when it has none.
Color? _borderColor(WidgetTester tester) {
  final box = tester.widget<Container>(
    find.descendant(of: _field, matching: find.byType(Container)).first,
  );
  final border = (box.decoration! as BoxDecoration).border as Border?;
  return border?.top.color;
}

bool _isEnglish(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'en';

void main() {
  testWidgets('entry mode: one button labelled with the hint, calls onTap', (
    tester,
  ) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (context) => AppSearchField(
        hint: _isEnglish(context)
            ? _en.universitySearchHint
            : _ar.universitySearchHint,
        onTap: () => taps++,
      ),
      (layout) async {
        expectNoOverflow(tester);
        expect(find.byType(TextField), findsNothing);
        expectLocalizedLabel(
          tester,
          _field,
          en: _en.universitySearchHint,
          ar: _ar.universitySearchHint,
        );
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
        final before = taps;
        await tester.tap(_field);
        await tester.pump();
        expect(taps, before + 1);
      },
    );
  });

  testWidgets('live mode calls onChanged on every keystroke', (tester) async {
    final changes = <String>[];
    await pumpComponent(
      tester,
      (_) => AppSearchField(
        hint: _en.universitySearchHint,
        onChanged: changes.add,
        clearLabel: _en.searchClear,
      ),
    );
    await tester.enterText(find.byType(TextField), 'a');
    await tester.enterText(find.byType(TextField), 'ap');
    await tester.enterText(find.byType(TextField), 'apu');
    expect(changes, ['a', 'ap', 'apu']);
  });

  testWidgets('× shows only with text, is 48 × 48 and clears', (tester) async {
    await forEachLayout(
      tester,
      (context) {
        final l10n = _isEnglish(context) ? _en : _ar;
        return _LiveProbe(
          hint: l10n.universitySearchHint,
          clear: l10n.searchClear,
        );
      },
      (layout) async {
        expect(_clear, findsNothing);
        await tester.enterText(find.byType(TextField), 'oxford');
        await tester.pump();
        expect(_clear, findsOneWidget);
        expect(_icon(AppIcons.circleX), findsOneWidget);
        expectNoOverflow(tester);
        expectMinTapTarget(tester, _clear);
        expectLocalizedLabel(
          tester,
          _clear,
          en: _en.searchClear,
          ar: _ar.searchClear,
        );
        await tester.tap(_clear);
        await tester.pump();
        expect(find.text('oxford'), findsNothing);
        expect(_clear, findsNothing);
        final probe = tester.state<_LiveProbeState>(find.byType(_LiveProbe));
        expect(probe.changes.last, '');
      },
    );
  });

  testWidgets('no × without a clear label (the country sheet)', (tester) async {
    await pumpComponent(
      tester,
      (_) => AppSearchField(
        hint: _en.universitySearchHint,
        onChanged: (_) {},
        outlined: false,
      ),
    );
    await tester.enterText(find.byType(TextField), 'eg');
    await tester.pump();
    expect(_clear, findsNothing);
    expect(_borderColor(tester), isNull);
  });

  testWidgets('autofocus raises the keyboard', (tester) async {
    await pumpComponent(
      tester,
      (_) => AppSearchField(
        hint: _en.universitySearchHint,
        onChanged: (_) {},
        autofocus: true,
      ),
    );
    expect(tester.testTextInput.isVisible, isTrue);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode!.hasFocus, isTrue);
  });

  testWidgets('the border is Line at rest and navy with focus', (tester) async {
    await pumpComponent(
      tester,
      (_) => AppSearchField(
        hint: _en.universitySearchHint,
        onChanged: (_) {},
      ),
    );
    expect(_borderColor(tester), AppColors.line);
    await tester.tap(_field);
    await tester.pump();
    expect(_borderColor(tester), AppColors.navy);
  });

  // Found on the emulator (spec 005, T035): the theme's field height made
  // the live field 54 tall with its text at the top.
  testWidgets('live mode is as tall as entry mode, its text centred', (
    tester,
  ) async {
    for (final layout in ComponentLayout.all) {
      await pumpComponent(
        tester,
        (_) => AppSearchField(hint: _en.universitySearchHint, onTap: () {}),
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      final entry = tester.getRect(_field);
      await pumpComponent(
        tester,
        (_) => AppSearchField(
          hint: _en.universitySearchHint,
          onChanged: (_) {},
          clearLabel: _en.searchClear,
        ),
        locale: layout.locale,
        size: layout.size,
        textScale: layout.textScale,
      );
      final live = tester.getRect(_field);
      final text = tester.getRect(find.byType(EditableText));
      expect(live.height, moreOrLessEquals(entry.height), reason: '$layout');
      expect(
        text.center.dy,
        moreOrLessEquals(live.center.dy, epsilon: 0.5),
        reason: '$layout',
      );
    }
  });
}

/// A live field that records its changes, so the test can read the last one
/// after each layout's fresh tree.
class _LiveProbe extends StatefulWidget {
  const _LiveProbe({required this.hint, required this.clear});

  final String hint;
  final String clear;

  @override
  State<_LiveProbe> createState() => _LiveProbeState();
}

class _LiveProbeState extends State<_LiveProbe> {
  final List<String> changes = [];

  @override
  Widget build(BuildContext context) => AppSearchField(
    hint: widget.hint,
    clearLabel: widget.clear,
    onChanged: changes.add,
  );
}
