import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/app_otp_field.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Owns the field's value, as a page's bloc does.
class _Host extends StatefulWidget {
  const _Host({
    this.initial = '',
    this.enabled = true,
    this.hasError = false,
    this.autofocus = true,
  });

  final String initial;
  final bool enabled;
  final bool hasError;
  final bool autofocus;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late String value = widget.initial;
  final List<String> completed = [];

  void clear() => setState(() => value = '');

  @override
  Widget build(BuildContext context) => AppOtpField(
    length: 6,
    value: value,
    onChanged: (code) => setState(() => value = code),
    onCompleted: completed.add,
    enabled: widget.enabled,
    hasError: widget.hasError,
    semanticLabel: 'Code',
    autofocus: widget.autofocus,
  );
}

final Finder _field = find.byType(AppOtpField);

/// The six painted boxes, left to right in the tree.
final Finder _boxes = find.descendant(
  of: _field,
  matching: find.byWidgetPredicate(
    (w) => w is Container && w.decoration is BoxDecoration,
  ),
);

_HostState _host(WidgetTester tester) => tester.state<_HostState>(
  find.byType(_Host),
);

BoxDecoration _decorationOf(WidgetTester tester, int index) =>
    tester.widget<Container>(_boxes.at(index)).decoration! as BoxDecoration;

/// The digits the boxes show, left to right.
String _shown(WidgetTester tester) => [
  for (var i = 0; i < 6; i++)
    ...tester
        .widgetList<Text>(
          find.descendant(of: _boxes.at(i), matching: find.byType(Text)),
        )
        .map((text) => text.data ?? ''),
].join();

Future<void> _pump(WidgetTester tester, {_Host host = const _Host()}) =>
    pumpComponent(tester, (_) => host);

/// Types [digits] one key at a time after what the field holds: several
/// characters at once would be a paste.
Future<void> _type(WidgetTester tester, String digits) async {
  for (final digit in digits.split('')) {
    final text = tester.widget<TextField>(find.byType(TextField)).controller;
    await tester.enterText(find.byType(TextField), '${text?.text}$digit');
  }
  await tester.pump();
}

