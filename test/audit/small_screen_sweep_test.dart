/// The small-screen sweep (spec 002, T092; US5 #1, SC-003).
///
/// Every screen of the audit is pumped at 360 x 640 and 440 x 956, both at
/// text scale 1.3, in `en` and `ar`, and must build with no exception (an
/// overflow is a `FlutterError`). The screens are the four tab roots, each
/// tab's `dev-sub` in all five sample states, the flow, the not-found page,
/// every gallery section pumped on its own, the auth screens and sheets
/// (spec 003, T071), and the catalogue screens and sheets (spec 005, T068).
///
/// The whole sweep then repeats with the system's bold-text setting on.
/// Bold text widens glyphs, so it can overflow what regular text doesn't,
/// and it must not pull text out of Cairo (spec edge case). The font check
/// would pass vacuously if bold never took effect, so one test also pumps a
/// screen without bold and shows its text really changes weight.
///
/// Each case is its own `testWidgets`, so its tree is fresh: a Flex reports
/// overflow once per render object, and a reused tree would hide a second
/// overflow. The name says screen, size, language and bold, so a failure
/// names its case.
library;

import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';
import 'account_audit_screens.dart';
import 'audit_screens.dart';
import 'auth_audit_screens.dart';
import 'catalogue_audit_screens.dart';

/// The two phones of the sweep, both at [ComponentLayout.largeTextScale].
const List<Size> _sizes = [
  ComponentLayout.smallSize,
  ComponentLayout.largeSize,
];

/// Turns the system's bold-text setting on for the test, and off again after.
void _useBoldText(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(boldText: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// One run of text as it is drawn: the style that applies to it.
typedef _TextRun = ({String text, TextStyle style});

/// Every run of real text on screen, with its fully inherited style.
///
/// It goes through `Text` so icons (also drawn as `RichText` glyphs) and
/// text fields are left out.
List<_TextRun> _textRuns(WidgetTester tester) {
  final runs = <_TextRun>[];
  final richTexts = find.descendant(
    of: find.byType(Text),
    matching: find.byType(RichText),
  );
  for (final rich in tester.widgetList<RichText>(richTexts)) {
    void add(InlineSpan span) {
      // Only spans that carry characters are drawn; a wrapper has none.
      if (span is TextSpan && (span.text?.trim().isNotEmpty ?? false)) {
        runs.add((text: span.text!, style: _effectiveStyle(rich.text, span)));
      }
    }

    add(rich.text);
    rich.text.visitChildren((span) {
      add(span);
      return true;
    });
  }
  return runs;
}

/// [target]'s style merged down from [root], as the engine resolves it.
TextStyle _effectiveStyle(InlineSpan root, InlineSpan target) =>
    _resolve(root, target, const TextStyle()) ?? const TextStyle();

TextStyle? _resolve(InlineSpan span, InlineSpan target, TextStyle inherited) {
  final style = inherited.merge(span.style);
  if (identical(span, target)) return style;
  TextStyle? found;
  span.visitDirectChildren((child) {
    found = _resolve(child, target, style);
    // Stop at the first branch that holds the target.
    return found == null;
  });
  return found;
}

/// Fails unless there is text and every run of it is bold and in Cairo.
void _expectBoldCairo(WidgetTester tester, String screen) {
  final runs = _textRuns(tester);
  expect(runs, isNotEmpty, reason: '$screen shows no text to check');
  for (final run in runs) {
    expect(
      run.style.fontFamily,
      'Cairo',
      reason: '$screen: "${run.text}" left Cairo under bold text',
    );
    expect(
      run.style.fontWeight?.value ?? 0,
      greaterThanOrEqualTo(FontWeight.w700.value),
      reason: '$screen: "${run.text}" is not bold under bold text',
    );
  }
}

/// Registers one `testWidgets` per size, language and bold setting for the
/// screen [name], opening it with [open] and then running [afterOpen].
void _sweep(
  String name,
  Future<void> Function(WidgetTester tester, AuditLayout layout) open, {
  Future<void> Function(WidgetTester tester)? afterOpen,
}) {
  for (final size in _sizes) {
    for (final locale in ComponentLayout.locales) {
      for (final bold in const [false, true]) {
        testWidgets(
          '$name @ ${size.width.toInt()}x${size.height.toInt()} '
          'x${ComponentLayout.largeTextScale}, ${locale.languageCode}'
          '${bold ? ', bold' : ''}',
          (tester) async {
            if (bold) _useBoldText(tester);
            await tester.pumpWidget(const SizedBox.shrink());
            await open(tester, (
              size: size,
              textScale: ComponentLayout.largeTextScale,
              locale: locale,
            ));
            expectNoOverflow(tester, reason: 'opening $name');
            if (afterOpen != null) {
              await afterOpen(tester);
              expectNoOverflow(tester, reason: 'after switching $name');
            }
            if (bold) _expectBoldCairo(tester, name);
          },
        );
      }
    }
  }
}

void main() {
  setUp(() {
    registerAuditServices();
    registerAuthAuditServices();
  });
  tearDown(unregisterAuditServices);

  group('small-screen sweep', () {
    for (final screen in [
      ...tabRootScreens,
      flowScreen,
      notFoundScreen,
      ...gallerySectionScreens,
      ...authScreens,
    ]) {
      _sweep(screen.name, screen.open);
    }

    // The catalogue's real stack over captured replies, scoped to its
    // screens so the others keep the fake Explore they were written against.
    group('catalogue', () {
      setUp(registerCatalogueAuditServices);
      tearDown(unregisterCatalogueAuditServices);
      for (final screen in catalogueScreens) {
        _sweep(screen.name, screen.open);
      }
    });

    // Spec 009's screens, over the fakes and mocked cubits of their page
    // tests and goldens.
    group('account (spec 009)', () {
      setUp(registerAccountAuditServices);
      tearDown(unregisterAccountAuditServices);
      for (final screen in accountScreens) {
        _sweep(screen.name, screen.open);
      }
    });

    // The five sample states of each tab's sub-screen. The loading state's
    // shimmer never settles, so the chip switch pumps fixed durations.
    for (var index = 0; index < AppTab.values.length; index++) {
      for (final state in sampleStates) {
        _sweep(
          '${subScreens[index].name} $state',
          subScreens[index].open,
          afterOpen: (tester) => selectSampleState(tester, state),
        );
      }
    }
  });
  group('the bold-text check can fail', () {
    testWidgets('bold text really changes the weight of the screen text', (
      tester,
    ) async {
      const layout = (
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
        locale: Locale('en'),
      );
      await subScreens.first.open(tester, layout);
      final regular = _textRuns(tester);
      expect(
        regular.any((r) => (r.style.fontWeight?.value ?? 0) < 700),
        isTrue,
        reason: 'the screen has no regular-weight text, so bold proves nothing',
      );
      // Without bold the strict check must reject the same screen.
      expect(() => _expectBoldCairo(tester, 'regular'), throwsA(anything));

      await tester.pumpWidget(const SizedBox.shrink());
      _useBoldText(tester);
      await subScreens.first.open(tester, layout);
      _expectBoldCairo(tester, 'bold');
    });

    testWidgets('a text outside Cairo is reported', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Text('x', style: TextStyle(fontFamily: 'Roboto')),
        ),
      );
      expect(
        () => _expectBoldCairo(tester, 'probe'),
        throwsA(isA<TestFailure>()),
      );
    });
  });
}
