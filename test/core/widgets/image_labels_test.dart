// Optional image labels on the shared components (spec 005, FR-039).
// Without a label each image stays decorative, as spec 002 drew them
// (002 FR-044); with one it is announced as an image with that label.
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const String _logo = 'APU logo';
const String _photo = 'Photo of APU';

/// Whether a semantics node labelled [label], or holding it among merged
/// labels, is on screen.
Finder _announced(String label) => find.bySemanticsLabel(RegExp(label));

void main() {
  final cases =
      <String, ({Widget labelled, Widget plain, List<String> labels})>{
        'AppLogoTile': (
          labelled: const AppLogoTile.header(image: null, semanticLabel: _logo),
          plain: const AppLogoTile.header(image: null),
          labels: [_logo],
        ),
        'AppUniversityHeader': (
          labelled: const AppUniversityHeader(
            name: 'APU',
            logo: null,
            logoLabel: _logo,
          ),
          plain: const AppUniversityHeader(name: 'APU', logo: null),
          labels: [_logo],
        ),
        'AppRowLeading.logo': (
          labelled: const AppListRow(
            title: 'APU',
            leading: AppRowLeading.logo(null, semanticLabel: _logo),
            trailing: AppRowTrailing.none,
          ),
          plain: const AppListRow(
            title: 'APU',
            leading: AppRowLeading.logo(null),
            trailing: AppRowTrailing.none,
          ),
          labels: [_logo],
        ),
        'AppUniversityCard.compact': (
          labelled: const AppUniversityCard.compact(
            name: 'APU',
            photoLabel: _photo,
            logoLabel: _logo,
          ),
          plain: const AppUniversityCard.compact(name: 'APU'),
          labels: [_photo, _logo],
        ),
        'AppUniversityCard.full': (
          labelled: const AppUniversityCard.full(
            name: 'APU',
            stats: [],
            photoLabel: _photo,
            logoLabel: _logo,
          ),
          plain: const AppUniversityCard.full(name: 'APU', stats: []),
          labels: [_photo, _logo],
        ),
        'AppAppBar.hero': (
          labelled: const AppAppBar.hero(photoLabel: _photo),
          plain: const AppAppBar.hero(),
          labels: [_photo],
        ),
      };

  for (final MapEntry(key: name, value: c) in cases.entries) {
    testWidgets('$name: a label is announced; without one the image stays '
        'decorative', (tester) async {
      final semantics = tester.ensureSemantics();
      try {
        await pumpComponent(tester, (_) => c.labelled, gutter: false);
        for (final label in c.labels) {
          expect(_announced(label), findsOneWidget, reason: label);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpComponent(tester, (_) => c.plain, gutter: false);
        for (final label in c.labels) {
          expect(_announced(label), findsNothing, reason: label);
        }
      } finally {
        semantics.dispose();
      }
    });
  }

  testWidgets('a labelled image is flagged as an image', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await pumpComponent(
        tester,
        (_) => const AppLogoTile.bar(image: null, semanticLabel: _logo),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_logo)),
        matchesSemantics(label: _logo, isImage: true),
      );
    } finally {
      semantics.dispose();
    }
  });
}
