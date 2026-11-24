import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Records the slots it sees each time it builds.
class _Reader extends StatelessWidget {
  const _Reader(this.seen);

  final List<CatalogueSlots?> seen;

  @override
  Widget build(BuildContext context) {
    seen.add(CatalogueSlots.maybeOf(context));
    return const SizedBox.shrink();
  }
}

Widget _overlay(BuildContext context) => const Text('overlay');
Widget _otherOverlay(BuildContext context) => const Text('other');

void main() {
  testWidgets('maybeOf is null without slots', (tester) async {
    final seen = <CatalogueSlots?>[];
    await tester.pumpWidget(_Reader(seen));
    expect(seen.single, isNull);
  });

  testWidgets('maybeOf finds the nearest slots; all are optional', (
    tester,
  ) async {
    final seen = <CatalogueSlots?>[];
    await tester.pumpWidget(CatalogueSlots(child: _Reader(seen)));
    final slots = seen.single;
    expect(slots, isNotNull);
    expect(slots?.programmeHeroAction, isNull);
    expect(slots?.programmeBarLeading, isNull);
    expect(slots?.onApply, isNull);
    expect(slots?.universityCard, isNull);
    expect(slots?.bottomOverlay, isNull);
    expect(slots?.onProgrammeOpened, isNull);
  });

  testWidgets('dependents rebuild only when a slot changes', (tester) async {
    final seen = <CatalogueSlots?>[];
    final reader = _Reader(seen);
    await tester.pumpWidget(
      CatalogueSlots(bottomOverlay: _overlay, child: reader),
    );
    await tester.pumpWidget(
      CatalogueSlots(bottomOverlay: _overlay, child: reader),
    );
    expect(seen, hasLength(1));

    await tester.pumpWidget(
      CatalogueSlots(bottomOverlay: _otherOverlay, child: reader),
    );
    expect(seen, hasLength(2));
    expect(seen.last?.bottomOverlay, same(_otherOverlay));
  });
}
