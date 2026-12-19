import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/read_more_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// About 600 characters, as long as a real description might run.
final String _long = List.filled(
  6,
  'This diploma covers financial accounting, management accounting, '
  'taxation and auditing.',
).join(' ');

const _short = 'A two-year diploma in accounting.';

// The description is the first Text; "Read more" holds the second.
Text _description(WidgetTester tester) => tester.widget<Text>(
  find
      .descendant(of: find.byType(ReadMoreText), matching: find.byType(Text))
      .first,
);

void main() {
  test('shows: only with a description that has text', () {
    expect(AboutSection.shows(null), isFalse);
    expect(AboutSection.shows(''), isFalse);
    expect(AboutSection.shows('   '), isFalse);
    expect(AboutSection.shows(_short), isTrue);
  });

  testWidgets('the heading is a header, then the description', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, (_) => const AboutSection(description: _short));
    expect(find.text('About this programme'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('About this programme')),
      matchesSemantics(label: 'About this programme', isHeader: true),
    );
    expect(find.text(isolate(_short)), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a short description: no "Read more"', (tester) async {
    await pumpComponent(tester, (_) => const AboutSection(description: _short));
    expect(find.text('Read more'), findsNothing);
    expect(_description(tester).maxLines, isNull);
  });

  testWidgets('a description of 600 characters at 1.3: four lines, then '
      '"Read more" shows it all in place', (tester) async {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      await tester.pumpWidget(const SizedBox.shrink());
      await pumpComponent(
        tester,
        // Expanded, the text runs past the screen, as it scrolls on P.1.
        (_) => SingleChildScrollView(child: AboutSection(description: _long)),
        size: const Size(360, 640),
        textScale: 1.3,
        locale: locale,
      );
      expect(_description(tester).maxLines, ReadMoreText.programmeLines);
      final link = find.byType(AppTextLink);
      expect(link, findsOneWidget);
      final cutHeight = tester.getSize(find.byType(AboutSection)).height;

      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.byType(AppTextLink), findsNothing);
      expect(_description(tester).maxLines, isNull);
      expect(
        tester.getSize(find.byType(AboutSection)).height,
        greaterThan(cutHeight),
      );
      expectNoOverflow(tester);
    }
    tester.view
      ..resetPhysicalSize()
      ..resetDevicePixelRatio();
  });

  testWidgets('surrounding spaces are trimmed', (tester) async {
    await pumpComponent(
      tester,
      (_) => const AboutSection(description: '  $_short \n'),
    );
    expect(find.text(isolate(_short)), findsOneWidget);
  });

  testWidgets('en and ar across layouts: no overflow', (tester) async {
    await forEachLayout(
      tester,
      (_) => AboutSection(description: _long),
      (_) => expectNoOverflow(tester),
    );
  });
}
