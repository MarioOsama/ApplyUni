import 'dart:async';

import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps frames for [duration] of real time (the binding is live, and the
/// shimmer animates forever, so `pumpAndSettle` would never return).
Future<void> pumpFor(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Polls [done] until it is true, failing with [what] after [timeout].
Future<void> waitUntil(
  WidgetTester tester,
  FutureOr<bool> Function() done, {
  required String what,
  Duration timeout = const Duration(seconds: 60),
}) async {
  final end = DateTime.now().add(timeout);
  while (!await done()) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('Timed out waiting for $what');
    }
    await tester.pump(const Duration(milliseconds: 250));
  }
}

/// Whether a skeleton or a spinner is on screen.
bool isLoading() =>
    find.byType(AppShimmer).evaluate().isNotEmpty ||
    find.byType(CircularProgressIndicator).evaluate().isNotEmpty;

/// Waits for the screen to stop loading, then for pictures to arrive.
///
/// It also closes what the app may put over the screen by itself: the
/// notifications pre-prompt sheet ("Not now"). Snack bars are waited out.
Future<void> settle(
  WidgetTester tester,
  AppLocalizations l10n, {
  Duration pictures = const Duration(seconds: 4),
}) async {
  await pumpFor(tester, const Duration(milliseconds: 600));
  var quiet = 0;
  final end = DateTime.now().add(const Duration(seconds: 90));
  while (quiet < 4) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('The screen kept loading');
    }
    final later = find.text(l10n.notificationsPromptLater);
    if (later.evaluate().isNotEmpty) {
      await tester.tap(later.first);
      await pumpFor(tester, const Duration(seconds: 1));
      quiet = 0;
      continue;
    }
    if (isLoading() || find.byType(SnackBar).evaluate().isNotEmpty) {
      quiet = 0;
    } else {
      quiet++;
    }
    await tester.pump(const Duration(milliseconds: 300));
  }
  await pumpFor(tester, pictures);
}

/// The vertical scrollables that are on screen.
Finder verticalScrollables() => find
    .byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical)
    .hitTestable();

/// Scrolls the screen, in both directions, until the centre of [target] can
/// take a tap.
Future<void> scrollTo(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 25; i++) {
    if (target.evaluate().isNotEmpty) {
      // To the middle of every list around it, at once.
      await Scrollable.ensureVisible(target.evaluate().first, alignment: 0.5);
      await pumpFor(tester, const Duration(milliseconds: 400));
      if (target.hitTestable().evaluate().isNotEmpty) return;
    }
    // Not built yet (a lazy list): scroll the page down to build more.
    final scrollables = verticalScrollables();
    if (scrollables.evaluate().isEmpty) break;
    await tester.drag(
      scrollables.first,
      const Offset(0, -260),
      warnIfMissed: false,
    );
    await pumpFor(tester, const Duration(milliseconds: 400));
  }
  throw TestFailure(
    'Could not scroll to ${target.describeMatch(Plurality.one)}',
  );
}

/// Puts every vertical list on screen back at its top.
Future<void> scrollToTop(WidgetTester tester) async {
  for (final element in verticalScrollables().evaluate().toList()) {
    final state = (element as StatefulElement).state as ScrollableState;
    state.position.jumpTo(state.position.minScrollExtent);
  }
  await pumpFor(tester, const Duration(milliseconds: 500));
}
