/// The tap-target and label audit (spec 002, T089; FR-041, FR-044, SC-004).
///
/// Every gallery section, the four tab roots, a tab's sub-screen, the flow
/// and the auth screens and sheets (spec 003, T071) are checked in `en`
/// and `ar` with flutter_test's `androidTapTargetGuideline` (48 x 48) and
/// `labeledTapTargetGuideline`.
///
/// The guideline alone would pass vacuously on a tall screen. In
/// `MinimumTapTargetGuideline._traverse` (flutter_test `accessibility.dart`)
/// a node is skipped when it touches the edge of the view or of a scrolling
/// ancestor, which includes everything scrolled partly out of view, and
/// semantics drop what is clipped out entirely. So each screen is scrolled
/// half a viewport at a time and both guidelines run at every offset: a
/// control cut by the edge at one offset sits in the middle at the next.
///
/// A second, stricter pass makes the coverage checkable. It re-reads the
/// semantics tree, measures every tappable node that is fully inside the
/// view and its scroll viewports, and fails unless every tappable node seen
/// at any offset was measured at some offset. Controls that stop rendering
/// fail the up-front count instead.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';
import 'audit_screens.dart';
import 'auth_audit_screens.dart';
import 'tap_target_scan.dart';

/// The gallery sections that show no control, so nothing in them is
/// tappable. Every other screen must show at least one tappable node.
const Set<String> _sectionsWithoutControls = {
  'gallery: Colors',
  'gallery: Typography',
  'gallery: Scales',
  'gallery: Icons',
  'gallery: Banners',
  'gallery: Tracker',
};

void main() {
  setUp(() {
    registerAuditServices();
    registerAuthAuditServices();
  });
  tearDown(unregisterAuditServices);

  final screens = [
    ...gallerySectionScreens,
    ...tabRootScreens,
    subScreens.first,
    flowScreen,
    ...authScreens,
  ];

  test('covers the 17 gallery sections, 4 tabs, a sub-screen, the flow and '
      'the 25 auth screens', () {
    expect(gallerySectionScreens, hasLength(17));
    expect(authScreens, hasLength(25));
    expect(screens, hasLength(17 + 4 + 1 + 1 + 25));
  });

  for (final screen in screens) {
    for (final locale in ComponentLayout.locales) {
      testWidgets(
        '${screen.name} (${locale.languageCode}): tap targets and labels, '
        'scrolled through',
        (tester) async {
          final semantics = tester.ensureSemantics();
          // Disposed in finally so a failure isn't joined by a leaked handle.
          try {
            await screen.open(tester, (
              size: ComponentLayout.designSize,
              textScale: 1.0,
              locale: locale,
            ));
            expect(tester.takeException(), isNull);
            // The section really rendered, not an empty frame.
            if (screen.name.startsWith('gallery: ')) {
              expect(
                find.text(screen.name.substring('gallery: '.length)),
                findsWidgets,
              );
            }
            await auditTapTargets(
              tester,
              expectControls: !_sectionsWithoutControls.contains(screen.name),
            );
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  }

  // The scan must be able to fail: a 20 x 20 tappable is reported, and
  // coverage is tracked across offsets.
  testWidgets('the scan reports a small tappable and tracks coverage', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              // A margin, so the first and last items clear the edge.
              padding: const EdgeInsets.all(8),
              children: [
                for (var i = 0; i < 20; i++)
                  GestureDetector(
                    onTap: () {},
                    child: Semantics(
                      label: 'item $i',
                      child: SizedBox(
                        height: i == 7 ? 20 : 60,
                        width: i == 7 ? 20 : 300,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      final scroll = mainVerticalScroll(tester)!;
      // One offset only leaves the item cut by the bottom edge unmeasured,
      // which is what the coverage check exists to catch.
      final first = TapScan();
      scanSemanticsTree(tester, first, scroll.pixels);
      expect(first.unmeasured, isNotEmpty);

      final scan = TapScan();
      for (var o = 0.0; o <= scroll.maxScrollExtent + 150; o += 150) {
        scroll.jumpTo(math.min(o, scroll.maxScrollExtent));
        await tester.pump();
        scanSemanticsTree(tester, scan, scroll.pixels);
      }
      expect(scan.tooSmall.toSet(), hasLength(1));
      expect(scan.tooSmall.first, contains('item 7'));
      expect(scan.unmeasured, isEmpty);
    } finally {
      semantics.dispose();
    }
  });
}
