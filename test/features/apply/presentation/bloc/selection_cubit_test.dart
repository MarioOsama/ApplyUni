import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../apply_mocks.dart';
import '../../apply_samples.dart';

const _labels = ProgrammeLabels(
  levels: [Level(id: 6, nameEn: 'Diploma', nameAr: 'دبلومه')],
  fields: [
    Field(id: 1, key: 'a', displayName: 'Accounting', departmentIds: [1]),
  ],
);

void main() {
  late MockWatchSelectionUseCase watch;
  late MockRemoveUniversityUseCase remove;
  late MockClearSelectionUseCase clear;
  late MockGetProgrammeLabelsUseCase getLabels;
  late StreamController<Selection?> changes;

  final three = ApplySamples.selection([1, 2, 3]);
  final two = ApplySamples.selection([1, 2]);

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    watch = MockWatchSelectionUseCase();
    remove = MockRemoveUniversityUseCase();
    clear = MockClearSelectionUseCase();
    getLabels = MockGetProgrammeLabelsUseCase();
    changes = StreamController<Selection?>.broadcast();
    when(() => watch.current).thenReturn(three);
    when(() => watch(any())).thenAnswer((_) => changes.stream);
    when(() => getLabels()).thenAnswer((_) async => _labels);
  });

  tearDown(() => changes.close());

  SelectionCubit build() => SelectionCubit(
    watchSelection: watch,
    removeUniversity: remove,
    clearSelection: clear,
    getLabels: getLabels,
  );

  test('starts from the selection as it is now (no first-frame gap)', () {
    final cubit = build();
    expect(cubit.state, SelectionState(selection: three));
    expect(cubit.state.contains(2), isTrue);
    expect(cubit.state.contains(9), isFalse);
    unawaited(cubit.close());
  });

  test('with no selection: none, and contains nothing', () {
    when(() => watch.current).thenReturn(null);
    final cubit = build();
    expect(cubit.state.selection, isNull);
    expect(cubit.state.contains(1), isFalse);
    unawaited(cubit.close());
  });

  blocTest<SelectionCubit, SelectionState>(
    'follows every change of the selection, the clearing included',
    build: build,
    act: (_) async {
      changes
        ..add(two)
        ..add(null);
    },
    expect: () => [
      SelectionState(selection: two),
      const SelectionState(),
    ],
  );

  blocTest<SelectionCubit, SelectionState>(
    'remove and clear go to their use cases',
    build: build,
    act: (cubit) => cubit
      ..remove(2)
      ..clear(),
    verify: (_) {
      verify(() => remove(2)).called(1);
      verify(() => clear()).called(1);
    },
  );

  blocTest<SelectionCubit, SelectionState>(
    'loadLabels reads them once',
    build: build,
    act: (cubit) async {
      await cubit.loadLabels();
      await cubit.loadLabels();
    },
    expect: () => [SelectionState(selection: three, labels: _labels)],
    verify: (_) => verify(() => getLabels()).called(1),
  );

  blocTest<SelectionCubit, SelectionState>(
    'labels that failed to load are read again next time',
    setUp: () {
      var calls = 0;
      when(
        () => getLabels(),
      ).thenAnswer((_) async => calls++ == 0 ? ProgrammeLabels.none : _labels);
    },
    build: build,
    act: (cubit) async {
      await cubit.loadLabels();
      await cubit.loadLabels();
    },
    expect: () => [SelectionState(selection: three, labels: _labels)],
    verify: (_) => verify(() => getLabels()).called(2),
  );

  test('stops following once closed', () async {
    final cubit = build();
    await cubit.close();
    expect(changes.hasListener, isFalse);
  });
}
