import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const childKey = Key('child');
  const content = Size(40, 20);
  // Loose, so without FillWidth the child would keep its own 40 width.
  const loose300 = BoxConstraints(maxWidth: 300);

  Widget host(Widget child) => Directionality(
    textDirection: TextDirection.ltr,
    child: Align(alignment: AlignmentDirectional.topStart, child: child),
  );

  const filled = FillWidth(
    child: SizedBox(
      key: childKey,
      child: SizedBox(width: 40, height: 20),
    ),
  );

  testWidgets('fills a bounded width and keeps the child height', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(ConstrainedBox(constraints: loose300, child: filled)),
    );

    expect(tester.getSize(find.byKey(childKey)), const Size(300, 20));
    expect(tester.takeException(), isNull);
  });

  testWidgets('hugs its child in an unbounded width instead of throwing', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: filled,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(childKey)), content);
  });

  testWidgets('reports intrinsics, so IntrinsicHeight works around it', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        ConstrainedBox(
          constraints: loose300,
          child: const IntrinsicHeight(child: filled),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(childKey)), const Size(300, 20));
  });

  testWidgets('dry layout matches the real layout', (tester) async {
    await tester.pumpWidget(
      host(ConstrainedBox(constraints: loose300, child: filled)),
    );
    final box = tester.renderObject<RenderBox>(find.byType(FillWidth));

    expect(
      box.getDryLayout(const BoxConstraints(maxWidth: 300)),
      const Size(300, 20),
    );
    expect(box.getDryLayout(const BoxConstraints()), content);
  });
}
