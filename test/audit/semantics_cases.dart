/// Shared helpers of the semantics audit (spec 002, T090): localizations,
/// a tiny PNG, semantics lifecycle and the node walks. Not a test itself:
/// the name has no `_test` suffix, so `flutter test` doesn't run it.
library;

import 'dart:convert';

import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';

/// The English strings the labels are compared against.
final semEn = AppLocalizationsEn();

/// The Arabic strings the labels are compared against.
final semAr = AppLocalizationsAr();

/// A valid 1 x 1 PNG, so the image path runs with no network.
final semPng = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==',
  ),
);

/// The ancestor of [icon] that owns the control (an icon button, a nav
/// button), so the label is read from the control and not from its glyph.
Finder controlOf(IconData icon, {Type type = AppIconButton}) =>
    find.ancestor(of: find.byIcon(icon), matching: find.byType(type));

/// Runs [check] with semantics on, and turns them off again whatever
/// happens, so one failing test can't leave them enabled for the next.
Future<void> withSemantics(
  WidgetTester tester,
  Future<void> Function() check,
) async {
  final handle = tester.ensureSemantics();
  try {
    await check();
  } finally {
    handle.dispose();
  }
}

/// Every semantics node on screen.
List<SemanticsNode> allNodes(WidgetTester tester) {
  // The view's own pipeline owner holds the semantics tree.
  final root =
      tester.binding.renderViews.first.owner?.semanticsOwner?.rootSemanticsNode;
  expect(root, isNotNull, reason: 'semantics must be enabled');
  final nodes = <SemanticsNode>[];
  void walk(SemanticsNode node) {
    nodes.add(node);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  // Safe: expect() above fails the test when the root is null.
  walk(root!);
  return nodes;
}

/// Fails if any node on screen is an image: logos and photos must be
/// excluded, because the name next to them already says what they show.
void expectNoImageNode(WidgetTester tester) {
  expect(
    allNodes(
      tester,
    ).where((n) => n.getSemanticsData().flagsCollection.isImage),
    isEmpty,
    reason: 'a decorative logo or photo is announced as an image',
  );
}

/// Fails unless [finder] is on screen and announces the [en] or [ar] string
/// for the language pumped (see `expectLocalizedLabel`).
void expectLabel(
  WidgetTester tester,
  Finder finder,
  String Function(AppLocalizationsEn) en,
  String Function(AppLocalizationsAr) ar,
) {
  expect(finder, findsOneWidget, reason: 'control is not on screen');
  expectLocalizedLabel(tester, finder, en: en(semEn), ar: ar(semAr));
}
