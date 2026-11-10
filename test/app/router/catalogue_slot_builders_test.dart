import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/catalogue_slot_builders.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_starter_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/apply/apply_mocks.dart';

void main() {
  late ApplyStarterCubit starter;

  setUp(() {
    starter = ApplyStarterCubit(MockStartSelectionUseCase());
    sl.registerFactory<ApplyStarterCubit>(() => starter);
  });

  tearDown(sl.reset);

  Future<CatalogueSlots?> pumpSlots(WidgetTester tester) async {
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
    return seen;
  }

  testWidgets("P.1's Apply is apply's startApplying (US1); the other slots "
      'stay empty until their stories fill them', (tester) async {
    final slots = await pumpSlots(tester);
    expect(slots, isNotNull);
    expect(slots?.onApply, same(startApplying));
    expect(slots?.programmeHeroAction, isNull);
    expect(slots?.programmeBarLeading, isNull);
    expect(slots?.universityCard, isNull);
    expect(slots?.bottomOverlay, isNull);
    expect(slots?.onProgrammeOpened, isNull);
  });

  testWidgets('the starter cubit is provided above the page, made only when '
      'Apply reads it', (tester) async {
    late BuildContext page;
    var made = 0;
    sl
      ..unregister<ApplyStarterCubit>()
      ..registerFactory<ApplyStarterCubit>(() {
        made++;
        return starter;
      });
    await tester.pumpWidget(
      CatalogueSlotBuilders.wrap(
        Builder(
          builder: (context) {
            page = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(made, 0);
    expect(page.read<ApplyStarterCubit>(), same(starter));
    expect(made, 1);
  });

  testWidgets('a rebuild keeps the same slots, so the pages under them '
      "aren't told to rebuild", (tester) async {
    final first = await pumpSlots(tester);
    final second = await pumpSlots(tester);
    expect(second?.onApply, same(first?.onApply));
    expect(second?.updateShouldNotify(first!), isFalse);
  });
}
