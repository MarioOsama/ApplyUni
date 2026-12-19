/// Shared setup for the design-system golden tests (spec 002, T095).
///
/// Goldens run only on Linux: Windows and macOS rasterize text and
/// anti-aliasing differently, so a baseline made there never matches CI
/// (research R16). Generate baselines in the CI image, see quickstart §5.
library;

import 'dart:io';

import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/component_harness.dart';

/// True off Linux, where goldens are skipped.
///
/// Pass it to `testWidgets(skip: ...)`.
final bool goldenSkip = !Platform.isLinux;

/// Pumps [children] as a column on a [width] × [height] surface at a device
/// pixel ratio of 1, in [locale] and at [textScale], with the spinner frames
/// pumped by hand.
///
/// The surface is fixed, so the PNG has the same pixel size on every run.
/// It never settles: loading buttons animate forever, so it pumps one
/// fixed frame instead (`animated: true` in `pumpComponent`).
Future<void> pumpGolden(
  WidgetTester tester, {
  required Locale locale,
  required double height,
  required List<Widget> children,
  double width = 402,
  double textScale = 1,
  bool gutter = true,
  Color? background,
}) async {
  await pumpComponent(
    tester,
    (_) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(height: AppSpacing.s12),
          children[i],
        ],
      ],
    ),
    locale: locale,
    size: Size(width, height),
    textScale: textScale,
    animated: true,
    gutter: gutter,
    background: background,
  );
}
