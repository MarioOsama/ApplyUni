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

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// One scroll step, as a fraction of the viewport. A quarter, so anything
/// up to three quarters of the viewport is seen whole at some stop: a list
/// row at text scale 1.3 under a fixed header, a carousel card (spec 005).
const double _stepFraction = 0.25;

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

/// A scroll viewport above a node, and the edges with more content beyond
/// them: only those edges can cut a node.
typedef _Clip = ({
  Rect rect,
  bool cutsTop,
  bool cutsBottom,
  bool cutsLeft,
  bool cutsRight,
});

/// A horizontal scroller on show (a carousel), as its viewport's rectangle
/// in logical pixels and how far its content is shifted from its start.
typedef HorizontalShift = ({Rect viewport, double shift});

/// Walks the semantics tree and records every tappable node in [scan].
///
/// A node is measured only when it is inside the view (edges included) and
/// strictly inside every scroll viewport edge with more content beyond it; a
/// node touching such an edge may be cut by it, so it is left for another
/// offset. An edge with nothing beyond (a viewport whose content fits, or
/// the end a list is scrolled to) cuts nothing, so a full-width control or a
/// list's last row flush with its end is measured.
///
/// [horizontal] gives the shift of each horizontal scroller on show, so a
/// node inside one is recorded in that scroller's content coordinates too
/// (spec 005: Explore's carousel).
void scanSemanticsTree(
  WidgetTester tester,
  TapScan scan,
  double scrolled, {
  List<HorizontalShift> horizontal = const [],
}) {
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
        // Scrolling up moves the content up, so more lies below.
        (
          rect: rect,
          cutsTop: data.hasAction(SemanticsAction.scrollDown),
          cutsBottom: data.hasAction(SemanticsAction.scrollUp),
          cutsLeft: data.hasAction(SemanticsAction.scrollRight),
          cutsRight: data.hasAction(SemanticsAction.scrollLeft),
        ),
    ];
    final tappable =
        !node.isMergedIntoParent &&
        !data.flagsCollection.isHidden &&
        (data.hasAction(SemanticsAction.tap) ||
            data.hasAction(SemanticsAction.longPress));
    if (tappable) {
      // Content coordinates for scrolled nodes.
      final shift = clips.any((c) => c.cutsTop || c.cutsBottom) ? scrolled : 0;
      var shiftX = 0.0;
      for (final clip in clips.where((c) => c.cutsLeft || c.cutsRight)) {
        final logical = Rect.fromLTRB(
          clip.rect.left / dpr,
          clip.rect.top / dpr,
          clip.rect.right / dpr,
          clip.rect.bottom / dpr,
        );
        for (final h in horizontal) {
          // The clip is the scroller's viewport cut by the screen, so its
          // top or bottom may differ when the scroller is partly off screen
          // (spec 005: U.2's chips in the gallery); it still lies inside
          // that viewport, and inside no other scroller's.
          if ((h.viewport.left - logical.left).abs() < 1 &&
              (h.viewport.right - logical.right).abs() < 1 &&
              logical.top >= h.viewport.top - 1 &&
              logical.bottom <= h.viewport.bottom + 1) {
            shiftX += h.shift;
          }
        }
      }
      final piece = (
        label: data.label,
        rect: Rect.fromLTWH(
          rect.left / dpr + shiftX,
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
      // Strictly inside an edge with more beyond it; up to an edge with
      // nothing beyond (the end of a list, as a sheet's last row).
      bool within(double margin, {required bool cuts}) =>
          cuts ? margin > gap : margin >= -gap;
      final inClips = clips.every(
        (clip) =>
            within(rect.left - clip.rect.left, cuts: clip.cutsLeft) &&
            within(clip.rect.right - rect.right, cuts: clip.cutsRight) &&
            within(rect.top - clip.rect.top, cuts: clip.cutsTop) &&
            within(clip.rect.bottom - rect.bottom, cuts: clip.cutsBottom),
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
///
/// A sheet over a page is the screen on show: its scroll views come first.
ScrollPosition? mainVerticalScroll(WidgetTester tester) {
  final all = [
    for (final state in tester.stateList<ScrollableState>(
      find.byType(Scrollable),
    ))
      if (state.position.axis == Axis.vertical &&
          state.position.maxScrollExtent > 0)
        state,
  ];
  // Each navigator has its own current route, so a sheet is found by its
  // BottomSheet instead.
  final onTop = [
    for (final state in all)
      if (state.context.findAncestorWidgetOfExactType<BottomSheet>() != null)
        state,
  ];
  final positions = [
    for (final state in onTop.isEmpty ? all : onTop) state.position,
  ];
  if (positions.isEmpty) return null;
  // The page's own scroll view is the one with the longest content.
  return positions.reduce(
    (a, b) => a.maxScrollExtent >= b.maxScrollExtent ? a : b,
  );
}

/// The horizontal scrollers on show whose content overflows (a carousel;
/// a text field's own scroll view only when its text does).
List<ScrollableState> _horizontalScrollers(WidgetTester tester) => [
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  ))
    if (state.position.axis == Axis.horizontal &&
        state.position.maxScrollExtent > 0)
      state,
];

List<HorizontalShift> _horizontalShifts(WidgetTester tester) => [
  for (final state in _horizontalScrollers(tester))
    if (state.context.findRenderObject() case final RenderBox box
        when box.hasSize && box.attached)
      (
        viewport: box.localToGlobal(Offset.zero) & box.size,
        // Content moves against the scroll direction; in a reversed (RTL)
        // scroller it moves right.
        shift: state.position.axisDirection == AxisDirection.left
            ? -state.position.pixels
            : state.position.pixels,
      ),
];

/// Whether [state]'s viewport is whole on screen: inside the view, and,
/// when it scrolls with the page, inside [page]'s viewport too (a fixed
/// header's chip row doesn't).
bool _onScreen(
  WidgetTester tester,
  ScrollableState state,
  ScrollPosition? page,
) {
  Rect? rectOf(BuildContext context) {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize && box.attached
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
  }

  bool inside(Rect rect, Rect outer) =>
      rect.top >= outer.top - 0.5 && rect.bottom <= outer.bottom + 0.5;

  final rect = rectOf(state.context);
  if (rect == null) return false;
  final view = tester.binding.renderViews.first.flutterView;
  if (!inside(
    rect,
    Offset.zero & (view.physicalSize / view.devicePixelRatio),
  )) {
    return false;
  }
  if (page == null) return true;
  final pageContext = page.context.storageContext;
  var inPage = false;
  state.context.visitAncestorElements((element) {
    inPage = element == pageContext;
    return !inPage;
  });
  final pageRect = rectOf(pageContext);
  return !inPage || (pageRect != null && inside(rect, pageRect));
}

/// Asks every render object for fresh semantics.
///
/// A scroll moves a list's children but doesn't recompute the clipped
/// rectangles of the nodes inside one child, so a row in a tall card (one
/// child holding many rows, as U.4's) keeps the clip of an earlier offset
/// and reads as cut short. A fresh pass measures it where it now is.
void _refreshSemantics(WidgetTester tester) {
  void mark(RenderObject object) {
    object
      ..markNeedsSemanticsUpdate()
      ..visitChildren(mark);
  }

  mark(tester.binding.renderViews.first);
}

/// Steps [position] a quarter of a viewport at a time from its start to its
/// end, running [atEach] at every stop but the start when [skipStart].
///
/// The end is read again at every stop: a lazy list's extent is an estimate
/// that grows as it builds, and a paged list loads its next page at its end
/// (spec 005's lists), so stops worked out up front would never reach the
/// last items.
Future<void> _stepThrough(
  WidgetTester tester,
  ScrollPosition position,
  Future<void> Function(double offset) atEach, {
  bool skipStart = false,
}) async {
  var target = position.minScrollExtent;
  // A bound, so a list that keeps growing fails instead of hanging.
  for (var stop = 0; stop < 500; stop++) {
    final offset = math.min(target, position.maxScrollExtent);
    position.jumpTo(offset);
    _refreshSemantics(tester);
    // A second frame lets a page that loads at the end arrive.
    await tester.pump();
    await tester.pump();
    if (!(skipStart && stop == 0)) await atEach(offset);
    if (offset >= position.maxScrollExtent) return;
    target = offset + position.viewportDimension * _stepFraction;
  }
  fail('the scroll view kept growing: its end was never reached');
}

/// Runs both guidelines and the coverage scan at every scroll offset of the
/// screen on show, and returns how many tappable nodes it measured.
///
/// At each vertical offset, every horizontal scroller on show is also
/// stepped through to its end and back, so a carousel's later cards are
/// measured whole (spec 005).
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
  final guidelineFailures = <String>[];
  Future<void> check(String where) async {
    // Collected rather than thrown, so a guideline failure at one offset
    // doesn't stop the strict scan from covering the rest of the screen.
    for (final guideline in [
      if (sizeGuideline) androidTapTargetGuideline,
      labeledTapTargetGuideline,
    ]) {
      try {
        await expectLater(tester, meetsGuideline(guideline));
      } on TestFailure catch (failure) {
        guidelineFailures.add('at $where: ${failure.message}');
      }
    }
    scanSemanticsTree(
      tester,
      scan,
      scroll?.pixels ?? 0,
      horizontal: _horizontalShifts(tester),
    );
  }

  // Each horizontal scroller is stepped through once, at the first stop
  // that shows it whole: its cards are measured there.
  final stepped = <ScrollableState>{};
  Future<void> atOffset(double offset) async {
    await check('offset $offset');
    for (final (index, state) in _horizontalScrollers(tester).indexed) {
      if (stepped.contains(state) || !_onScreen(tester, state, scroll)) {
        continue;
      }
      stepped.add(state);
      final position = state.position;
      final start = position.pixels;
      await _stepThrough(
        tester,
        position,
        (x) => check('offset $offset, scroller $index at $x'),
        // Its start was checked with the page, unless it sat elsewhere (a
        // chip row scrolled to its selected chip).
        skipStart: start <= position.minScrollExtent,
      );
      position.jumpTo(start);
      await tester.pump();
    }
  }

  if (scroll == null) {
    await atOffset(0);
  } else {
    await _stepThrough(tester, scroll, atOffset);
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
