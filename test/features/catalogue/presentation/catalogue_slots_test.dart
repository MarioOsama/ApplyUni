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
    expect(slots?.bellBadge, isNull);
    expect(slots?.explorePrompts, isNull);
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

  group('bellBadge (spec 008 US3)', () {
    Widget badge(BuildContext context, Widget Function(int? count) header) =>
        header(3);
    Widget otherBadge(BuildContext _, Widget Function(int? count) header) =>
        header(4);

    Widget header(int? count) => Text('header $count');

    testWidgets('bellBadgeOf builds the header with no count when there are '
        'no slots, or none for the bell', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) => CatalogueSlots.bellBadgeOf(context, header),
          ),
        ),
      );
      expect(find.text('header null'), findsOneWidget);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CatalogueSlots(
            child: Builder(
              builder: (context) => CatalogueSlots.bellBadgeOf(context, header),
            ),
          ),
        ),
      );
      expect(find.text('header null'), findsOneWidget);
    });

    testWidgets('bellBadgeOf builds the header through the slot', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CatalogueSlots(
            bellBadge: badge,
            child: Builder(
              builder: (context) => CatalogueSlots.bellBadgeOf(context, header),
            ),
          ),
        ),
      );
      expect(find.text('header 3'), findsOneWidget);
    });

    testWidgets('dependents rebuild when the slot changes', (tester) async {
      final seen = <CatalogueSlots?>[];
      final reader = _Reader(seen);
      await tester.pumpWidget(CatalogueSlots(bellBadge: badge, child: reader));
      await tester.pumpWidget(CatalogueSlots(bellBadge: badge, child: reader));
      expect(seen, hasLength(1));

      await tester.pumpWidget(
        CatalogueSlots(bellBadge: otherBadge, child: reader),
      );
      expect(seen, hasLength(2));
      expect(seen.last?.bellBadge, same(otherBadge));
    });
  });

  group('explorePrompts (spec 008 US4)', () {
    Widget prompts(BuildContext _) => const Text('prompts');
    Widget otherPrompts(BuildContext _) => const Text('other prompts');

    testWidgets('explorePromptsOf is null when there are no slots, or none '
        'for the prompts', (tester) async {
      Widget? seen = const SizedBox.shrink();
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            seen = CatalogueSlots.explorePromptsOf(context);
            return const SizedBox.shrink();
          },
        ),
      );
      expect(seen, isNull);

      seen = const SizedBox.shrink();
      await tester.pumpWidget(
        CatalogueSlots(
          child: Builder(
            builder: (context) {
              seen = CatalogueSlots.explorePromptsOf(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(seen, isNull);
    });

    testWidgets('explorePromptsOf builds the slot for the context', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CatalogueSlots(
            explorePrompts: prompts,
            child: Builder(
              builder: (context) =>
                  CatalogueSlots.explorePromptsOf(context) ??
                  const Text('none'),
            ),
          ),
        ),
      );
      expect(find.text('prompts'), findsOneWidget);
    });

    testWidgets('dependents rebuild when the slot changes', (tester) async {
      final seen = <CatalogueSlots?>[];
      final reader = _Reader(seen);
      await tester.pumpWidget(
        CatalogueSlots(explorePrompts: prompts, child: reader),
      );
      await tester.pumpWidget(
        CatalogueSlots(explorePrompts: prompts, child: reader),
      );
      expect(seen, hasLength(1));

      await tester.pumpWidget(
        CatalogueSlots(explorePrompts: otherPrompts, child: reader),
      );
      expect(seen, hasLength(2));
      expect(seen.last?.explorePrompts, same(otherPrompts));
    });
  });
}
