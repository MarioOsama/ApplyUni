// ComparePicksCubit (F.2, spec 006 T076): runs the replace for the Saved
// list's picks and exposes how it went.
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/compare/domain/entities/comparison_pick.dart';
import 'package:apply_uni_app/features/compare/domain/entities/replace_outcome.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/replace_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_picks_cubit.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../compare_mocks.dart';

const List<ComparisonPick> _picks = [
  ComparisonPick(3, 'Three'),
  ComparisonPick(1, 'One'),
];

const ReplaceOutcome _outcome = ReplaceOutcome(count: 1, goneNames: ['One']);

void main() {
  late MockReplaceComparisonUseCase replace;

  setUpAll(() => registerFallbackValue(const ReplaceComparisonParams([])));

  setUp(() => replace = MockReplaceComparisonUseCase());

  ComparePicksCubit build() => ComparePicksCubit(replaceComparison: replace);

  test('starts idle', () {
    expect(build().state, const ComparePicksState.idle());
  });

  blocTest<ComparePicksCubit, ComparePicksState>(
    'runs the replace with the picks in order, then is replaced with the '
    'outcome (the names that are gone included)',
    build: () {
      when(() => replace(any())).thenAnswer((_) async => const Right(_outcome));
      return build();
    },
    act: (cubit) => cubit.replace(_picks),
    expect: () => const [
      ComparePicksState.running(),
      ComparePicksState.replaced(_outcome),
    ],
    verify: (_) => verify(
      () => replace(const ReplaceComparisonParams(_picks)),
    ).called(1),
  );

  blocTest<ComparePicksCubit, ComparePicksState>(
    'a failure is failed, carrying it',
    build: () {
      when(
        () => replace(any()),
      ).thenAnswer((_) async => const Left(Failure.network()));
      return build();
    },
    act: (cubit) => cubit.replace(_picks),
    expect: () => const [
      ComparePicksState.running(),
      ComparePicksState.failed(Failure.network()),
    ],
  );

  test('a second call while one runs does nothing', () async {
    final answer = Completer<Either<Failure, ReplaceOutcome>>();
    when(() => replace(any())).thenAnswer((_) => answer.future);
    final cubit = build();
    addTearDown(cubit.close);

    final first = cubit.replace(_picks);
    final second = cubit.replace(_picks);
    expect(cubit.state, const ComparePicksState.running());
    answer.complete(const Right(_outcome));
    await Future.wait([first, second]);

    verify(() => replace(any())).called(1);
    expect(cubit.state, const ComparePicksState.replaced(_outcome));
  });

  test('it can run again after it failed, from running again', () async {
    when(
      () => replace(any()),
    ).thenAnswer((_) async => const Left(Failure.timeout()));
    final cubit = build();
    addTearDown(cubit.close);
    await cubit.replace(_picks);
    expect(cubit.state, const ComparePicksState.failed(Failure.timeout()));

    when(() => replace(any())).thenAnswer((_) async => const Right(_outcome));
    await cubit.replace(_picks);
    expect(cubit.state, const ComparePicksState.replaced(_outcome));
  });

  test(
    'closing while it runs leaves the state running, with no error',
    () async {
      final answer = Completer<Either<Failure, ReplaceOutcome>>();
      when(() => replace(any())).thenAnswer((_) => answer.future);
      final cubit = build();

      final running = cubit.replace(_picks);
      await cubit.close();
      answer.complete(const Right(_outcome));
      await running;

      expect(cubit.state, const ComparePicksState.running());
    },
  );
}
