/// The tap-target and label audit (spec 002, T089; FR-041, FR-044, SC-004).
///
/// Every gallery section, the four tab roots, a tab's sub-screen, the flow
/// the auth screens and sheets (spec 003, T071) and the catalogue screens
/// and sheets (spec 005, T068) are checked in `en`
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
import 'account_audit_screens.dart';
import 'audit_screens.dart';
import 'auth_audit_screens.dart';
import 'catalogue_audit_screens.dart';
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
  // AD.6 locks the whole screen, back included, while the deletion runs
  // (spec 009, T055): its only button is a busy, disabled one.
  'AD.6 Deleting',
};

/// Spec 009's screens that are taller than the design frame. At 402 x 874
/// the size guideline reads a row or field cut by the scroll's edge as a
/// thin target (360 x 8 and the like), so these are audited in a viewport
/// tall enough to show them whole, with every guideline on (Maro,
/// 2026-12-10, T076). The strict scan runs as everywhere.
const Set<String> _tallAccountScreens = {
  'A.21 Create account, refusal',
  'PR.1 Profile',
  'PR.1 Profile, long name and email',
  'PR.7 Profile, offline',
  'ST.1 Profile, Apple only, notifications off',
};

/// The viewport for [_tallAccountScreens]: the frame's width, tall enough
/// for the longest of them.
const Size _tallViewport = Size(402, 2600);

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
  // The forms scroll text fields part out of sight, which the size guideline
  // misreads; the strict scan measures their size whole at another offset.
  final formScreens = authScreens.toSet();

  test('covers the 21 gallery sections, 4 tabs, a sub-screen, the flow, '
      'the 25 auth screens and the 39 catalogue screens', () {
    expect(gallerySectionScreens, hasLength(21));
    expect(authScreens, hasLength(25));
    expect(screens, hasLength(21 + 4 + 1 + 1 + 25));
    expect(catalogueScreens, hasLength(39));
  });

  for (final screen in screens) {
    _audit(screen, sizeGuideline: !formScreens.contains(screen));
  }

  // The catalogue's real stack over captured replies, scoped to its screens
  // so the others keep the fake Explore they were written against.
  group('catalogue', () {
    setUp(registerCatalogueAuditServices);
    tearDown(unregisterCatalogueAuditServices);
    for (final screen in catalogueScreens) {
      // ST.2 (spec 009) is taller than the screen, and its sign-in card's
      // buttons scroll part out of sight, which the size guideline misreads
      // as a 328 x 2 target; the strict scan measures them whole at another
      // offset.
      _audit(screen, sizeGuideline: screen.name != 'ST.2 Profile, guest');
    }
  });

  // Spec 009's screens, over the fakes and mocked cubits of their page tests
  // and goldens.
  group('account (spec 009)', () {
    setUp(registerAccountAuditServices);
    tearDown(unregisterAccountAuditServices);
    for (final screen in accountScreens) {
      _audit(
        screen,
        size: _tallAccountScreens.contains(screen.name)
            ? _tallViewport
            : ComponentLayout.designSize,
      );
    }
  });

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

  // An edge cuts a node only while more lies beyond it: a list's last row
  // flush with its end is measured once the list is at its end (spec 005's
  // level sheet), and not while the list can still scroll past it.
  testWidgets('a row flush with an edge is measured only when nothing lies '
      'beyond that edge', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view
      ..physicalSize = const Size(400, 300)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            // No padding: rows are flush with both ends of the list.
            body: ListView(
              children: [
                for (var i = 0; i < 10; i++)
                  GestureDetector(
                    onTap: () {},
                    child: Semantics(
                      label: 'row $i',
                      child: const SizedBox(height: 100, width: 300),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
      final scroll = mainVerticalScroll(tester)!;
      bool measured(TapScan scan, String label) =>
          scan.measured.any((piece) => piece.label == label);

      // At the start, row 0 is flush with the top (nothing above) and row 2
      // with the bottom (more below).
      final atStart = TapScan();
      scanSemanticsTree(tester, atStart, scroll.pixels);
      expect(measured(atStart, 'row 0'), isTrue);
      expect(measured(atStart, 'row 2'), isFalse);

      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pump();
      final atEnd = TapScan();
      scanSemanticsTree(tester, atEnd, scroll.pixels);
      expect(measured(atEnd, 'row 9'), isTrue);
      expect(measured(atEnd, 'row 7'), isFalse);
    } finally {
      semantics.dispose();
    }
  });
}

/// Registers one test per language for [screen]: opened at [size] (the
/// design size unless a screen needs a taller view), both guidelines and the
/// strict scan at every scroll offset.
void _audit(
  AuditScreen screen, {
  bool sizeGuideline = true,
  Size size = ComponentLayout.designSize,
}) {
  for (final locale in ComponentLayout.locales) {
    testWidgets(
      '${screen.name} (${locale.languageCode}): tap targets and labels, '
      'scrolled through',
      (tester) async {
        final semantics = tester.ensureSemantics();
        // Disposed in finally so a failure isn't joined by a leaked handle.
        try {
          await screen.open(tester, (
            size: size,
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
            sizeGuideline: sizeGuideline,
          );
        } finally {
          semantics.dispose();
        }
      },
    );
  }
}
