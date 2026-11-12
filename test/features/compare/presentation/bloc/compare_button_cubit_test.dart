import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/compare/domain/entities/add_to_comparison_result.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../catalogue/catalogue_samples.dart';
import '../../compare_mocks.dart';
import '../../compare_samples.dart';

/// The programme the button is for: id 23, as P.1 shows it.
final Programme _programme = CatalogueSamples.programme();

void main() {
  late MockAddToComparisonUseCase add;
  late MockRemoveFromComparisonUseCase remove;
  late MockWatchComparisonUseCase watch;
  late StreamController<Comparison> changes;
  late Comparison current;
  late CompareButtonCubit cubit;

  /// What the store does: it changes, then it tells the listeners.
  void comparisonChanges(Comparison next) {
    current = next;
    changes.add(next);
  }

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(_programme);
  });

  setUp(() {
    add = MockAddToComparisonUseCase();
    remove = MockRemoveFromComparisonUseCase();
    watch = MockWatchComparisonUseCase();
    changes = StreamController<Comparison>.broadcast(sync: true);
    current = Comparison.empty;
    when(() => watch.current).thenAnswer((_) => current);
    when(() => watch(any())).thenAnswer((_) => changes.stream);
    when(() => remove(any())).thenAnswer((invocation) async {
      final id = invocation.positionalArguments.first as int;
      comparisonChanges(current.remove(id));
      return const Right(unit);
    });
  });

  tearDown(() async {
    await cubit.close();
    await changes.close();
  });

  CompareButtonCubit make() => cubit = CompareButtonCubit(
    addToComparison: add,
    removeFromComparison: remove,
    watchComparison: watch,
  );

  /// Adds like the store: the real rule over a real comparison.
  void addLikeTheStore() {
    when(() => add(any())).thenAnswer((invocation) async {
      final programme = invocation.positionalArguments.first as Programme;
      final outcome = current.add(CompareSamples.entry(programme.id));
      comparisonChanges(outcome.comparison);
      return Right(outcome.result);
    });
  }

  List<CompareButtonState> record() {
    final states = <CompareButtonState>[];
    cubit.stream.listen(states.add);
    return states;
  }

  // The effects the listeners would see: a change of effect, by identity.
  List<CompareButtonEffect> effectsOf(List<CompareButtonState> states) {
    final effects = <CompareButtonEffect>[];
    for (final state in states) {
      final effect = state.effect;
      if (effect != null &&
          (effects.isEmpty || !identical(effects.last, effect))) {
        effects.add(effect);
      }
    }
    return effects;
  }

  group('state', () {
    test('starts from the comparison as it is', () {
      current = CompareSamples.comparison([5, 23]);
      make();
      expect(cubit.state.ids, [5, 23]);
      expect(cubit.state.count, 2);
      expect(cubit.state.contains(23), isTrue);
      expect(cubit.state.contains(7), isFalse);
      expect(cubit.state.effect, isNull);
    });

    test('follows the comparison when something else changes it, with '
        'no effect', () async {
      make();
      final states = record();
      comparisonChanges(CompareSamples.comparison([23, 4]));
      comparisonChanges(CompareSamples.comparison([4]));
      await pumpEventQueue();

      expect(states.map((s) => s.ids), [
        [23, 4],
        [4],
      ]);
      expect(effectsOf(states), isEmpty);
    });

    test('a change that keeps the last effect is not a new effect', () async {
      addLikeTheStore();
      make();
      await cubit.toggle(_programme);
      final states = record();
      comparisonChanges(CompareSamples.comparison([23, 4]));
      await pumpEventQueue();

      expect(effectsOf(states), hasLength(1));
      expect(states.single.effect, same(cubit.state.effect));
    });
  });

  group('toggle: not in the comparison', () {
    test('adds it: C.4 with the count, and the button fills', () async {
      addLikeTheStore();
      current = CompareSamples.comparison([4]);
      make();
      final states = record();

      await cubit.toggle(_programme);
      await pumpEventQueue();

      verify(() => add(_programme)).called(1);
      final effects = effectsOf(states);
      expect(effects, hasLength(1));
      expect((effects.single as CompareAdded).count, 2);
      expect(cubit.state.ids, [4, 23]);
      expect(cubit.state.contains(_programme.id), isTrue);
    });

    test('the first programme: "1 of 3"', () async {
      addLikeTheStore();
      make();
      await cubit.toggle(_programme);
      expect((cubit.state.effect! as CompareAdded).count, 1);
    });

    test('the third programme: "3 of 3"', () async {
      addLikeTheStore();
      current = CompareSamples.comparison([1, 2]);
      make();
      await cubit.toggle(_programme);
      expect((cubit.state.effect! as CompareAdded).count, 3);
    });

    test('at three: C.5, and nothing changes', () async {
      addLikeTheStore();
      current = CompareSamples.comparison([1, 2, 3]);
      make();
      final states = record();

      await cubit.toggle(_programme);
      await pumpEventQueue();

      expect(effectsOf(states).single, isA<CompareFull>());
      expect(cubit.state.ids, [1, 2, 3]);
      expect(current, CompareSamples.comparison([1, 2, 3]));
      verifyNever(() => remove(any()));
    });

    test('in already when the add is answered: nothing to say', () async {
      when(
        () => add(any()),
      ).thenAnswer((_) async => const Right(AddToComparisonResult.alreadyIn));
      make();
      final states = record();

      await cubit.toggle(_programme);
      await pumpEventQueue();

      expect(states, isEmpty);
    });

    test('a failed add says nothing and changes nothing', () async {
      when(
        () => add(any()),
      ).thenAnswer((_) async => const Left(UnknownFailure()));
      make();
      final states = record();

      await cubit.toggle(_programme);
      await pumpEventQueue();

      expect(states, isEmpty);
    });

    test(
      'two adds of the same kind in a row are two effects (identity)',
      () async {
        addLikeTheStore();
        make();
        final states = record();

        await cubit.toggle(_programme);
        await cubit.toggle(_programme); // removes
        await cubit.toggle(_programme); // adds again
        await pumpEventQueue();

        final effects = effectsOf(states);
        expect(effects, [
          isA<CompareAdded>(),
          isA<CompareRemoved>(),
          isA<CompareAdded>(),
        ]);
        expect(identical(effects.first, effects.last), isFalse);
      },
    );
  });

  group('toggle: in the comparison', () {
    test('removes it: the removal effect, and the button empties', () async {
      addLikeTheStore();
      current = CompareSamples.comparison([4, 23]);
      make();
      final states = record();

      await cubit.toggle(_programme);
      await pumpEventQueue();

      verify(() => remove(_programme.id)).called(1);
      verifyNever(() => add(any()));
      expect(effectsOf(states).single, isA<CompareRemoved>());
      expect(cubit.state.ids, [4]);
    });
  });

  group('close', () {
    test('a toggle answered after close emits nothing and does not '
        'throw', () async {
      final answer = Completer<Either<Failure, AddToComparisonResult>>();
      when(() => add(any())).thenAnswer((_) => answer.future);
      make();
      final pending = cubit.toggle(_programme);
      await cubit.close();
      answer.complete(const Right(AddToComparisonResult.added));
      await pending;
      expect(cubit.isClosed, isTrue);
    });

    test('a change of the comparison after close is ignored', () async {
      make();
      await cubit.close();
      expect(
        () => comparisonChanges(CompareSamples.comparison([1])),
        returnsNormally,
      );
    });
  });
}
