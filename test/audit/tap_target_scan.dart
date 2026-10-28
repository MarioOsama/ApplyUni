/// The scroll-stepping and strict tap-target scan behind the tap-target audit
/// (spec 002, T089).
///
/// flutter_test's `MinimumTapTargetGuideline` skips every node that touches
/// the view or a scroll viewport edge, so on a tall screen it can pass
/// without measuring most controls. [auditTapTargets] scrolls the screen
/// half a viewport at a time, runs both guidelines at every offset, and
/// adds a strict scan that makes the coverage checkable: every tappable
/// node seen must have been measured whole at some offset.
library;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Overlap between two scroll steps, as a fraction of the viewport.
const double _stepFraction = 0.5;

/// A tappable node as the scan saw it: its label and its rectangle in
/// content coordinates (logical pixels, scroll offset added back).
typedef TapPiece = ({String label, Rect rect});

/// What one screen's scan found.
class TapScan {
  /// Every tappable node seen, at any offset. A node cut by a scroll edge is
  /// seen as the visible piece only.
  final List<TapPiece> seen = [];

  /// The tappable nodes that were fully visible and measured.
  final List<TapPiece> measured = [];

  /// Measured nodes under 48 on a side.
  final List<String> tooSmall = [];

  /// The pieces seen that no measured node contains: a control the scan
  /// never saw whole, so never measured.
  List<TapPiece> get unmeasured => [
    for (final piece in seen)
      if (!measured.any(
        (m) =>
            m.label == piece.label &&
            m.rect.inflate(1).contains(piece.rect.topLeft) &&
            m.rect.inflate(1).contains(piece.rect.bottomRight),
      ))
        piece,
  ];
}

/// A scroll viewport above a node, and the axes it can scroll.
typedef _Clip = ({Rect rect, bool vertical, bool horizontal});

/// Walks the semantics tree and records every tappable node in [scan].
///
/// A node is measured only when it is inside the view (edges included) and
/// strictly inside every scroll viewport above it along the axes that
/// viewport scrolls; a node touching such an edge may be cut by it, so it is
/// left for another offset. A viewport that can't scroll (its content fits)
/// cuts nothing, so a full-width control in it is measured.
void scanSemanticsTree(WidgetTester tester, TapScan scan, double scrolled) {
  final renderView = tester.binding.renderViews.first;
  final dpr = renderView.flutterView.devicePixelRatio;
  // Semantics rects are in physical pixels.
  final viewRect = Offset.zero & renderView.flutterView.physicalSize;
  const gap = 0.001;

  void visit(SemanticsNode node, Matrix4 parent, List<_Clip> clips) {
    final matrix = node.transform == null
        ? parent
        : (parent.clone()..multiply(node.transform!));
    final rect = MatrixUtils.transformRect(matrix, node.rect);
    final data = node.getSemanticsData();
    final nextClips = [
      ...clips,
      if (node.flagsCollection.hasImplicitScrolling)
        (
          rect: rect,
          vertical:
              data.hasAction(SemanticsAction.scrollUp) ||
              data.hasAction(SemanticsAction.scrollDown),
          horizontal:
              data.hasAction(SemanticsAction.scrollLeft) ||
              data.hasAction(SemanticsAction.scrollRight),
        ),
    ];
    final tappable =
        !node.isMergedIntoParent &&
        !data.flagsCollection.isHidden &&
        (data.hasAction(SemanticsAction.tap) ||
            data.hasAction(SemanticsAction.longPress));
    if (tappable) {
      // Content coordinates for scrolled nodes.
      final shift = clips.any((c) => c.vertical) ? scrolled : 0;
      final piece = (
        label: data.label,
        rect: Rect.fromLTWH(
          rect.left / dpr,
          rect.top / dpr + shift,
          rect.width / dpr,
          rect.height / dpr,
        ),
      );
      scan.seen.add(piece);
      final inView =
          rect.left >= viewRect.left - gap &&
          rect.right <= viewRect.right + gap &&
          rect.top >= viewRect.top - gap &&
          rect.bottom <= viewRect.bottom + gap;
      final inClips = clips.every(
        (clip) =>
            (!clip.horizontal ||
                (rect.left - clip.rect.left > gap &&
                    clip.rect.right - rect.right > gap)) &&
            (!clip.vertical ||
                (rect.top - clip.rect.top > gap &&
                    clip.rect.bottom - rect.bottom > gap)),
      );
      if (inView && inClips) {
        scan.measured.add(piece);
        if (piece.rect.width < 47.999 || piece.rect.height < 47.999) {
          scan.tooSmall.add('"${piece.label}" ${piece.rect}');
        }
      }
    }
    node.visitChildren((child) {
      visit(child, matrix, nextClips);
      return true;
    });
  }

  final owner = renderView.owner!.semanticsOwner!;
  visit(owner.rootSemanticsNode!, Matrix4.identity(), const []);
}

/// The vertical scroll position of the screen, or null when nothing scrolls.
ScrollPosition? mainVerticalScroll(WidgetTester tester) {
  final positions = [
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    ))
      if (state.position.axis == Axis.vertical &&
          state.position.maxScrollExtent > 0)
        state.position,
  ];
  if (positions.isEmpty) return null;
  // The page's own scroll view is the one with the longest content.
  return positions.reduce(
    (a, b) => a.maxScrollExtent >= b.maxScrollExtent ? a : b,
  );
}

/// Runs both guidelines and the coverage scan at every scroll offset of the
/// screen on show, and returns how many tappable nodes it measured.
///
/// Without [sizeGuideline] the 48 × 48 size is left to the strict scan
/// alone (spec 003, T071). A text field's semantics node sits inside the
/// field's own horizontal scroll view, so when the page scrolls a field
/// half out of sight the guideline doesn't see it touch the page's edge and
/// measures only the visible strip. The strict scan measures it whole at
/// another offset.
Future<int> auditTapTargets(
  WidgetTester tester, {
  required bool expectControls,
  bool sizeGuideline = true,
}) async {
  final scan = TapScan();
  final scroll = mainVerticalScroll(tester);
  final offsets = <double>[
    if (scroll == null)
      0
    else ...[
      for (
        var o = 0.0;
        o < scroll.maxScrollExtent;
        o += scroll.viewportDimension * _stepFraction
      )
        o,
      scroll.maxScrollExtent,
    ],
  ];
  final guidelineFailures = <String>[];
  for (final offset in offsets) {
    scroll?.jumpTo(offset);
    await tester.pump();
    // Collected rather than thrown, so a guideline failure at one offset
    // doesn't stop the strict scan from covering the rest of the screen.
    for (final guideline in [
      if (sizeGuideline) androidTapTargetGuideline,
      labeledTapTargetGuideline,
    ]) {
      try {
        await expectLater(tester, meetsGuideline(guideline));
      } on TestFailure catch (failure) {
        guidelineFailures.add('at offset $offset: ${failure.message}');
      }
    }
    scanSemanticsTree(tester, scan, scroll?.pixels ?? 0);
  }
  expect(
    scan.tooSmall,
    isEmpty,
    reason: 'tappable nodes under 48 x 48 (strict scan)',
  );
  expect(
    scan.unmeasured,
    isEmpty,
    reason: 'tappable nodes never fully visible, so never measured',
  );
  if (expectControls) {
    expect(scan.measured, isNotEmpty, reason: 'the screen shows no controls');
  }
  expect(
    guidelineFailures,
    isEmpty,
    reason: 'flutter_test guideline failures',
  );
  return scan.measured.length;
}