void main() {
  group('typing', () {
    testWidgets('one digit at a time fills the boxes in order, and delete '
        'takes the last one back', (tester) async {
      await _pump(tester);
      await _type(tester, '481');
      expect(_host(tester).value, '481');
      expect(_shown(tester), '481');

      await tester.enterText(find.byType(TextField), '48');
      await tester.pump();
      expect(_host(tester).value, '48');
      expect(_shown(tester), '48');
    });

    testWidgets('an Arabic-Indic digit is kept as its Western digit', (
      tester,
    ) async {
      await _pump(tester);
      await tester.enterText(find.byType(TextField), '٤');
      await tester.pump();
      expect(_host(tester).value, '4');
    });

    testWidgets('a letter or a seventh digit changes nothing', (tester) async {
      await _pump(tester, host: const _Host(initial: '48'));
      await tester.enterText(find.byType(TextField), '48a');
      await tester.pump();
      expect(_host(tester).value, '48');

      await _type(tester, '1516');
      await tester.enterText(find.byType(TextField), '4815169');
      await tester.pump();
      expect(_host(tester).value, '481516');
    });
  });

  group('paste and autofill (FR-006)', () {
    for (final pasted in ['481516', '481 516', '481-516', '٤٨١٥١٦']) {
      testWidgets('"$pasted" fills all six boxes at once', (tester) async {
        await _pump(tester);
        await tester.enterText(find.byType(TextField), pasted);
        await tester.pump();
        expect(_host(tester).value, '481516');
        expect(_shown(tester), '481516');
        expect(_host(tester).completed, ['481516']);
      });
    }

    for (final pasted in ['48151', '4815169', '12 34', 'code']) {
      testWidgets('"$pasted" (not exactly six digits) fills nothing', (
        tester,
      ) async {
        await _pump(tester);
        await tester.enterText(find.byType(TextField), pasted);
        await tester.pump();
        expect(_host(tester).value, isEmpty);
        expect(_host(tester).completed, isEmpty);
      });
    }

    testWidgets('a paste replaces what was typed, never appends', (
      tester,
    ) async {
      await _pump(tester, host: const _Host(initial: '48'));
      // The platform hands over the field's text with the paste inserted.
      await tester.enterText(find.byType(TextField), '48516234');
      await tester.pump();
      expect(_host(tester).value, '516234');
    });

    testWidgets('autofill arriving at once fills the boxes', (tester) async {
      await _pump(tester);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '481516',
          selection: TextSelection.collapsed(offset: 6),
        ),
      );
      await tester.pump();
      expect(_host(tester).value, '481516');
    });

    testWidgets('autofill after some typed digits fills the boxes once', (
      tester,
    ) async {
      await _pump(tester);
      await _type(tester, '481');
      // The platform sets the whole field; only "516" is new.
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '481516',
          selection: TextSelection.collapsed(offset: 6),
        ),
      );
      await tester.pump();
      expect(_host(tester).value, '481516');
      expect(_shown(tester), '481516');
      expect(_host(tester).completed, ['481516']);
    });

    testWidgets('several digits that leave the field short or over six '
        'change nothing', (tester) async {
      await _pump(tester, host: const _Host(initial: '48'));
      await tester.enterText(find.byType(TextField), '48151');
      await tester.pump();
      expect(_host(tester).value, '48');

      await tester.enterText(find.byType(TextField), '4815169');
      await tester.pump();
      expect(_host(tester).value, '48');
      expect(_host(tester).completed, isEmpty);
    });
  });

  testWidgets('onCompleted fires once, when the last box fills', (
    tester,
  ) async {
    await _pump(tester, host: const _Host(initial: '48151'));
    await tester.enterText(find.byType(TextField), '481516');
    await tester.pump();
    expect(_host(tester).completed, ['481516']);

    // A rejected seventh digit doesn't fire it again.
    await tester.enterText(find.byType(TextField), '4815169');
    await tester.pump();
    expect(_host(tester).completed, ['481516']);
  });

  testWidgets('follows its owner: a cleared value empties the boxes', (
    tester,
  ) async {
    await _pump(tester, host: const _Host(initial: '481'));
    _host(tester).clear();
    await tester.pump();
    expect(_shown(tester), isEmpty);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      isEmpty,
    );
  });

  testWidgets('the field: number keyboard, one-time-code autofill, done, '
      'no suggestions', (tester) async {
    await _pump(tester);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.keyboardType, TextInputType.number);
    expect(field.autofillHints, [AutofillHints.oneTimeCode]);
    expect(field.textInputAction, TextInputAction.done);
    expect(field.autocorrect, isFalse);
    expect(field.enableSuggestions, isFalse);
  });

  group('boxes', () {
    testWidgets('autofocus: the first box has the focused border and the '
        'caret; the rest rest', (tester) async {
      await _pump(tester);
      final first = _decorationOf(tester, 0);
      expect(
        first.border,
        Border.all(color: AppColors.navy, width: AppStrokes.focus),
      );
      expect(
        _decorationOf(tester, 1).border,
        Border.all(color: AppColors.lineStrong, width: AppStrokes.hairline),
      );
      final caret = find.descendant(
        of: _boxes.at(0),
        matching: find.byType(ColoredBox),
      );
      expect(caret, findsOneWidget);
      expect(tester.getSize(caret).height, AppSizes.otpCaretHeight);
    });

    testWidgets('the caret moves to the next empty box', (tester) async {
      await _pump(tester);
      await _type(tester, '48');
      expect(
        _decorationOf(tester, 2).border,
        Border.all(color: AppColors.navy, width: AppStrokes.focus),
      );
      expect(
        find.descendant(of: _boxes.at(2), matching: find.byType(ColoredBox)),
        findsOneWidget,
      );
    });

    testWidgets('without focus no box is marked', (tester) async {
      await _pump(tester, host: const _Host(autofocus: false));
      for (var i = 0; i < 6; i++) {
        expect(
          _decorationOf(tester, i).border,
          Border.all(color: AppColors.lineStrong, width: AppStrokes.hairline),
        );
      }
    });

    testWidgets('hasError: every box has the error border on blush', (
      tester,
    ) async {
      await _pump(tester, host: const _Host(hasError: true));
      final colors = tester.element(_field).appColors;
      for (var i = 0; i < 6; i++) {
        final decoration = _decorationOf(tester, i);
        expect(decoration.color, colors.errorSurface);
        expect(
          decoration.border,
          Border.all(color: colors.errorBorder, width: AppStrokes.error),
        );
      }
    });

    testWidgets('disabled: locked and faded', (tester) async {
      await _pump(tester, host: const _Host(initial: '481516', enabled: false));
      expect(
        tester.widget<TextField>(find.byType(TextField)).enabled,
        isFalse,
      );
      final opacity = tester.widget<Opacity>(
        find.descendant(of: _field, matching: find.byType(Opacity)).first,
      );
      expect(opacity.opacity, AppStateTokens.disabledOpacity);
    });
  });

  testWidgets('CTS: six boxes of at least 48 × 48, left to right in both '
      'languages, no overflow', (tester) async {
    await forEachLayout(
      tester,
      (_) => const _Host(initial: '481516', autofocus: false),
      (layout) {
        expectNoOverflow(tester);
        expect(_boxes, findsNWidgets(6));
        for (var i = 0; i < 6; i++) {
          final size = tester.getSize(_boxes.at(i));
          expect(size.width, greaterThanOrEqualTo(AppSizes.minTapTarget));
          expect(size.height, greaterThanOrEqualTo(AppSizes.minTapTarget));
          if (i > 0) {
            // "4" first on the left, in Arabic too (FR-005).
            expect(
              tester.getRect(_boxes.at(i)).left,
              greaterThan(tester.getRect(_boxes.at(i - 1)).right - 0.01),
            );
          }
        }
        expect(_shown(tester), '481516');
        // The whole row fits the screen's content width.
        final row = tester.getRect(_boxes.first).left;
        final end = tester.getRect(_boxes.last).right;
        expect(row, greaterThanOrEqualTo(0));
        expect(end, lessThanOrEqualTo(layout.size.width));
      },
    );
  });

  testWidgets('a tap on any box focuses the field', (tester) async {
    await _pump(tester, host: const _Host(autofocus: false));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.focusNode?.hasFocus, isFalse);

    await tester.tap(_boxes.last);
    await tester.pump();
    expect(field.focusNode?.hasFocus, isTrue);
  });

  testWidgets('a drag over the boxes scrolls the page', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await pumpComponent(
      tester,
      (_) => SizedBox(
        height: 200,
        child: ListView(
          controller: scroll,
          children: const [
            _Host(autofocus: false),
            SizedBox(height: 600),
          ],
        ),
      ),
    );

    await tester.drag(_boxes.at(2), const Offset(0, -100));
    await tester.pump();
    expect(scroll.offset, greaterThan(0));
  });

  testWidgets('lays out inside a form sized to its content '
      '(IntrinsicHeight, as the auth screens use)', (tester) async {
    await pumpComponent(
      tester,
      (_) => const SingleChildScrollView(
        child: IntrinsicHeight(child: _Host(initial: '48', autofocus: false)),
      ),
    );
    expectNoOverflow(tester);
    expect(_boxes, findsNWidgets(6));
  });

  testWidgets('semantics: one text field, "Code", the next box, the digits '
      'so far', (tester) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(tester, (_) => const _Host(initial: '48'), (layout) {
      final isArabic = layout.locale.languageCode == 'ar';
      final digitOf = isArabic
          ? AppLocalizationsAr().otpDigitOf(3, 6)
          : AppLocalizationsEn().otpDigitOf(3, 6);
      final nodes = find.bySemanticsLabel('Code');
      expect(nodes, findsOneWidget);
      final data = tester.getSemantics(nodes).getSemanticsData();
      expect(data.flagsCollection.isTextField, isTrue);
      expect(data.hint, digitOf);
      expect(data.value, '48');
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    });
    handle.dispose();
  });
}
