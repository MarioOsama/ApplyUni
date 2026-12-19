// AppHeroStatusBand: the status bar over a scrolled-away hero (spec 005,
// Maro 2026-11-09).
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

const double _inset = 24;

void main() {
  Future<void> pumpBand(WidgetTester tester) => tester.pumpApp(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(padding: const EdgeInsets.only(top: _inset)),
        child: Scaffold(
          body: AppHeroStatusBand(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const AppAppBar.hero(),
                for (var i = 0; i < 40; i++)
                  SizedBox(height: 60, child: Text('Row $i')),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  double opacity(WidgetTester tester) => tester
      .widget<AnimatedOpacity>(
        find.descendant(
          of: find.byType(AppHeroStatusBand),
          matching: find.byType(AnimatedOpacity),
        ),
      )
      .opacity;

  // The status-bar style a dark band asks for, or null without one.
  Finder darkRegion() => find.byWidgetPredicate(
    (w) =>
        w is AnnotatedRegion<SystemUiOverlayStyle> &&
        w.value.statusBarIconBrightness == Brightness.dark,
  );

  testWidgets('hidden over the hero; shown with dark icons once the white '
      'content reaches the status bar; hidden again back up', (tester) async {
    await pumpBand(tester);
    expect(opacity(tester), 0);
    expect(darkRegion(), findsNothing);
    final band = tester.getRect(
      find.descendant(
        of: find.byType(AppHeroStatusBand),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(band.top, 0);
    expect(band.height, _inset);

    // Just short of the sheet edge reaching the status bar.
    final threshold = AppSizes.hero - AppSizes.heroSheetEdge - _inset;
    await tester.drag(find.byType(ListView), Offset(0, -(threshold - 20)));
    await tester.pumpAndSettle();
    expect(opacity(tester), 0);

    await tester.drag(find.byType(ListView), const Offset(0, -60));
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
    expect(darkRegion(), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    expect(opacity(tester), 0);
    expect(darkRegion(), findsNothing);
  });

  testWidgets('takes no taps and says nothing to screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBand(tester);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppHeroStatusBand),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byType(AppHeroStatusBand),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
    semantics.dispose();
  });
}
