import 'package:apply_uni_app/app/router/catalogue_slot_builders.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('wraps the page in slots, every one empty until the stories '
      'fill them', (tester) async {
    CatalogueSlots? seen;
    await tester.pumpWidget(
      CatalogueSlotBuilders.wrap(
        Builder(
          builder: (context) {
            seen = CatalogueSlots.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final slots = seen;
    expect(slots, isNotNull);
    expect(slots?.programmeHeroAction, isNull);
    expect(slots?.programmeBarLeading, isNull);
    expect(slots?.onApply, isNull);
    expect(slots?.universityCard, isNull);
    expect(slots?.bottomOverlay, isNull);
    expect(slots?.onProgrammeOpened, isNull);
  });
}
